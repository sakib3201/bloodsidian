#!/usr/bin/env bash
# Fails if our code names anything that could change a file or start a program. Tests may write, to memory.
# Two files are allowed one thing each: lib/state/saved.blood writes the app's own state, outside the vault, and
# app/browser.blood starts the web browser.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
pattern='\.(write[a-z_]*|remove[a-z_]*|rename[a-z_]*|exchange|truncate|open|open_os|open_mode_os|copy_file[a-z_]*|make_dir[a-z_]*|create_dir[a-z_]*|symlink|link_os|set_times[a-z_]*|temp_[a-z_]*)\('
writes="(Fs|std\.sys|std\.os)$pattern"
starts='std\.sys\.(Process|Command|command)'
found=$(
    grep -rnE "$writes" app lib --include='*.blood' --exclude='*_tests.blood' | grep -v '^lib/state/saved\.blood:' || true
    grep -rnE "$starts" app lib --include='*.blood' --exclude='*_tests.blood' | grep -v '^app/browser\.blood:' || true
)
if [ -n "$found" ]; then
    echo "$found" >&2
    echo "read-only: the lines above could change files" >&2
    exit 1
fi
echo "ok: read-only"
