#!/usr/bin/env bash
# Builds the graphics library from source so that it reserves less memory, and puts it in .toolchain/.
# Takes several minutes and needs Rust. `just setup` puts the official build back.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tag=v29.0.1.1
[ -d .toolchain/lib ] || { echo "Run 'just setup' first." >&2; exit 1; }
src=.cache/wgpu-native
[ -d "$src" ] || git clone -q --depth 1 --branch "$tag" --recurse-submodules --shallow-submodules https://github.com/gfx-rs/wgpu-native "$src"
# The one change, described in the README of Blood's ui package.
sed -i 's/memory_hints: Default::default(),/memory_hints: wgt::MemoryHints::MemoryUsage,/' "$src/src/conv.rs"
grep -q 'memory_hints: wgt::MemoryHints::MemoryUsage,' "$src/src/conv.rs" || { echo "light-wgpu: the line to change was not found" >&2; exit 1; }
# The build reads C headers with libclang. It is unpacked here, not installed.
llvm=$PWD/.cache/clang-libs
if ! compgen -G "$llvm/usr/lib64/libclang.so*" > /dev/null; then
    rm -rf "$llvm" && mkdir -p "$llvm"
    (cd "$llvm" && dnf -q download --arch x86_64 clang-libs && rpm -K ./*.rpm > /dev/null && rpm2cpio ./*.rpm | cpio -idm --quiet && rm ./*.rpm)
fi
export LIBCLANG_PATH=$llvm/usr/lib64
headers=$(echo "$PWD"/.toolchain/lib/clang/*/include)
export BINDGEN_EXTRA_CLANG_ARGS="-I$headers"
(cd "$src" && cargo build --release --locked -j "$(( ($(nproc) + 1) / 2 ))")
cp .toolchain/lib/libwgpu_native.so "$src/official.so"
cp "$src/target/release/libwgpu_native.so" .toolchain/lib/
echo "ok: lighter graphics library in .toolchain/lib"
