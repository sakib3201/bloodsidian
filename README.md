# Bloodsidian

A light, native note app written in [Blood](https://github.com/anomalyco/blood). It opens an existing
Obsidian vault of plain Markdown files. Today it is a reader: links, tabs, callouts,
embeds, pictures and coloured code. It cannot change a note.

## Run it

Needs Fedora on x86-64, a Vulkan driver, `just`, Blood 0.0.22 and Clang 19 or newer. `just setup` looks for
Clang in `~/.local/blood-llvm`; set `BLOODSIDIAN_CLANG` to use another one.

```sh
just setup   # once; downloads libraries into .toolchain/, no sudo
just run ~/path/to/notes
```

Click a note, or use the arrow keys and Enter. The wheel, Space, Page Up/Down, Home and End scroll the note. Drag the
sidebar's edge to resize it.

| Key | What it does |
|---|---|
| Ctrl+O | opens a note by part of its name |
| Alt+Left, Alt+Right | back and forward |
| Ctrl+click | opens a link or note in a new tab |
| Ctrl+Tab, Ctrl+Shift+Tab, Ctrl+W | next tab, previous tab, close tab |
| Ctrl+\ | hides or shows the sidebar |
| Ctrl+Shift+O | hides or shows the list of sections |

The app reopens where you stopped reading. It keeps that in `~/.local/state/bloodsidian/`, one file per vault, and
writes nowhere else. `--no-motion` turns movement off.

| Command | What it does |
|---|---|
| `just test` | runs the tests |
| `just check` | type checks and lints |
| `just shot out.png "Every block.md"` | draws a sample note to a picture, without a window |
| `just open-all VAULT` | opens every note without a window, times it, and proves nothing changed |
| `just try-loop` | runs the app without a window while files change, and checks saving and reopening |
| `just light-graphics` | builds a graphics library that reserves 47 MB instead of 211 MB; needs Rust and some minutes |
| `just scroll-test` | opens a 2,000-block note to scroll by hand |
| `just scroll-measure` | scrolls that note by script and prints frame times |
| `just vendor --verify` | checks that the copied Blood packages are unchanged |

The plan and task cards are in the Obsidian vault next door; `AGENTS.md` links them.

## Layout

| Path | What it is |
|---|---|
| `app/` | the window: tree, reader, tabs, quick open, messages |
| `lib/` | reading files, Markdown, links, line layout, remembered places and the look; none of it needs a window |
| `assets/fonts/` | Inter and JetBrains Mono |
| `pkg/` | unmodified Blood packages, see `pkg/README.md` |
| `testdata/` | an invented vault for tests |
| `tools/` | setup, package copying, long note generator |

If you move the project folder, run `just setup` again: the wrapper contains absolute paths. Setup also puts the
official graphics library back, so run `just light-graphics` after it if you want the light one.
