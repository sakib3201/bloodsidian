#!/usr/bin/env python3
"""Runs the app off screen on a copy of the sample vault, and works in it through bin/bloodsidian-mcp as an agent would."""
import json, os, pathlib, shutil, socket, stat, subprocess, sys, tempfile, time

root = pathlib.Path(__file__).resolve().parent.parent
tmp = pathlib.Path(tempfile.mkdtemp(prefix="bloodsidian-agent-"))
vault = tmp / "vault"
shutil.copytree(root / "testdata/vault", vault)
before = {p: p.read_bytes() for p in vault.rglob("*") if p.is_file()}
sock = tmp / "bloodsidian.sock"
env = dict(os.environ, XDG_STATE_HOME=str(tmp / "state"), XDG_CONFIG_HOME=str(tmp / "config"), XDG_RUNTIME_DIR=str(tmp), BLOODSIDIAN_SOCKET=str(sock))
app = subprocess.Popen([root / "bin/bloodsidian", vault, "--edit", "--note", "Garden plan.md", "--off-screen", "14"], env=env)
mcp = subprocess.Popen([root / "bin/bloodsidian-mcp"], env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
META = {"io.modelcontextprotocol/clientInfo": {"name": "trial", "version": "1"}, "io.modelcontextprotocol/protocolVersion": "2026-07-28", "io.modelcontextprotocol/clientCapabilities": {}}
count = 0


def send(method, params=None, modern=True):
    global count
    count += 1
    params = dict(params or {})
    if modern:
        params["_meta"] = META
    mcp.stdin.write(json.dumps({"jsonrpc": "2.0", "id": count, "method": method, "params": params}) + "\n")
    mcp.stdin.flush()
    got = json.loads(mcp.stdout.readline())
    assert got["id"] == count, got
    return got


def tool(name, **args):
    got = send("tools/call", {"name": name, "arguments": args})["result"]
    assert got["resultType"] == "complete"
    return got["content"][0]["text"], got["isError"]


try:
    for _ in range(100):
        if sock.exists():
            break
        time.sleep(0.05)
    assert stat.S_IMODE(sock.stat().st_mode) == 0o600, "others can open the socket"
    # Both kinds of clients find the tools.
    assert send("server/discover")["result"]["supportedVersions"] == ["2026-07-28"]
    assert send("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}}, False)["result"]["protocolVersion"] == "2025-06-18"
    mcp.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n')
    names = [t["name"] for t in send("tools/list")["result"]["tools"]]
    assert names == [t["name"] for t in send("tools/list", None, False)["result"]["tools"]] and "insert_block" in names, names
    assert send("resources/list")["error"]["code"] == -32601

    script = 'const y = slider("Years", {min: 1, max: 30, value: 10})\ntext("Total", 100 * y)'
    said, bad = tool("check_script", script=script)
    assert not bad and "Total 1000" in said, said
    assert tool("check_script", script="while (true) {}")[1]
    assert tool("check_script", script='require("fs")')[1]

    said, bad = tool("get_context")
    here = json.loads(said)
    assert not bad and here["note"] == "Garden plan.md" and here["may_edit"], said
    said, bad = tool("insert_block", text=f"```psycho\n{script}\n```", version=here["version"])
    assert not bad, said
    said, bad = tool("insert_block", text="Again", version=here["version"])
    assert bad and "slider" in said, "an old version was accepted"
    assert tool("read_note", path="../state")[1] and tool("open_note", path="Nothing.md")[1]
    # Searching and new notes are off until the user allows them.
    for name, args in (("search_notes", {"query": "beans"}), ("make_note", {"path": "New.md", "text": "x"})):
        said, bad = tool(name, **args)
        assert bad and "not allowed" in said, said
    assert not (vault / "New.md").exists()
    # A graph: refused with its line, then drawn in the note.
    said, bad = tool("check_graph", graph="A -- B\nB -- B")
    assert bad and "Line 2" in said, said
    graph = "title: Beds\n[Soil]\nCompost -> Beans: feeds\n[Plants]\nBeans -- Peas"
    said, bad = tool("check_graph", graph=graph)
    assert not bad and "3 names, 2 lines" in said, said
    said, bad = tool("insert_block", text=f"```graph\n{graph}\n```", version=json.loads(tool("get_context")[0])["version"])
    assert not bad, said
    # The look: read it, change it, and be refused what cannot be used.
    said, bad = tool("get_look")
    assert said.startswith("{"), (said[:300], bad)
    names = {t["name"]: t for t in json.loads(said)["settings"]}
    assert not bad and names["layout.sidebar_width"]["now"] == "292" and names["color.heading"]["kind"] == "colour", said
    said, bad = tool("change_look", changes={"color.heading": "#ffb38a", "layout.sidebar_width": 230})
    assert not bad and "230" in said, said
    said, bad = tool("change_look", changes={"color.text": "#222222"})
    assert bad and "hard to see" in said, said
    assert tool("change_look", changes={"layout.hide": "sidebar"})[1] and tool("change_look", changes={})[1]
    look = tmp / "config/bloodsidian/look.json"
    for _ in range(100):
        if look.exists():
            break
        time.sleep(0.05)
    assert json.loads(look.read_text()) == {"color.heading": "#ffb38a", "layout.sidebar_width": 230}, look.read_text()
    # A change in an editor counts too, and shows up for the agent.
    look.write_text('{"size.body": 22}')
    for _ in range(60):
        if json.loads(tool("get_look")[0])["changes"][-1]["who"] == "The file":
            break
        time.sleep(0.05)
    seen = {t["name"]: t["now"] for t in json.loads(tool("get_look")[0])["settings"]}
    assert seen["size.body"] == "22" and seen["color.heading"] == "#e8e8ea", seen
    history = json.loads((tmp / "state/bloodsidian/look-history.json").read_text())
    assert history["steps"][0]["who"] == "trial", history
    # The app saves by itself, and nothing else changed.
    want = f"```graph\n{graph}\n```"
    assert f"```psycho\n{script}\n```" in tool("read_note")[0].replace("\\n", "\n").replace('\\"', '"')
    for _ in range(100):
        if want in (vault / "Garden plan.md").read_text():
            break
        time.sleep(0.05)
    changed = [p.name for p, old in before.items() if p.read_bytes() != old]
    assert changed == ["Garden plan.md"], changed
    assert (vault / "Garden plan.md").read_bytes().startswith(before[vault / "Garden plan.md"].rstrip())
    # A client that says nothing, or too much, does not hold up the others for long.
    with socket.socket(socket.AF_UNIX) as s:
        s.connect(str(sock))
        assert not tool("get_context")[1]
    app.wait(20)
    assert app.returncode == 0 and not sock.exists()
    assert "not open" in tool("get_context")[0]
    print("ok: an agent found the open note, tested a script and a graph and wrote both into the note")
finally:
    app.poll() is None and app.kill()
    mcp.stdin.close()
    mcp.wait(5)
    shutil.rmtree(tmp)
