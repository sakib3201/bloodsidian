---
paths:
  - "**/*.blood"
---

# Writing Blood

- **Blood is pinned to 0.0.30** and changes quickly. Do not write it from memory. The full skill that
  belongs to this version is in `~/.blood/toolchains/v0.0.30/share/skill/` (`SKILL.md`, `references/traps.md`,
  `references/language.md`). `blood guide list` names the short guides: `ui`, `ownership`, `effects`, `testing`, `perf`, `traps`, `style`.
- **Look before writing a helper:** `blood map --sig 'std.*WORD*'` and `blood pkg search WORD`. Often Blood has it already.
- **Run Blood through `just`**, or export `BLOOD_CC=$PWD/tools/cc.sh` first.
- **While working:** `blood test lib/index -k "part of a name"` runs only that. `--trace TEST` shows how one failed, `dbg(x)` prints a value.
- **Text from people and files** can hold any language. `s[a..b]` stops the program when it cuts a character in two,
  so never step over a first letter by one byte. Try such code with `ü`, `ș`, `ক` and an emoji.
- **Disk errors:** `.Denied` and `.NotPermitted` are two kinds. Handle both.
- **No hidden copies** in code that runs per frame or per letter: `get_view`, `v[i]` and `x[a..b]` borrow, `Vec.get`, `Map.get` and
  `Vec.slice` copy. Measure with `just bench` or `blood profile`; do not guess.
- **Tests:** `test "name" (seed: u64)` runs with 8 seeds, `provide { std.sys.MemFs }` gives a disk in memory. `--seeds 0:500` looks for rare cases.
  Where all small cases can be tried, try them all: `dates_tests`, `neat_all_tests` (`lib/note`), `json_bits_tests` (`lib/draw`), `rival_tests` (`lib/save`).
- **Drawing:** a canvas holds 256 strokes and 128 triangles, and drops the rest. Springs and curves are in `motion`, no longer in `ui.motion`.
- **Blood traps met here:** `v.on_input` belongs after the node it is for, and its `e.x`, `e.y` start at that node's
  corner. A text box with room for two lines draws from the top left, so use `mark_at` or `mark_to` for one line.
  What is painted after a child node does not show, so paint first and add clickable nodes last.
- **For every computer:** releases are built with `BLOOD_CPU=generic`, where Blood's own text search is three times slower. `lib/index/seek.blood` and `note.reaches_far`
  use `std.simd.u8x16`, which is quick there too. Time such code with `BLOOD_CPU=generic blood build bloodsidian.main --release`.
- **A new version of Blood:** change `tag` and `commit` in `tools/vendor.sh` and `toolchain` in `workspace.blood`, read `UPGRADE.md` in the
  toolchain's `share/migrations/`, run `just vendor` for every package, then `blood rewrite --to NEW --from OLD --in app` (also `lib` and `mcp`).
  Compare pictures and `just bench` with the old build: 0.0.28 drew flowchart arrows differently, and in 0.0.29 every emoji was empty
  (`app/system_fonts.blood` keeps Blood from fonts of the kind COLRv1). Only a test or a picture showed it.
