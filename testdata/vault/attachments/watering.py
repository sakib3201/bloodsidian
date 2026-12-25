"""How much water a bed needs. An invented example."""

DRY_DAYS = 3


def litres(area, days_without_rain, mulch=False):
    if days_without_rain < DRY_DAYS:
        return 0
    amount = area * 4.5
    return amount * 0.7 if mulch else amount


def plan(beds, days):
    return {name: litres(area, days) for name, area in beds.items()}
