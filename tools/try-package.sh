#!/usr/bin/env bash
# Installs, updates and removes what tools/package.sh put into dist/, in a home folder made for this. Nothing of yours is touched.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
bad() { echo "try-package: $1" >&2; exit 1; }
file=$(cd "$root/dist" && ls bloodsidian-*-linux-x86_64.tar.gz | head -n 1) || bad "run tools/package.sh first"
version=${file#bloodsidian-}; version=${version%-linux-x86_64.tar.gz}
(cd "$root/dist" && sha256sum -c --quiet SHA256SUMS) || bad "dist/ does not match its sums"
export HOME="$tmp/home" XDG_STATE_HOME="$tmp/state" XDG_CONFIG_HOME="$tmp/config"
unset PREFIX LD_LIBRARY_PATH
mkdir -p "$HOME/Notes" "$tmp/release"; echo '# My note' > "$HOME/Notes/One.md"
tar -xzf "$root/dist/$file" -C "$tmp"
"$tmp/${file%.tar.gz}/install.sh"
app="$HOME/.local/bin/bloodsidian"
[ "$("$app" --version)" = "Bloodsidian $version" ] || bad "the installed program names another version"
grep -m 1 '^Exec=' "$HOME/.local/share/applications/"*Bloodsidian.desktop | grep -q -e '--last --edit %f$' || bad "the menu entry does not open notes for writing"
ldd "$app" | grep -q "libwgpu_native.so => $HOME/.local/lib/bloodsidian/" || bad "the graphics library is not the one that came along"
"$app" "$HOME/Notes" --note One.md --shot "$tmp/one.png" 2> "$tmp/said"
[ -s "$tmp/one.png" ] && ! grep -q "font not found" "$tmp/said" || { cat "$tmp/said"; bad "the installed program cannot draw"; }

# A newer release: the same files, called 99.0.0.
new=bloodsidian-99.0.0-linux-x86_64
cp -r "$tmp/${file%.tar.gz}" "$tmp/$new"; echo newer > "$tmp/$new/lib/bloodsidian/mark"
tar -C "$tmp" -czf "$tmp/release/$new.tar.gz" "$new"
(cd "$tmp/release" && sha256sum "$new.tar.gz" > SHA256SUMS)
export BLOODSIDIAN_RELEASES="file://$tmp/release"
update="$HOME/.local/bin/bloodsidian-update"
"$update" --check | grep -q "99.0.0 is there" || bad "the newer release was not seen"
cp "$tmp/release/$new.tar.gz" "$tmp/good"
printf 'x' >> "$tmp/release/$new.tar.gz"
if "$update" 2>"$tmp/said"; then bad "a changed download was installed"; fi
grep -q "nothing was installed" "$tmp/said" && [ ! -e "$HOME/.local/lib/bloodsidian/mark" ] || bad "a changed download left something behind"
cp "$tmp/good" "$tmp/release/$new.tar.gz"
"$update" >/dev/null && [ -e "$HOME/.local/lib/bloodsidian/mark" ] || bad "the newer release was not installed"
# An installed key makes releases worthless that it did not sign.
key() { mkdir -m 700 "$tmp/$1"; gpg --homedir "$tmp/$1" --batch --quiet --passphrase '' --quick-gen-key "$1@example.org" ed25519 sign never 2>/dev/null; }
sign() { rm -f "$tmp/release/SHA256SUMS.asc"; gpg --homedir "$tmp/$1" --batch --quiet --armor --detach-sign "$tmp/release/SHA256SUMS"; }
key right; key wrong
gpg --homedir "$tmp/right" --armor --export > "$HOME/.local/lib/bloodsidian/release-key.asc"
if "$update" 2>/dev/null; then bad "an unsigned release was taken although there is a key"; fi
sign wrong; if "$update" 2>/dev/null; then bad "a release signed by someone else was taken"; fi
sign right; "$update" >/dev/null || bad "a signed release was refused"
"$tmp/${file%.tar.gz}/install.sh" --remove >/dev/null
[ -z "$(find "$HOME/.local" \( -type f -o -type l \) ! -name '*.cache')" ] || { find "$HOME/.local"; bad "something was left behind"; }
[ "$(cat "$HOME/Notes/One.md")" = "# My note" ] || bad "a note was changed"
echo "ok: archive"

# get.sh: the same from nothing, the way curl hands it to sh.
get() { sh -s -- "$@" < "$root/dist/get.sh"; }
rm -rf "$HOME/.local"; cp -r "$root/dist" "$tmp/get"
export BLOODSIDIAN_RELEASES="file://$tmp/get"
printf 'x' >> "$tmp/get/$file"
if get >/dev/null 2>"$tmp/said"; then bad "get.sh installed a changed download"; fi
grep -q "nothing was installed" "$tmp/said" && [ ! -e "$HOME/.local" ] || bad "get.sh left something of a changed download behind"
cp "$root/dist/$file" "$tmp/get/$file"
mkdir "$tmp/fake"; printf '#!/bin/sh\necho "	libxcb.so.1 => not found"\n' > "$tmp/fake/ldd"; chmod +x "$tmp/fake/ldd"
if PATH="$tmp/fake:$PATH" get >/dev/null 2>"$tmp/said"; then bad "get.sh did not see that a library is missing"; fi
grep -q "^  libxcb.so.1" "$tmp/said" && [ ! -e "$HOME/.local" ] || bad "get.sh does not name the missing library"
head -c 3000 "$root/dist/get.sh" > "$tmp/half"; if sh "$tmp/half" >/dev/null 2>&1 && [ -e "$HOME/.local" ]; then bad "half of get.sh did something"; fi
get >/dev/null && get >/dev/null || bad "get.sh does not install, or not twice"
[ "$("$HOME/.local/bin/bloodsidian" --version)" = "Bloodsidian $version" ] || bad "get.sh installed another version"
get --remove >/dev/null
[ -z "$(find "$HOME/.local" \( -type f -o -type l \) ! -name '*.cache')" ] || { find "$HOME/.local"; bad "get.sh --remove left something behind"; }
[ "$(cat "$HOME/Notes/One.md")" = "# My note" ] || bad "a note was changed"
echo "ok: get.sh"

box="$root/.cache/package/flatpak"
if [ -d "$box" ]; then
    said=$(HOME="$tmp/home" flatpak build --filesystem="$tmp" "$box" bloodsidian "$tmp/home/Notes" --note One.md --shot "$tmp/two.png" 2>&1) || bad "the Flatpak does not run: $said"
    [ -s "$tmp/two.png" ] || bad "the Flatpak cannot draw: $said"
    flatpak build "$box" sh -c 'command -v xdg-open setsid' >/dev/null || bad "the Flatpak cannot open links"
    echo "ok: Flatpak"
fi

# The RPM is only unpacked: installing it would need the administrator.
rpm=$(ls "$root/dist/bloodsidian-$version"-*.x86_64.rpm 2>/dev/null | head -n 1) || true
if [ -n "$rpm" ]; then
    mkdir "$tmp/rpm"; (cd "$tmp/rpm" && rpm2cpio "$rpm" | cpio -idm --quiet)
    app="$tmp/rpm/usr/bin/bloodsidian"
    [ "$("$app" --version)" = "Bloodsidian $version" ] || bad "the program in the RPM names another version"
    ldd "$app" | grep -q "libwgpu_native.so => $tmp/rpm/" || bad "the RPM does not use its own graphics library"
    "$app" "$HOME/Notes" --note One.md --shot "$tmp/three.png" 2> "$tmp/said"
    [ -s "$tmp/three.png" ] && ! grep -q "font not found" "$tmp/said" || { cat "$tmp/said"; bad "the program in the RPM cannot draw"; }
    [ ! -e "$tmp/rpm/usr/lib/bloodsidian/bin/bloodsidian-update" ] || bad "the RPM must leave updates to dnf"
    rpm -qp --requires "$rpm" | grep -q libwgpu && bad "the RPM asks other packages for the graphics library"
    # What it needs must be something this system can give.
    while read -r need; do rpm -q --whatprovides "$need" >/dev/null 2>&1 || bad "the RPM needs $need, which nothing here provides"; done \
        < <(rpm -qp --requires "$rpm" | grep -v '^rpmlib(')
    if [ -f "$root/dist/bloodsidian-release-key.asc" ]; then
        # A list of keys of its own, so that this computer's is not touched.
        mkdir "$tmp/rpmdb"; rpmkeys --dbpath "$tmp/rpmdb" --import "$root/dist/bloodsidian-release-key.asc"
        rpmkeys --dbpath "$tmp/rpmdb" --define '_pkgverify_level all' --checksig "$rpm" >/dev/null || bad "the RPM is not signed by the release key"
        echo "ok: RPM, signed"
    else echo "ok: RPM, not signed"; fi
fi
