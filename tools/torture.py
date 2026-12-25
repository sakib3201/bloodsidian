"""The other program of the torture test. Usage: torture.py VAULT BACKUPS SECONDS OUT.json

Adds words `qs1z`, `qs2z`, ... to the notes called "Play ...", as carefully as the app does: it swaps its new version in
and swaps back when the note changed in the meantime. Meanwhile it remembers every token seen in the vault or in the
backups, because the app keeps only the newest backups. Prints what was written and every token that was seen.
"""
import ctypes, glob, json, os, random, re, sys, time

vault, backups, seconds, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]
libc = ctypes.CDLL(None, use_errno=True)
TOKEN = re.compile(rb"q[as]\d+z")
random.seed(7)
seen, looked = set(), {}


def exchange(a, b):
    if libc.renameat2(-100, a.encode(), -100, b.encode(), 2) != 0:
        raise OSError(ctypes.get_errno(), "renameat2")


def look():
    """Collects tokens from files that are new or changed since the last look."""
    for root in (vault, backups):
        for folder, _, names in os.walk(root):
            for name in names:
                path = os.path.join(folder, name)
                try:
                    st = os.stat(path)
                    mark = (st.st_ino, st.st_mtime_ns, st.st_size)
                    if looked.get(path) == mark:
                        continue
                    with open(path, "rb") as f:
                        seen.update(TOKEN.findall(f.read()))
                    looked[path] = mark
                except FileNotFoundError:
                    pass


written = tries = 0
end = time.monotonic() + seconds
while time.monotonic() < end:
    notes = [p for p in glob.glob(vault + "/Play*.md") if "(" not in p]
    path = random.choice(notes)
    temp = os.path.join(vault, ".other-program.tmp")
    with open(path, "rb") as f:
        base = f.read()
    lines = base.split(b"\n")
    at = random.randrange(len(lines))
    token = b"qs%dz" % (written + 1)
    ending = b"\r" if lines[at].endswith(b"\r") else b""
    lines[at] = lines[at].removesuffix(b"\r") + b" " + token + ending
    with open(temp, "wb") as f:
        f.write(b"\n".join(lines))
    os.chmod(temp, os.stat(path).st_mode & 0o777)
    tries += 1
    exchange(temp, path)
    with open(temp, "rb") as f:
        fair = f.read() == base
    if fair:
        written += 1
    else:
        # The app saved in between: put its version back and count this as not written.
        exchange(temp, path)
        with open(temp, "rb") as f:
            seen.update(t for t in TOKEN.findall(f.read()) if t != token)
    os.remove(temp)
    look()
    time.sleep(random.choice([0.02, 0.05, 0.3, 1.0]))
look()
json.dump({"written": written, "tries": tries, "seen": sorted(t.decode() for t in seen)}, open(out, "w"))
