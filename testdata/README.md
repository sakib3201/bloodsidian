# Sample vault

Invented notes for tests. Nothing here comes from a real vault. Keep the exact bytes: some files are wrong on purpose.

| File | Checks |
|---|---|
| `Home.md` | links of every kind, a missing link, an embed |
| `Garden plan.md` | heading links, block id, nested numbered list |
| `Watering log.md` | tables, alignment, a link with `|` in a cell |
| `Quote of the week.md` | nested quote |
| `Properties.md` | text, a date, yes and no, lists and a nested property with a comment |
| `Every block.md` | every standard Markdown block |
| `Small things.md` | footnotes, private remarks, simple HTML and the signs of tasks |
| `Tasks with dates.md` | tasks with due, planned and start dates, rules for repeating, and fields in brackets |
| `Queries.md`, `Shelf/` | Dataview blocks, a chart from one, a block of the plugin Tasks, values within a line, bases in a file, as cards and in the note, a question with a mistake; the folder has the notes they ask about |
| `Garden map.canvas` | a canvas: a group, text with tasks and Bengali, a note, a picture, an address, arrows with words |
| `Pond.excalidraw`, `Watering.excalidraw.md` | drawings with every kind of shape; the second is packed in a note and has a picture |
| `attachments/Garden book.pdf` | a PDF of 12 pages made by hand, the fourth lying on its side |
| `Garden board.md` | a board as the Kanban plugin writes it: cards below cards, a column that ticks, an archive |
| `Callouts.md` | callout types, folding, nesting |
| `Embeds.md` | embedded notes, sections, images, sizes |
| `Embeds itself.md` | must stop at one level |
| `Embed loop A.md` | two notes that embed each other, with B |
| `Code.md` | Go, PHP, Blood, unknown language, diff, nested and unclosed fences |
| `Diagrams.md` | flowcharts, pie, bars and lines, a quadrant chart, a sequence, states, a plan, a graph, and two diagrams that cannot be drawn |
| `Charts.md` | charts from the table above them, a missing value, a column that does not exist |
| `Math.md` | formulas in text, in a table and on their own, next to prices; two that are not finished |
| `Frontmatter only.md` | no body |
| `Frontmatter broken.md` | never closed |
| `Frontmatter odd.md` | comments and quoting to preserve |
| `Not frontmatter.md` | a rule that is not frontmatter |
| `Empty.md` | zero bytes |
| `Only blank lines.md` | nothing to show |
| `No final newline.md` | must stay without one |
| `Windows line endings.md` | CR LF must be kept |
| `Byte order mark.md` | BOM must be kept and not shown |
| `Scripts.md` | script blocks: every control, an endless loop, a mistake, one in a list |
| `Code changes.md` | changes in one column, side by side, in steps, with two files, in a list, and an empty one |
| `Live code.md` | code from a file: the same, changed, moved, without a copy, missing, outside the vault |
| `Runnable code.md` | blocks that can run, one without an end, one with an error, one that cannot run |
| `Steps.md` | shown step by step; a flowchart, a change and a drawing that play |
| `Emoji 🌱 in name.md` | joined emoji, also in the file name |
| `Many languages.md` | many scripts, from right to left, mixed lines, breaks without spaces |
| `Other scripts.md` | must not crash |
| `Very long line.md` | 3,000 words in one line, then 5,000 letters without a space |
| `Deep nesting.md` | 30 list levels, 40 quote levels |
| `name with  two spaces & (symbols) #1.md` | odd file name |
| `Not valid text.md` | bytes that are not UTF-8 |
| `Projects/` | two notes named `Notes`; one folder in lower case |
| `attachments/` | a real PNG and a broken one, and code for `Live code.md` |
| `.hidden note.md, .obsidian/` | must not be listed; `.obsidian/` holds settings for folders and templates |
| `Templates/` | what new, daily and weekly notes start from |
| `not a note.txt` | must not be listed |

`tools/make-big-note.sh FILE [BLOCKS]` writes a long note, 2,000 blocks by default.
