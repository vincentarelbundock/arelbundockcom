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
]

```r
refresh_data()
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
]


```r
refresh_data()
```
