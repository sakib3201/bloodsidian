#!/usr/bin/env bash
# Runs the real window loop off screen on a copy of the sample vault, changes files meanwhile, and checks what it did.
# Everything it touches is in a temporary folder.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_STATE_HOME=$tmp/state
cp -r "$root/testdata/vault" "$tmp/vault"
mkdir "$tmp/new"
for i in $(seq 500); do echo "# New $i" > "$tmp/new/New $i.md"; done
run() { "$root/bin/bloodsidian" "$tmp/vault" --off-screen "$@" 2>&1; }

run 5 --note Embeds.md > "$tmp/first" &
app=$!
sleep 2
cp "$tmp"/new/*.md "$tmp/vault/"
wait $app
cat "$tmp/first"
grep -q " 1 refreshes" "$tmp/first" || { echo "try-loop: 500 changed files should cause one refresh" >&2; exit 1; }
grep -q "[1-9] pictures" "$tmp/first" || { echo "try-loop: no pictures were decoded" >&2; exit 1; }

ls "$tmp/state/bloodsidian"
grep -q '"Embeds.md"' "$tmp"/state/bloodsidian/* || { echo "try-loop: the open note was not remembered" >&2; exit 1; }
run 2 > "$tmp/second"
cat "$tmp/second"
grep -q "[1-9] pictures" "$tmp/second" || { echo "try-loop: Embeds.md was not opened again" >&2; exit 1; }

# The small window for one line opens, draws, and leaves the open notes of the folder as they were.
before=$(cat "$tmp"/state/bloodsidian/* 2>/dev/null | cksum)
run 1 --quick-note > "$tmp/line"
grep -q "[1-9][0-9]* frames" "$tmp/line" || { echo "try-loop: the small window drew nothing" >&2; exit 1; }
grep -q "the field has the keyboard" "$tmp/line" || { echo "try-loop: what is typed in the small window goes nowhere" >&2; exit 1; }
[[ $before = "$(cat "$tmp"/state/bloodsidian/* 2>/dev/null | cksum)" ]] || { echo "try-loop: the small window changed what is remembered" >&2; exit 1; }

# A damaged file starts afresh.
for f in "$tmp"/state/bloodsidian/*; do echo '{"broken' > "$f"; done
run 1
for f in "$tmp"/vault/*.md; do n=${f##*/}; [[ $n = New* ]] || cmp "$f" "$root/testdata/vault/$n"; done
echo "ok: loop"
