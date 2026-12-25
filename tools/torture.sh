#!/usr/bin/env bash
# Two programs change the same notes at once, the app through its own messages and a script. Fails if one word is lost.
#   tools/torture.sh [SECONDS]     60 by default
# Everything it touches is in a temporary folder, which is kept when something was lost.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
seconds=${1:-60}
tmp=$(mktemp -d)
export XDG_STATE_HOME=$tmp/state
cp -r "$root/testdata/vault" "$tmp/vault"
cp "$root/testdata/vault/Every block.md" "$tmp/vault/Play every block.md"
cp "$root/testdata/vault/Garden plan.md" "$tmp/vault/Play garden.md"
cp "$root/testdata/vault/Windows line endings.md" "$tmp/vault/Play windows.md"
cp "$root/testdata/vault/Properties.md" "$tmp/vault/Play properties.md"
printf 'Short' > "$tmp/vault/Play short.md"
chmod 640 "$tmp/vault/Play garden.md"
mkdir -p "$tmp/state/bloodsidian/backup"
"${BLOODSIDIAN:-$root/bin/bloodsidian}" "$tmp/vault" --edit --torture --off-screen "$seconds" > "$tmp/app" 2>&1 &
app=$!
# The script stops first, so that the app's last saves meet a quiet disk; what they replace is compared all the same.
python3 "$root/tools/torture.py" "$tmp/vault" "$tmp/state/bloodsidian/backup" "$((seconds - 2))" "$tmp/other.json" || { kill $app; exit 1; }
wait $app || { cat "$tmp/app"; exit 1; }
cat "$tmp/app"
python3 - "$tmp" "$root/testdata/vault" <<'PY'
import json, pathlib, re, sys
tmp, samples = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
other = json.loads((tmp / "other.json").read_text())
typed, settled = map(int, re.search(r"typed (\d+) words, settled (\d+)", (tmp / "app").read_text()).groups())
seen = set(other["seen"])
for base in (tmp / "vault", tmp / "state/bloodsidian/backup"):
    for p in base.rglob("*"):
        if p.is_file():
            seen.update(re.findall(r"q[as]\d+z", p.read_bytes().decode("utf-8", "replace")))
lost = [t for n, k in ((typed, "a"), (other["written"], "s")) for i in range(1, n + 1) if (t := f"q{k}{i}z") not in seen]
changed = [str(p.relative_to(samples)) for p in samples.rglob("*") if p.is_file() and (tmp / "vault" / p.relative_to(samples)).read_bytes() != p.read_bytes()]
left = [p.name for p in (tmp / "vault").rglob(".bloodsidian-*")]
if (tmp / "vault/Play garden.md").stat().st_mode & 0o777 != 0o640:
    changed.append("the permissions of Play garden.md")
if re.search(rb"[^\r]\n", (tmp / "vault/Play windows.md").read_bytes()):
    changed.append("the line endings of Play windows.md")
print(f"the app typed {typed} words and settled {settled} conflicts; the script wrote {other['written']} words")
print(f"lost: {len(lost)} {lost[:20]}; other notes changed: {changed}; temporary files left: {left}")
sys.exit(1 if lost or changed or left or typed < 20 or other["written"] < 5 else 0)
PY
rm -rf "$tmp"
echo "ok: nothing was lost in $seconds s"
