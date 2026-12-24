# Bloodsidian

A light, native note app written in [Blood](https://github.com/anomalyco/blood). It opens an existing
Obsidian vault of plain Markdown files. Today it lists folders and shows notes; it cannot change them.

## Run it

Needs Fedora on x86-64, a Vulkan driver, `just`, Blood 0.0.22 and Clang 19 or newer. `just setup` looks for
Clang in `~/.local/blood-llvm`; set `BLOODSIDIAN_CLANG` to use another one.

```sh
just setup   # once; downloads libraries into .toolchain/, no sudo
just run ~/path/to/notes
```

Click a note, or use the arrow keys and Enter. The wheel, Space, Page Up/Down, Home and End scroll the note. Drag the
sidebar's edge to resize it.

| Command | What it does |
|---|---|
| `just test` | runs the tests |
| `just check` | type checks and lints |
| `just shot out.png "Every block.md"` | draws a sample note to a picture, without a window |
| `just open-all VAULT` | opens every note without a window, times it, and proves nothing changed |
| `just scroll-test` | opens a 2,000-block note to scroll by hand |
| `just scroll-measure` | scrolls that note by script and prints frame times |
| `just vendor --verify` | checks that the copied Blood packages are unchanged |

The plan and task cards are in the Obsidian vault next door; `AGENTS.md` links them.

## Layout

| Path | What it is |
|---|---|
| `app/` | the window: tree, reader, messages |
| `lib/` | reading files, Markdown, line layout and the look; none of it needs a window |
| `assets/fonts/` | Inter and JetBrains Mono |
| `pkg/` | unmodified Blood packages, see `pkg/README.md` |
| `testdata/` | an invented vault for tests |
| `tools/` | setup, package copying, long note generator |

If you move the project folder, run `just setup` again: the wrapper contains absolute paths.
