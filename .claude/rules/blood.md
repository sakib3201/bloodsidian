---
paths:
  - "**/*.blood"
---

# Writing Blood

- **Blood is pinned to 0.0.22** and changes quickly. Use `blood guide`, `blood guide ui` and `blood map --sig`
  rather than memory.
- **Blood traps met here:** `v.on_input` belongs after the node it is for, and its `e.x`, `e.y` start at that node's
  corner. A text box with room for two lines draws from the top left, so use `mark_at` or `mark_to` for one line.
  What is painted after a child node does not show, so paint first and add clickable nodes last.
