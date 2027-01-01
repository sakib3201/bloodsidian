---
paths:
  - "lib/{bridge,script,runner,repo,diff_note,coderef}/**"
  - "mcp/**"
  - "app/{agent,git}.blood"
  - "app/blocks/{script,run,diff}.blood"
---

# Agents, scripts, git and running code

- **Script blocks:** `lib/script` alone runs scripts, with Psychoscript, under limits, on a thread of its own. The prelude is
  one line, so that line numbers hold. Moving a control never changes the file; "Save as default" writes `//=` lines.
- **Agents:** a request goes from `mcp/` over the socket in `lib/bridge` to `app/agent.blood`, which answers between frames.
  A change names the version it was made for, is one undo step, and gets a mark. Agents can never run code blocks.
- **What agents may do** is in `State.prefs.agents` and the file `agents.json` in the app's state, never in the look, which agents may change. A new way to reach notes that are
  not open asks `s.prefs.agents` first and refuses with `State.not_allowed`.
- **Code in notes:** `docs/diff-block.md` has the formats. `lib/diff_note` reads patches and gives lines stable names for S8;
  `lib/coderef` finds live code; both are drawn by `app/blocks/diff.blood`. `lib/repo` alone starts `git`. It pushes only when the user clicks Push, never by force, and a merge that fails is taken back.
- **Running code:** only `lib/runner` starts it, only through `State.want_run` after a click, and it asks once per note and
  again for every new text. `tools/write-places.sh` fails if `lib/bridge`, `lib/script`, `mcp/` or `app/agent.blood` can reach it.
- Run `just try-agent` after changing `lib/bridge`, `mcp/` or `app/agent.blood`.
