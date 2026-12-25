# Bloodsidian: notes for agents

- **Plan, rules and tasks** are in the Obsidian vault next door, in `../sakibs_obsidian/topics/Bloodsidian/planning/`.
  Before any work, read `Bloodsidian agent playbook.md`, `Bloodsidian architecture.md` and the current card in
  `milestones/`. Work only on slices Sakib has approved, and stop at each slice gate.
- **Decisions:** `../sakibs_obsidian/topics/Bloodsidian/Bloodsidian questions and decisions.md`. They win over the cards.
- **Product facts for design work:** `PRODUCT.md`. The chosen look, with exact values, is `Bloodsidian look.md` in the same
  planning folder.
- **Commands:** `just setup`, `just run`, `just test`, `just check`. Plain `blood build` fails without the
  `BLOOD_CC` that the justfile sets.
  - `just shot out.png "Every block.md" [--size 1200x800]` draws a sample note to a picture without a window. Look at
    the picture after every visible change. Do not open windows or capture the screen.
  - `just open-all [VAULT]` opens every note without a window, times it, and proves that nothing changed.
  - `just scroll-measure` prints frame times for a long note. Run it after changing how rows are drawn.
  - `just bench VAULT [OTHER_PROGRAM]` times every operation and shows the memory after each, next to an older build if one is
    given. Run it after changing something that is used often. The other program needs `../assets` beside its folder: without
    fonts it looks faster and smaller than it is. A single run varies much; compare in turns.
  - `just try-loop` runs the real window loop off screen on a copy of the sample vault. Run it after changing
    `app/main.blood`, watching or saving.
  - `just shot out.png "Garden plan.md" --edit --at "Beans" --show names` also draws the cursor and the boxes
    (`new`, `rename`, `delete`, `names`, `conflict`, `selection`). `--check --edit` times typing and saves nothing.
  - `just shot out.png "Home.md" --find beans` draws the search; `--show split|props|property|found` the rest of slice 4;
    `--show git|commits|run|output` the git panel and running code (nothing really runs).
  - `just torture [SECONDS]` lets the app and a script change the same notes, and fails if one word is lost.
  - `just light-graphics` builds a graphics library that uses less memory; `just setup` undoes it.
  - `just vendor NAME` copies a Blood package into `pkg/` (`psychoscript` comes from its own repository); `just vendor --verify` checks that none was changed.
  - `just try-agent` lets a pretended agent work in the off-screen app through `bin/bloodsidian-mcp`. Run it after
    changing `lib/bridge`, `mcp/` or `app/agent.blood`.
- **Layout:** `lib/` holds small packages without a window (`theme`, `note`, `vault`, `rich`, `draw`, `index`,
  `state`, `save`, `script`, `bridge`, `diff_note`, `coderef`, `repo`, `runner`,
  `motion_steps`); `app/` holds the window; `mcp/` is the program agents start.
  Colours and sizes come from `lib/theme` only.
- **Small windows:** below `space.slim` (640) `State.is_slim` lays the sidebar over the note (`State.drawer`, `--show drawer`), makes rows
  44 high and shows one tab. Look at 390x780 as well after changing how something is laid out.
- **Pictures:** `lib/draw` turns a Mermaid block, a table with a `chart` block or a formula into a `Drawing`: a list of
  named shapes. `app/blocks/shapes.blood` alone paints it. Keep shape names stable: S8 animates by them. What cannot be
  drawn returns a `Trouble` with a line number, never a half picture. `--show large|told` draws an enlarged picture or a
  chart's numbers; `just open-all` counts what is drawn per kind.
- **Script blocks:** `lib/script` alone runs scripts, with Psychoscript, under limits, on a thread of its own. The prelude is
  one line, so that line numbers hold. Moving a control never changes the file; "Save as default" writes `//=` lines.
- **Agents:** a request goes from `mcp/` over the socket in `lib/bridge` to `app/agent.blood`, which answers between frames.
  A change names the version it was made for, is one undo step, and gets a mark. Agents can never run code blocks.
- **Code in notes:** `docs/diff-block.md` has the formats. `lib/diff_note` reads patches and gives lines stable names for S8;
  `lib/coderef` finds live code; both are drawn by `app/blocks/diff.blood`. `lib/repo` alone starts `git`, and never pushes.
- **Running code:** only `lib/runner` starts it, only through `State.want_run` after a click, and it asks once per note and
  again for every new text. `tools/write-places.sh` fails if `lib/bridge`, `lib/script`, `mcp/` or `app/agent.blood` can reach it.
