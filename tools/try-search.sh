#!/usr/bin/env bash
# Asks `bloodsidian --answer-search` what KDE's search would ask, on a bus made for this. Your desktop is not touched, and no window opens.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
if [ "${1:-}" != inside ]; then exec env -u DISPLAY -u WAYLAND_DISPLAY dbus-run-session -- "$0" inside; fi
tmp=$(mktemp -d); pids=()
trap 'kill "${pids[@]}" 2>/dev/null || true; rm -rf "$tmp"' EXIT
bad() { echo "try-search: $1" >&2; exit 1; }
app="$root/bin/bloodsidian"; name=io.github.sakib3201.Bloodsidian.Search
export XDG_RUNTIME_DIR="$tmp/run" XDG_STATE_HOME="$tmp/state" XDG_CONFIG_HOME="$tmp/config"
mkdir -m 700 "$XDG_RUNTIME_DIR"
cp -r "$root/testdata/vault" "$tmp/Notes"
mkdir -p "$tmp/state/bloodsidian" "$tmp/bin"
echo "{\"version\":1,\"paths\":[\"$tmp/Notes\"]}" > "$tmp/state/bloodsidian/vaults.json"
# Stands in for the program that would open a window.
printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "%s/started"\n' "$tmp" > "$tmp/bin/setsid"; chmod +x "$tmp/bin/setsid"
export PATH="$tmp/bin:$PATH"
"$app" --answer-search & pids+=($!)
ask() { gdbus call --session --dest $name --object-path /find --method "org.kde.krunner1.$@"; }
for _ in $(seq 50); do busctl --user --address="$DBUS_SESSION_BUS_ADDRESS" status $name >/dev/null 2>&1 && break; sleep 0.1; done
ask Match "garden pl" | tee "$tmp/said" | grep -q "'Garden plan.md', 'Garden plan', 'io.github.sakib3201.Bloodsidian', 30" || bad "the note was not offered: $(cat "$tmp/said")"
ask Match "garden plan" | grep -q "'Garden plan', 'io.github.sakib3201.Bloodsidian', 100" || bad "the exact name does not count more"
[ "$(ask Match "g")" = "(@a(sssida{sv}) [],)" ] || bad "one letter should find nothing"
[ "$(ask Actions)" = "(@a(sss) [],)" ] || bad "Actions has a wrong answer"
if ask Nonsense >/dev/null 2>&1; then bad "an unknown question was answered"; fi
ask Run "../../etc/passwd" "" >/dev/null; sleep 0.3
[ ! -e "$tmp/started" ] || bad "something outside the folder was opened"
ask Run "Garden plan.md" "" >/dev/null
for _ in $(seq 50); do [ -e "$tmp/started" ] && break; sleep 0.1; done
[ "$(cat "$tmp/started")" = "$(printf '%s\n' -f "$app" "$tmp/Notes" --note "Garden plan.md")" ] || bad "a new window would start wrongly: $(cat "$tmp/started")"
rm "$tmp/started"
# With a window that has this folder, the note opens there.
BLOODSIDIAN_SOCKET="$tmp/run/bloodsidian.sock" "$app" "$tmp/Notes" --note Home.md --off-screen 20 2>/dev/null & pids+=($!)
for _ in $(seq 100); do [ -S "$tmp/run/bloodsidian.sock" ] && break; sleep 0.1; done
sleep 1
ask Run "Garden plan.md" "" >/dev/null; sleep 1
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"get_context","arguments":{}}}' | "$root/bin/bloodsidian-mcp" > "$tmp/said"
grep -q 'Garden plan.md' "$tmp/said" || bad "the open window did not show the note: $(cat "$tmp/said")"
[ ! -e "$tmp/started" ] || bad "a second window would have opened"
echo "ok: the desktop's search finds and opens notes"
