# Bloodsidian

A light, native note app written in [Blood](https://github.com/anomalyco/blood). It will open an existing
Obsidian vault of plain Markdown files. Today it only opens a test window.

## Run it

Needs Fedora on x86-64, a Vulkan driver, `just`, Blood 0.0.22 and Clang 19 or newer. `just setup` looks for
Clang in `~/.local/blood-llvm`; set `BLOODSIDIAN_CLANG` to use another one.

```sh
just setup   # once; downloads libraries into .toolchain/, no sudo
just run
```

`just test` runs the tests, and `just check` type checks and lints.

## Layout

| Path | What it is |
|---|---|
| `app/` | the app |
| `pkg/` | unmodified Blood packages, see `pkg/README.md` |
| `tools/setup.sh` | builds `.toolchain/` |

If you move the project folder, run `just setup` again: the wrapper contains absolute paths.
