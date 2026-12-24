#!/usr/bin/env bash
# Fails if our code names anything that could change a file. Tests may write, to memory. Goes away with slice 3.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
pattern='\.(write[a-z_]*|remove[a-z_]*|rename[a-z_]*|exchange|truncate|open|open_os|open_mode_os|copy_file[a-z_]*|make_dir[a-z_]*|create_dir[a-z_]*|symlink|link_os|set_times[a-z_]*|temp_[a-z_]*)\('
if grep -rnE "(Fs|std\.sys|std\.os)$pattern|std\.sys\.(Process|Command)" app lib --include='*.blood' --exclude='*_tests.blood'; then
    echo "read-only: the lines above could change files" >&2
    exit 1
fi
echo "ok: read-only"
