#!/usr/bin/env python3
"""Lets a pretended desktop turn light and dark, on a bus made for this, and looks whether the app follows.
It also takes the messages about tasks that are due. Your desktop is not touched."""
import json, os, pathlib, shutil, socket, struct, subprocess, sys, tempfile, time

root = pathlib.Path(__file__).resolve().parent.parent
if sys.argv[1:] != ["inside"]:
    env = {k: v for k, v in os.environ.items() if k not in ("DISPLAY", "WAYLAND_DISPLAY")}
    os.execvpe("dbus-run-session", ["dbus-run-session", "--", sys.executable, __file__, "inside"], env)


def pad(b, n):
    return b + b"\0" * (-len(b) % n)


def text(b, s):
    s = s.encode()
    return pad(b, 4) + struct.pack("<I", len(s)) + s + b"\0"


class Portal:
    """Just enough of D-Bus to be asked for the colour scheme."""

    def __init__(self):
        place = next(p[5:] for one in os.environ["DBUS_SESSION_BUS_ADDRESS"].split(";") for p in one.split(":", 1)[1].split(",") if p.startswith("path="))
        self.s = socket.socket(socket.AF_UNIX)
        self.s.connect(place)
        self.f = self.s.makefile("rb")
        self.s.sendall(b"\0AUTH EXTERNAL %s\r\n" % str(os.getuid()).encode().hex().encode())
        assert self.f.readline().startswith(b"OK")
        self.s.sendall(b"BEGIN\r\n")
        self.serial, self.asked, self.told = 0, 0, []
        bus = {1: "/org/freedesktop/DBus", 2: "org.freedesktop.DBus", 6: "org.freedesktop.DBus"}
        self.send(1, {**bus, 3: "Hello"})
        self.send(1, {**bus, 3: "RequestName"}, "su", pad(text(b"", "org.freedesktop.portal.Desktop"), 4) + struct.pack("<I", 4))
        self.send(1, {**bus, 3: "RequestName"}, "su", pad(text(b"", "org.freedesktop.Notifications"), 4) + struct.pack("<I", 4))

    def send(self, kind, fields, signature="", body=b""):
        self.serial += 1
        head = b""
        for code, v in {**fields, **({8: signature} if signature else {})}.items():
            head = pad(head, 8) + bytes([code])
            if code == 5:
                head = pad(head + b"\1u\0", 4) + struct.pack("<I", v)
            elif code == 8:
                head += b"\1g\0" + bytes([len(v)]) + v.encode() + b"\0"
            else:
                head = text(head + (b"\1o\0" if code == 1 else b"\1s\0"), v)
        self.s.sendall(pad(struct.pack("<cBBBIII", b"l", kind, 0, 1, len(body), self.serial, len(head)) + head, 8) + body)

    def hear(self, value, seconds):
        """Answers questions for a while."""
        end = time.time() + seconds
        while time.time() < end:
            self.s.settimeout(0.1)
            try:
                if not self.s.recv(1, socket.MSG_PEEK):
                    return
            except TimeoutError:
                continue
            self.s.settimeout(5)
            head = self.f.read(16)
            _, kind, _, _, body, serial, fields = struct.unpack("<cBBBIII", head)
            rest = self.f.read((fields + 7) // 8 * 8 + body)
            if kind == 1 and b"Read\0" in rest and b"color-scheme" in rest:
                at = rest.index(b"\7\1s\0") + 4
                size = struct.unpack("<I", rest[at:at + 4])[0]
                self.asked += 1
                self.send(2, {5: serial, 6: rest[at + 4:at + 4 + size].decode()}, "v", pad(b"\1v\0\1u\0", 4) + struct.pack("<I", value))

            if kind == 1 and b"Notify\0" in rest:
                at = rest.index(b"\7\1s\0") + 4
                size = struct.unpack("<I", rest[at:at + 4])[0]
                self.told.append(rest[-body:].decode(errors="replace"))
                self.send(2, {5: serial, 6: rest[at + 4:at + 4 + size].decode()}, "u", struct.pack("<I", 1))

    def turn(self, value):
        body = pad(text(text(b"", "org.freedesktop.appearance"), "color-scheme") + b"\1u\0", 4) + struct.pack("<I", value)
        self.send(4, {1: "/org/freedesktop/portal/desktop", 2: "org.freedesktop.portal.Settings", 3: "SettingChanged"}, "ssv", body)


def ground(env):
    ask = {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "get_look", "arguments": {}}}
    out = subprocess.run([root / "bin/bloodsidian-mcp"], input=json.dumps(ask) + "\n", capture_output=True, text=True, env=env, timeout=10).stdout
    look = json.loads(json.loads(out.splitlines()[-1])["result"]["content"][0]["text"])
    return next(s["now"] for s in look["settings"] if s["name"] == "color.ground")


