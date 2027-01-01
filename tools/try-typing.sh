#!/usr/bin/env bash
# Types Japanese and Korean into the app with a pretended input method. KWin runs without a screen on a socket of its own, so no window is seen.
# Everything it touches is in a temporary folder.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
for need in kwin_wayland dbus-run-session; do command -v $need >/dev/null || { echo "try-typing: needs $need" >&2; exit 1; }; done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"/{vault,config,state,cache,data,run}; chmod 700 "$tmp/run"
"$root/tools/cc.sh" -I"$root/tools/wayland" -o "$tmp/typist" "$root"/tools/wayland/{pretend_typist,input-method-unstable-v1-protocol}.c -lwayland-client
echo "start" > "$tmp/vault/Note.md"
# Ctrl+E writes in the note. Ctrl+P opens the box for commands, a field of Blood's own, and Escape leads back to the note.
cat > "$tmp/steps" <<'S'
w3000
k^18
pにほ
pにほん
c日本
k^25
pめも
cメモ
k1
c語
p하
c한
c글
k57
w2500
S
cat > "$tmp/app.sh" <<S
#!/bin/sh
exec "$root/bin/bloodsidian" "$tmp/vault" --edit --note Note.md
S
chmod +x "$tmp/app.sh"
env -u DISPLAY -u WAYLAND_DISPLAY -u WAYLAND_SOCKET HOME="$tmp" XDG_RUNTIME_DIR="$tmp/run" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" \
    XDG_CACHE_HOME="$tmp/cache" XDG_DATA_HOME="$tmp/data" KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 TYPIST_STEPS="$tmp/steps" \
    timeout 14 dbus-run-session -- kwin_wayland --virtual --no-lockscreen --socket try-typing --inputmethod "$tmp/typist" "$tmp/app.sh" > "$tmp/log" 2>&1 || true
grep "^typist\|^bloodsidian" "$tmp/log" || { tail -n 20 "$tmp/log"; echo "try-typing: the pretended input method never ran" >&2; exit 1; }
text=$(cat "$tmp/vault/Note.md")
echo "$text"
[[ $text == *日本語한글* ]] || { echo "try-typing: the note lacks what was typed" >&2; exit 1; }
[[ $text != *にほ* && $text != *メモ* && $text != *하* ]] || { echo "try-typing: letters went where they do not belong" >&2; exit 1; }
echo "ok: input methods"
