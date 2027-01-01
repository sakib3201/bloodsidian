export BLOOD_CC := justfile_directory() / "tools/cc.sh"

# List the commands
default:
    @just --list

# Prepare .toolchain/ (once, or after changing versions)
setup:
    tools/setup.sh

# Build and open the app on a folder of notes
run VAULT="docs/demo-vault": build
    ./bin/bloodsidian {{quote(VAULT)}}

# Write in a copy of a vault: the copy stays in .cache/try-vault, and is made again with `just fresh-copy`
try-edit VAULT="docs/demo-vault": build
    @test -d .cache/try-vault || just fresh-copy {{quote(VAULT)}}
    ./bin/bloodsidian .cache/try-vault --edit

# Copy a vault for writing. The copy that was there is kept beside it, with the time in its name
fresh-copy VAULT="docs/demo-vault":
    mkdir -p .cache
    @test ! -d .cache/try-vault || mv .cache/try-vault ".cache/try-vault-$(date +%Y%m%d-%H%M%S)"
    cp -r --preserve=mode,timestamps {{quote(VAULT)}} .cache/try-vault

# Let the app and a script change the same notes at once, and look for lost words
torture SECONDS="60": build
    tools/torture.sh {{SECONDS}}

# Build the app
build:
    @test -x "$BLOOD_CC" || { echo "Run 'just setup' first."; exit 1; }
    mkdir -p bin
    blood build bloodsidian.main -o ./bin/bloodsidian
    blood build bloodsidian_mcp.main -o ./bin/bloodsidian-mcp

# Run all tests, a few packages at a time
test:
    @printf '%s\n' app lib/agenda lib/bridge lib/bring lib/bus lib/coderef lib/diff_note lib/draw lib/from_html lib/index lib/motion_steps lib/note lib/query lib/repo lib/rich lib/runner lib/save lib/script lib/spell lib/state lib/theme lib/vault lib/web_page lib/words \
        | xargs -P 3 -I{} sh -c 'out=$(blood test {} 2>&1) && echo "{}: $(echo "$out" | tail -1)" || { echo "{}: FAILED"; echo "$out"; exit 1; }'

# Type check and lint everything we wrote, and check that only lib/save writes notes
check:
    tools/write-places.sh
    python3 tools/words.py
    blood check app/
    blood check mcp/
    blood lint app/ lib/ mcp/

# Copy Blood packages into pkg/, or check the copies with --verify
vendor *ARGS:
    tools/vendor.sh {{ARGS}}

# Draw a note to a PNG without a window: just shot out.png "Every block.md" [--size 1200x800]
shot OUT NOTE="Every block.md" *ARGS: build
    ./bin/bloodsidian testdata/vault --note {{quote(NOTE)}} --shot {{quote(OUT)}} {{ARGS}}

# Draw the README screenshots from docs/demo-vault without a window
screenshots: build
    tools/screenshots.sh

# Open every note of a vault without a window, time it, and prove that nothing changed
open-all VAULT="testdata/vault": build
    tools/open-all.sh {{quote(VAULT)}}

# Run the window loop off screen while files change, and check saving and reopening
try-loop: build
    tools/try-loop.sh

# Let an agent's program work in the app, off screen, on a copy of the sample vault
try-agent: build
    python3 tools/try-agent.py

# Ask the app what the search of KDE would ask, on a bus of its own
try-search: build
    tools/try-search.sh

# Let a pretended desktop turn light and dark, on a bus of its own, and see whether the look follows
try-desktop: build
    python3 tools/try-desktop.py

# Type Japanese and Korean with a pretended input method, in a KWin without a screen
try-typing: build
    tools/try-typing.sh

# Build a graphics library that reserves less memory (needs Rust, takes minutes)
light-graphics:
    tools/light-wgpu.sh

# Build the archive, the Flatpak and the RPM that people install, and try them. Nothing is sent anywhere
package:
    tools/package.sh
    tools/try-package.sh

# Try get.sh from dist/ on Ubuntu, Debian, Fedora and Arch, in containers (needs podman, downloads the systems)
try-systems *IMAGES:
    tools/try-systems.sh {{IMAGES}}

# Write a new version number into the app: just release-version 0.2.0
release-version VERSION:
    tools/release.sh version {{VERSION}}

# Build, try and describe everything for a release, into dist/. Nothing is sent
release:
    tools/release.sh prepare

# Put dist/ on GitHub as a draft only you can see; --dry-run only checks. You publish it there
release-draft *ARGS:
    tools/release.sh draft {{ARGS}}

# Time scrolling through a 2,000-block note, without a window
scroll-measure: build _big-note
    ./bin/bloodsidian bin/big --check --size 1920x1080

# Time everything the app does and show its memory, also side by side with another build: just bench VAULT OTHER_PROGRAM
bench VAULT="testdata/vault" *ARGS: build
    tools/bench.sh {{quote(VAULT)}} {{ARGS}}

# Open the 2,000-block note to scroll by hand
scroll-test: build _big-note
    ./bin/bloodsidian bin/big --note big-note.md

_big-note:
    mkdir -p bin/big
    tools/make-big-note.sh bin/big/big-note.md
