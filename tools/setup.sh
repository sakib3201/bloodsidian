#!/usr/bin/env bash
# Builds .toolchain/: a clang wrapper plus the headers and libraries Blood's `ui` needs on Fedora.
# Nothing is installed system-wide and no sudo is needed. Safe to run again.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tc="$root/.toolchain"
clang=${BLOODSIDIAN_CLANG:-$HOME/.local/blood-llvm/bin/clang}
packages=(wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel dbus-devel)
wgpu_tag=v29.0.1.1
wgpu_sha=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a

for cmd in blood dnf rpm2cpio cpio curl unzip sha256sum; do
    command -v "$cmd" >/dev/null || { echo "setup: missing command: $cmd" >&2; exit 1; }
done
[ -x "$clang" ] || { echo "setup: no clang at $clang (set BLOODSIDIAN_CLANG)" >&2; exit 1; }

# Build in a fresh folder, and replace the old one only when everything has worked.
new="$root/.toolchain.new"
rm -rf "$new"
mkdir -p "$new"/{bin,include,lib/clang,rpms,unpacked}

echo "==> development packages"
(cd "$new/rpms" && dnf -q download --arch x86_64 "${packages[@]}")
rpm -K "$new"/rpms/*.rpm >/dev/null || { echo "setup: bad package signature" >&2; exit 1; }
for rpm in "$new"/rpms/*.rpm; do
    (cd "$new/unpacked" && rpm2cpio "$rpm" | cpio -idm --quiet)
done
cp -r "$new/unpacked/usr/include/." "$new/include/"
# D-Bus keeps one header beside its library.
cp "$new/unpacked/usr/lib64/dbus-1.0/include/dbus/dbus-arch-deps.h" "$new/include/dbus-1.0/dbus/"
# The linker wants unversioned names, so point them at the system's runtime libraries.
for lib in wayland-client xcb xcb-randr xkbcommon freetype harfbuzz fontconfig dbus-1; do
    found=$(find /usr/lib64 -maxdepth 1 -name "lib$lib.so.[0-9]*" | sort | head -n 1)
    [ -n "$found" ] || { echo "setup: lib$lib is not installed" >&2; exit 1; }
    ln -s "$found" "$new/lib/lib$lib.so"
done

echo "==> wgpu-native $wgpu_tag"
curl -fsSL -o "$new/wgpu.zip" \
    "https://github.com/gfx-rs/wgpu-native/releases/download/$wgpu_tag/wgpu-linux-x86_64-release.zip"
echo "$wgpu_sha  $new/wgpu.zip" | sha256sum -c --quiet
unzip -q "$new/wgpu.zip" -d "$new/wgpu"
cp -r "$new/wgpu/include/." "$new/include/"
cp "$new/wgpu/lib/libwgpu_native.so" "$new/lib/"

echo "==> clang wrapper"
# Blood trusts headers only in system folders or in <compiler>/lib/clang and <compiler>/include.
# Clang's own headers are therefore copied here, next to the wrapper.
resource=$("$clang" -print-resource-dir)
version=$(basename "$resource")
cp -rL "$resource" "$new/lib/clang/$version"
cat > "$new/bin/clang" <<WRAPPER
#!/bin/sh
exec "$clang" -resource-dir "$tc/lib/clang/$version" -DUI_LINUX_HAS_WGPU=1 \\
    -I"$tc/include" -I"$tc/include/freetype2" -I"$tc/include/harfbuzz" -I"$tc/include/dbus-1.0" \\
    -L"$tc/lib" -Wl,-rpath,"$tc/lib" "\$@"
WRAPPER
chmod +x "$new/bin/clang"

rm -rf "$new"/{rpms,unpacked,wgpu,wgpu.zip} "$tc"
mv "$new" "$tc"
# The guardrails for commits and pushes: see AGENTS.md.
git config core.hooksPath .githooks
echo "==> done. Try: just run"