- **Movement:** state changes at once and only the picture follows; `app/player.blood` holds all of it. `lib/motion_steps` is
  the clock for steps, `lib/draw/tween.blood` what lies between two pictures. `Pictures.still` turns everything off.
  Panels fade with `State.risen`, never with `fade_enter`: Blood gives no keyboard to what is not visible yet.
  `--show playing|played|steps` draws a moment of it; `app/motion_tests.blood` presses keys during every movement.
- **Graph:** `lib/index/links.blood` finds the links, `lib/draw/graph_layout.blood` places the notes on a thread of its own, always
  the same way, and `app/graph.blood` draws them. `--show graph|near` draws it; `just open-all` times it.
- **The look:** `lib/theme/settings.blood` names every setting that may change and refuses what could not be read or used; add new
  colours and sizes there as well. `app/look.blood` wears, undoes and lists changes; `lib/state/look_file.blood` alone writes
  `~/.config/bloodsidian/look.json`. Runs without a window touch it only when `XDG_CONFIG_HOME` is set. `--show look` draws the list.
- **Memory and rest:** `app/memory.blood` makes the C library give large pieces back, and forgets the text of all notes a minute
  after the last search. The window loop waits 250 ms at a time once nothing was drawn for two seconds. `index.Doc` keeps
  a note once, in small letters; `Doc.text()` puts the large ones back.
- **Keys in panels:** a panel that covers the window holds back all other keys, so call `draw_keys` inside each panel.
- **In the browser:** `web/build.sh FOLDER` builds the app as WebAssembly for the demo in `../bloodsidian-web`, which calls it from
  `demo/build.sh`. `web/in_browser.blood` keeps the notes in memory behind `vault.Files` and `save.Notes`, and does between
  frames what threads do on Linux. `State.in_page` leaves out git and running code. When the window loop in `app/main.blood`
  gets a new duty, see whether `web_ready` needs it too, build it, and run `node tools/demo.mjs` in the website.
- **Test notes:** `testdata/vault/`, described in `testdata/README.md`. Never copy text from a real vault.
- **Blood is pinned to 0.0.22** and changes quickly. Use `blood guide`, `blood guide ui` and `blood map --sig`
  rather than memory.
- **Never edit `pkg/`.** It is an unmodified copy of Blood's packages.
- **Writing:** the file's text is the only truth. Every change replaces one range of bytes in a `Draft`
  (`app/editor/draft.blood`); never rebuild a note from its blocks. Without `--edit` the app only reads. Until Sakib
  says otherwise, `--edit` is only for a copy: `just try-edit`. Never use it on the real vault, also not with `--check`.
- **Two sides:** `State.pane` is always the side with the keyboard, `State.other` the second one. To work on the other one,
  call `s.flip()`, do it, and flip back. Drafts are shared by both sides; what is typed is an `Op` for one side.
- **Who may write:** `lib/save/save.blood` alone changes notes. It compares, swaps and checks, and never replaces a
  version it has not seen. `lib/state/saved.blood` writes only the app's state in `~/.local/state/bloodsidian/`, and
  `app/browser.blood` alone may start a program. The app reads the vault only through `vault.Files`. `just check` fails
  on anything else. Run `just torture` after changing drafts, saving or watching.
- **Names and links:** `lib/index/moves.blood` decides which links must change after a move, `app/rename.blood` changes them, through
  the draft of a note that is open or through `lib/save`, and takes them back. `just torture` renames as well.
- **Obsidian's settings:** `lib/vault/settings.blood` reads `.obsidian/`, and nothing writes there. `lib/note/template.blood` knows the
  date signs. `State.open_diary` makes daily and weekly notes.
- **Copied pictures:** `Clip` in `app/browser.blood` starts `wl-paste` on a thread of its own, until Blood can do it (its issue 171).
- **Find in the note:** `app/find_here.blood`. `--show here|newprop` draws the bar and the box for a new property.
- **Blood traps met here:** `v.on_input` belongs after the node it is for, and its `e.x`, `e.y` start at that node's
  corner. A text box with room for two lines draws from the top left, so use `mark_at` or `mark_to` for one line.
  What is painted after a child node does not show, so paint first and add clickable nodes last.
- **Never credit an agent** in a commit or pull request: no co-author lines, no "generated with" text, no session links.
