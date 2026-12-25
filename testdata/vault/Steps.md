# Steps

This note is shown step by step with F5. The arrow keys go on and back, Escape ends it.

%% step %%

## First the ground

Loosen it, and take out the roots.

- a fork
- a bucket

%% step %%

## Then the seeds

```mermaid
flowchart LR
    Ground[Loosen the ground] --> Rows[Draw rows]
    Rows --> Seeds[Put in the seeds]
    Seeds --> Water[Water softly]
    Water -->|every second day| Water2[Water again]
    Seeds --> Label[Write a label]
```

%% step %%

## The change in the plan

```diff
path: garden/plan.py
=== Step 1: The first plan
+def rows(bed):
+    return bed.width / 30
=== Step 2: Whole rows only
 def rows(bed):
-    return bed.width / 30
+    return bed.width // 30
#> Half a row cannot be sown.
=== Step 3: Leave a path
 def rows(bed):
-    return bed.width // 30
+    path = 40
+    return (bed.width - path) // 30
```

%% step %%

A drawing that a script made in three steps:

```psycho
shapes({width: 480, height: 120, steps: [
  [{name: "drop", circle: [40, 60, 14], fill: "blue"}, {name: "said", text: "Rain falls", at: [80, 60], size: 18}],
  [{name: "drop", circle: [240, 60, 26], fill: "blue"}, {name: "said", text: "It gathers", at: [290, 60], size: 18}],
  [{name: "barrel", box: [330, 30, 120, 60], corner: 6}, {name: "drop", circle: [390, 60, 10], fill: "green"}, {name: "said", text: "It is kept", at: [80, 60], size: 18}]
]})
```
