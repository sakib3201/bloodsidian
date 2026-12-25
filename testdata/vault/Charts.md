# Charts

A `chart` block shows the table just above it.

| Month | Beans | Peas | Rain in mm |
|---|--:|--:|--:|
| April | 2 | 1 | 40 |
| May | 12 | 9 | 62 |
| June | 35 | 28 | 85 |
| July | 80 | 41 | 110 |
| August | 95 | - | 71 |
| September | 60 | 12 | 30 |

```chart
type: line
x: Month
y: Beans, Peas
title: Harvest in kilograms
```

| Bed | Balance |
|---|--:|
| South | $1,240 |
| North | -$310 |
| By the shed | $560 |

```chart
type: bar
title: What each bed earned
```

| Bed | Plants |
|---|--:|
| South | 14 |
| North | 9 |
| East | 22 |

```chart
type: area
```

| Bed | Plants |
|---|--:|
| South | 14 |

```chart
type: bar
y: Flowers
```
