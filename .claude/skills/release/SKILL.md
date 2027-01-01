---
name: release
description: Bring develop to main and push it. Only when Sakib asks for a release.
disable-model-invocation: true
---

# Release

Sakib must have asked for this release. The question "may I?" names what goes out.

1. `git switch develop`, `git status` is clean, `git fetch`, and `develop` is not behind `origin/develop` or `origin/main`.
2. Run the skill `verify`, and `just try-loop`, `just torture` and `just open-all`.
3. Show Sakib `git log --oneline --no-merges main..develop` in plain words, unless they already know what is in it.
4. `git switch main && git merge --no-ff develop -m "release: WHAT IS NEW"`.
5. `git push origin main`, then `git push origin develop`. Never force. If it is refused, fetch and look why.
6. If `web/` or anything the demo shows changed, tell Sakib that the demo in `../bloodsidian-web` needs `demo/build.sh`.
7. `git switch develop`.

For files people install, the steps are in `docs/developing.md`, "Releases": `just release` before step 4, and after step 5 Sakib runs `just release-draft` and
publishes on GitHub. An agent runs `just release-draft` only when Sakib asked for exactly that, and never publishes.
