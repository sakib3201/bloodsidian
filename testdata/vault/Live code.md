# Live code

The same as in the file:

```ref
file: attachments/watering.py
lines: 6-10

def litres(area, days_without_rain, mulch=False):
    if days_without_rain < DRY_DAYS:
        return 0
    amount = area * 4.5
    return amount * 0.7 if mulch else amount
```

Changed since it was written down:

```ref
file: attachments/watering.py
lines: 6-9

def litres(area, days_without_rain):
    if days_without_rain < 3:
        return 0
    return area * 4
```

Moved to another place:

```ref
file: attachments/watering.py
lines: 2-3

def plan(beds, days):
    return {name: litres(area, days) for name, area in beds.items()}
```

Only pointed at, without a copy:

```ref
file: attachments/watering.py
lines: 3
```

A file that is not there, and one outside the vault:

```ref
file: attachments/nothing.py
lines: 1-2
```

```ref
file: ../../../../etc/hostname
lines: 1
```
