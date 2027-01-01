---
paths:
  - "app/*.blood"
  - "lib/theme/**"
  - "lib/state/**"
---

# The window, its panels and its look

- **The raw part:** the block with the cursor is of the kind `Raw`. `Block.raw_at` is the only way to read its lines as they are drawn: in calm editing it leaves out the signs
  that `Block.spot` does not touch, and says where each byte stands in the file. `State.calm_spot` and `Shown.open` decide when its row is laid out again.
- **Two sides:** `State.pane` is always the side with the keyboard, `State.other` the second one. To work on the other one,
  call `s.flip()`, do it, and flip back. Drafts are shared by both sides; what is typed is an `Op` for one side.
- **Small windows:** below `space.slim` (640) `State.is_slim` lays the sidebar over the note (`State.drawer`, `--show drawer`), makes rows
  44 high and shows one tab. Look at 390x780 as well after changing how something is laid out.
- **Keys in panels:** a panel that covers the window holds back all other keys, so call `draw_keys` inside each panel.
- **The look:** `lib/theme/settings.blood` names every setting that may change and refuses what could not be read or used; add new
  colours and sizes there as well. `app/look.blood` wears, undoes and lists changes; `lib/state/look_file.blood` alone writes
  `~/.config/bloodsidian/look.json`. Runs without a window touch it only when `XDG_CONFIG_HOME` is set. `--show look` draws the list.
- **Settings and own keys:** `app/prefs.blood`. A row needs a line in `Pref`, `prefs_shown` and `pref_row`. A new command is `s.cmd("English name", "Ctrl+X", msg)`: the English name is its
  id, so changing it loses the keys people gave it. A key for the whole window goes through `s.key(mut v, …)`, or the user cannot move it. Keys that writing needs are in `KEPT_KEYS`.
  `--show settings|keys|newkeys|shortlines`.
- **Themes:** `app/themes.blood`. `look.json` keeps the theme's name (`theme.THEME`), the file in `themes/` its settings, and `Looks.dressed` puts the user's own on
  top. While the box is open a theme is only tried on: `State.look` is what is seen, `State.worn()` what counts. Whatever closes the box brings the worn one back
  (`try_theme` after each message). A theme may not set `layout.*`.
  The app's own are in `lib/theme/built_in.blood`: a new colour setting needs a value for each there, and a picture of charts, diagrams and code changes
  in each. `just shot out.png --theme NAME_OR_FILE` draws one, `--show themes` the box.
- **Light and dark:** `theme.light` and `theme.dark` in `look.json` take the place of `theme` while the app follows the desktop. `lib/bus/desktop.blood` asks the
  portal, `app/desktop.blood` listens in the window loop and only while the look follows, and `Looks.fitted` leaves out own colours that fit only the other theme.
  Run `just try-desktop` after changing any of these. `LookFile.save_theme` never replaces a file.
- **Memory and rest:** `app/memory.blood` makes the C library give large pieces back, and forgets the text of all notes a minute
  after the last search. The window loop waits 250 ms at a time once nothing was drawn for two seconds. `index.Doc` keeps
  a note once, in small letters; `Doc.text()` puts the large ones back.
- **The pointer's shape:** everything to click inside a note calls `v.cursor(...)` after its `on_click` or `on_input`, or it gets the text bar of the note around it. Links in
  drawings say it through `State.over`, the arrows that fold through `State.over_arrow`. `app/pointer_tests.blood` checks it.
- **Long hints:** `draw_lines` with `Kit.lines` shows text that needs more than one line. Never cut off what someone must read before they choose.
- **The empty text of a field:** in quick open and the search the app paints it with `write_line` under a field without a ground, since a field has one font and cannot mix scripts.
- **Buttons over code:** `Extra.drop` moves code down when its first line would reach them. Whatever finds a place in a code block must add it.
- **Words on screen:** every text of the app goes through `tr(look, "English text", [parts])`; each language has a table in `lib/words/` (`bn`, `de`, `es`, `fr`, `id`, `pt`, `ru`), and
  `tools/words.py` (part of `just check`) says what is missing. A new language also needs a line in `words.LANGUAGES`, in `words.find` and in `layout.language`. Until somebody
  chooses, `Looks.home` gives the language of the computer. Never put anything from a note or a file name through it. Agents and the terminal
  get English. `--language german` draws a picture that way; German and Russian are the longest. `--show languages` draws the list.
- **Every script:** paint text with `write_line`, never `v.paint_text`, or other scripts show as empty squares. A text box takes `field_font`.
  Whatever may come on screen counts in `State.scripts_on_show`, so that `ready` loads its font.
- Look at a picture after every visible change: `just shot out.png "Every block.md" --size 1200x800`, and 390x780 for phones.
- **Input methods:** the window loop tells the input method where the cursor of a note is, after a frame is shown, and tells it again when the window gets the keyboard back.
  `State.composing` holds unfinished letters. The protocol comes from `tools/wayland/` through `tools/cc.sh`. Run `just try-typing` after changing this or the loop.
