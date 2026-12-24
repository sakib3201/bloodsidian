#!/usr/bin/env bash
# Opens every note of a vault without a window, times it, and proves that nothing in the vault changed.
#   tools/open-all.sh VAULT
set -euo pipefail
[ $# = 1 ] && [ -d "$1" ] || { echo "usage: open-all.sh VAULT" >&2; exit 2; }
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# Names, sizes, times and contents of everything in the vault.
state() { (cd "$1" && find . -printf '%p %s %T@ %m\n' | sort && find . -type f -print0 | sort -z | xargs -0 sha256sum) | sha256sum; }
before=$(state "$1")
"$root/bin/bloodsidian" "$1" --check --size 1920x1080
[ "$before" = "$(state "$1")" ] || { echo "open-all: the vault changed!" >&2; exit 1; }
echo "ok: nothing in the vault changed"
