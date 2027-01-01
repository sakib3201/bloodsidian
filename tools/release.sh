#!/usr/bin/env bash
# The steps of a release on GitHub. docs/developing.md, "Releases", tells them in order.
#   tools/release.sh version 0.2.0   write a new version number into the app
#   tools/release.sh prepare         build and try everything, and write the notes: dist/ is then what goes out. Nothing is sent
#   tools/release.sh draft           put dist/ on GitHub as a draft that only you see. Publishing stays a button on GitHub
#   tools/release.sh draft --dry-run only check, and say what would be sent
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); cd "$root"
repo=sakib3201/bloodsidian
stop() { echo "release: $1" >&2; exit 1; }
version=$(sed -n 's/.*version: "\([0-9.]*\)".*/\1/p' app/package.blood | head -n 1)
notes="docs/releases/$version.md"

case ${1:-} in
version)
    new=${2:-}
    [[ $new =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || stop "a version looks like 0.2.0"
    [ "$new" != "$version" ] && [ "$(printf '%s\n%s\n' "$version" "$new" | sort -V | tail -n 1)" = "$new" ] || stop "$new is not newer than $version"
    for f in app/package.blood mcp/package.blood app/args.blood mcp/main.blood; do
        grep -qF "\"$version\"" "$f" || stop "$f does not have $version in it, so nothing was changed"
    done
    sed -i "0,/version: \"$version\"/s//version: \"$new\"/" app/package.blood mcp/package.blood
    sed -i "s/VERSION: str = \"$version\"/VERSION: str = \"$new\"/" app/args.blood mcp/main.blood
    echo "The app is now $new. Write what is new into docs/releases/$new.md, and commit both." ;;
prepare)
    [ -z "$(git status --porcelain)" ] || stop "there are changes that are not committed"
    [ -s "$notes" ] || stop "write what is new into $notes first"
    tools/package.sh
    for kind in .flatpak .x86_64.rpm; do ls dist/*"$kind" >/dev/null 2>&1 || stop "the file for $kind was not built; see the lines above"; done
    tools/try-package.sh
    rpm=$(basename dist/*.x86_64.rpm)
    { cat "$notes"; echo; sed "s/@VERSION@/$version/g; s/@RPM@/$rpm/g" docs/releases/install.md; } > dist/release-notes.md
    # The same files of the source make the same tree, also after they were merged into main.
    git rev-parse 'HEAD^{tree}' > .cache/package/source-tree
    echo "==> dist/ is ready for v$version. Once its source is on GitHub's main: just release-draft" ;;
draft)
    dry=${2:-}; [ -z "$dry" ] || [ "$dry" = --dry-run ] || stop "unknown option $dry"
    [ -s dist/release-notes.md ] && [ -s .cache/package/source-tree ] || stop "run 'just release' first"
    (cd dist && sha256sum -c --quiet SHA256SUMS) || stop "dist/ does not match its sums; run 'just release' again"
    mapfile -t files < <(sed 's/^[0-9a-f]*  /dist\//' dist/SHA256SUMS)
    [[ " ${files[*]} " == *" dist/bloodsidian-$version-linux-x86_64.tar.gz "* ]] || stop "dist/ holds another version than $version; run 'just release' again"
    files+=(dist/SHA256SUMS); [ ! -f dist/SHA256SUMS.asc ] || files+=(dist/SHA256SUMS.asc)
    git fetch --quiet origin main
    at=$(git rev-parse FETCH_HEAD)
    [ "$(git rev-parse "$at^{tree}")" = "$(cat .cache/package/source-tree)" ] ||
        stop "GitHub's main is not the source these files were built from. Merge and push main first, or run 'just release' again on it"
    state=$(gh release view "v$version" --repo $repo --json isDraft --jq .isDraft 2>/dev/null) || state=none
    [ "$state" != false ] || stop "v$version is already published. A new release needs a new number: just release-version NUMBER"
    [ "$state" != none ] || [ -z "$(git ls-remote --tags origin "v$version")" ] || stop "GitHub already has a tag v$version without a release"
    printf '%s\n' "Draft v$version from $at, with:" "${files[@]}"
    if [ "$dry" = --dry-run ]; then echo "Nothing was sent."; exit 0; fi
    if [ "$state" = true ]; then
        # A file that is no longer made must not stay in the draft.
        gh release view "v$version" --repo $repo --json assets --jq '.assets[].name' | while read -r old; do
            [[ " ${files[*]} " == *" dist/$old "* ]] || gh release delete-asset "v$version" "$old" --repo $repo --yes
        done
        gh release edit "v$version" --repo $repo --target "$at" --notes-file dist/release-notes.md
        gh release upload "v$version" "${files[@]}" --repo $repo --clobber
    else gh release create "v$version" "${files[@]}" --repo $repo --draft --target "$at" --title "Bloodsidian $version" --notes-file dist/release-notes.md; fi
    echo "Look at the draft on https://github.com/$repo/releases and press Publish there. Leave \"Set as a pre-release\" off: updates and get.sh do not see those." ;;
*) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
