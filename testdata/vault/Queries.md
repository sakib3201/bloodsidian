# Queries

Bloodsidian answers these blocks from all notes. The file keeps the question.

```dataview
TABLE rating AS "Stars", pages AS "Pages", finished
FROM #shelf
SORT rating DESC
```

```chart
type: bar
x: File
y: Pages
title: How long the books are
```

## A list and tasks

```dataview
LIST mood FROM "Shelf" WHERE mood
```

```dataview
TASK FROM #shelf WHERE !completed
```

## A base from a file

![[Shelf.base#Still open]]

## Tasks of the plugin Tasks

```tasks
not done
path includes Shelf
group by filename
```

## A value within a line

This note has `= length(this.file.outlinks)` links, the best book has `= [[Clay and fire]].rating` stars, and `= this.nothing` is empty. Its author is `= [[Clay and fire]].author`.

## A base as cards

![[Shelf.base#Covers]]

## A base in the note

```base
filters: file.inFolder("Shelf")
views:
  - type: table
    groupBy:
      property: status
      direction: ASC
    order: [file.name, pages]
```

## A question with a mistake

```dataview
TABLE rating
FROM #shelf
WHERE ratng(5)
```
