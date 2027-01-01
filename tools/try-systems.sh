#!/usr/bin/env bash
# Runs packaging/get.sh from dist/ on other Linux systems, in containers that are thrown away. Needs podman, and downloads the systems.
#   tools/try-systems.sh [IMAGE...]
# Each one must first say which libraries are missing, then install, draw a note and go away again. A system that is too old must say so.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
[ -f "$root/dist/get.sh" ] || { echo "try-systems: run 'just package' first" >&2; exit 1; }
[ $# -gt 0 ] || set -- docker.io/library/ubuntu:24.04 docker.io/library/debian:13 registry.fedoraproject.org/fedora:43 docker.io/library/archlinux:latest docker.io/library/debian:12
logs="$root/.cache/try-systems"; mkdir -p "$logs"
inside=$(cat <<'IN'
set -eu
bad() { echo "BAD: $1"; exit 1; }
. /etc/os-release
if command -v apt-get >/dev/null; then export DEBIAN_FRONTEND=noninteractive; apt-get update -qq; apt-get install -qq -y --no-install-recommends curl ca-certificates >/dev/null; fi
export BLOODSIDIAN_RELEASES=file:///dist
go() { curl -fsSL file:///dist/get.sh | sh -s -- "$@"; }
if [ "$ID${VERSION_ID:-}" = debian12 ]; then
    if go 2>/tmp/said; then bad "it was installed on a system that is too old"; fi
    cat /tmp/said; grep -q "too old" /tmp/said || bad "it does not say that the system is too old"
    echo "GOOD: says that it is too old"; exit 0
fi
# A system without a desktop lacks libraries. The advice must be enough to go on.
if ! go 2>/tmp/said; then
    cat /tmp/said
    [ ! -e ~/.local/lib/bloodsidian ] || bad "something was left behind"
    advice=$(sed -n 's/^  sudo //p' /tmp/said); [ -n "$advice" ] || bad "no advice"
    case $advice in apt*) advice="apt-get${advice#apt} -qq -y" ;; dnf*) advice="$advice -q -y" ;; pacman*) advice="pacman -Sy --noconfirm ${advice#pacman -S}" ;; esac
    $advice >/tmp/packages 2>&1 || { tail -20 /tmp/packages; bad "the advice does not work"; }
    go
fi
# Arch leaves the driver to the user; this one draws without a graphics card.
if [ "$ID" = arch ]; then pacman -S --noconfirm vulkan-swrast >/dev/null 2>&1; fi
mkdir -p /tmp/notes; printf '# Hello\n\nA note.\n' > /tmp/notes/One.md
~/.local/bin/bloodsidian --version
~/.local/bin/bloodsidian /tmp/notes --note One.md --shot /tmp/one.png 2>/tmp/said || { cat /tmp/said; bad "it cannot draw"; }
[ -s /tmp/one.png ] || { cat /tmp/said; bad "it drew nothing"; }
go >/dev/null || bad "running it again fails"
go --remove
[ ! -e ~/.local/lib/bloodsidian ] && [ ! -L ~/.local/bin/bloodsidian ] && [ -s /tmp/notes/One.md ] || bad "it did not go away cleanly"
echo "GOOD: installed, drew a note, and removed"
IN
)
one() {
    local log; log="$logs/$(echo "$1" | tr '/:' '__').log"
    if timeout 550 podman run --rm --pull=missing --security-opt label=disable -v "$root/dist:/dist:ro" "$1" sh -c "$inside" </dev/null >"$log" 2>&1 && grep -q '^GOOD' "$log"; then echo "ok: $1 - $(sed -n 's/^GOOD: //p' "$log")"
    else echo "FAILED: $1, see $log"; tail -n 15 "$log"; return 1; fi
}
jobs=()
for image; do one "$image" & jobs+=($!); done
worst=0
for j in "${jobs[@]}"; do wait "$j" || worst=1; done
exit $worst
