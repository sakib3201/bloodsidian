# Developing Bloodsidian

Bloodsidian is a native Linux desktop app written in [Blood](https://github.com/anomalyco/blood) 0.0.30 with its
`ui` library. This guide gets the source code building and running on your machine, then covers the commands,
screenshots and repository layout.

For the product overview and feature tour, see [../README.md](../README.md).

## Requirements

- **Linux x86-64**, tested on Fedora 45 (KDE Plasma, Wayland). The setup script downloads Fedora RPMs with
  `dnf download`, so another distro needs the same headers and libraries installed another way.
- **A Vulkan driver**.
- **Blood 0.0.30** on `PATH` (the workspace pins `toolchain: "0.0.30"` in `workspace.blood`).
- **Clang 19 or newer** and `lld`.
- **`just`**, plus `git`, `curl`, `rpm2cpio`, `cpio`, `unzip` and `sha256sum` for setup.
- The runtime libraries `libwayland-client`, `libxcb`, `libxkbcommon`, `freetype`, `harfbuzz`, `fontconfig` and
  `dbus-libs`. The `*-devel` headers are fetched by `just setup`; the runtime libraries must already be
  installed, because the app links against them.
- Optional: `poppler-utils`, for PDFs.
- Optional: `hunspell` and its word lists, for spell check. `DICPATH` names another folder with lists.
- Optional: `wl-paste` (from `wl-clipboard`) for pasting pictures into notes with Ctrl+V.

### Install Blood

Install the official installer, or use a Blood you already have:

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh
export PATH="$HOME/.blood/bin:$PATH"
blood --version   # should print blood 0.0.30
```

`blood new` and `blood guide` are useful while reading the code. Blood is pre-alpha and changes quickly;
use `blood guide`, `blood guide ui` and `blood map --sig` rather than guessing an API.

### Install Clang

On Fedora:

```sh
sudo dnf install clang lld
```

`just setup` looks for Clang at `~/.local/blood-llvm/bin/clang` by default. If yours is elsewhere, point
`BLOODSIDIAN_CLANG` at it:

```sh
export BLOODSIDIAN_CLANG=/usr/bin/clang
```

## Setup

From the repository root:

```sh
just setup
```

This does not use `sudo` and installs nothing system-wide. It builds `.toolchain/`:

1. Downloads the header RPMs for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig and D-Bus with
   `dnf download`, checks their signatures, and unpacks them.
2. Downloads `wgpu-native` v29.0.1.1, verifies its SHA-256 and copies its header and library.
3. Copies Clang's resource directory and writes `.toolchain/bin/clang`, a wrapper with the include and
   library paths Blood needs.

The wrapper contains absolute paths, so **run `just setup` again if you move the repository**. Setup also
restores the official graphics library; run `just light-graphics` afterwards if you want the lower-memory
build (needs Rust and takes a few minutes).

## Build and run

Always use the `just` recipes: they set `BLOOD_CC` to `tools/cc.sh`, which calls the `.toolchain/bin/clang` wrapper and adds the
Wayland protocol for input methods from `tools/wayland/`, which Blood leaves out. A plain
`blood build` fails without that variable.

```sh
just build                 # builds bin/bloodsidian and bin/bloodsidian-mcp
just run                   # opens docs/demo-vault (the invented showcase vault)
just run ~/notes           # opens your own Obsidian vault, read-only
```

To try writing, work on a copy of the vault. `just try-edit` copies the vault to `.cache/try-vault` (if it
does not exist yet) and opens the copy with `--edit`:

```sh
just try-edit                  # copy of docs/demo-vault, with --edit
just try-edit ~/notes          # copy of your vault, with --edit; never the original
just fresh-copy ~/notes        # make a new copy, keeping the old one beside it
```

Without `--edit` the app never changes a note. Reading position and other small state live under
`~/.local/state/bloodsidian/`; the look lives in `~/.config/bloodsidian/look.json` and is validated before it
is applied. `--plain-look` ignores that file.

### Useful command-line flags

```text
bloodsidian [FOLDER] [--edit] [--note PATH] [--shot out.png | --check | --bench]
            [--size WxH] [--no-motion] [--plain-look] [--sections]
            [--quick TEXT] [--find TEXT] [--at TEXT] [--show NAME] [--theme NAME_OR_FILE]
```

`--show` is mainly for pictures and debugging: `split`, `props`, `graph`, `near`, `look`, `git`, `commits`,
`run`, `output`, `playing`, `played`, `steps`, `large`, `told`, `here`, `new`, `newprop`, `rename`,
`tasks`, `calendar`, `board`, `folded`, `focus`, `count`, `slash`, `webpage`, `replaceall`, `folder`, `merge`, `rowmenu`, `loose`, `themes`, `savetheme`, `delete`, `undelete`, `property`, `names`, `selection`, `conflict` and `agent`. With `--find TEXT`, `--show found`
opens a match.

## Branches

Start from `develop` and merge back into it; `main` only takes releases from `develop`. `just setup` turns on the git hooks in
`.githooks/`, which guard both. [../AGENTS.md](../AGENTS.md) has the rules, for people and for coding agents.

## Tests and checks

```sh
just test                  # every package's tests, a few at a time
just check                 # write-places check, type checks and lint
just vendor --verify       # proves pkg/ matches the vendored Blood packages
```

`just check` runs `tools/write-places.sh` (only `lib/save` may write notes), `blood check app/`,
`blood check mcp/` and `blood lint app/ lib/ mcp/`.

Other tools that run without a window:

| Command | What it does |
|---|---|
| `just shot out.png "Every block.md" [--size 1200x800]` | Draws one note of `testdata/vault` to a PNG. |
| `just shot out.png "Charts.md" --theme Dusk.json` | Draws a note with the theme in that file, or says what is wrong with it. `--theme Daylight` takes one of the app's own. |
| `just shot out.png "Home.md" --edit --show spelling` | Draws the marks of the spell check; `spell` also opens its box. |
| `just shot out.png "Garden plan.md" --edit --at Beans --show names` | Draws the editor cursor and one of the boxes. |
| `just shot out.png "Home.md" --find beans` | Draws the search panel. |
| `just screenshots` | Redraws the README pictures from `docs/demo-vault` into `docs/images/` (runs `tools/screenshots.sh`). |
| `just open-all [VAULT]` | Opens every note without a window, times it, and checks the vault did not change. |
| `just scroll-measure` | Builds a 2,000-block note and prints scroll frame times. |
| `just bench [VAULT] [OTHER_PROGRAM]` | Times operations and shows memory after each; optionally compares an older build. |
| `just try-loop` | Runs the window loop off screen while files change; checks saving and reopening. |
| `just torture [SECONDS]` | Lets the app and a script change the same notes and looks for lost words. |
| `just package` | Builds the archive, the Flatpak and the RPM into `dist/`, then installs, updates and removes the archive in a pretend home folder. |
| `just try-systems [IMAGE...]` | Runs `dist/get.sh` on other Linux systems in containers: installs, draws a note and removes it. |
| `just try-typing` | Types Japanese and Korean with a pretended input method, in a KWin without a screen. Needs `kwin_wayland`; opens no window. |
| `just try-desktop` | Lets a pretended desktop turn light and dark on a D-Bus of its own, and sees whether the look follows. Opens no window. |
| `just try-search` | Asks `bloodsidian --answer-search` what KDE's search would ask, on a D-Bus of its own. Opens no window. |
| `just try-agent` | Lets a pretend agent work in the off-screen app through `bin/bloodsidian-mcp`. |

## Packages

`tools/package.sh` builds for every x86-64 computer (`BLOOD_CPU=generic`) and sends nothing anywhere. The version is in `app/package.blood`,
`app/args.blood` and the same two places of `mcp/`; `just release-version` changes all of them. The app lies in `lib/bloodsidian/` with its graphics library and fonts, and `bin/` holds links to it. The Flatpak needs only
`flatpak` and `org.freedesktop.Platform` 26.08; the RPM needs `rpmbuild`. `SIGN_KEY=KEY tools/package.sh` signs the RPM (needs `rpm-sign`) and `SHA256SUMS` and puts the
public key into the program, whose `bloodsidian-update` then refuses every release that this key did not sign.
`packaging/` holds the menu entry, the store page, the icon, the RPM recipe and the scripts for installing and updating.
`packaging/get.sh` is what people run with `curl`. `just try-systems` runs it on Ubuntu, Debian, Fedora and Arch in containers; it needs `podman` and downloads
those systems once.

## Releases

1. For a new number: `just release-version 0.2.0`. Write what is new into `docs/releases/0.2.0.md`, and commit both.
2. `just release` builds and tries everything. `dist/` then holds exactly the files to upload, and `release-notes.md` with the text.
3. Merge `develop` into `main` and push `main`.
4. `just release-draft` puts the files and the text on GitHub as a draft, which visitors do not see. It needs `gh auth login`, and refuses when GitHub's
   `main` is not the source the files were built from. `just release-draft --dry-run` only checks.
5. Open the draft on GitHub, look at it, and press **Publish release**. This makes the tag `v0.2.0`, and the install line and `bloodsidian-update` bring the new
   version from then on. Leave "Set as a pre-release" off, because they do not see those.

By hand instead of step 4: on GitHub choose **Draft a new release**, the tag `v0.2.0` on `main`, paste `dist/release-notes.md` as the text and add all other files of `dist/`.
They must all go in under their own names, `SHA256SUMS` and `get.sh` too.

## Screenshots and demo vault

The README pictures are real screenshots of the app, rendered off screen by `bin/bloodsidian --shot`; they are
not mock-ups. Their notes are the invented Engineering vault in `docs/demo-vault/` (never a real vault).
Regenerate them with:

```sh
just build
just screenshots
```

`tools/screenshots.sh` copies the demo vault to a temporary folder, points `XDG_CONFIG_HOME` and
`XDG_STATE_HOME` at temporary folders so your own look and reading state are untouched, and writes
`docs/images/*.png`.

## Repository layout

| Path | What it is |
|---|---|
| `app/` | The window: state, tree, reader, live editor (`app/editor/`), tabs, two panes, search, properties, git panel, graph, look, motion and painting. |
| `lib/` | Packages without a window: `vault`, `note`, `rich`, `theme`, `index`, `state`, `save`, `draw`, `script`, `bridge`, `diff_note`, `coderef`, `repo`, `runner`, `motion_steps`, `query` (answers of Dataview blocks, Bases and blocks of the plugin Tasks), `spell` (which words can be checked) and `words` (the app's texts in other languages). The pure packages declare `caps: []`; the ones that touch the outside declare exactly the capabilities they need. |
| `mcp/` | The `bloodsidian-mcp` program that coding agents start. |
| `pkg/` | Unmodified copies of Blood packages used by the app (`md`, `mermaid`, `diff`, `psychoscript`, `ui`, ...). Never edit them here; use `just vendor NAME` and `just vendor --verify`. |
| `assets/fonts/` | Inter, JetBrains Mono and STIX Two Math, with their licenses. |
| `testdata/vault/` | Invented notes for tests; some files are deliberately malformed. Keep their bytes exactly. |
| `docs/demo-vault/` | Polished invented notes used for the README screenshots. |
| `docs/images/` | README screenshots, drawn by `tools/screenshots.sh`. |
| `docs/` | [developing.md](developing.md) and [diff-block.md](diff-block.md). |
| `tools/` | Setup, screenshot generation, vendoring, test and benchmark scripts. |
| `skills/bloodsidian/` | The agent skill for working in the open note; see [../skills/bloodsidian/README.md](../skills/bloodsidian/README.md). |

### How it fits together

- `lib/vault` lists and reads files; `lib/note` turns Markdown into blocks that keep their exact byte ranges in
  the file; `lib/rich` lays out lines and hit areas; `lib/theme` owns every colour, size, space and duration.
- `lib/save` is the only code that changes notes. It compares, swaps and checks, and never replaces a version
  it has not seen. `lib/state/saved.blood` writes only the app's small state outside the vault.
- `lib/index` finds note names, links, moves and search matches. `lib/draw` turns Mermaid blocks, tables with
  `chart` blocks and TeX formulas into named shapes; `app/blocks/shapes.blood` paints them.
- `lib/script` runs Psychoscript blocks under limits on their own thread. `lib/runner` starts `sh`, `python`
  and `js` blocks only after a click and a confirmation. `lib/bridge` carries agent requests from `mcp/` to
  `app/agent.blood` through a socket.
- `lib/repo` is the only package that starts `git`, and it pushes only when the user clicks Push, never by force. `lib/diff_note` reads diff blocks and
  `lib/coderef` resolves live code references.
- Movement is data: `lib/motion_steps` is the clock, `lib/draw/tween.blood` the in-between pictures, and
  `app/player.blood` decides when to move. `Pictures.still` turns it all off; `--no-motion` does the same from
  the command line.

For the full repository rules (agent workflow, the write boundary, vendoring and checks), read
[../AGENTS.md](../AGENTS.md).

## Troubleshooting

- **`run 'just setup' first` / `.toolchain` missing:** run `just setup`. Run it again after moving the repo.
- **`could not start clang`:** make sure Clang 19+ is installed and found, or set `BLOODSIDIAN_CLANG`.
- **A plain `blood build` fails:** use `just build`; it sets `BLOOD_CC` to `tools/cc.sh`.
- **`libwayland-client.so` or other library not found:** install the runtime packages (for example
  `sudo dnf install libwayland-client libxcb libxkbcommon freetype harfbuzz fontconfig dbus-libs`), then run
  `just setup` again.
- **Window does not appear / GPU error:** check that your Vulkan driver works (`vulkaninfo`).
- **You want the default look back:** run with `--plain-look`, or delete `~/.config/bloodsidian/look.json`.
- **You want to undo `just light-graphics`:** run `just setup` again.

## License

Bloodsidian is MIT licensed. See [../LICENSE](../LICENSE).
