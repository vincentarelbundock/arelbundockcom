#import "/.calepin/calepin.typ" as calepin

= Reshape

== Wide to long

Converting data from wide format (where variables are in columns) to long format (where variables become rows).

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
melt(DT,
  id.vars       = "V4",
  variable.name = "Variable",
  value.name    = "Value")
```

  ]

  #calepin.elements.tab("base")[
```r
reshape(DF,
  varying = setdiff(names(DF), "V4"),
  v.names = "value",
  timevar = "variable",
  times = setdiff(names(DF), "V4"),
  direction = "long")
```

  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> tidyr::pivot_longer(
  cols = c("V1", "V2", "V3"),
  names_to = "Variable",
  values_to = "Value")
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.unpivot(index="V4", variable_name="Variable", value_name="Value")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.melt(id_vars="V4", var_name="Variable", value_name="Value")
```
  ]
]

== Long to wide

Converting data from long format back to wide format.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Create example long data
long = CJ(a = 1:2, b = 1:2, c = c("x", "y"))
long[, let(d = rnorm(8))]

dcast(long, a + b ~ c)
```

  ]

  #calepin.elements.tab("base")[
```r
# Create example long data
long = expand.grid(a = 1:2, b = 1:2, c = c("x", "y"))
long$d = rnorm(8)

reshape(long, 
  idvar = c("a", "b"),
  timevar = "c",
  direction = "wide")
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Create example long data
long = tidyr::expand_grid(a = 1:2, b = 1:2, c = c("x", "y"))
long$d = rnorm(8)

tidyr::pivot_wider(long,
  id_cols = c("a", "b"),
  names_from = "c",
  values_from = "d")
```
  ]

  #calepin.elements.tab("polars")[
```python
long = pl.DataFrame({
  "a": [1, 1, 2, 2], "b": [1, 2, 1, 2],
  "c": ["x", "y", "x", "y"], "d": [0.1, 0.2, 0.3, 0.4],
})
long.pivot(on="c", index=["a", "b"], values="d")
```
  ]

  #calepin.elements.tab("pandas")[
```python
long = pd.DataFrame({
  "a": [1, 1, 2, 2], "b": [1, 2, 1, 2],
  "c": ["x", "y", "x", "y"], "d": [0.1, 0.2, 0.3, 0.4],
})
long.pivot(index=["a", "b"], columns="c", values="d")
```
  ]
]

== Split rows

Separating data into groups based on a factor.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
split(DT, by = "V4")
```

  ]

  #calepin.elements.tab("base")[
```r
split(DF, DF$V4)
```

  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> group_split(V4)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.partition_by("V4", as_dict=True)
```
  ]

  #calepin.elements.tab("pandas")[
```python
{key: value for key, value in PD.groupby("V4")}
```
  ]
]

== Split columns

Separating a single column into multiple columns based on a delimiter.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Create example data
tmp = data.table(a = c("A:a", "B:b", "C:c"))

tmp[, c("w", "z") := tstrsplit(a, split = ":")]
tmp
```

  ]

  #calepin.elements.tab("base")[
```r
# Create example data
tmp = data.frame(a = c("A:a", "B:b", "C:c"))

tmp$w = sapply(strsplit(as.character(tmp$a), ":"), `[`, 1)
tmp$z = sapply(strsplit(as.character(tmp$a), ":"), `[`, 2)
tmp
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Create example data
tmp = tibble(a = c("A:a", "B:b", "C:c"))

tmp = tidyr::separate(tmp, a, c("w", "z"), remove = FALSE)
tmp
```
  ]

  #calepin.elements.tab("polars")[
```python
tmp = pl.DataFrame({"a": ["A:a", "B:b", "C:c"]})
tmp.with_columns(pl.col("a").str.split_exact(":", 1).struct.rename_fields(["w", "z"])).unnest("a")
```
  ]

  #calepin.elements.tab("pandas")[
```python
tmp = pd.DataFrame({"a": ["A:a", "B:b", "C:c"]})
tmp[["w", "z"]] = tmp["a"].str.split(":", expand=True)
```
  ]
]

== Bind rows

Combining multiple datasets by rows. To begin, we create example data.

```r
x = data.table(1:3)
y = data.table(4:6)
z = data.table(7:9, 0L)
```

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Simple row bind
rbind(x, y)

# Simple row bind
rbindlist(list(x, y, x))

# Row bind with different columns
rbind(x, z, fill = TRUE)

# Bind list of data.tables with ID column
rbindlist(list(x, y), idcol = TRUE)
```

  ]

  #calepin.elements.tab("base")[
```r
# Simple row bind
rbind(x, y)

# Simple row bind
do.call(rbind, list(x, y, x))

# Bind with ID column
rbind(
  cbind(x, id = 1),
  cbind(y, id = 2)
)
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Simple row bind
bind_rows(x, y)

# Simple row bind
bind_rows(list(x, y, x))

# Row bind with different columns
bind_rows(x, z)

# Bind list with ID column
bind_rows(list(x, y), .id = "id")
```
  ]

  #calepin.elements.tab("polars")[
```python
x = pl.DataFrame({"value": [1, 2, 3]})
y = pl.DataFrame({"value": [4, 5, 6]})
z = pl.DataFrame({"value": [7, 8, 9], "other": [0, 0, 0]})
pl.concat([x, y])
pl.concat([x, z], how="diagonal")
```
  ]

  #calepin.elements.tab("pandas")[
```python
x = pd.DataFrame({"value": [1, 2, 3]})
y = pd.DataFrame({"value": [4, 5, 6]})
z = pd.DataFrame({"value": [7, 8, 9], "other": [0, 0, 0]})
pd.concat([x, y], ignore_index=True)
pd.concat([x, z], ignore_index=True)
```
  ]
]

=== Bind columns

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Column bind
base::cbind(x, y)
```

  ]

  #calepin.elements.tab("base")[
```r
# Column bind
cbind(x, y)
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Column bind
bind_cols(x, y)
```
  ]

  #calepin.elements.tab("polars")[
```python
x = pl.DataFrame({"x": [1, 2, 3]})
y = pl.DataFrame({"y": [4, 5, 6]})
pl.concat([x, y], how="horizontal")
```
  ]

  #calepin.elements.tab("pandas")[
```python
x = pd.DataFrame({"x": [1, 2, 3]})
y = pd.DataFrame({"y": [4, 5, 6]})
pd.concat([x, y], axis="columns")
```
  ]
]
