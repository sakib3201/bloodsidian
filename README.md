# Bloodsidian

**A light, native note app for your Obsidian vault — written in [Blood](https://github.com/anomalyco/blood).**

**[bloodsidian.pages.dev](https://bloodsidian.pages.dev/)** · [Try it in your browser](https://bloodsidian.pages.dev/demo/) ·
[Documentation](https://bloodsidian.pages.dev/docs/)

Bloodsidian opens a folder of plain Markdown notes as they are. No conversion, no database, no web view, no account:
just a native GPU window built with Blood's own `ui` library, made for reading long notes, writing when you want to,
and keeping code in notes alive.

[![Moving a slider, playing a diagram, stepping through a code change and opening the graph](docs/images/demo.gif)](https://bloodsidian.pages.dev/demo/)

*The app in a browser, recorded in the [demo](https://bloodsidian.pages.dev/demo/): nothing to install.*

![Bloodsidian reading the Job queue note](docs/images/reading.png)

*Screenshots show the real app, drawn off screen from the invented notes in [`docs/demo-vault`](docs/demo-vault).*

## Install on Linux

Bloodsidian is a pre-alpha: expect mistakes and changes, and keep a backup of your notes.

```sh
curl -fsSL https://github.com/sakib3201/bloodsidian/releases/latest/download/get.sh | sh
```

This downloads the newest release, compares its checksum and installs it for you alone, without `sudo`. The app is then in the menu.
To read the script before you run it:

```sh
curl -fsSLO https://github.com/sakib3201/bloodsidian/releases/latest/download/get.sh
less get.sh
sh get.sh
```

Or take a file from the [newest release](https://github.com/sakib3201/bloodsidian/releases/latest):

| File | For | How |
|---|---|---|
| `bloodsidian-VERSION.flatpak` | any Linux with Flatpak, also older ones | `flatpak install --user ./bloodsidian-VERSION.flatpak` |
| `bloodsidian-VERSION-1.fc45.x86_64.rpm` | Fedora 45, for every user of the computer | `sudo dnf install ./bloodsidian-VERSION-1.fc45.x86_64.rpm` |
| `bloodsidian-VERSION-linux-x86_64.tar.gz` | doing it by hand | unpack it and run `./install.sh` |

**What it needs:** an Intel or AMD processor (x86-64) and a Vulkan driver. All but the Flatpak also need glibc 2.38, which Ubuntu 24.04, Debian 13,
Fedora 39 and newer ones have. The script says which libraries are missing and how to get them. There is no version for Windows or macOS yet; the
[demo](https://bloodsidian.pages.dev/demo/) runs in the browser.

| | Update | Remove |
|---|---|---|
| Script or archive | `bloodsidian-update`, or by itself every week with `bloodsidian-update --weekly` | `~/.local/lib/bloodsidian/install.sh --remove` |
| Flatpak | install the newer file | `flatpak uninstall io.github.sakib3201.Bloodsidian` |
| RPM | install the newer file | `sudo dnf remove bloodsidian` |

Your notes are left alone by all of these. The Flatpak runs in a sandbox that sees your home folder and has no internet.

**First start:** from the menu the app opens the folder that was open last, and you can write in it. Right click the entry and choose "Open for reading only"
to change nothing. After the script, the archive or the RPM, KDE's search (`Alt+Space`) also finds notes by name.

**A single file:** `bloodsidian NOTE.md` opens a note, and the program for files offers the app for `.md` and `.markdown`. A file in a folder of notes opens
there. For any other file the app lists only the notes beside it, and does not look into the folders there.

**Checksums:** the files are not signed. `sha256sum -c --ignore-missing SHA256SUMS` beside a download says whether it is exactly the released one; the script
and `bloodsidian-update` do that by themselves.

## Features

### A calm place to read

- Opens an existing Obsidian vault in place, with the same files, links, folders and properties Obsidian sees.
- Tabs, back and forward history, quick open, a resizable sidebar that one click hides, an outline, two side-by-side panes and
  remembered reading positions.
- `Ctrl+P` runs any command by a few letters of its name, with those you used last on top. `Ctrl+T` lists all tags. A note is also found by its `aliases`.
- `Ctrl+Shift+B` shows which notes link to the open one, and which only name it. Rest the pointer on a link to read the note behind it.
- **Sort** above the tree orders notes by name or by when they were changed. Right click a folder to give it an icon, an emoji or a colour. Both are kept
  outside of the vault.
- Bookmarks above the tree (`Ctrl+Shift+K`), tabs that close with their × or the middle mouse button and come back with `Ctrl+Shift+T`, and tabs by number (`Ctrl+1` to `Ctrl+9`).
- Built for long notes: full-width text, quiet dark and light themes, fast layout and smooth scrolling.
- The window is native and GPU-drawn. Nothing is rendered in a browser.

### Obsidian notes, as they are

- Wikilinks with aliases, heading targets and embeds; standard Markdown links; images; callouts; checkboxes; tables;
  block quotes; code blocks with syntax highlighting.
- Footnotes, `[^name]` and `^[written in place]`: a small number leads to the text at the end, and `↩` leads back.
- Private remarks, `%% like this %%` and `<!-- like this -->`, stay in the file and are shown only while you edit there.
- Tasks can be begun `[/]`, dropped `[-]`, or carry `[>]`, `[!]`, `[?]` and `[*]`. Simple HTML such as `<kbd>`, `<sub>`,
  `<sup>`, `<u>` and `<mark>` looks as it should.
- Frontmatter properties at the top of notes. Click a property to edit it — only its value changes, so comments, order
  and quoting stay. "Add a property" adds a row.
- Daily and weekly notes (`Ctrl+D`, `Ctrl+Shift+D`), templates, and the vault's `.obsidian` settings for folders and
  note names. Settings are only read, never written.
- Renaming or moving a note updates every link that would break, across the vault, and `Ctrl+Z` takes the rename and
  links back.
- The vault's files stay plain Markdown. Other tools, git and Obsidian can change them while the app is open.

### Languages

- Notes can be written in any script: Bengali, Hindi, Arabic, Hebrew, Chinese, Japanese, Thai and many more, also mixed in one line.
- Input methods for Chinese, Japanese, Korean and others work on Wayland: unfinished letters stand at the cursor and are never saved. On X11 they do not work yet.
  Arabic and Hebrew run from right to left. The fonts come from your computer (Noto fonts cover nearly everything), and the app says when
  one is missing.
- The app itself speaks English, Bengali, Spanish, French, Brazilian Portuguese, Indonesian, Russian and German. It starts in the language of your computer;
  `Ctrl+P`, then "Change the app language", chooses another. The translations marked "new translation" have not been read by a native speaker yet.

### Diagrams, charts and math

- Mermaid `flowchart`, `graph`, `sequenceDiagram`, `stateDiagram`, `gantt`, `xychart-beta`, `pie` and `quadrantChart` blocks are drawn natively. A node like
  `A[Text]:::key` becomes solid blue. Kinds that cannot be drawn stay as code with one clear line explaining why.
- A `graph` block draws names as dots with lines between them, in up to 8 coloured groups. Agents can make one too, and test it with `check_graph`:

  ````markdown
  ```graph
  title: What feeds what
  [Soil]
  Compost -> Raised beds: feeds
  [Plants]
  Raised beds -> Beans -- Sweet peas
  ```
  ````

- A `chart` block draws the table just above it as a `bar`, `line`, `area`, `points` or `pie` chart. Change a cell and
  the chart follows.
- `$a^2$` in text and `$$ ... $$` display formulas are typeset in TeX. Prices such as `$5` stay text.
- Click a picture to enlarge it; hover a chart to read its numbers. Flowcharts, stepped diffs and script drawings can
  be played and dragged.

![Properties, a callout, TeX math, a table and a chart in one note](docs/images/reports.png)

### Interactive script blocks

- A `psycho` block is a small JavaScript program with sliders, number boxes, choices, toggles, buttons, text, tables,
  charts and drawings.
- It runs sandboxed for at most one second, with no files, network or timers. Moving a control never changes the note.
- "Save as default" writes the chosen values into the first lines of the block; `//=` lines carry those defaults.

````md
```psycho
const years = slider("Years", {min: 1, max: 40, value: 10})
text("In", years, "years")
```
````

![A psycho block with sliders and a live line chart](docs/images/scripts.png)

### Code changes that explain themselves

- A `diff` block shows a patch with line numbers, syntax colours and your comments (`#>`) between the lines. Switch
  between **Column**, **Sides** and **One** layouts.
- Steps (`=== Step 1: ...`) play one after another, so a change can be read as a story.
- A `ref` block shows lines straight from a file and says when the file changed since you wrote the note. It reads
  only the vault and this repository, read-only.
- `sh`, `python` and `js` blocks have a **Run** button. The first time in a note, and whenever the code is new, the app
  shows the exact command and folder and asks. Code stops after a minute, or with **Stop**. Agents can never run code.
- The full `diff` block format is in [docs/diff-block.md](docs/diff-block.md).

![Side-by-side and stepped code changes with comments](docs/images/code-changes.png)

### Search and quick open

- `Ctrl+Shift+F` searches the text of every note and opens the result at the matching line. When nothing is found, `Enter` makes a note with that name.
- `-word` leaves notes out, and `file:name` looks at names only. `Ctrl+Enter` keeps a search, and `Tab` in the empty box shows those you kept.
- A code block with the word `query` shows what a search finds inside a note, as in Obsidian. A part of a search the app does not know, such as `OR`
  or `line:`, is named there, and no half answer is given.
- All words must match; `"exact words"` must stay together; `path:folder` and `tag:name` narrow the search.
- `Ctrl+O` opens a note by part of its name.
- `Ctrl+F` finds words in the open note, and `Ctrl+H` finds and replaces.

![Searching the vault for lease](docs/images/search.png)

### See how notes connect

- `Ctrl+G` opens the graph of all notes. Drag to move, zoom with the wheel, click a note to open it, and press `Tab`
  to show only what is around the current note.
- Links are kept up to date when notes are renamed or moved.

![The graph of all notes](docs/images/graph.png)

### Write without fighting the file

- Click in a note and type: only the Markdown signs that the cursor touches are seen, and everything else stays formatted. In the settings (`Ctrl+,`) you can see all signs of the paragraph instead. `Ctrl+E` and
  `Escape` start and stop keyboard writing.
- Undo and redo, bold and italic, list indentation, find and replace, property editing, `[[` note-name completion and
  pasted pictures (via `wl-paste`). Headings and named blocks are offered after `[[Note#`, and the vault's tags after `#`.
- Chosen words get a small bar with bold, italic, highlight, link and heading. `layout.hide` with `bar` takes it away.
- "Table" above the table you write in adds, moves, sorts and takes out columns and rows.
- "Tidy up this note" in `Ctrl+P` lists blanks at the end of lines, double empty lines, headings without air, mixed list signs and wrong numbers. Put them right one by
  one or all at once; what the note shows stays the same.
- `Ctrl+Shift+A` adds a line to today's note while another note stays open. Start with `[]` for a task.
- `bloodsidian --quick-note` opens a small window for one line, which goes to today's note of the folder you used last. Give it a key in your desktop's settings: in KDE the
  app's entry offers "Quick note", elsewhere make a shortcut for that command.
- Copy files in your file manager and paste them into a note: each is copied beside your pictures and linked. This needs `wl-clipboard`. Dropping them with the mouse does
  not work yet, because Blood does not pass it on.
- Paste a web address over chosen words to make a link of them; `Ctrl+Shift+V` pastes only the text.
- `Alt+Up` and `Alt+Down` move a line, a list item with all below it, a block, or a whole section when the cursor is in its heading.
- Saves by itself after a short pause, with `Ctrl+S` to save now. A dot on the tab means something is not saved yet.
- If another program changed the same note, the app shows both versions and asks before replacing anything. Every
  replaced version goes to `~/.local/state/bloodsidian/backup/`; a deleted note goes to `.trash/` in the vault.
- `Ctrl+Shift+Y` shows the older versions of the open note and what changed since each. `Enter` goes back to one, and
  `Ctrl+Z` takes that back. The newest 40 versions stay, then one of every hour for a month, then one of every day, up to
  300. They follow a note when it is renamed in the app. `Tab` in the same panel lists deleted notes, and `Enter` puts one
  back in its folder.
- From the menu of apps, notes open for writing. In a terminal, writing needs `--edit`; without it the app cannot change a note. To try it on a copy, use
  `just try-edit`.
- `Ctrl+Shift+G` opens the git panel: tick the files to commit, or put a commit into the open note. Fetch, Pull and Push are there when the branch has another
  place. Nothing is ever forced, and when both places changed the same lines, your files stay as they were.

![Typing a heading and bold words, and inserting a table with a slash](docs/images/write.gif)

### Canvases and drawings

- Obsidian's canvases (`.canvas`) and Excalidraw drawings (`.excalidraw` and `.excalidraw.md`) open from the file list, quick open and links.
  Drag to move, zoom with the wheel or `+` and `-`, press `0` to see all of it, and click a card to go to its note.
- `![[Map.canvas]]` shows one inside a note.
- **Change** (or `E`) changes a canvas. Double click makes a card or writes on one, dragging moves, a corner resizes, and the dots beside a chosen card are pulled to another card for an arrow.
  Below are notes and pictures, web addresses, groups and colours. `Delete` removes, `Ctrl+Z` takes back. *New canvas* in `Ctrl+P` makes an empty one.
- Every change is saved at once and touches only its own place in the file, so what other programs wrote there stays.
- Drawings are changed the same way, with a pen, boxes, ellipses, diamonds, arrows, lines and words (`P` `R` `O` `D` `A` `L` `T`, `V` to choose). Arrows hold on to shapes, and double click writes in one.
  *New drawing* makes one in the form of the Excalidraw plugin. Pressure of a pen and the hand-drawn look are not kept on screen, but stay in the file.
- When you rename a note or folder in Bloodsidian, the canvases that show it get the new name.

### Tasks, days and boards

- `Ctrl+J` lists the open tasks of all notes. Type to narrow them down, click a box or press `Ctrl+Enter` to tick one, and `Tab` shows those that are done.
- "Task reminders" in `Ctrl+P` shows a message of the desktop on the day of a task, or at the minute in
  `⏰ 2027-01-31 14:30` or `(@2027-01-31 14:30)`. It is off at first, and works only while the app runs.
- Tasks can have dates in the way of Obsidian's Tasks plugin: `📅` due, `⏳` planned, `🛫` start, or `[due:: 2027-01-31]`. The list sorts them into overdue, today, the next 7 days and later.
- Type `/` behind a space in a task to add a date or a rule. Days can be words such as `tomorrow`, `friday` or `in 3 days`, in English, Bengali, German, Spanish and French.
- A task with `🔁 every week` leaves the next one above it when you tick it. Bloodsidian writes the day it was done as `✅ 2027-01-31`.
- `Ctrl+Shift+J` shows a month. Days with a note have a dot; a click opens the note of a day or a week, and `Enter` makes one.
- **Events:** put a calendar file (`.ics`) anywhere in the vault. Days with something have a short line, the events of the chosen day stand under the month,
  and those of a daily note stand beside it in the outline. Repeated events and time zones count. The file is only read.
- **Flashcards:** `Ctrl+Alt+J` asks the questions in notes with the tag `#flashcards`. `Question::Answer` on a line is a card, `:::` asks it both ways, a line with only `?`
  stands between a long question and its answer, and `==marked words==` become gaps. `Space` shows the answer, and `1`, `2`, `3` say how hard it was. When a card comes next
  is written in the note the way the Spaced Repetition plugin for Obsidian does it, so both can be used in turns.
- `Ctrl+Shift+E` shows a note as a board: headings with `##` are columns, and the list items under them are cards. Pull a card with the mouse or move it
  with `Ctrl` and the arrows, tick it with `Space`, add one with `Ctrl+N`. The file stays plain Markdown and works with the Kanban plugin of Obsidian.

![Pulling the cards of a board into other columns](docs/images/board.gif)

### Queries and bases

- A ```` ```dataview ```` block shows its answer: `LIST`, `TABLE` and `TASK` with `FROM`, `WHERE`, `SORT`, `GROUP BY`, `FLATTEN` and `LIMIT`. Put the cursor in it to see the question again.
- Obsidian's Bases (`.base` files, `![[X.base#View]]` and ```` ```base ```` blocks) show their views as tables, lists and cards, one below the other. Click a heading to
  sort by it, up and then down; the base itself stays as it was. Click a value to change it in its note, and `Ctrl+Z` takes that back. What a base works out itself cannot be changed.
- A ```` ```tasks ```` block answers the questions of the plugin Tasks: its filters with `AND`, `OR` and `NOT`, `sort by`, `group by` and `limit`. Click a box in an answer, also in that
  of a `TASK` query, to tick the task in its own note.
- A value within a line, such as `` `= this.rating` ``, is shown in place of the code. Put the cursor there to see the code again.
- A ```` ```chart ```` block right below a query draws its table.
- What does not work yet is said in the note, such as `CALENDAR` or `file.ctime`. Not run at all: `dataviewjs` and functions in JavaScript. Maps show as tables.

### Comfort while writing

- The small arrow beside a heading or list item closes the part under it, and `Ctrl+.` does the same. The file never changes.
- `Tab` goes to the next cell of a table and adds a row after the last one. `/` at the start of a line lists what can be inserted.
- Spell check is off until you choose "Spell check" in `Ctrl+P`. It marks wrong words on show, in several languages in one note, with the word
  lists of the program `hunspell` (`hunspell-en`, `hunspell-bn` and so on). `F7` or a right click offers other words, or keeps yours.
- `F11` shows only the note. `Ctrl+Shift+U` counts its words, or those of the chosen text, in any script.
- PDFs open in a tab, also beside a note. `[[Book.pdf#page=3]]` leads to a page, `![[Book.pdf#page=3]]` shows it in a note, and `Ctrl+P`, then "Copy link to this page", makes such a link.
  They are only looked at, and words inside them are not searched yet. It needs the programs of Poppler (`poppler-utils`), which most Linux desktops have.
- `Ctrl+P`, then "Save a web page as a note", takes an address and keeps the article as Markdown with its pictures, code, tables and formulas, in the folder `Clippings`. Menus and
  advertisements are left out. It needs `curl`, and pages that only a browser can build are refused. `bloodsidian FOLDER --save-page ADDRESS` does the same without a window.
- `Ctrl+P`, then "Import notes from another app", reads the export of another app and puts it into a new folder: a ZIP of Notion (Markdown and CSV), `.enex` files of Evernote, `.jex` of Joplin,
  a Google Takeout with Keep, or any folder or ZIP of Markdown and HTML. Links between the notes, pictures, files, tags, dates and tasks come along, and a database of Notion becomes properties and a table.
  A note says what had to be left out. `bloodsidian FOLDER --import EXPORT` does the same without a window.
- `Ctrl+P`, then "Export as a web page", writes one file with pictures, diagrams and formulas inside. It has no scripts and loads nothing.
  From a terminal: `bloodsidian FOLDER --note "Name.md" --web-page out.html`.
- Templates fill in `{{date}}` and `{{title}}`, and also the dates and the title written for the Templater plugin, such as `<% tp.date.now("YYYY-MM-DD", 7) %>`.
  Its programs are not run.

### Keep the vault tidy

- Right click a note or folder in the tree to make, copy, rename, move or delete it, to copy a link to it, or to show it in the file manager. A deleted note comes back with `Undo` or `Ctrl+Z`. Or pull it onto another folder with the mouse. All links follow,
  and `Ctrl+Z` takes a move back. The notes of a deleted folder are under Deleted notes.
- `Ctrl+Shift+H` replaces words in all notes. It first shows how many places change, and some of the lines. Accents count: `u` never matches `ü`.
- `Ctrl+P` also gives a tag or a property another name everywhere, merges a note into another, gives the chosen text a note of its own,
  and lists pictures that no note shows and notes that no note links to. Nothing is thrown away before you say so.

### Agents in your terminal

- Coding agents such as Claude Code and OpenCode can read and change the open note from your own terminal through
  `bin/bloodsidian-mcp`.
- A thin blue line marks what an agent wrote, and `Ctrl+Z` takes it back. Each change names the note version it was
  made for; agents cannot change a note that is not open or run code blocks.
- The settings (`Ctrl+,`) say whether agents may read other notes, search all notes, and make new ones. Searching and making are off until you turn them on.
- How to connect one to the installed app: [Agents](https://bloodsidian.pages.dev/docs/agents/) in the documentation. With the app built from source:
  [skills/bloodsidian/README.md](skills/bloodsidian/README.md).

### Make it yours

- `Ctrl+,` opens the settings: theme, language, text size, line spacing and width, the sidebar, spell check, task reminders and animations. A line at the bottom
  explains the chosen one.
- `Tab` there shows the keyboard shortcuts. `Enter` on a command and then the new keys changes them; `Backspace` brings back the usual ones. Keys that writing needs stay as they are.
- Colours, sizes and layout live in `~/.config/bloodsidian/look.json` as named settings, and apply as soon as the file
  is saved. `lib/theme/settings.blood` lists every setting.
- **Themes:** `Ctrl+P`, then "Choose a theme": Daylight, Warm paper, Soft dark, High contrast, Blood, or the app's own. Each one is shown while you go through the list; `Enter` keeps it and `Escape`
  puts the old look back. A theme of your own is a file such as `~/.config/bloodsidian/themes/Dusk.json` with the settings for colours, charts, sizes and space, and changes
  apply as soon as it is saved. Your own sizes and layout stay on top of any theme; colours you changed go, and `Ctrl+Alt+Z` brings them back.
  "Save appearance as a theme" makes such a file from what you see, and "Open the themes folder" is where you copy one to a friend or put theirs.
- **Light and dark:** with "Match the system's light or dark mode" the app has one theme for each and changes with the desktop. Choosing a theme then
  changes the one you see. This needs a desktop with the usual portal, such as KDE Plasma or GNOME.
- The [demo](https://bloodsidian.pages.dev/demo/?note=Make%20it%20yours) has the themes that come with the app too.
- Unreadable looks and damaged files are refused; the last good look stays. `--plain-look` starts without the file.
- `Ctrl+Shift+L` lists look changes, `Ctrl+Alt+Z` undoes the last one and `Ctrl+Alt+0` restores the default look.
- Motion is short, interruptible and can be turned off completely with `Ctrl+Shift+M` or `--no-motion`.

![Going through the themes in the list and keeping Warm paper](docs/images/themes.gif)

### Keys worth knowing

| Key | What it does |
|---|---|
| `Ctrl+O` | Open a note by part of its name |
| `Ctrl+,` | Settings and keyboard shortcuts |
| `Ctrl++`, `Ctrl+-`, `Ctrl+0`, or `Ctrl` with the wheel | Larger text, smaller text, text as large as usual |
| `Ctrl+Alt+O` | Open another folder of notes |
| `Alt+Left`, `Alt+Right` | Back and forward |
| `Ctrl+Shift+A` | Add a line to today's note |
| `Alt+Up`, `Alt+Down` | Move the line, list item, block or section while writing |
| `Ctrl+Shift+V` | Paste without making a link of chosen words |
| `Ctrl+Tab`, `Ctrl+Shift+Tab`, `Ctrl+W` | Next tab, previous tab, close tab |
| `Ctrl+click` | Open a link or note in a new tab |
| `Ctrl+\` | Show or hide the sidebar, like the button beside the tabs |
| `Ctrl+Shift+O` | Show or hide the outline |
| `Ctrl+Shift+P` | Show or hide properties at the top of notes |
| `Ctrl+Shift+\`, `Alt+1`, `Alt+2` | Open a second side; go to the left or right side |
| `Ctrl+F`, `Ctrl+Shift+F` | Find in the open note; search all notes |
| `Ctrl+G` | Graph of all notes; `Tab` shows only nearby notes |
| `Ctrl+D`, `Ctrl+Shift+D` | Today's note; this week's note |
| `Ctrl+E`, `Escape` | Start and stop writing with the keyboard |
| `Ctrl+Z`, `Ctrl+Y` | Undo, redo (also takes back an agent's change) |
| `Ctrl+B`, `Ctrl+I`, `Ctrl+K` | Bold, italic, link |
| `Ctrl+S`, `Ctrl+H` | Save now; find and replace in the open note |
| `Ctrl+N`, `F2`, `Delete` | New note, rename or move, delete (Delete only while not writing) |
| `Ctrl+J` | All tasks |
| `Ctrl+Shift+J` | Calendar |
| `Ctrl+Alt+J` | Flashcards |
| `Ctrl+Shift+E` | The note as a board, or as text |
| `Ctrl+.` | Close or open the part under a heading |
| `F11` | Only the note, or everything again |
| `F7` | Other words for a wrong one, once spell check is on |
| `Ctrl+Shift+U` | Count the words |
| `Ctrl+Shift+N` | New folder |
| `Ctrl+Shift+H` | Replace words in all notes |
| `Ctrl+Shift+Y` | Older versions of the open note; `Tab` shows deleted notes |
| `Ctrl+Shift+G` | Git panel: commit ticked files or insert a commit, or fetch, pull and push |
| `F5` | Show a note step by step; arrow keys go on and back |
| `Ctrl+Shift+M` | Turn all movement off or on |
| `Ctrl+Shift+L`, `Ctrl+Alt+Z`, `Ctrl+Alt+0` | List look changes, undo the last look change, restore the default look |

## Development

Bloodsidian is written in Blood 0.0.30 and uses its native `ui` library. It needs Linux x86-64 (Fedora 45 is the
tested setup), a Vulkan driver, Blood 0.0.30, Clang 19+ and `just`.

See **[docs/developing.md](docs/developing.md)** for the full developer guide: installing Blood and Clang, running
`just setup`, building and running the app from source, the test and check commands, regenerating the screenshots,
the repository layout and troubleshooting.

More docs:

- [docs/developing.md](docs/developing.md) — install, build, run, test and project layout
- [docs/diff-block.md](docs/diff-block.md) — the format of `diff` blocks in notes
- [skills/bloodsidian/README.md](skills/bloodsidian/README.md) — connect Claude Code or OpenCode to the open note
- [docs/demo-vault](docs/demo-vault) — the invented notes shown in the screenshots

## License

MIT — see [LICENSE](LICENSE). The way footnotes and packed drawings are read comes from
[Bloodstone](https://github.com/TPAteeq/bloodstone) by TPAteeq, also MIT.
