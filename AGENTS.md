# Bloodsidian: notes for agents

- **Plan, rules and tasks** are in the Obsidian vault next door, in `../sakibs_obsidian/topics/Bloodsidian/planning/`.
  Before any work, read `Bloodsidian agent playbook.md`, `Bloodsidian architecture.md` and the current card in
  `milestones/`. Work only on slices Sakib has approved, and stop at each slice gate.
- **Decisions:** `../sakibs_obsidian/topics/Bloodsidian/Bloodsidian questions and decisions.md`. They win over the cards.
- **Product facts for design work:** `PRODUCT.md`. The chosen look, with exact values, is `Bloodsidian look.md` in the same
  planning folder.
- **Commands:** `just setup`, `just run`, `just test`, `just check`. Plain `blood build` fails without the
  `BLOOD_CC` that the justfile sets.
  - `just shot out.png [--size 1200x800]` draws the app to a picture without a window. Look at the picture after
    every visible change. Do not open windows or capture the screen.
  - `just scroll-measure` prints frame times for a long note. Run it after changing how rows are drawn.
  - `just vendor NAME` copies a Blood package into `pkg/`; `just vendor --verify` checks that none was changed.
- **Test notes:** `testdata/vault/`, described in `testdata/README.md`. Never copy text from a real vault.
- **Blood is pinned to 0.0.22** and changes quickly. Use `blood guide`, `blood guide ui` and `blood map --sig`
  rather than memory.
- **Never edit `pkg/`.** It is an unmodified copy of Blood's packages.
- **Read-only until slice 3:** before then, the app must contain no code that writes to the vault.
- **Never credit an agent** in a commit or pull request: no co-author lines, no "generated with" text, no session links.
