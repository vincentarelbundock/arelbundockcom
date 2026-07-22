#import "/.calepin/calepin.typ" as calepin

= Filter

== Integer index with a very long arbitrary title

Positive indices keep the specified rows.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[3:4,]
```
  ]

  #calepin.elements.tab("base")[
```r
DF[3:4,]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> slice(3:4)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.slice(2, 2)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.iloc[2:4]
```
  ]
]

Negative indices exclude the specified rows.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[-(3:7),]
```
  ]

  #calepin.elements.tab("base")[
```r
DF[-(3:7),]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> slice(-(3:7))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.filter(~pl.int_range(pl.len()).is_between(2, 6))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.drop(PD.index[2:7])
```
  ]
]

== Logical index

Filter rows using a logical vector. Keep the rows where the condition is TRUE. `%chin%` is a fast version of `%in%`, optimized for strings. `%like%` is a convenient operator for regular expression matches. 

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[V2 > 5]
DT[V4 %chin% c("A", "C")] # faster than %in% for strings
DT[V4 %like% c("A|C")]    # regular expressions
```
  ]

  #calepin.elements.tab("base")[
```r
subset(DF, V2 > 5)
subset(DF, V4 %in% c("A", "C"))
subset(DF, grepl("A|C", V4))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> filter(V2 > 5)
TB |> filter(V4 %in% c("A", "C"))
TB |> filter(grepl("A|C", V4))
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.filter(pl.col("V2") > 5)
PL.filter(pl.col("V4").is_in(["A", "C"]))
PL.filter(pl.col("V4").str.contains("A|C"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.loc[PD["V2"] > 5]
PD.loc[PD["V4"].isin(["A", "C"])]
PD.loc[PD["V4"].str.contains("A|C")]
```
  ]
]

Filter rows based on multiple conditions.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[V1 == 1 & V4 == "A"]
```
  ]

  #calepin.elements.tab("base")[
```r
subset(DF, V1 == 1 & V4 == "A")
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> filter(V1 == 1, V4 == "A")
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.filter(pl.col("V1") == 1, pl.col("V4") == "A")
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.loc[(PD["V1"] == 1) & (PD["V4"] == "A")]
```
  ]
]

== Unique

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
unique(DT)
unique(DT, by = c("V1", "V4"))
```
  ]

  #calepin.elements.tab("base")[
```r
DF[!duplicated(DF), ]
DF[!duplicated(DF[c("V1", "V4")]), ]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> distinct()
TB |> distinct(V1, V4, .keep_all = TRUE)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.unique(maintain_order=True)
PL.unique(subset=["V1", "V4"], maintain_order=True)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.drop_duplicates()
PD.drop_duplicates(subset=["V1", "V4"])
```
  ]
]

== Missing values

Drop rows with missing values in specified columns.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
na.omit(DT, cols = 1:4)
```
  ]

  #calepin.elements.tab("base")[
```r
DF[complete.cases(DF[, 1:4]), ]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> tidyr::drop_na(1:4)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.drop_nulls(subset=["V1", "V2", "V3", "V4"])
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.dropna(subset=["V1", "V2", "V3", "V4"])
```
  ]
]

== Random sample

Draw a random sample of rows.

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
DT[sample(.N, 3)]
DT[sample(.N, .N / 2)]
```
  ]

  #calepin.elements.tab("base")[
```r
DF[sample(nrow(DF), 3), ]
DF[sample(nrow(DF), nrow(DF) / 2), ]
```
  ]

  #calepin.elements.tab("dplyr")[
```r
TB |> slice_sample(n = 3)
TB |> slice_sample(prop = 0.5)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.sample(n=3)
PL.sample(fraction=0.5)
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.sample(n=3)
PD.sample(frac=0.5)
```
  ]
]

== Other

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
#| eval: false
DT[V2 %between% c(3, 5)]
DT[data.table::between(V2, 3, 5, incbounds = FALSE)]
DT[V2 %inrange% list(-1:1, 1:3)]
```
  ]

  #calepin.elements.tab("base")[
```r
#| eval: false
subset(DF, grepl("^B", V4))
subset(DF, V2 >= 3 & V2 <= 5)
subset(DF, V2 > 3 & V2 < 5)
subset(DF, V2 %in% c(-1:1, 1:3))
```
  ]

  #calepin.elements.tab("dplyr")[
```r
#| eval: false
TB |> filter(grepl("^B", V4))
TB |> filter(dplyr::between(V2, 3, 5))
TB |> filter(V2 > 3 & V2 < 5)
TB |> filter(V2 >= -1:1 & V2 <= 1:3)
```
  ]

  #calepin.elements.tab("polars")[
```python
PL.filter(pl.col("V4").str.starts_with("B"))
PL.filter(pl.col("V2").is_between(3, 5))
PL.filter(pl.col("V2").is_between(3, 5, closed="none"))
```
  ]

  #calepin.elements.tab("pandas")[
```python
PD.loc[PD["V4"].str.startswith("B")]
PD.loc[PD["V2"].between(3, 5)]
PD.loc[PD["V2"].between(3, 5, inclusive="neither")]
```
  ]
]

