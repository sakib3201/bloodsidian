#!/usr/bin/env bash
# Writes a long note of mixed blocks, always the same for the same count.
#   tools/make-big-note.sh FILE [BLOCKS]
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: make-big-note.sh FILE [BLOCKS]" >&2; exit 2; }
awk -v n="${2:-2000}" '
function words(count,   s, i) {
    s = ""
    for (i = 0; i < count; i++) {
        seed = (seed * 1103515245 + 12345) % 2147483648
        s = s (i ? " " : "") w[int(seed / 65536) % nw + 1]
    }
    return s
}
BEGIN {
    seed = 7
    nw = split("the kiln holds heat for a long time and every shelf needs room so plan **firing** order first then `cone` *six* glazes with [[Notes]] beside water garden beans boat hull varnish slowly", w, " ")
    for (b = 0; b < n; b++) {
        k = b % 10
        if (k == 0) print "## Section " b / 10 + 1 ": " words(3)
        else if (k == 3) { for (i = 0; i < 4; i++) print "- " words(6 + i * 5) }
        else if (k == 5) print "```go\nfunc step" b "(x int) int {\n\treturn x + " b "\n}\n```"
        else if (k == 7) print "| Step | Heat | Note |\n|---|---:|---|\n| 1 | " b " | " words(5) " |\n| 2 | " b + 40 " | " words(9) " |"
        else if (k == 8) print "> " words(18)
        else print words(20 + (b * 7) % 90) "."
        print ""
    }
}' > "$1"
