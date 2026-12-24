# Scroll test (S0.5)

Asks one question: can Blood scroll a 2,000-block note smoothly? Throwaway code, not part of the app.

- `just scroll-measure` scrolls by script, without a window, and prints frame times.
- `just scroll-test` opens a window. Wheel, arrows, Page Up/Down, Home and End scroll; Escape closes it.

Result on 2026-12-25, 1920x1080, Intel UHD 620, 3,000 rows:

| Measure | Half of frames | 99% of frames | Worst |
|---|---:|---:|---:|
| Building a frame (goal: 99% under 8 ms) | 3.1 ms | 4.1 ms | 5.8 ms |
| All processor time per frame, every thread | 5.5 ms | 7.2 ms | 9.5 ms |

Memory: 82 MB. First picture after 142 ms.

Found on the way:

- One 3,000-word paragraph takes up to 12 ms per frame (99%), over the goal. Split or cache long paragraphs.
- Off screen, Blood waits for the graphics card on every frame (about 8 ms here). A window does not.
- Inter is not installed on this computer, so this ran with the system font. The app must bring its own fonts.
- Not tested: several styles in one paragraph. Inline marks are shown as plain text here.
- `md` splits only a table's header row into cells; body rows need our own splitter.
