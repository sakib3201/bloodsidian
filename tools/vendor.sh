#!/usr/bin/env bash
# Copies Blood packages into pkg/ from the pinned release, or checks that the copies are unchanged.
#   tools/vendor.sh md ansi      copy these packages (nested names such as math/tex work)
#   tools/vendor.sh --verify     fail if pkg/ differs from the release
set -euo pipefail

tag=v0.0.22
commit=0d07ddcf8972
url=https://github.com/anomalyco/blood

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
src="$root/.cache/blood-$tag"
list="$root/pkg/VENDORED"
[ $# -gt 0 ] || { echo "usage: vendor.sh NAME... | --verify" >&2; exit 2; }

if [ ! -d "$src" ]; then
    echo "==> fetching Blood $tag"
    mkdir -p "$root/.cache"
    tmp=$(mktemp -d "$root/.cache/fetch.XXXXXX")
    trap 'rm -rf "$tmp"' EXIT
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" --filter=blob:none --sparse "$url" "$tmp/blood"
    git -C "$tmp/blood" sparse-checkout set pkg
    mv "$tmp/blood" "$src"
fi
found=$(git -C "$src" rev-parse HEAD)
[[ $found == "$commit"* ]] || { echo "vendor: $tag is $found, expected $commit" >&2; exit 1; }
[ -z "$(git -C "$src" status --porcelain)" ] || { echo "vendor: $src was changed; delete it" >&2; exit 1; }

if [ "$1" = --verify ]; then
    bad=0
    while read -r name; do
        diff -r "$src/pkg/$name" "$root/pkg/$name" || bad=1
    done < "$list"
    # Every folder in pkg/ must come from the list.
    for dir in "$root"/pkg/*/; do
        name=$(basename "$dir")
        grep -qE "^$name(/|$)" "$list" || { echo "vendor: pkg/$name is not in VENDORED" >&2; bad=1; }
    done
    [ $bad = 0 ] || { echo "vendor: pkg/ differs from Blood $tag" >&2; exit 1; }
    echo "ok: pkg/ matches Blood $tag ($(wc -l < "$list") packages)"
    exit
fi

for name in "$@"; do
    [[ $name =~ ^[a-z0-9_]+(/[a-z0-9_]+)*$ ]] || { echo "vendor: bad name: $name" >&2; exit 2; }
    [ -f "$src/pkg/$name/package.blood" ] || { echo "vendor: Blood has no package $name" >&2; exit 1; }
done
touch "$list"
for name in "$@"; do
    rm -rf "$root/pkg/$name"
    mkdir -p "$(dirname "$root/pkg/$name")"
    cp -r "$src/pkg/$name" "$root/pkg/$name"
    echo "$name" >> "$list"
    echo "copied $name"
done
sort -u -o "$list" "$list"
echo "Add new packages to 'members' in workspace.blood."
