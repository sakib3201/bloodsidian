# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

(Recorded as `web` because the schema has no desktop value. The product is a native Linux desktop window drawn by Blood's `ui` library: no HTML, CSS or browser. Web-only advice does not apply.)

## Stack

Blood 0.0.30 with its native GPU `ui` library, on Fedora with KDE Wayland. No web view.

## Users

Made first for one person, and from now on for others too: a software developer who keeps an Obsidian vault of plain Markdown notes, many of them long reports and plans written by coding agents. Two situations matter most: reading long notes in the evening in a dim room, and glancing at a note while coding, with the app beside an editor and terminal.

Linux comes first. macOS and Windows are targets after it, so nothing new should make them harder than needed.

## Product Purpose

A light, native note app that opens an existing Obsidian vault as it is. It replaces basic Obsidian for daily reading and later writing, and adds what a developer wants in notes: explained code diffs, live code references, runnable and interactive blocks, and tools for the user's own command-line agents. Success is choosing it over Obsidian every day.

## Positioning

Notes that can explain code: a change can be read, commented, stepped through and kept true to the repository, inside a plain Markdown file that any other tool can still open.

## Operating Context

- The vault has about 180 notes, with tables, callouts, wikilinks, frontmatter and more than 100 Mermaid diagrams.
- Agents, git and Obsidian change the same files while the app is open.
- Agents are used from the user's own terminal (Claude Code, OpenCode), not from a chat inside the app.
- Seen both full screen at 1920×1080 and at about half that width.

## Capabilities and Constraints

- Today the app opens only a test window. Features arrive in slices; the plan is in the vault.
- Text runs the full width of its pane. The user chose this knowingly, and it must still be comfortable for long reading.
- Dark comes first. A light version may follow.
- The `ui` library on Linux has no horizontal scrolling, right-click, input method on Wayland, blur or screen reader support.
- Notes stay plain Markdown and remain readable in Obsidian.
- The app's own words are English at first. Notes, names and searches may be in any language.
- Each note reopens at the last reading position, and the app reopens where the user left off.

## Brand Commitments

- The name Bloodsidian.
- Quality bar named by the user: Obsidian and Linear. They are a bar for craft, not a look to copy.

## Evidence on Hand

Real notes are private: do not copy their content into this repository.

## Product Principles

1. The note comes first; the app must not feel generic, but it never competes with the text.
2. Long reading must not tire the eyes.
3. Motion never makes the user wait, and long animation plays only on request.
4. A note is never damaged, reformatted or changed without the user knowing.
5. Code runs only when the user clicks.
