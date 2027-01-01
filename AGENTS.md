# Bloodsidian: notes for agents

A light note app for Linux in Blood. Notes are plain Markdown files that belong to the user, so losing a word is the worst bug.

## Always

- **Never write to a real vault**, and never copy text from one. `--edit` is only for a copy: `just try-edit`. Also not with `--check`.
- **Never edit `pkg/`.** It is an unmodified copy of Blood's packages (`just vendor`).
- **Do not open windows or capture the screen.** `just shot` draws without a window.
- **Work only on what Sakib has approved**, in small steps, and stop for review at the end of each slice.
- **Never weaken, skip or delete a check** to make it pass.
- **Never credit an agent** in a commit or pull request: no co-author lines, no "generated with" text, no session links.

## Branches

- **`develop` is where work comes together.** Start each piece of work on a branch of its own from `develop` (`fix/…`, `feature/…`,
  `slice/…`), and merge it back into `develop` with `--no-ff` once its checks pass and Sakib has approved the work.
- **`main` is what is released.** It changes only when Sakib asks for a release (skill `release`), or for an urgent fix they
  want there at once; that fix is then merged into `develop` too.
- Sakib may push to `main` at any time. Agents push only when Sakib asks. Never force a push. Delete a branch once it is merged.
- Where the playbook in the vault says "merge to `main`", read `develop`.

## Commands

`just setup`, `just run`, `just test`, `just check`; `just --list` shows all. Plain `blood build` fails without the `BLOOD_CC` that the
justfile sets. Which check belongs to which change: skill `verify` (`.claude/skills/verify/SKILL.md`). Use it before you say something is done.

## Layout

`lib/` holds small packages without a window (`theme`, `agenda`, `note`, `vault`, `rich`, `draw`, `index`,
`state`, `save`, `script`, `bridge`, `bus`, `diff_note`, `coderef`, `repo`, `runner`,
`motion_steps`, `query`, `spell`, `words`, `web_page`, `from_html`, `bring`); `app/` holds the window; `mcp/` is the program agents start.
Colours and sizes come from `lib/theme` only.

## Read only what the work needs

The rules for each part are in `.claude/rules/`. Claude Code loads one by itself when you open a file it is for. **With any other tool,
read it before you change such a file.**

| You change | Read |
|---|---|
| any `.blood` file | `blood.md` |
| `app/`, `lib/theme`, `lib/state` | `window.md` |
| drafts, saving, renaming, links, `lib/vault`, `lib/index` | `writing.md` |
| `lib/draw`, `lib/rich`, `app/blocks`, movement, the graph | `drawing.md` |
| `mcp/`, `lib/bridge`, scripts, git, running code, code in notes | `agents-and-code.md` |
| `web/`, `app/main.blood` | `browser.md` |
| `testdata/`, `docs/demo-vault/` | `notes-for-tests.md` |

Only when the work calls for it:

- **A new slice or feature:** `../sakibs_obsidian/topics/Bloodsidian/planning/`: `Bloodsidian agent playbook.md`, `Bloodsidian architecture.md`
  and the current card in `milestones/`.
- **What was decided:** `../sakibs_obsidian/topics/Bloodsidian/Bloodsidian questions and decisions.md`. It wins over the cards.
- **Design:** `PRODUCT.md`, and `Bloodsidian look.md` in the planning folder for exact values.
- **Setup, flags, layout in full:** `docs/developing.md`. **Code changes in notes:** `docs/diff-block.md`.

## Guardrails

These stop mistakes; they are not permission. If one stops you, find out why, and never go around it without Sakib.

- **Git hooks** in `.githooks/`, for every tool and person: no commit straight on `main`, no changes to `pkg/`,
  no keys or tokens, no credit to agents, no forced push, and a quick check before a push. `just setup` turns them on.
  `ALLOW_MAIN=1` and `ALLOW_GENERATED=1` are for Sakib, or for you after they said yes to exactly that.
- **Claude Code** (`.claude/`): `settings.json` refuses edits to files that are copied or generated, `hooks/guard.sh` looks at commands.
- Stop and ask when the same check fails after three different fixes, when a dependency or tool must be installed or upgraded, or
  when a decision is missing.
