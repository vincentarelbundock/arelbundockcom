#import "/.calepin/calepin.typ" as calepin

= Summarize

== Single columns

Create a new data frame with a single row and a single column, summarizing the information of one column. Named or unnamed results.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, sum(V1)]
DT[, .(sumV1 = sum(V1))]
```
  ]

  #calepin.elements.tab("base")[
```r
sum(DF$V1)
data.frame(sumV1 = sum(DF$V1))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> pull(V1) |> sum()
TB |> summarise(sumV1 = sum(V1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col("V1").sum())
PL.select(sumV1=pl.col("V1").sum())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD["V1"].sum()
pd.DataFrame({"sumV1": [PD["V1"].sum()]})
```
  ]
]

Create a new data frame with a single row and two columns, summarizing the information of two manually specified columns.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .(sumV1 = sum(V1), sdV3 = sd(V3))]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(sumV1 = sum(DF$V1), sdV3 = sd(DF$V3))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> summarise(sumV1 = sum(V1), sdV3 = sd(V3))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(sumV1=pl.col("V1").sum(), sdV3=pl.col("V3").std())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.agg(sumV1=("V1", "sum"), sdV3=("V3", "std"))
```
  ]
]

== Multiple columns

Apply a function to each column.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, head, 1)]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(lapply(DF, head, 1))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> summarize(across(everything(), \(x) head(x, 1)))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.head(1)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.head(1)
```
  ]
]

Apply a function to each column that matches a specific type.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, lapply(.SD, mean), .SDcols = is.numeric]
```
  ]

  #calepin.elements.tab("base")[
```r
data.frame(lapply(DF[sapply(DF, is.numeric)], mean))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> summarize(across(where(is.numeric), mean))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col(pl.NUMERIC_DTYPES).mean())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.select_dtypes("number").mean().to_frame().T
```
  ]
]

== By group

Count the number of observation by group.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .N, by = V4]
```
  ]

  #calepin.elements.tab("base")[
```r
as.data.frame(table(DF$V4))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  tally()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").len()
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4", as_index=False).size()
```
  ]
]

Multiple named summaries

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .(nobs = .N, meanV1 = mean(V1)), by = V4]
```
  ]

  #calepin.elements.tab("base")[
```r
do.call(rbind, by(DF, ~V4, \(x) {
  data.frame(nobs = nrow(x), meanV1 = mean(x$V1))
  }
))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarize(nobs = n(), meanV1 = mean(V1)) |>
  ungroup()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(nobs=pl.len(), meanV1=pl.col("V1").mean())
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4", as_index=False).agg(nobs=("V1", "size"), meanV1=("V1", "mean"))
```
  ]
]

Apply a function to the full data frame in each group. Here, we return the first row in each group using the `head()` function.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, head(.SD, 1), by = V4]
```
  ]

  #calepin.elements.tab("base")[
```r
do.call(rbind, by(DF, DF$V4, \(x) head(x, 1)))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarize(across(everything(), head, 1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4", maintain_order=True).first()
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4", as_index=False).first()
```
  ]
]

Get the row number of first (and last) observation by group. In `data.table`, we use the `.I` operator, which reports the row number.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .I[1], by = V4]
DT[, range(.I), by = V4]
```
  ]

  #calepin.elements.tab("base")[
```r
do.call(rbind, by(DF, ~V4, \(x) x[1,]))
do.call(rbind, by(DF, ~V4, \(x) x[c(1, nrow(x)),]))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarize(cur_group_rows()[1]) |>
  ungroup()
TB |>
  group_by(V4) |>
  reframe(cur_group_rows()[c(1, n())]) |>
  ungroup()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.with_row_index().group_by("V4").agg(
  first_index=pl.col("index").first(),
  last_index=pl.col("index").last(),
)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.reset_index().groupby("V4")["index"].agg(["first", "last"])
```
  ]
]

List-columns are columns where each element is a vector, data frame, or other object.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .(.(V1)),  by = V4]
DT[, .(.(.SD)), by = V4]
```
  ]

  #calepin.elements.tab("base")[
```r
tapply(DF$V1, DF$V4,
  function(x) list(x))
split(DF, DF$V4)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |>
  group_by(V4) |>
  summarise(list(V1))
TB |>
  group_by(V4) |>
  group_nest()
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.group_by("V4").agg(pl.col("V1"))
PL.partition_by("V4", as_dict=True)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.groupby("V4")["V1"].agg(list)
{key: value for key, value in PD.groupby("V4")}
```
  ]
]
