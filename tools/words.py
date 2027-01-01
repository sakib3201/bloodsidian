#!/usr/bin/env python3
"""Checks that every text of the app can be translated: each `tr(…, "text")` has its line in every table of lib/words, no
table has a line that is not used, and the `{}` in both agree. `--list` prints what the app says."""
import glob, re, sys

used = {}
for path in sorted(glob.glob("app/**/*.blood", recursive=True)):
    if path.endswith("_tests.blood"):
        continue
    for number, line in enumerate(open(path, encoding="utf-8"), 1):
        for call in re.finditer(r'\btr\(', line):
            # All texts inside this call, up to its parts: `tr(look, if a { "x" } else { "y" }, [parts])`.
            rest = line[call.end():]
            head = re.match(r'(?:[\w.]+), (?:"((?:[^"\\]|\\.)*)"|(if .*?|match .*?)(?:, \[|\)$|\)))', rest)
            if not head:
                continue
            for text in [head[1]] if head[1] is not None else re.findall(r'"((?:[^"\\]|\\.)*)"', head[2]):
                used.setdefault(text, f"{path}:{number}")
        for call in re.finditer(r'\bs\.cmd\("((?:[^"\\]|\\.)*)"', line):
            used.setdefault(call[1], f"{path}:{number}")
# Texts that are looked up through a value, not written in the call.
for text in ["{} note", "{} notes", "{} link", "{} links", "{} match", "{} matches", "{} place", "{} places", "There is already a folder with this name.",
             "A folder cannot go into itself.",
             "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
             "Due today", "Due tomorrow", "Due in a week", "Due in a month", "Repeat every day", "Repeat every week", "Repeat every month", "Repeat every year",
             "Type a whole path, such as ~/Downloads/Note.html.", "Type the words to look for.", "A tag has no spaces, and not only digits.", "You", "An agent", "The file",
             "By name, from A to Z", "By name, from Z to A", "Changed last comes first", "Changed last comes at the end",
             "{} change", "{} changes", "Sort by this column, A to Z", "Sort by this column, Z to A", "Add a column on the right", "Add a column on the left", "Move the column to the right",
             "Move the column to the left", "Add a row below", "Add a row above", "Move the row up", "Move the row down", "Take out this column", "Take out this row",
             "Folder", "Book", "Star", "Heart", "House", "Work", "Calendar page", "Music", "Camera", "Code", "Flag", "Person", "Leaf", "Light bulb", "Pencil", "Tick",
             "This is no longer on the canvas.", "This canvas cannot be read.", "This is no longer in the drawing.", "This drawing cannot be read.", "This drawing is too large to be changed here.", "There is no drawing in this note, or it is damaged.", "Type a name.", "This name cannot be used.",
             "this needs the programs of Poppler (poppler-utils), which could not be started", "it took too long", "there is no such page", "it is locked with a password", "the file is damaged or of an unknown kind",
             "Another page is still on its way.", "Other notes are still on their way.", "Type the whole path of the export, such as ~/Downloads/Export.zip.", "Type the address of a page, such as https://example.org/page."]:
    used.setdefault(text, "by value")
# What can go wrong with a page is found away from the window, and translated where it is said.
for why in re.findall(r'\.Err\((?:if .*?)?"[^\n]*', open("app/clipper.blood", encoding="utf-8").read() + open("app/browser.blood", encoding="utf-8").read().split("pub service Web {")[1]):
    for text in re.findall(r'"([A-Z][^"$]{12,})"', why):
        used.setdefault(text, "app/clipper.blood")
for why in re.findall(r'(?:\.Err\(|why: )("[A-Z][^"$]{12,}")', "".join(open(f"{p}", encoding="utf-8").read() for p in ["app/bringing.blood", "lib/bring/pack.blood"])):
    used.setdefault(why[1:-1], "app/bringing.blood")
if "--list" in sys.argv:
    print("\n".join(used))
    sys.exit(0)

bad = []
for path in sorted(glob.glob("lib/words/??.blood")):
    table = dict(re.findall(r'^    \("((?:[^"\\]|\\.)*)", "((?:[^"\\]|\\.)*)"\),?$', open(path, encoding="utf-8").read(), re.M))
    bad += [f"{path}: missing: {t}   ({where})" for t, where in used.items() if t not in table]
    bad += [f"{path}: not used any more: {t}" for t in table if t not in used]
    bad += [f"{path}: other number of {{}}: {t}" for t, said in table.items() if t.count("{}") != said.count("{}")]
print("\n".join(bad) or f"ok: {len(used)} texts have a translation")
sys.exit(1 if bad else 0)
