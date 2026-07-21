#import "/.calepin/calepin.typ" as calepin

= Modify

== Single columns

Create or modify a column.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, let(V5 = V1^2)]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF$V5 = DF$V1^2
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> mutate(V5 = V1^2)
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.with_columns(V5=pl.col("V1") ** 2)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD.assign(V5=PD["V1"] ** 2)
```
  ]
]

Create several new columns, each named explicitly.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, let(
  V5 = sqrt(V1),
  V6 = "X")]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF$V5 = sqrt(DF$V1)
DF$V6 = "X"
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> mutate(
  V5 = sqrt(V1),
  V6 = "X")
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.with_columns(V5=pl.col("V1").sqrt(), V6=pl.lit("X"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD.assign(V5=PD["V1"] ** 0.5, V6="X")
```
  ]
]

== Multiple columns

Take the square of every numeric column.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, names(.SD) := lapply(.SD, \(x) x^2), .SDcols = is.numeric]
DT
```
  ]

  #calepin.elements.tab("base")[
TODO
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> 
  mutate(across(where(is.numeric), \(x) x^2))
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.with_columns(pl.col(pl.NUMERIC_DTYPES) ** 2)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD[PD.select_dtypes("number").columns] **= 2
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== Replace

Replace values in rows that match a condition applied to a column.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[V2 <= 4, let(V2 = 0)]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF$V2 = replace(DF$V2, DF$V2 < 4, 0)
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = DF |> 
  mutate(V2 = base::replace(V2, V2 < 4, 0))
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.with_columns(pl.when(pl.col("V2") <= 4).then(0).otherwise(pl.col("V2")))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD["V2"] = PD["V2"].mask(PD["V2"] <= 4, 0)
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== If, else, case

Fast version of `ifelse()`. Return a vector the same length as the vector tested, with specific value for in case where the condition is `TRUE`, where it is `FALSE`, and where it is `NA`.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
x = c(-3:3, NA)
fifelse(test = x < 0,
  yes  = "neg",
  no   = "pos",
  na   = "NA")
```
  ]

  #calepin.elements.tab("base")[
```r
x = c(-3:3, NA)
result = ifelse(is.na(x),
  "NA",
  ifelse(x < 0, "neg", "pos"))
result
```
  ]

  #calepin.elements.tab("dplyr")[
```r
x = c(-3:3, NA)
if_else(condition = x < 0,
  true      = "neg",
  false     = "pos",
  missing   = "NA")
```
  ]

  #calepin.elements.tab("polars")[
```python
pl.Series("x", range(-3, 4)).replace_strict({-3:"neg", -2:"neg", -1:"neg"}, default="pos")
```
  ]

  #calepin.elements.tab("pandas")[
```python
np.where(pd.Series(range(-3, 4)) < 0, "neg", "pos")
```
  ]
]

Recode several cases at once, based on a vector of conditions.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
x = 1:10
fcase(
  x %% 6 == 0, "fizz buzz",
  x %% 2 == 0, "fizz",
  x %% 3 == 0, "buzz",
  default = as.character(x)
)
```
  ]

  #calepin.elements.tab("base")[
```r
x = 1:10
result = ifelse(x %% 6 == 0, "fizz buzz",
  ifelse(x %% 2 == 0, "fizz",
  ifelse(x %% 3 == 0, "buzz", as.character(x))))
