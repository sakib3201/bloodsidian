#!/bin/sh
# The C compiler for Blood, with what its package `ui` leaves out: the Wayland protocol for input methods.
# `tools/wayland/` is made by wayland-scanner from text-input-unstable-v3.xml. Without it Chinese, Japanese and Korean cannot be typed.
root=$(cd "$(dirname "$0")/.." && pwd)
exec "$root/.toolchain/bin/clang" -I"$root/tools/wayland" "$@"
