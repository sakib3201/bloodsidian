#!/usr/bin/env bash
# Fails if our code changes files or starts programs anywhere but in the places made for it. Tests may write, to memory.
# lib/save/save.blood changes notes, lib/state/saved.blood writes the app's own state, outside the vault, and
# app/browser.blood starts the web browser, and lib/bridge/bridge.blood makes and takes away its own socket.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
pattern='\.(write[a-z_]*|remove[a-z_]*|rename[a-z_]*|exchange|truncate|open|open_os|open_mode_os|copy_file[a-z_]*|make_dir[a-z_]*|create_dir[a-z_]*|symlink|link_os|set_times[a-z_]*|temp_[a-z_]*)\('
writes="(Fs|std\.sys|std\.os)$pattern"
starts='std\.sys\.(Process|Command|command)'
found=$(
    grep -rnE "$writes" app lib mcp --include='*.blood' --exclude='*_tests.blood' | grep -vE '^lib/(state/saved|save/save|bridge/bridge)\.blood:' || true
    grep -rnE "$starts" app lib mcp --include='*.blood' --exclude='*_tests.blood' | grep -v '^app/browser\.blood:' || true
)
if [ -n "$found" ]; then
    echo "$found" >&2
    echo "write-places: the lines above could change files" >&2
    exit 1
fi
echo "ok: only lib/save writes notes"