tmp = pathlib.Path(tempfile.mkdtemp())
app = None
try:
    (tmp / "config/bloodsidian").mkdir(parents=True)
    (tmp / "run").mkdir(mode=0o700)
    shutil.copytree(root / "testdata/vault", tmp / "Notes")
    env = {**os.environ, "XDG_CONFIG_HOME": str(tmp / "config"), "XDG_STATE_HOME": str(tmp / "state"), "XDG_RUNTIME_DIR": str(tmp / "run"), "BLOODSIDIAN_SOCKET": str(tmp / "run/bloodsidian.sock")}
    look = tmp / "config/bloodsidian/look.json"
    follow = '{"theme.light": "Warm paper", "theme.dark": "Soft dark"}'
    portal = Portal()
    portal.hear(2, 0.3)

    def expect(want, what):
        for _ in range(20):
            portal.hear(2, 0.2)
            if (now := ground(env)) == want:
                return
        sys.exit(f"try-desktop: {what}: the ground is {now}, not {want}")

    look.write_text("{}")
    app = subprocess.Popen([root / "bin/bloodsidian", tmp / "Notes", "--off-screen", "60"], env=env, stderr=subprocess.DEVNULL)
    while not (tmp / "run/bloodsidian.sock").exists():
        time.sleep(0.05)
        assert app.poll() is None, "the app ended"
    portal.hear(2, 1)
    assert portal.asked == 0, "the desktop was asked although the look does not follow it"
    look.write_text(follow)
    expect("#f7f1e3", "a light desktop")
    portal.turn(1)
    expect("#24262d", "it turned dark")
    portal.turn(2)
    expect("#f7f1e3", "it turned light again")
    look.write_text('{"theme": "Soft dark"}')
    expect("#24262d", "the look stopped following")
    portal.turn(2)
    portal.hear(2, 0.8)
    assert ground(env) == "#24262d", "it still follows"
    # A task that is due today is told once, when that is wanted.
    (tmp / "Notes/Due.md").write_text(f"- [ ] Water <beans> ü 📅 {time.strftime('%Y-%m-%d')}\n- [x] Done 📅 {time.strftime('%Y-%m-%d')}\n")
    portal.hear(2, 0.8)
    assert not portal.told, "a task was told although nobody asked for it"
    look.write_text('{"layout.reminders": "on"}')
    for _ in range(20):
        portal.hear(2, 0.2)
        if portal.told:
            break
    assert len(portal.told) == 1 and "Water &lt;beans&gt; ü · Due" in portal.told[0] and "Done" not in portal.told[0], f"the message about a task is wrong: {portal.told}"
    portal.hear(2, 16)
    assert len(portal.told) == 1, "a task was told twice"
    assert app.poll() is None, "the app ended"
finally:
    if app:
        app.terminate()
        app.wait()
    shutil.rmtree(tmp)
print("ok: the look follows the desktop's light and dark, and it is told about tasks that are due")