- **Web pages as notes:** `lib/from_html` makes Markdown from HTML (`read_page` finds the article, `convert` takes everything) and touches neither files nor network.
  `app/clipper.blood` asks `curl` on a thread of its own, only for an address that the user typed, and writes through `save.Notes`. Pictures come by their first bytes, never from a computer at home: `follow` looks at each new address before it asks.
  Try it without a window: `bloodsidian COPY --save-page ADDRESS`. `--show savepage`.
- **Notes of other apps:** `lib/bring` turns the files of an export into notes and touches no disk; `bring.app_of` says which app it was. `app/bringing.blood` reads the export and writes through
  `save.Notes` on a thread of its own, always into a folder that it just made (`new_folder`). What cannot be taken along goes into `left`, never silently away. `--show import`, `COPY --import EXPORT`.
- **PDFs:** `app/pdf.blood`. The pages are blocks of the kind `Embed` with names such as `a.pdf#page=3`, so the reader, tabs and places work as for notes. `Pictures.papers` knows the sizes, only pages near
  the view are drawn (`next_pictures`) and kept (`drop_far_pages`). `Pdf.Poppler` in `app/browser.blood` starts Poppler's programs. `is_read_only` keeps drafts away from PDFs and bases.
- **Small comforts:** `app/comfort.blood`: undo after deleting, commands used last, a copy of a note, and the bars that scroll (`Rail`, drawn over the window from `note_track` and
  `tree_track`). `--show undelete`. Make a scene only with `new_scene`: keys share its room, and Blood drops those that find none without a word.
- **The folder:** `app/folders.blood` chooses it. The window loop ends when `State.places.next` is set, and `main` opens that folder in a new window, so
  everything is saved as when closing. With `--last` and nothing to open, the root is empty: no code may read or write then.
- **Tasks, calendar, boards:** `app/tasks.blood` fills the box of the search with tasks and ticks them through `State.follow_all`. `app/calendar.blood` and
  `State.diary_path` find daily and weekly notes. `app/kanban.blood` draws a board from its own places (`card_rect`, `card_at`), so mouse and picture agree;
  `lib/note/board.blood` changes its text. `run_kanban` is in both window loops. `--show tasks|calendar|board`.
- **Flashcards:** `lib/note/cards.blood` finds cards and writes the plugin's remark (`plan_edit`), `app/cards.blood` asks them. An answer goes through `follow_all` as `Bulk.Recall`.
  `--show cards|card|answer`.
- **Events:** `lib/agenda` reads `.ics` files, and counts what it cannot follow (`odd`) instead of guessing. `app/events.blood` works out the month on show and the day of the open
  note, in `run_events`. `--show events|beside`.
- **Order and icons:** `app/order.blood` sorts the tree (`State.order`; the list of paths for links keeps its own order), draws folder icons and adds the quick line to today's
  note through `follow_all`. `--show order|icon|foldermarks|quickline`.
- **Reminders:** `app/remind.blood` reads due tasks on a thread of its own, only with `layout.reminders` on, and `lib/bus/tell.blood` sends the message. `Saved.reminded` says up to
  when everything was told. `just try-desktop` takes such a message.
- **The small window:** `--quick-note` sets `State.only_line`: nothing but the question is drawn, no tabs are kept, and the line goes to a window that has the folder open (`add_line`)
  before it is written here. `--show lineonly`.
- **Single files:** `app/open_file.blood` finds the folder for a clicked file. With `Args.flat` the layer `vault.Files.Flat` hides the folders beside it, and nothing may walk below.
- **KDE's search:** `bloodsidian --answer-search` is started by D-Bus (`packaging/`). `lib/bus` speaks D-Bus, `app/finder.blood` answers with the names of notes, and opens one
  through the bridge method `show` or `open_window` in `app/browser.blood`. Run `just try-search` after changing any of these.
- **Closed parts:** `app/fold.blood` hides blocks of the page, named by their words, and never the file. The cursor and every jump open what hides them.
  Keys with Ctrl+Shift need a line for the small and for the capital letter.
- **Queries:** `lib/query` reads and answers Dataview blocks (`dql.blood`) and Bases (`base.blood`) as Markdown; both use one reader of expressions (`expr.blood`, `eval.blood`,
  `calls.blood`). `app/queries.blood` puts the answer in place of the block, as a group of the kind `Embed`. `State.learn` reads only notes that changed, 8 ms in each frame.
  Blocks with the word `query` go through `index.read_query` and `index.unknown_in`. What is not known must say so (`oops`), never give a wrong answer. A `.base` never gets a draft (`is_base`).
- **Other questions:** `lib/query/tasks.blood` reads blocks of the plugin Tasks, and `inline_value` values within a line; `Page.fill_values` puts these into the text with the style `asked`,
  which `Block.trace` knows. An `Answer` says with `tasks` and `grids` where its rows come from, in the order of its boxes and tables. `app/gallery.blood` ticks, sorts and changes them
  and draws cards. All changes go through `change_note`. An order by clicking is only in `Asked.sorts`.
- **Commands:** `app/commands.blood` lists everything the app can do for the palette (`Ctrl+P`). Whatever gets a key gets a line there too, with the same
  `Msg`. `app/quick_open.blood` is one box for notes, commands and tags; `app/peek.blood` shows the note behind a link and needs `run_peek` in both window loops.
