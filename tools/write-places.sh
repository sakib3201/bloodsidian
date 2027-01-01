#!/usr/bin/env bash
# Fails if our code changes files or starts programs anywhere but in the places made for it. Tests may write, to memory.
# lib/save/save.blood changes notes, lib/state/saved.blood writes the app's own state, outside the vault, lib/state/look_file.blood
# writes the one file with the look, and
# app/browser.blood starts the web browser, wl-paste, hunspell, and curl with iconv for pages that the user wants to keep, Poppler for PDFs, and lib/bridge/bridge.blood makes and takes away its own socket. lib/repo starts
# git, and lib/runner the code blocks that the user clicked.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
pattern='\.(write[a-z_]*|remove[a-z_]*|rename[a-z_]*|exchange|truncate|open|open_os|open_mode_os|copy_file[a-z_]*|make_dir[a-z_]*|create_dir[a-z_]*|symlink|link_os|set_times[a-z_]*|temp_[a-z_]*)\('
writes="(Fs|std\.sys|std\.os)$pattern"
starts='std\.sys\.(Process\.|Command|command\(|spawn|run_|exec)'
found=$(
    grep -rnE "$writes" app lib mcp --include='*.blood' --exclude='*_tests.blood' | grep -vE '^lib/(state/saved|state/look_file|save/save|bridge/bridge)\.blood:' || true
    grep -rnE "$starts" app lib mcp --include='*.blood' --exclude='*_tests.blood' | grep -v -E '^(app/browser|lib/repo/repo|lib/runner/runner)\.blood:' || true
)
if [ -n "$found" ]; then
    echo "$found" >&2
    echo "write-places: the lines above could change files" >&2
    exit 1
fi
# Agents and script blocks must have no way to git or to running code.
reach=$(
    grep -rnE '\b(runner|repo)\b' lib/bridge lib/script mcp --include='*.blood' || true
    grep -nE '\b(runner|repo)\.|\.Run\b|run_jobs|want_run|agree_to_run|start_run|agreed|act_on_git|git\.jobs|GitJob|errands\.|fetch_page|Web\.get|update\(' app/agent.blood app/blocks/script.blood || true
)
if [ -n "$reach" ]; then
    echo "$reach" >&2
    echo "write-places: agents and scripts must not reach what runs code or git" >&2
    exit 1
fi
echo "ok: only lib/save writes notes"
