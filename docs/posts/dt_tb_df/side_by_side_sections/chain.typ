#import "/.calepin/calepin.typ" as calepin

= Chain (pipe)

Expression chaining allows you to perform multiple operations in sequence without creating intermediate objects.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Chain operations using [][]
DT[, by = V4, .(V1sum = sum(V1))][
  V1sum > 4]

# Sort results in descending order
DT[, by = V4, .(V1sum = sum(V1))][
  order(-V1sum)]
```

  ]

  #calepin.elements.tab("base")[
```r
# Chain using intermediate assignment
subset(aggregate(V1 ~ V4,
  data = DF,
  FUN = sum), V1 > 4)

# Sort results
# TODO
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Chain using pipe operator
TB |>
  group_by(V4) |>
  summarise(V1sum = sum(V1)) |>
  filter(V1sum > 4)

# Sort results
TB |>
  group_by(V4) |>
  summarise(V1sum = sum(V1)) |>
  arrange(desc(V1sum))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(V1sum=pl.col("V1").sum()).filter(pl.col("V1sum") > 4).sort("V1sum", descending=True)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4", as_index=False).agg(V1sum=("V1", "sum")).query("V1sum > 4").sort_values("V1sum", ascending=False)
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```
