#import "/.calepin/calepin.typ" as calepin

= Select

== Keep

Extract one column as a vector.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# DT[["V3"]]
# DT[, V3]
DT[[3]]
```
  ]

  #calepin.elements.tab("base")[
```r
# DF[["V3"]]
# DF[, 3, drop = TRUE]
DF[[3]]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
# TB[["V3"]]
# TB |> pull(V3)
TB[[3]]
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.get_column("V3")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD["V3"]
```
  ]
]

Extract one column as a data frame.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# DT[, .SD, .SDcols = "V3"]
DT[, "V3"]
```
  ]

  #calepin.elements.tab("base")[
```r
# DF[, "V3", drop = FALSE]
DF[, 3, drop = FALSE]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
# TB |> select(V3)
TB[, "V3"]
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select("V3")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD[["V3"]]
```
  ]
]

Select several columns by column names.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
#| eval: false
DT[, .(V2, V3, V4)]
DT[, V2:V4]
DT[, .SD, .SDcols = V2:V4]
DT[, .SD, .SDcols = c("V2", "V3", "V4")]
cols = c("V2", "V3")
DT[, ..cols]
```
  ]

  #calepin.elements.tab("base")[
```r
#| eval: false
DF[, c("V2", "V3", "V4")]
subset(DF, select = c("V2", "V3", "V4"))
cols = c("V2", "V3")
DF[, cols]
DF[ , names(DF) %in% cols]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
#| eval: false
TB |> select(V2, V3, V4)
TB |> select(V2:V4)
TB |> select(any_of(c("V2", "V3", "V4")))
cols = c("V2", "V3")
DF |> select(!!cols)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select("V2", "V3", "V4")
cols = ["V2", "V3"]
PL.select(cols)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD[["V2", "V3", "V4"]]
cols = ["V2", "V3"]
PD[cols]
```
  ]
]

== Drop

Exclude several columns by column name.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# DT[, .SD, .SDcols = !c("V2", "V3")]
DT[, !c("V2", "V3")]
```
  ]

  #calepin.elements.tab("base")[
```r
DF[ , !(names(DF) %in% c("V2", "V3"))]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> select(-V2, -V3)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.drop("V2", "V3")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.drop(columns=["V2", "V3"])
```
  ]
]

Remove a column from the data set. Using `let()` is efficient because it modifies the data set in place.  This code is not executed because the `V5` column is not present in the data set.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, let(V1 = NULL)]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF = DF[, !names(DF) %in% "V1"]
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> select(-V1)
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.drop("V1")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD.drop(columns="V1")
```
  ]
]

Remove several columns from the data set. Using `:=` is efficient because it modifies the data set in place.  This code is not executed because the `V6` and `V7` columns are not present in the data set.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
cols = c("V2", "V3")
DT[, (cols) := NULL]
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF = DF[, !(names(DF) %in% c("V2", "V3"))]
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> select(-V2, -V3)
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
cols = ["V2", "V3"]
PL = PL.drop(cols)
```
  ]

  #calepin.elements.tab("pandas")[
```python
cols = ["V2", "V3"]
PD = PD.drop(columns=cols)
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== Rename

Select and rename.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[, .(X1 = V1, X2 = V2)]
```
  ]

  #calepin.elements.tab("base")[
```r
setNames(
  DF[, c("V1", "V2")],
  c("X1", "X2"))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> select(X1 = V1, X2 = V2)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col("V1").alias("X1"), pl.col("V2").alias("X2"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD[["V1", "V2"]].rename(columns={"V1": "X1", "V2": "X2"})
```
  ]
]

Using the `data.table::setnames()` to rename columns is efficient because it renames column in place. This code is not executed to avoid renaming columns in the original data set.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
setnames(DT, old = c("V1", "V2"), new = c("X1", "X2"))
DT
```
  ]

  #calepin.elements.tab("base")[
```r
colnames(DF)[match(c("V1", "V2"), colnames(DF))] = c("X1", "X2")
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> rename(X1 = V1, X2 = V2)
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.rename({"V1": "X1", "V2": "X2"})
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD.rename(columns={"V1": "X1", "V2": "X2"})
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== Advanced selections

Complex selections using regular expressions or dedicated functions.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
#| eval: false
DT[, .SD, .SDcols = c("V1", "V2")]
DT[, .SD, .SDcols = patterns("^V[1-2]$")]
DT[, .SD, .SDcols = patterns("V")]
DT[, .SD, .SDcols = patterns("3$")]
DT[, .SD, .SDcols = patterns(".2")]
DT[, .SD, .SDcols = patterns("^V1$|^X$")]
DT[, .SD, .SDcols = patterns("^(?!V2)", perl = TRUE)]
```
  ]

  #calepin.elements.tab("base")[
```r
#| eval: false
DF[, c("V1", "V2")]
DF[ , grep("^V[1-2]$", names(DF))]
DF[ , c("V4", setdiff(names(DF), "V4"))]
DF[ , grep("V", names(DF))]
DF[ , grep("3$", names(DF))]
DF[ , grep(".2", names(DF))]
DF[ , c("V1", "X")]
DF[ , !grepl("^V2", names(DF))]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
#| eval: false
TB |> select(V1, V2)
TB |> select(num_range("V", 1:2))
TB |> select(contains("V"))
TB |> select(ends_with("3"))
TB |> select(matches(".2"))
TB |> select(one_of(c("V1", "X")))
TB |> select(-starts_with("V2"))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.select(pl.col("^V[1-2]$"))
PL.select(pl.col("^.*3$"))
PL.select(pl.exclude("V2"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.filter(regex=r"^V[1-2]$")
PD.filter(regex=r"3$")
PD.drop(columns="V2")
```
  ]
]
