---
paths:
  - "lib/draw/**"
  - "lib/rich/**"
  - "lib/motion_steps/**"
  - "app/blocks/**"
  - "app/{pictures,player,paint,graph,page,reader,icons}.blood"
---

# Pictures, movement and the graph

- **Pictures:** `lib/draw` turns a Mermaid block, a table with a `chart` block or a formula into a `Drawing`: a list of
  named shapes. `app/blocks/shapes.blood` alone paints it. Keep shape names stable: S8 animates by them. What cannot be
  drawn returns a `Trouble` with a line number, never a half picture. `--show large|told` draws an enlarged picture or a
  chart's numbers; `just open-all` counts what is drawn per kind.
- **Mermaid:** `scenes.blood` gives sequence and state diagrams of Blood's package our look; `gantt.blood` reads and draws plans by itself.
- **Graph blocks:** `lib/draw/web_block.blood` reads and draws ```` ```graph ````, with the places from `graph_layout.blood`. The tool `check_graph` in `mcp/` uses the same
  reader, so what it accepts is drawn.
- **Canvases and drawings:** `lib/draw/sheet.blood` reads `.canvas` (`canvas_file.blood`) and Excalidraw (`excalidraw.blood`, unpacked by `packed.blood`) into a
  `Sheet`: a `Drawing`, pictures and links. `app/sheet.blood` shows it over the window (`run_sheet` is in both window loops); in a note it is a block of the kind `SHEET`.
  A canvas is changed by `canvas_edit.blood` (`SheetEdit`) through places in the JSON text (`json_bits.blood`), never by writing the file anew. `app/sheet_change.blood` has the mouse and keys;
  `State.change_sheet` puts each change on top of what the file says now, and words without a place go to `rescue_words`. `Sheet.parts` and `Sheet.origin` say what can be taken and where. `--show canvas|canvaswords|newcanvas`.
  Drawings go through `excalidraw_edit.blood` (`Work` gathers the new values, so that each thing is written once); `pack` in `packed.blood` packs them again, and the words under `## Text Elements` change with them,
  because those count for the plugin. `Sheet.ghost` is the stroke that is being drawn. `--show pen`.
  `Drawing.through` leaves out what the window does not show. `vault.EntryKind.Sheet` is not for `.excalidraw.md`, which is a note.
- **Scripts and directions:** `lib/rich/scripts.blood` says which script a letter belongs to and where a line may break; `rich.blood` cuts a line into
  runs by script and direction. A `Run`'s bytes are in reading order and its place on the line is not, so ask `spans`, `point_of` and
  `byte_near` instead of counting along. Look at `Many languages.md` after changes there.
- **Arrow keys** in a line with both directions go through `Placed.stops`, the places from left to right as they are drawn (`Reader.byte_seen_beside`). Never decide
  by the letters beside the cursor: it gets stuck where the directions meet.
- **Signs the fonts lack** (`✅`, `⏫`, `⏳`): `drawn_signs` in `lib/rich` paints a plain sign in their place, on screen only.
- **Long blocks:** `Reader.fields` counts a raw block's lines along once (`Field.from`). Never look for a line's place from the start of the block again for each line.
- **Movement:** state changes at once and only the picture follows; `app/player.blood` holds all of it. `lib/motion_steps` is
  the clock for steps, `lib/draw/tween.blood` what lies between two pictures. `Pictures.still` turns everything off.
  Panels fade with `State.risen`, never with `fade_enter`: Blood gives no keyboard to what is not visible yet.
  `--show playing|played|steps` draws a moment of it; `app/motion_tests.blood` presses keys during every movement.
- **Graph:** `lib/index/links.blood` finds the links, `lib/draw/graph_layout.blood` places the notes on a thread of its own, always
  the same way, and `app/graph.blood` draws them. `--show graph|near` draws it; `just open-all` times it.
- Run `just open-all` after changing what is drawn, and `just scroll-measure` after changing how rows are drawn.
