#!/bin/sh
# Downloads the newest Bloodsidian, checks it, and installs it for you alone, without sudo. Run it again to get a newer one.
#   curl -fsSL https://github.com/sakib3201/bloodsidian/releases/latest/download/get.sh | sh
#   curl -fsSL https://github.com/sakib3201/bloodsidian/releases/latest/download/get.sh | sh -s -- --remove
# It goes to ~/.local, or to $PREFIX. Notes and settings are never touched.
set -eu

from=${BLOODSIDIAN_RELEASES:-https://github.com/sakib3201/bloodsidian/releases/latest/download}
prefix=${PREFIX:-$HOME/.local}
home="$prefix/lib/bloodsidian"

stop() { echo "bloodsidian: $1" >&2; exit 1; }
get() { curl -fsSL --proto '=https,file' --max-time 600 -o "$tmp/$1" "$from/$1"; }

# Says how to get the libraries that are missing, for the systems whose package names are known.
say_packages() {
    kind=$(. /etc/os-release 2>/dev/null && echo " ${ID:-} ${ID_LIKE:-} ") || kind=
    case $kind in
        *" debian "* | *" ubuntu "*) echo "  sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 libdbus-1-3 libvulkan1 mesa-vulkan-drivers" ;;
        *" fedora "*) echo "  sudo dnf install libwayland-client libxkbcommon libxcb harfbuzz fontconfig freetype dbus-libs vulkan-loader mesa-vulkan-drivers" ;;
        *" arch "*) echo "  sudo pacman -S wayland libxkbcommon libxcb harfbuzz fontconfig freetype2 dbus vulkan-icd-loader ttf-dejavu" ;;
        *) echo "  Look for them in your system's packages, or use the Flatpak from https://github.com/sakib3201/bloodsidian/releases/latest" ;;
    esac
}

# All of it is a function called on the last line, so that half a download does nothing.
main() {
    case ${1:-} in
        --remove)
            [ -f "$home/install.sh" ] || stop "there is no Bloodsidian in $prefix"
            PREFIX=$prefix exec bash "$home/install.sh" --remove ;;
        "") ;;
        *) stop "unknown option $1. There is only --remove" ;;
    esac
    [ -z "${SUDO_USER:-}" ] || stop "please run this without sudo; it installs for you alone"
    [ "$(uname -s)" = Linux ] || stop "this is for Linux. On other systems there is the browser version: https://bloodsidian.pages.dev/demo/"
    [ "$(uname -m)" = x86_64 ] || stop "this needs an Intel or AMD processor with 64 bits (x86-64), and this one is $(uname -m)"
    for tool in curl tar gzip sha256sum bash ldd; do command -v "$tool" >/dev/null || stop "this needs the program $tool"; done
    libc=$(getconf GNU_LIBC_VERSION 2>/dev/null | sed 's/^glibc //') || libc=
    [ -n "$libc" ] || stop "this system has no glibc. Use the Flatpak: https://github.com/sakib3201/bloodsidian/releases/latest"
    [ "$(printf '%s\n2.38\n' "$libc" | sort -V | head -n 1)" = 2.38 ] ||
        stop "this system is too old: it has glibc $libc, and 2.38 is needed (Ubuntu 24.04, Debian 13, Fedora 39 or newer). Use the Flatpak: https://github.com/sakib3201/bloodsidian/releases/latest"
    # An installed release key must sign what comes next, and the updater knows how to check that.
    if [ -f "$home/release-key.asc" ]; then exec "$home/bin/bloodsidian-update"; fi

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM
    get SHA256SUMS || stop "no release could be reached at $from"
    file=$(grep -oE 'bloodsidian-[0-9]+\.[0-9]+\.[0-9]+-linux-x86_64\.tar\.gz$' "$tmp/SHA256SUMS" | head -n 1)
    [ -n "$file" ] || stop "this release has no archive"
    echo "Downloading $file ..."
    get "$file" || stop "the download failed"
    (cd "$tmp" && grep -E "  $file\$" SHA256SUMS | sha256sum -c --strict >/dev/null 2>&1) || stop "the download is damaged or was changed, so nothing was installed"
    mkdir "$tmp/new"
    tar -xzf "$tmp/$file" -C "$tmp/new" --strip-components=1 --no-same-owner
    missing=$(ldd "$tmp/new/lib/bloodsidian/bin/bloodsidian" | sed -n 's/^[[:space:]]*\([^ ]*\) => not found.*/  \1/p')
    if [ -n "$missing" ]; then
        { echo "bloodsidian: nothing was installed, because these libraries are missing:"; echo "$missing"; echo "Get them like this, and then run this again:"; say_packages; } >&2
        exit 1
    fi
    PREFIX=$prefix bash "$tmp/new/install.sh"
    if ! PATH="$PATH:/sbin:/usr/sbin" ldconfig -p 2>/dev/null | grep -q 'libvulkan\.so\.1'; then
        echo "No Vulkan was found, which the window needs. Get it like this:"; say_packages
    fi
    case ":$PATH:" in *":$prefix/bin:"*) ;; *) echo "To start it by its name alone, add $prefix/bin to your PATH." ;; esac
}

main "$@"
