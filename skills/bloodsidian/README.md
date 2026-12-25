# Agents in Bloodsidian

Agents run in your own terminal. They reach the open app through `bin/bloodsidian-mcp`, a small program that `just build`
makes. The app must be open, and with `--edit` when the agent should change notes (until then, only on a copy: `just try-edit`).

Replace `/path/to/bloodsidian` below with the folder of this repository.

## Claude Code

    claude mcp add bloodsidian -- /path/to/bloodsidian/bin/bloodsidian-mcp
    mkdir -p ~/.claude/skills && ln -s /path/to/bloodsidian/skills/bloodsidian ~/.claude/skills/bloodsidian

## OpenCode

    opencode mcp add --global bloodsidian -- /path/to/bloodsidian/bin/bloodsidian-mcp
    mkdir -p ~/.config/opencode/skills && ln -s /path/to/bloodsidian/skills/bloodsidian ~/.config/opencode/skills/bloodsidian

## Try it

Open a note, select a list of numbers, and say in the terminal: "Turn what I selected into a chart with a slider."
A thin blue line marks what an agent wrote, until you change that part. Ctrl+Z takes it back.

## What agents cannot do

Run code blocks, delete or rename notes, change a note that is not open, or read anything outside the vault. Their scripts
run without files and network, for one second at most. Only programs of your own user can open the socket,
`$XDG_RUNTIME_DIR/bloodsidian.sock`.
