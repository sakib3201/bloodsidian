#!/usr/bin/env bash
# Installs Bloodsidian for this user, without sudo, or takes it away again. Notes and settings are never touched.
#   ./install.sh            into ~/.local (or $PREFIX)
#   ./install.sh --remove
set -euo pipefail
prefix=${PREFIX:-$HOME/.local}
home="$prefix/lib/bloodsidian"
id=io.github.sakib3201.Bloodsidian
extras=("share/applications/$id.desktop" "share/icons/hicolor/scalable/apps/$id.svg" "share/metainfo/$id.metainfo.xml" "share/krunner/dbusplugins/$id.desktop" "share/dbus-1/services/$id.Search.service")
names=(bloodsidian bloodsidian-mcp bloodsidian-update)
if [ "${1:-}" = --remove ]; then
    [ ! -x "$home/bin/bloodsidian-update" ] || "$home/bin/bloodsidian-update" --never >/dev/null 2>&1 || true
    for n in "${names[@]}"; do [ ! -L "$prefix/bin/$n" ] || rm "$prefix/bin/$n"; done
    for f in "${extras[@]}"; do rm -f "$prefix/$f"; done
    rm -rf "$home" "$home.old"
    echo "Bloodsidian is gone. Your notes are where they were; backups of them are in ~/.local/state/bloodsidian."
    exit 0
fi
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
"$here/lib/bloodsidian/bin/bloodsidian" --version >/dev/null || { echo "install: the program does not run on this computer; see the lines above" >&2; exit 1; }
mkdir -p "$prefix/bin" "$prefix/lib"
# The new one is complete before the old one goes, and the old one stays until the next time.
rm -rf "$home.new"
cp -r "$here/lib/bloodsidian" "$home.new"
# It stays with the app, to take it away again.
cp "$here/install.sh" "$home.new/"
rm -rf "$home.old"
[ ! -e "$home" ] || mv "$home" "$home.old"
mv "$home.new" "$home"
for n in "${names[@]}"; do ln -sfn "../lib/bloodsidian/bin/$n" "$prefix/bin/$n"; done
for f in "${extras[@]}"; do install -Dm644 "$here/$f" "$prefix/$f"; done
# A menu does not always look in ~/.local/bin.
sed -i "s|^Exec=bloodsidian|Exec=\"$prefix/bin/bloodsidian\"|" "$prefix/${extras[0]}"
sed -i "s|^Exec=/usr/bin/bloodsidian|Exec=\"$prefix/bin/bloodsidian\"|" "$prefix/share/dbus-1/services/$id.Search.service"
command -v update-desktop-database >/dev/null && update-desktop-database -q "$prefix/share/applications" || true
echo "$("$home/bin/bloodsidian" --version) is installed. Start it from the menu, or with: $prefix/bin/bloodsidian FOLDER"
