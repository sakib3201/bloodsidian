#!/usr/bin/env bash
# Builds what people install, into dist/: an archive, a Flatpak, an RPM if rpmbuild is there, the script get.sh, and SHA256SUMS over all of them.
#   tools/package.sh             SIGN_KEY=<gpg key> also signs the RPM and the sums, and puts the public key into the program and into dist/
# Nothing is sent anywhere.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); cd "$root"
export BLOOD_CC="$root/tools/cc.sh"
# For every x86-64 computer, not only for one like this.
export BLOOD_CPU=generic
if [ -n "${SIGN_KEY:-}" ]; then
    gpg --list-secret-keys "$SIGN_KEY" >/dev/null 2>&1 || { echo "package: there is no secret key $SIGN_KEY" >&2; exit 1; }
    ! command -v rpmbuild >/dev/null || command -v rpmsign >/dev/null || { echo "package: signing the RPM needs rpmsign, from the package rpm-sign" >&2; exit 1; }
fi
id=io.github.sakib3201.Bloodsidian
version=$(sed -n 's/.*version: "\([0-9.]*\)".*/\1/p' app/package.blood | head -n 1)
for f in app/args.blood mcp/main.blood; do
    grep -q "VERSION: str = \"$version\"" $f || { echo "package: $f and app/package.blood name different versions" >&2; exit 1; }
done
# Times and order in the archive come from the commit, not from this moment.
stamp=$(git log -1 --format=%ct); name="bloodsidian-$version-linux-x86_64"
work="$root/.cache/package"; tree="$work/$name"; app="$tree/lib/bloodsidian"
rm -rf "$work"; mkdir -p "$app"/{bin,lib,assets,LICENSES} "$tree/share" dist
# What an older build left there must not go out with this one.
rm -f dist/bloodsidian-* dist/SHA256SUMS* dist/get.sh dist/release-notes.md
echo "==> program"
blood build bloodsidian.main --release -o "$app/bin/bloodsidian" >/dev/null &
one=$!
blood build bloodsidian_mcp.main --release -o "$app/bin/bloodsidian-mcp" >/dev/null || { wait $one; exit 1; }
wait $one
cp "$root/.toolchain/lib/libwgpu_native.so" "$app/lib/"
cp -r assets/fonts "$app/assets/"
cp LICENSE "$app/LICENSES/Bloodsidian.txt"
cp pkg/LICENSE "$app/LICENSES/Blood.txt"
# The copyright that stands at the top of the protocol.
sed -n '/^ \* Copyright/,/^ \*\//p' tools/wayland/third_party/text-input-unstable-v3-protocol.c | sed 's/^ \*\/\{0,1\} \{0,1\}//' > "$app/LICENSES/text-input.txt"
cp packaging/wgpu-native-LICENSE.txt "$app/LICENSES/wgpu-native.txt"
cp packaging/bloodsidian-update "$app/bin/"
[ -z "${SIGN_KEY:-}" ] || gpg --armor --export "$SIGN_KEY" > "$app/release-key.asc"
# The linker wrote this computer's folders into the programs. They find their library beside themselves instead.
python3 - "$app/bin/bloodsidian" "$app/bin/bloodsidian-mcp" "$root" <<'PY'
import sys
root = sys.argv[-1].encode()
for path in sys.argv[1:-1]:
    data = open(path, "rb").read()
    at = data.find(root + b"/.toolchain/lib")
    if at >= 0:
        end = data.index(b"\0", at)
        new = b"$ORIGIN/../lib"
        data = data[:at] + new + b"\0" * (end - at - len(new)) + data[end:]
        open(path, "wb").write(data)
    if root in data or b"/home/" in data:
        sys.exit(f"package: {path} still names a folder of this computer")
PY
install -Dm644 packaging/$id.desktop "$tree/share/applications/$id.desktop"
install -Dm644 packaging/$id.krunner.desktop "$tree/share/krunner/dbusplugins/$id.desktop"
install -Dm644 packaging/$id.Search.service "$tree/share/dbus-1/services/$id.Search.service"
install -Dm644 packaging/$id.svg "$tree/share/icons/hicolor/scalable/apps/$id.svg"
mkdir -p "$tree/share/metainfo"
sed "s/@VERSION@/$version/; s/@DATE@/$(date -u -d "@$stamp" +%F)/" packaging/$id.metainfo.xml > "$tree/share/metainfo/$id.metainfo.xml"
install -m755 packaging/install.sh "$tree/install.sh"
desktop-file-validate "$tree/share/applications/$id.desktop"
appstreamcli validate --no-net "$tree/share/metainfo/$id.metainfo.xml" >/dev/null || { appstreamcli validate --no-net "$tree/share/metainfo/$id.metainfo.xml"; exit 1; }

echo "==> archive"
made=("$name.tar.gz" get.sh)
install -m755 packaging/get.sh dist/get.sh
tar -C "$work" --sort=name --mtime="@$stamp" --owner=0 --group=0 --numeric-owner -cf - "$name" | gzip -9n > "dist/$name.tar.gz"

echo "==> Flatpak"
runtime=org.freedesktop.Platform; branch=26.08
if command -v flatpak >/dev/null && flatpak info "$runtime//$branch" >/dev/null 2>&1; then
    box="$work/flatpak"
    # Nothing is compiled inside, so the platform also stands in for its own SDK.
    flatpak build-init "$box" $id $runtime $runtime $branch
    cp -r "$tree/lib" "$box/files/lib"
    rm "$box/files/lib/bloodsidian/bin/bloodsidian-update"
    cp -r "$tree/share" "$box/files/share"
    # The search of the desktop cannot reach into a Flatpak.
    rm -r "$box/files/share/krunner" "$box/files/share/dbus-1"
    mkdir -p "$box/files/bin"
    for n in bloodsidian bloodsidian-mcp; do ln -s ../lib/bloodsidian/bin/$n "$box/files/bin/$n"; done
    # The notes may be in any folder of the user's own. There is no way to the internet.
    flatpak build-finish "$box" --command=bloodsidian --socket=wayland --socket=fallback-x11 --share=ipc --device=dri --filesystem=home >/dev/null
    flatpak build-export --timestamp="$(date -u -d "@$stamp" +%FT%TZ)" "$work/repo" "$box" stable >/dev/null
    flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo "$work/repo" "dist/bloodsidian-$version.flatpak" $id stable
    made+=("bloodsidian-$version.flatpak")
else echo "package: no Flatpak, because $runtime $branch is not installed" >&2; fi

echo "==> RPM"
if command -v rpmbuild >/dev/null; then
    SOURCE_DATE_EPOCH=$stamp rpmbuild -bb --quiet --define "version_ $version" --define "tree_ $tree" --define "_topdir $work/rpm" --define "_rpmdir $work/rpms" packaging/bloodsidian.spec
    for f in "$work"/rpms/x86_64/*.rpm; do
        [ -z "${SIGN_KEY:-}" ] || rpmsign --define "_openpgp_sign gpg" --define "_openpgp_sign_id $SIGN_KEY" --addsign "$f" >/dev/null
        cp "$f" dist/; made+=("$(basename "$f")")
    done
else echo "package: no RPM, because rpmbuild is not installed" >&2; fi

if [ -n "${SIGN_KEY:-}" ]; then cp "$app/release-key.asc" dist/bloodsidian-release-key.asc; made+=(bloodsidian-release-key.asc); fi
(cd dist && sha256sum "${made[@]}" > SHA256SUMS && { [ -z "${SIGN_KEY:-}" ] || gpg --local-user "$SIGN_KEY" --armor --detach-sign SHA256SUMS; })
echo "==> done"; ls -l dist
