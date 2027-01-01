---
paths:
  - "app/editor/**"
  - "app/{state,files,rename,conflict,history,properties,find_here,browser}.blood"
  - "lib/save/**"
  - "lib/index/**"
  - "lib/state/**"
  - "lib/vault/**"
  - "lib/note/**"
---

# Changing notes

- **Writing:** the file's text is the only truth. Every change replaces one range of bytes in a `Draft`
  (`app/editor/draft.blood`); never rebuild a note from its blocks. Without `--edit` the app only reads. Until Sakib
  says otherwise, `--edit` is only for a copy: `just try-edit`. Never use it on the real vault, also not with `--check`. The entry in the
  menu of apps opens with `--edit`, for people; that changes nothing for agents.
- **Who may write:** `lib/save/save.blood` alone changes notes. It compares, swaps and checks, and never replaces a
  version it has not seen. `lib/state/saved.blood` writes only the app's state in `~/.local/state/bloodsidian/`, and
  `app/browser.blood` alone may start a program. The app reads the vault only through `vault.Files`. `just check` fails
  on anything else. Run `just torture` after changing drafts, saving or watching.
- **Versions:** `lib/save/versions.blood` lists a note's versions in the backup folder and says which may go; it changes nothing.
  `app/versions.blood` is the panel (`Ctrl+Shift+Y`, `--show versions|deleted`). Going back keeps the present text first, then changes the draft.
- **Names and links:** `lib/index/moves.blood` decides which links must change after a move, `app/rename.blood` changes them, through
  the draft of a note that is open or through `lib/save`, and takes them back. `just torture` renames as well.
- **Changing many notes:** everything goes through `State.follow_all` (`app/rename.blood`) with a `Cause`: a move of a note or folder, a merge,
  or a `Bulk` from `app/tidy.blood` (words, tags, properties). It waits for unsaved drafts and keeps what `Ctrl+Z` needs. Never write a second loop.
  Folders move and go to `.trash` only through `lib/save`. A list of what is unused must wait until all notes were read.
- **Lists of a property** grow through `Prop.add_items`, which leaves the rest as it is written. `Prop.write` takes `a, b` as typed by a person and splits at commas.
- **Comparing text:** `lib/index/letters.blood` says which letters are the same. `fold(text, .Accents)` is for the search, `.Case` for whatever
  names a note or changes text. Never compare names or words with `ascii_lower_str`. `plain` keeps where each letter was in the file.
- **What Markdown must not read** (formulas, `[[links]]`, a lone `~`) is hidden before `md` sees it, in `lib/note/inline.blood`.
- **A place in the text** that is remembered between frames is checked again before anything there is replaced: another program may have
  changed the note in between.
- **Web pages:** `lib/web_page` turns a note into one HTML file, `app/export.blood` adds its pictures, and `save.Notes.web_page` writes it as a new file. Text of a note
  goes through `escape`, and only `http`, `https` and `mailto` become links. Two `$` signs in a Blood text are one: write four for a formula's sign.
- **What is offered while writing:** `Names.kind` says what the list under the cursor holds. Notes and the `/` list are in `app/editor/names.blood`, headings, blocks and
  tags in `hints.blood`. `--show names|headings|hashtags` with `--at WORDS` draws them. `app/editor/move.blood` finds what `Alt` with an arrow moves.
- **The bar, tables, tidying:** `app/editor/bar.blood` draws the bar over chosen words and the button of a table, `table.blood` changes a whole table in one step, and
  `lib/note/neat.blood` finds what is untidy. A new rule there must pass the test that a tidied note shows the same. `--show bar|table|tidy`.
- **The `/` list and Tab in tables:** `State.pieces` in `app/editor/names.blood`, `Draft.step_cell` in `draft.blood`.
- **Obsidian's settings:** `lib/vault/settings.blood` reads `.obsidian/`, and nothing writes there. `lib/note/template.blood` knows the
  date signs. `State.open_diary` makes daily and weekly notes.
- **Copied pictures:** `Clip` in `app/browser.blood` starts `wl-paste` on a thread of its own, until Blood can do it (its issue 171).
- **Spell check:** off until `layout.spelling` is `on` in the look. `lib/spell` picks the words, `app/spelling.blood` marks those on show and offers others, and `Speller` in
  `app/browser.blood` runs hunspell on a thread of its own. Each kind of letters goes to its own word lists: hunspell calls a word right when a list cannot write its
  letters. The user's own words are in the app's state. `--show spelling|spell`.
- **Find in the note:** `app/find_here.blood`. `--show here|newprop` draws the bar and the box for a new property.
- Run `just torture` after changing drafts, saving, renaming or watching.
- **Canvases after a rename:** `lib/index/canvas_moves.blood` changes only names and links inside the JSON text; `State.read_canvases` finds them, and `lib/save` writes them.
- **Dates of tasks:** `lib/note/plan.blood` reads and moves them the way the Tasks plugin does (`tick_patches`), `day_words.blood` knows days as words. `State.today`
  is set by the window loop. A task is never deleted, also not with `🏁 delete`.
- **What is not shown:** `lib/note/remarks.blood` swaps the bytes of remarks for one stand-in byte, and `footnote.blood` the colon of a
  definition, before Markdown is read, so every place in the file stays right. A note with either is read whole after each key
  (`note.reaches_far`). A new kind of hidden sign also needs a case in `trace_text` in `edit.blood`, or clicks land beside the word.
