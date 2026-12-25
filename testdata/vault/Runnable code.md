# Runnable code

These run only after a click, and after a question the first time.

```sh
echo "Beds in the plan:"
for bed in beans peas squash; do echo "- $bed"; done
```

```python
for day in range(3):
    print("day", day + 1, "-", 4.5 * (day + 1), "litres")
```

```js
console.log([4, 6, 2].reduce((a, b) => a + b, 0), "square metres");
```

This one goes on until it is stopped:

```sh
while true; do date +%T; sleep 1; done
```

This one ends with an error:

```sh
echo "no such bed" >&2
exit 3
```

This one is only shown:

```go
fmt.Println("not run")
```
