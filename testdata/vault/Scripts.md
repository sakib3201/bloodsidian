# Scripts

## Compound interest

```psycho
//= "Years": 20
const years = slider("Years", {min: 1, max: 40, value: 10})
const rate = slider("Rate", {min: 0, max: 12, step: 0.5, value: 5, unit: "%"})
const start = number("Start", {value: 1000, min: 0, step: 100})
const names = [], saved = [], plain = []
let money = start
for (let i = 0; i <= years; i++) {
  names.push(i)
  saved.push(Math.round(money))
  plain.push(start)
  money *= 1 + rate / 100
}
text("After", years, "years:", saved[years].toLocaleString())
chart({type: "area", x: names, y: {"With interest": saved, "Without": plain}, xTitle: "Year"})
```

## Every control

```psycho
const size = choice("Size", ["Small", "Medium", "Large"], "Medium")
const round = toggle("Round corners", true)
const clicks = button("Add a row")
const rows = [["Row", "Square"]]
for (let i = 1; i <= clicks + 2; i++) rows.push([i, i * i])
table(rows)
const w = {Small: 60, Medium: 110, Large: 180}[size]
shapes({width: 400, height: 90, shapes: [
  {name: "box", box: [10, 10, w, 60], fill: "blue", color: "blue", corner: round ? 14 : 0},
  {name: "line", line: [w + 20, 40, 300, 40], color: "muted"},
  {name: "dot", circle: [330, 40, 18], color: "orange"},
  {name: "word", text: size, at: [w / 2 - 10, 40], color: "ground"},
]})
```

## Never ends

```psycho
while (true) {}
```

## A mistake

```psycho
text("one")
slider("Years", {min: 5, max: 1})
```

## Inside a list

- An item
  ```psycho
  text("Two and two is", 2 + 2)
  ```
