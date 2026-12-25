---
paths:
  - "web/**"
  - "app/main.blood"
---

# The app in the browser

- **In the browser:** `web/build.sh FOLDER` builds the app as WebAssembly for the demo in `../bloodsidian-web`, which calls it from
  `demo/build.sh`. `web/in_browser.blood` keeps the notes in memory behind `vault.Files` and `save.Notes`, and does between
  frames what threads do on Linux. `State.in_page` leaves out git and running code. When the window loop in `app/main.blood`
  gets a new duty, see whether `web_ready` needs it too, build it, and run `node tools/demo.mjs` in the website.
- After a change here, rebuild the demo in `../bloodsidian-web` with `demo/build.sh`: its `app.wasm` is in git and must come from a committed state of this repository.