result
```
  ]

  #calepin.elements.tab("dplyr")[
```r
x = 1:10
case_when(
  x %% 6 == 0 ~ "fizz buzz",
  x %% 2 == 0 ~ "fizz",
  x %% 3 == 0 ~ "buzz",
  TRUE ~ as.character(x)
)
```
  ]

  #calepin.elements.tab("polars")[
```python
x = pl.Series(range(1, 11))
pl.when(x % 6 == 0).then(pl.lit("fizz buzz")).when(x % 2 == 0).then(pl.lit("fizz")).otherwise(pl.lit("buzz"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
x = pd.Series(range(1, 11))
np.select([x % 6 == 0, x % 2 == 0, x % 3 == 0], ["fizz buzz", "fizz", "buzz"], default=x.astype(str))
```
  ]
]

== Modify by group

Group summaries of a column in categories.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, by = "V4", .(sumV2 = sum(V2))]
```
  ]

  #calepin.elements.tab("base")[
```r
aggregate(V2 ~ V4, data = DF, FUN = sum)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarise(sumV2 = sum(V2)) |>
  ungroup()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(sumV2=pl.col("V2").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4", as_index=False).agg(sumV2=("V2", "sum"))
```
  ]
]

Group values of a column in groups while applying a function to each category.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[,
  by = tolower(V4),
  .(sumV1 = sum(V1))]
```
  ]

  #calepin.elements.tab("base")[
```r
aggregate(
  V1 ~ tolower(V4),
  data = DF,
  FUN = sum)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(tolower(V4)) |>
  summarise(sumV1 = sum(V1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by(pl.col("V4").str.to_lowercase()).agg(sumV1=pl.col("V1").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby(PD["V4"].str.lower())["V1"].sum()
```
  ]
]

Group values of a column in two categories, TRUE (for rows matching the condition) and FALSE (For rows not matching the condition).

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[,
  keyby = V4 == "A",
  sum(V1)]
```
  ]

  #calepin.elements.tab("base")[
```r
aggregate(V1 ~ groupA,
  data = transform(DF, groupA = V4 == "A"),
  FUN = sum)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4 == "A") |>
  summarise(sum(V1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by(pl.col("V4") == "A").agg(pl.col("V1").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby(PD["V4"] == "A")["V1"].sum()
```
  ]
]

Group values of a column in several categories with some of the rows of the initial dataset removed.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[1:5,
  by = V4,
  .(sumV1 = sum(V1))]
```
  ]

  #calepin.elements.tab("base")[
```r
aggregate(V1 ~ V4,
  data = DF[1:5,],
  FUN = sum)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  slice(1:5) |>
  group_by(V4) |>
  summarise(sumV1 = sum(V1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.filter(pl.col("V2") > 2).group_by("V4").agg(pl.col("V1").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.query("V2 > 2").groupby("V4")["V1"].sum()
```
  ]
]

Add a new column with the number of observations per group.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, let(n = .N), by = V1]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF$n <-
  ave(DF$V1,
  DF$V1,
  FUN = length)
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |>
  group_by(V1) |>
  add_tally()
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(n=pl.len().over("V4"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.assign(n=PD.groupby("V4")["V4"].transform("size"))
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== Advanced

Summarise all the columns, typically using an aggregation function.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, max)]
```
  ]

  #calepin.elements.tab("base")[
```r
apply(DF, 2, max)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> summarise(across(everything(), max))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.all().first())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.head(1)
```
  ]
]

Summarise several columns, typically using an aggregation function.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, mean),
  .SDcols = c("V1", "V2")]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(
  mean_V1 = mean(DF$V1),
  mean_V2 = mean(DF$V2))
```
  ]

  #calepin.elements.tab("dplyr")[
TODO
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col("V1", "V2").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD[["V1", "V2"]].sum().to_frame().T
```
  ]
]

Summarise several columns by groups, typically using an aggregation function.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, by = V4,
  lapply(.SD, mean),
  .SDcols = c("V1", "V2")]
DT[, by = V4,
  lapply(.SD, mean),
  .SDcols = patterns("V1|V2|Z0")]
```
  ]

  #calepin.elements.tab("base")[
```r
cols = intersect(c("V1", "V2", "Z0"), names(DF))
aggregate(DF[cols], by = list(DF$V4), FUN = mean, na.rm = TRUE)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarise(across(c(V1, V2), mean)) |>
  ungroup()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(pl.col("V1", "V2").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4")[["V1", "V2"]].sum()
```
  ]
]

Summarise several columns by group using multiple aggregation functions, grouping by one or more variables.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, by = V4,
  c(lapply(.SD, sum),
  lapply(.SD, mean))]
```
  ]

  #calepin.elements.tab("base")[
