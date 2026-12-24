export BLOOD_CC := justfile_directory() / ".toolchain/bin/clang"

# List the commands
default:
    @just --list

# Prepare .toolchain/ (once, or after changing versions)
setup:
    tools/setup.sh

# Build and open the app
run: build
    ./bin/bloodsidian

# Build the app
build:
    @test -x "$BLOOD_CC" || { echo "Run 'just setup' first."; exit 1; }
    mkdir -p bin
    blood build bloodsidian.main -o ./bin/bloodsidian

# Run the app's tests
test:
    blood test app/

# Type check everything we wrote, and lint the app
check:
    blood check app/
    blood lint app/
    blood check spikes/scroll/

# Copy Blood packages into pkg/, or check the copies with --verify
vendor *ARGS:
    tools/vendor.sh {{ARGS}}

# Draw the app to a PNG without opening a window: just shot out.png [--size 1200x800]
shot OUT *ARGS: build
    ./bin/bloodsidian --shot {{quote(OUT)}} {{ARGS}}

# Open the 2,000-block test note to scroll by hand (Escape closes it)
scroll-test: _build-scroll
    ./bin/scroll bin/big-note.md

# Scroll the test note by script, without a window, and print the frame times
scroll-measure: _build-scroll
    ./bin/scroll bin/big-note.md --measure

_build-scroll:
    mkdir -p bin
    tools/make-big-note.sh bin/big-note.md
    blood build scroll.main -o ./bin/scroll
