#import "/.calepin/calepin.typ" as calepin

= Sort

== Rows

Sort rows in ascending order.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[order(V3)]
```
  ]

  #calepin.elements.tab("base")[
```r
sort_by(DF, ~V3)
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> arrange(V3)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.sort("V3")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.sort_values("V3")
```
  ]
]

Sort rows in decreasing order.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[order(-V3)]
```
  ]

  #calepin.elements.tab("base")[
```r
sort_by(DF, ~list(-V3))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> arrange(desc(V3))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.sort("V3", descending=True)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.sort_values("V3", ascending=False)
```
  ]
]

Sort rows by multiple columns.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[order(V1, -V2)]
```
  ]

  #calepin.elements.tab("base")[
```r
sort_by(DF, ~list(V1, -V2))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> arrange(V1, desc(V2))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.sort(["V1", "V2"], descending=[False, True])
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.sort_values(["V1", "V2"], ascending=[True, False])
```
  ]
]

Sort dataset and the column passed in argument becomes key. Output is an object the same type as the object indexed. This code is not executed to avoid sorting the original data set in place.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
#| eval: false
setorder(DT, V4, -V1)
setorderv(DT, c("V4", "V1"), c(1, -1))
```
  ]

  #calepin.elements.tab("base")[
```r
#| eval: false
DF = DF[order(DF$V4, -DF$V1), ]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
#| eval: false
TB = TB |> arrange(V4, desc(V1))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.sort(["V4", "V1"], descending=[False, True])
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD.sort_values(["V4", "V1"], ascending=[True, False])
```
  ]
]

```r
refresh_data()
```

```python
refresh_python()
```

== Columns

Reorders the columns of a dataset. This code is not executed to avoid reordering columns in the original data set.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
setcolorder(DT, c("V4", "V1", "V2"))
DT
```
  ]

  #calepin.elements.tab("base")[
```r
DF = DF[, c("V4", "V1", "V2")]
DF
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB = TB |> select(V4, V1, V2)
TB
```
  ]

  #calepin.elements.tab("polars")[
```python
PL = PL.select("V4", "V1", "V2")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD = PD[["V4", "V1", "V2"]]
```
  ]
]


```r
refresh_data()
```

```python
refresh_python()
```
