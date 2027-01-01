#!/usr/bin/env bash
# Builds the app for web pages: stages app/ with web/in_browser.blood beside it, and adds Blood's own package for the browser.
#   web/build.sh FOLDER   puts app.wasm and Blood's scripts for the page there
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: web/build.sh FOLDER" >&2; exit 2; }
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); st="$root/.cache/web-stage"
mkdir -p "$1" "$st"; out=$(cd "$1" && pwd)
blood="$root/.cache/blood-v0.0.30"
[ -d "$blood/pkg/ui/web" ] || "$root/tools/vendor.sh" --verify
rsync -a --delete --exclude .blood --exclude /app/in_browser.blood "$root/app" "$root/lib" "$root/mcp" "$root/pkg" "$st/"
rsync -a "$blood/pkg/ui/web" "$st/pkg/ui/"
sed 's|"pkg/ui/tokens",|"pkg/ui/tokens", "pkg/ui/web",|' "$root/workspace.blood" > "$st/workspace.blood"
names='"open_surface", "close_surface", "step_surface", "edit_surface", "read_surface_*", "set_width", "open_vault", "settle", "news", "tell", "read_said", "take_clip", "take_sizes"'
sed -i "s|Dep { name: \"ui.doc\" },|Dep { name: \"ui.doc\" }, Dep { name: \"ui.web\" },|; s|symbols: \[\"mallopt\"|symbols: [$names, \"mallopt\"|" "$st/app/package.blood"
cmp -s "$root/web/in_browser.blood" "$st/app/in_browser.blood" || cp "$root/web/in_browser.blood" "$st/app/in_browser.blood"
cd "$st"
export BLOOD_CC="${BLOOD_WASM_CC:-$HOME/.local/blood-llvm/bin/clang}" BLOOD_WASM_LD="${BLOOD_WASM_LD:-$HOME/.local/blood-llvm/bin/wasm-ld}"
# For its size: a visitor downloads it.
blood build bloodsidian --emit cdylib --target wasm32-unknown-unknown --release --opt "${WEB_OPT:-z}" -o "$out/app.wasm"
cp "$blood/pkg/ui/web/js/"{abi,render,trap,window}.js "$out/"
# The page also calls what web/in_browser.blood exports beside Blood's own functions.
sed -i 's|^    close() {$|    ask(fn) { return guard(() => fn(e, handle, alloc)) },\n    close() {|' "$out/window.js"
grep -q "ask(fn)" "$out/window.js"
cp "$blood/LICENSE" "$out/BLOOD-LICENSE.txt" 2>/dev/null || cp "$root/pkg/LICENSE" "$out/BLOOD-LICENSE.txt"
echo "app.wasm: $(stat -c %s "$out/app.wasm") bytes, $(gzip -9c "$out/app.wasm" | wc -c) compressed"
