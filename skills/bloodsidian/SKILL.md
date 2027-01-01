---
name: bloodsidian
description: Work in the note that is open in the Bloodsidian app. Use when the user asks to turn something in a note into a slider, chart, diagram or interactive block, to change or add to the open note, to change how the app looks (colours, sizes, the sidebar), or says "this note" or "what I selected" while Bloodsidian is open.
---

# Working in Bloodsidian

Bloodsidian shows Markdown notes on the user's screen. The tools of the `bloodsidian` MCP server work in the open window:
what you write appears there at once, and one press of Ctrl+Z takes your last change back.

## How to change a note

1. `get_context` tells the open note, its `version`, the section on screen, and `selection`: "this" means the selection.
2. `read_note` gives the whole text, when you need more than the selection.
3. Write with `replace_selection` or `insert_block`, and give the `version` you last saw. Each answer has the new version.
   - Without a selection, give `old_text`: a text that is in the note exactly once.
   - `insert_block` puts the block under the cursor, or under the block that contains `after_text`.
4. If the answer says that the note changed, nothing was written. Read the new text in the answer, and decide again.

Change as little as possible, and leave the user's words as they are. Never edit the open note's file yourself.

`get_backlinks` tells which notes link to a note, and which only name it: use it for "where do I mention this?" and before
you suggest links.

`search_notes` looks through the whole vault, and `make_note` makes a new note. The user turns each of them on in the settings
(`Ctrl+,`), and can turn off reading other notes too. When an answer says that something is not allowed, tell the user and stop:
do not read or write the files yourself instead.

## What a note can show

- Mermaid blocks: flowcharts, pie, xychart and quadrant charts.
- A table, and under it a `chart` block (`type: line`, `x: Month`, `y: Costs, Income`) that draws the table.
- `psycho` blocks: small JavaScript programs with controls. Use one when something should move or be tried out.

## How the app looks

"Make the sidebar narrower and the headings warmer": call `get_look`, then `change_look` with all new values at once, such as
`{"layout.sidebar_width": 230, "color.heading": "#ffb38a"}`. `null` brings back a default. Nothing is changed when the answer
is a refusal; it tells the contrast or the range that is needed. Tell the user that Ctrl+Alt+Z undoes it. Never write
`look.json` yourself.

## Script blocks

    ```psycho
    const years = slider("Years", {min: 1, max: 40, value: 10})
    text("In", years, "years")
    ```

The script runs from top to bottom, and again after every change of a control. **Always run `check_script` first**: it gives
the line of a mistake, or lists what the block shows. Then insert it, with the lines ```` ```psycho ```` and ```` ``` ````.

Controls return their value. Each needs a name of its own.

| Function | Returns |
|---|---|
| `slider(name, {min, max, step, value, unit})` | a number |
| `number(name, {value, min, max, step, unit})` | a number, typed or stepped |
| `choice(name, ["A", "B"], "A")` | one of the texts |
| `toggle(name, true)` | true or false |
| `button(name)` | how often it was clicked |

Results appear in the order of the calls.

| Function | Shows |
|---|---|
| `text(...values)` | a paragraph |
| `table([["Name", "Age"], ["Ann", 3]])` | a table; the first row is the head |
| `chart({type, x, y, title, xTitle, yTitle})` | `type` is bar, line, area, points or pie; `x` a list of names; `y` numbers, or `{Name: numbers}` for up to 6 rows |
| `shapes({width, height, shapes: [...]})` | drawings: `{box: [x, y, w, h], fill, corner}`, `{line: [x1, y1, x2, y2]}`, `{circle: [x, y, r]}`, `{text: "Hi", at: [x, y], size}` |
| `shapes({width, height, steps: [[...], [...]]})` | the same in steps, with buttons to play them; a shape with the same `name` in two steps moves |

Every shape may have `name`, `color` and `width` (of its line). Colours are names: `text`, `muted`, `blue`, `orange`, `green`,
`yellow`, `pink`, `line`, `panel`, `ground`.

### Limits

One second, 64 MB, plain JavaScript. There is no network, no files, no timers, no `import`, no `document`, and nothing
is remembered between runs except the controls. Lines at the start such as `//= "Years": 12` are the values the user saved;
keep them.

## Examples

Compound interest:

    const years = slider("Years", {min: 1, max: 40, value: 10})
    const rate = slider("Interest", {min: 0, max: 12, step: 0.5, value: 5, unit: "%"})
    const all = [1000]
    for (let i = 1; i <= years; i++) all.push(all[i - 1] * (1 + rate / 100))
    text("After", years, "years:", all[years].toFixed(0))
    chart({type: "area", x: all.map((_, i) => i), y: all, xTitle: "Year"})

A choice that changes a table:

    const unit = choice("Unit", ["km", "miles"], "km")
    const f = unit === "km" ? 1 : 0.6214
    table([["Trip", unit], ["Work", +(12 * f).toFixed(1)], ["School", +(3 * f).toFixed(1)]])

Compare two plans:

    const users = number("Users", {value: 50, min: 1})
    chart({type: "bar", x: ["Basic", "Team"], y: [users * 4, 90 + users * 2], title: "Cost per month"})

Count something:

    const n = button("Another step")
    text("Steps so far:", n)

A drawing that follows a slider:

    const load = slider("Load", {min: 0, max: 100, value: 40, unit: "%"})
    shapes({width: 320, height: 60, shapes: [
      {name: "frame", box: [10, 10, 300, 30], color: "line"},
      {name: "bar", box: [10, 10, 3 * load, 30], fill: load > 80 ? "orange" : "blue"},
    ]})

## Common mistakes

- Calling `console.log`: it shows nothing. Use `text`.
- Making a control inside an `if` or loop, so that it comes and goes. Make all controls first.
- Two controls with one name, or a chart whose `y` lists are shorter than `x`.
- Sending the block without its lines of backquotes, or sending those lines to `check_script`.
- Using an old `version` after a change. Take the one from the last answer.