```r
aggregate(cbind(DF$V1, DF$V2, DF$V3) ~ V4,
  data = DF,
  FUN = function(x) c(sum = sum(x), mean = mean(x)))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarise(across(everything(),
  list(sum = sum, mean = mean)))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(pl.col("V1", "V2").agg_groups())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4")[["V1", "V2"]].agg(["mean", "sum"])
```
  ]
]

Summarise a subset of columns by column type or condition.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, mean), .SDcols = is.numeric]
foo = function(x) {is.numeric(x) && mean(x) > 3}
DT[, lapply(.SD, mean), .SDcols = foo]
```
  ]

  #calepin.elements.tab("base")[
```r
sapply(DF[sapply(DF, is.numeric)],
  mean)
sapply(DF[sapply(DF, \(x) {
   is.numeric(x) && mean(x) > 3
})], mean)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  summarise(across(where(is.numeric),
  mean))
TB |> summarise(across(
  where(~ is.numeric(.x) && mean(.x) > 3), mean))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col(pl.NUMERIC_DTYPES).mean())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.select_dtypes("number").mean()
```
  ]
]

Modify all the columns using the same function.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, rev)]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(lapply(DF, rev))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> mutate(across(everything(), rev))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.all().reverse())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.iloc[::-1].reset_index(drop=True)
```
  ]
]

Apply a transformation to each element of the variables selected.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, sqrt), .SDcols = V1:V2]
```
  ]

  #calepin.elements.tab("base")[

TODO

  ]

  #calepin.elements.tab("dplyr")[

TODO
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.col("V1", "V2") * 2)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.assign(V1=PD["V1"] * 2, V2=PD["V2"] * 2)
```
  ]
]

Apply a transformation for each element of the variables selected.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, names(.SD) := lapply(.SD, sqrt), .SDcols = V1:V3]
DT
```
  ]

  #calepin.elements.tab("base")[
TODO
  ]

  #calepin.elements.tab("dplyr")[
TODO
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.col("V1", "V2").cast(pl.Float64))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.astype({"V1": float, "V2": float})
```
  ]
]

Apply a transformation to each element of the variables selected by condition.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .SD - 1, .SDcols = is.numeric]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(lapply(DF,
  \(x) if (is.numeric(x)) x - 1 else x))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  transmute(across(where(is.numeric),
  ~ '-'(., 1L)))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.col(pl.NUMERIC_DTYPES) * 2)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.select_dtypes("number").mul(2)
```
  ]
]

Apply a transformation to each element of the variables selected by condition.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, names(.SD) := lapply(.SD, as.integer),
  .SDcols = is.numeric]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF[sapply(DF, is.numeric)] <-
  lapply(DF[sapply(DF, is.numeric)],
  as.integer)
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |>
  mutate(across(where(is.numeric),
  as.integer))
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.col(pl.NUMERIC_DTYPES).fill_null(0))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.fillna({c: 0 for c in PD.select_dtypes("number")})
```
  ]
]

Combine multiple functions in a single statement.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, by = V4,
  .(V1[1:2], "X")]
```
  ]

  #calepin.elements.tab("base")[
```r
DF = do.call(rbind,
  by(DF, DF$V4, function(sub) {
  head(data.frame(V1 = sub$V1,
  V2 = "X"), 2)
}))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  slice(1:2) |>
  transmute(V1 = V1,
  V2 = "X")
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_columns(pl.col("V1").sum().alias("sumV1"), pl.col("V2").mean().alias("meanV2"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.assign(sumV1=PD["V1"].sum(), meanV2=PD["V2"].mean())
```
  ]
]


```r
refresh_data()
```

```python
refresh_python()
```
