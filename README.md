# Bloodsidian

A light, native note app written in [Blood](https://github.com/anomalyco/blood). It opens an existing
Obsidian vault of plain Markdown files. It shows links, tabs, callouts,
embeds, pictures, coloured code, diagrams, charts and formulas. With `--edit` it also writes; without it, it cannot change a note.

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
| Ctrl+F | finds words in the open note; Enter and Shift+Enter go on and back, Escape closes it |
| Ctrl+D, Ctrl+Shift+D | today's note, this week's note |
| Ctrl+Shift+F | searches the text of all notes; Enter opens the note at the line |
| Ctrl+Shift+P | hides or shows the properties at the top of notes |
| Ctrl+Shift+G | git: commits the files you tick, or puts a commit into the open note; it never pushes |
| Ctrl+G | the graph of all notes: drag, zoom with the wheel, click a note to open it; Tab shows only what is near this note |
| Ctrl+Shift+L | the list of changes of the look |
| Ctrl+Alt+Z | undoes the last change of the look, whatever is open |
| Ctrl+Alt+0 | brings back the default look, whatever is open |
| F5 | shows a note step by step: the arrow keys go on and back, Escape ends it |
| Ctrl+Shift+M | turns all movement off, or on |
| Ctrl+Shift+\ | opens a second side with the same note, or closes the side in use |
| Alt+1, Alt+2 | go to the left or right side |

In the search, all words must be in the note. `"exact words"` must stand together; `path:folder` and `tag:name` narrow it
down. Drag the line between two sides to resize them.

## Diagrams, charts and formulas

Mermaid blocks of the kinds `flowchart`, `graph`, `xychart-beta`, `pie` and `quadrantChart` are drawn. Other kinds show
their code and one line that says why, with the line number. `A[Text]:::key` makes a box solid blue. Point at a chart to
read its numbers; click a picture to enlarge it, and press Escape to close it.

A `chart` block draws the table just above it. All lines are optional:

````md
| Month | Beans | Peas |
|---|--:|--:|
| May | 12 | 9 |
| June | 35 | 28 |

```chart
type: line
x: Month
y: Beans, Peas
title: Harvest in kilograms
```
````

`type` is `bar`, `line`, `area`, `points` or `pie`. Change a cell and the chart changes.

Formulas are written as `$a^2$` in text or between `$$` lines. A price such as $5 stays text.

## Script blocks

A `psycho` block is a small JavaScript program with sliders, choices, tables, charts and drawings. It runs without files or
network and is stopped after one second. Moving a control changes nothing in the note; "Save as default" writes the values
into the first lines of the block. `skills/bloodsidian/SKILL.md` lists the functions, with examples.

````md
```psycho
const years = slider("Years", {min: 1, max: 40, value: 10})
text("In", years, "years")
```
````

## Code changes, live code and running code

- A `diff` block shows a change with line numbers, code colours and your comments between the lines. **Column**, **Sides** and
  **One** switch the layout. [docs/diff-block.md](docs/diff-block.md) has the format, also for changes in steps.
- A `ref` block shows lines of a file as they are today, and says when they changed since you wrote the note. It reads
  only the vault and this repository.
- `sh`, `python` and `js` blocks have a **Run** button. The first time in a note, and whenever the code is new, the app
  shows the exact command and folder and asks. Code stops after a minute, or with **Stop**. Agents cannot run code.

## Steps

- A `diff` block with steps, a drawing with `steps` from a script, and every flowchart can be played, stepped and dragged.
- A line `%% step %%` between two paragraphs starts a new step of the note. Obsidian does not show this line.
- When numbers in a table change, the chart below moves to them.

## The look

`~/.config/bloodsidian/look.json` changes colours, sizes and the arrangement, and counts as soon as it is saved:

    {"color.heading": "#ffb38a", "layout.sidebar_width": 230, "layout.sidebar_side": "right"}

`lib/theme/settings.blood` lists every setting. An agent can change them too ("make the sidebar narrower and the headings
warmer"). A look with letters that are hard to read is refused, and so is a damaged file: then the last good look stays.
`--plain-look` starts the app without this file.

## Agents

Claude Code and OpenCode can read and change the open note from your terminal: see `skills/bloodsidian/README.md`. A thin blue
line marks what an agent wrote, and Ctrl+Z takes it back.

## Write

Writing is new, so for now try it on a copy: `just try-edit ~/path/to/notes` copies the folder to `.cache/try-vault` and
opens the copy. The next `just try-edit` goes on with the same copy; `just fresh-copy ~/path/to/notes` makes a new one
and keeps the old one beside it.

Click in a note and type. The block with the cursor shows its Markdown, the rest stays formatted.

| Key | What it does |
|---|---|
| Ctrl+E, Escape | start and stop writing with the keyboard |
| Ctrl+Z, Ctrl+Y | undo and redo |
| Ctrl+B, Ctrl+I | bold and italic |
| Tab, Shift+Tab | move a list item in and out |
| `[[` | offers the names of notes |
| Ctrl+S | saves now; the app also saves by itself after a short pause |
| Ctrl+H | finds and replaces in the open note; properties are left alone |
| Ctrl+V | pastes text, or a copied picture as a new file |
| Ctrl+N, F2, Delete | new note, with a template if the vault has some, rename or move, delete (Delete only while you are not writing) |

A dot on the tab means that something is not saved yet. When another program changed the same note, the app shows both
versions and asks. Every version that is replaced goes to `~/.local/state/bloodsidian/backup/`, and a deleted note to
`.trash/` in the vault.

Click a property to change it: only its value is written, so comments, order and quotes stay. Nested or unusual ones are
shown as they are and cannot be changed here.

"Add a property" adds a line, and × at the end of a row takes that property away.

A new name or folder also goes into every link that would break, in all notes. The box says how many there are, and Ctrl+Z
takes the name and the links back until something else is changed.

Folders and templates come from the settings in the vault's `.obsidian` folder, which are only read: where pictures go, daily
and weekly notes, and templates with `{{date}}`, `{{time}}` and `{{title}}`. In names such as `gggg-[W]ww`, weeks start on Sunday,
as in Obsidian in English; `GGGG-[W]WW` is the ISO week.

Pasting a picture needs the program `wl-paste` (from wl-clipboard), because Blood reads only text from the clipboard on Linux
(anomalyco/blood issue 171). Dropping files into the window does not work yet, for the same reason.

The app reopens where you stopped reading. It keeps that in `~/.local/state/bloodsidian/`, one file per vault.
Without `--edit` it writes nowhere else. `--no-motion` turns movement off.

| Command | What it does |
|---|---|
| `just test` | runs the tests |
| `just check` | type checks and lints |
| `just shot out.png "Every block.md"` | draws a sample note to a picture, without a window |
| `just open-all VAULT` | opens every note without a window, times it, and proves nothing changed |
| `just try-loop` | runs the app without a window while files change, and checks saving and reopening |
| `just torture` | lets the app and a script change the same notes for a minute, and looks for lost words |
| `just light-graphics` | builds a graphics library that reserves 47 MB instead of 211 MB; needs Rust and some minutes |
| `just scroll-test` | opens a 2,000-block note to scroll by hand |
| `just bench VAULT` | times every operation without a window and shows the memory after each; with another program behind it, compares the two |
| `just scroll-measure` | scrolls that note by script and prints frame times |
| `just vendor --verify` | checks that the copied Blood packages are unchanged |

The plan and task cards are in the Obsidian vault next door; `AGENTS.md` links them.

## Layout

| Path | What it is |
|---|---|
| `app/` | the window: tree, reader, editor (`app/editor/`), tabs, two sides, search, properties, messages |
| `lib/` | reading and saving files, Markdown, links, properties, search, line layout, diagrams, charts and formulas, remembered places and the look; none of it needs a window |
| `assets/fonts/` | Inter, JetBrains Mono and STIX Two Math |
| `pkg/` | unmodified Blood packages, see `pkg/README.md` |
| `testdata/` | an invented vault for tests |
| `tools/` | setup, package copying, long note generator |

If you move the project folder, run `just setup` again: the wrapper contains absolute paths. Setup also puts the
official graphics library back, so run `just light-graphics` after it if you want the light one.
