# Code changes

One column, with a comment, changed words and a long part that did not change.

```diff
commit: 4f2a9c1
path: garden/watering.py
@@ -4,24 +4,26 @@ def litres(area, days)
 row_0 = beds[0]
 row_1 = beds[1]
 row_2 = beds[2]
 row_3 = beds[3]
 row_4 = beds[4]
 row_5 = beds[5]
 row_6 = beds[6]
 row_7 = beds[7]
 row_8 = beds[8]
 row_9 = beds[9]
 row_10 = beds[10]
 row_11 = beds[11]
 row_12 = beds[12]
 row_13 = beds[13]
 row_14 = beds[14]
 row_15 = beds[15]
 def litres(area, days_without_rain):
-    if days_without_rain < 3:
+    if days_without_rain < DRY_DAYS:
#> The number has a name now, so that the plan and the reminder use the same one.
         return 0
-    return area * 4
+    amount = area * 4.5
+    return amount * 0.7 if mulch else amount
#> Mulch keeps a third of the water in the ground.
```

Side by side, from the header:

```diff
path: garden/plan.js
view: sides
@@ -1,4 +1,4 @@
 export function plan(beds) {
-  return beds.map(b => b.name + ": " + b.litres);
+  return beds.map(b => `${b.name}: ${b.litres.toFixed(1)} l`);
 }
```

In three steps:

```diff
path: garden/pump.py
=== Step 1: Start with one pump
+def water(bed):
+    pump.on()
+    sleep(bed.minutes)
+    pump.off()
=== Step 2: Never leave it running
 def water(bed):
     pump.on()
-    sleep(bed.minutes)
-    pump.off()
+    try:
+        sleep(bed.minutes)
+    finally:
+        pump.off()
#> An error while waiting left the pump on all night.
=== Step 3: Not when it rains
 def water(bed):
+    if rain.today() > 4:
+        return
     pump.on()
     try:
         sleep(bed.minutes)
     finally:
         pump.off()
```

Two files, one of them new:

```diff
--- a/garden/beds.json
+++ b/garden/beds.json
@@ -1,3 +1,3 @@
 {
-  "beans": 4
+  "beans": 6
 }
--- /dev/null
+++ b/garden/rain.sh
@@ -0,0 +1,2 @@
+#!/bin/sh
+cat rain.log | tail -1
```

- In a list it works too:

  ```diff
  -old
  +new
  ```

An empty one:

```diff
```
