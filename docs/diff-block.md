# Code changes in a note

A normal `diff` code block that holds the patch itself. Obsidian and GitHub show it as a coloured diff; Bloodsidian adds
line numbers, comments between the lines, and other layouts. Sakib approved this format on 2026-12-25.

````md
```diff
commit: 991973f
path: lib/draw/flow.blood
view: sides
@@ -10,3 +10,3 @@ fn place
 let gap = 12
-let turned = false
+let turned = wide > room
#> A chart that is too wide is drawn from top to bottom.
 draw(gap, turned)
```
````

- **First lines**, all optional and in any order: `commit:` where the change comes from, `path:` the file (it decides the
  colours of the code), and `view:` with `column` (one column, the default), `sides` (old and new side by side) or `one`
  (one version at a time).
- **The patch** is what `git show` or `diff -u` print, with one or more files. Without `@@` lines it works too, only
  without line numbers.
- **A comment** is a line that starts with `#>`, directly under the line it explains. More such lines go on with the
  comment. A comment above all lines of code is shown at the end.
- **Steps:** a line `=== Step 2: a title` starts the next step of a change. Each step is a patch of its own, made on top of
  the step before it.

The buttons in the app switch the layout for now. Only `view:` in the block is saved.

# Live code in a note

A `ref` block shows lines of a file as they are today.

````md
```ref
file: bloodsidian/lib/draw/flow.blood
lines: 10-12

let gap = 12
let turned = wide > room
draw(gap, turned)
```
````

- **`file:`** starts with `bloodsidian/` for this repository; every other path is in the vault. Nothing else is read. The
  list of folders is in `lib/coderef/coderef.blood`.
- **`lines:`** first and last line, or one number.
- **The code under the empty line** is what you saw when you wrote the note. When the file says something else, the block
  shows "Changed since you wrote this" and the difference. When the same code has moved, the block says where to. "Remember
  this code" writes today's lines and text into the block.
