---
name: verify
description: Check a change to Bloodsidian before calling it done. Says which checks belong to which files and how to look at the app without a window.
---

# Check a change

1. Always: `just check` and `just test`.
2. For the files that changed (`git diff --stat develop`), also run what the list below names for them.
3. For anything visible: draw it with `just shot` at 1200x800 and at 390x780, and look at the pictures.
4. After a new version of Blood or a change to `pkg/`: everything below, `web/build.sh`, and pictures and `just bench` next to the old build.
5. Say what ran and what came out. If something was not run, say so.

## What each command is for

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
  (`new`, `rename`, `delete`, `names`, `conflict`, `selection`, `versions`, `deleted`). `--check --edit` times typing and saves nothing.
- `just shot out.png "Home.md" --find beans` draws the search; `--show split|props|property|found` the rest of slice 4;
  `--show git|commits|run|output` the git panel and running code (nothing really runs); `--show palette|tags|links|peek` the box for commands and tags, the backlinks, and the note behind the first link.
- `just torture [SECONDS]` lets the app and a script change the same notes, and fails if one word is lost.
- `just light-graphics` builds a graphics library that uses less memory; `just setup` undoes it.
- `just vendor NAME` copies a Blood package into `pkg/` (`psychoscript` comes from its own repository); `just vendor --verify` checks that none was changed.
- `just package` builds what people install and tries it in a pretend home folder (2 to 3 minutes). Run it after changing `packaging/`,
  `tools/package.sh`, the font folder or the version.
- `just try-typing` types Japanese and Korean through a pretended input method in a KWin without a screen. Run it after changing
  the window loop, `State.composing` or `tools/wayland/`.
- `just try-agent` lets a pretended agent work in the off-screen app through `bin/bloodsidian-mcp`. Run it after
  changing `lib/bridge`, `mcp/` or `app/agent.blood`.
