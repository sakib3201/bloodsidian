#!/usr/bin/env bash
# Times everything the app does on a vault, without a window, and shows the memory it holds. With a second program, both
# run in turns and the table shows them side by side: the best of the half-way times, and the memory afterwards.
#   tools/bench.sh VAULT [OTHER_PROGRAM] [ROUNDS]
set -euo pipefail
[ $# -ge 1 ] && [ -d "$1" ] || { echo "usage: bench.sh VAULT [OTHER_PROGRAM] [ROUNDS]" >&2; exit 2; }
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out=$(mktemp -d); trap 'rm -r "$out"' EXIT
for i in $(seq "${3:-2}"); do
    [ -z "${2:-}" ] || "$2" "$1" --bench --size 1920x1080 2> "$out/old.$i"
    "$root/bin/bloodsidian" "$1" --bench --size 1920x1080 2> "$out/new.$i"
done
python3 -I - "$out" <<'PY'
import glob, sys
def read(kind):
    best = {}
    for f in sorted(glob.glob(f"{sys.argv[1]}/{kind}.*")):
        for line in open(f):
            p = line.rstrip("\n").split("\t")
            if len(p) != 6 or p[0] == "operation": continue
            us, worst, asked, kb = map(int, p[2:])
            b = best.get(p[0])
            best[p[0]] = (us, worst, asked, kb) if b is None else tuple(map(min, b, (us, worst, asked, kb)))
    return best
new, old = read("new"), read("old")
print(f"{'':32}{'half within':>22}{'worst':>22}{'memory after':>20}")
def pair(a, b, unit, digits):
    return (f"{a:.{digits}f} -> " if a is not None else "") + f"{b:.{digits}f} {unit}"
for name, n in new.items():
    o = old.get(name)
    print(f"{name:32}{pair(o and o[0] / 1000, n[0] / 1000, 'ms', 2):>22}{pair(o and o[1] / 1000, n[1] / 1000, 'ms', 2):>22}{pair(o and o[3] / 1024, n[3] / 1024, 'MB', 1):>20}")
PY
