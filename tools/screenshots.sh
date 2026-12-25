#!/usr/bin/env bash
# Draws the README pictures from the made-up notes in docs/demo-vault, without a window.
#   tools/screenshots.sh   (or: just screenshots)
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
bin="$root/bin/bloodsidian"
[ -x "$bin" ] || { echo "screenshots: $bin is missing; run 'just build' first" >&2; exit 1; }

out="$root/docs/images"
mkdir -p "$out"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Keep the user's own look and reading position out of the pictures.
export XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_STATE_HOME"
vault="$tmp/Engineering"
cp -r "$root/docs/demo-vault" "$vault"

shot() {
    local name=$1 note=$2 size=$3
    shift 3
    "$bin" "$vault" --note "$note" --shot "$out/$name.png" --size "$size" \
        --plain-look --no-motion "$@"
    echo "wrote docs/images/$name.png"
}

shot reading "Architecture/Job queue.md" 1440x1000
shot reports "Reports/Weekly throughput.md" 1440x1320 --show props
shot scripts "Reports/Capacity planner.md" 1440x900
shot code-changes "Reviews/Lease patch.md" 1440x900
shot search "Architecture/Job queue.md" 1440x900 --find lease
shot graph "Architecture/Job queue.md" 1440x900 --show graph
