#import "/.calepin/calepin.typ" as calepin

= Set Operations

Set operations treat datasets as sets and perform mathematical set operations on them.

```r
x <- data.table(c(1, 2, 2, 3, 3))
y <- data.table(c(2, 2, 3, 4, 4))
```

#calepin.elements.tabs(group: "idiom")[
  #calepin.elements.tab("data.table", active: true)[
```r
# Intersection (rows present in both x and y)
fintersect(x, y)

# Set difference (rows in x but not in y)
fsetdiff(x, y)
# Include duplicates
fsetdiff(x, y, all = TRUE)

# Union (combine unique rows)
funion(x, y)
# Include duplicates
funion(x, y, all = TRUE)

# Test for equality
fsetequal(x, x[order(-V1),])
all.equal(x, x)
```

  ]

  #calepin.elements.tab("base")[
```r
# Intersection
intersect(x, y)

# Set difference
setdiff(x, y)

# Union (unique rows)
union(x, y)
# With duplicates
unlist(c(x, y))

# Test for equality
identical(x, x)
all.equal(x, x)
```

  ]

  #calepin.elements.tab("dplyr")[
```r
# Intersection
dplyr::intersect(x, y)

# Set difference
dplyr::setdiff(x, y)

# Union (unique rows)
dplyr::union(x, y)
# With duplicates
union_all(x, y)

# Test for equality
setequal(x, x[order(-V1),])
all.equal(x, x)
```
  ]

  #calepin.elements.tab("polars")[
```python
x = pl.DataFrame({"value": [1, 2, 2, 3, 3]})
y = pl.DataFrame({"value": [2, 2, 3, 4, 4]})
x.join(y, on=x.columns, how="semi").unique()
x.join(y, on=x.columns, how="anti")
pl.concat([x, y]).unique()
x.equals(y)
```
  ]

  #calepin.elements.tab("pandas")[
```python
x = pd.DataFrame({"value": [1, 2, 2, 3, 3]})
y = pd.DataFrame({"value": [2, 2, 3, 4, 4]})
x.merge(y, how="inner").drop_duplicates()
x.merge(y, how="left", indicator=True).query("_merge == 'left_only'")
pd.concat([x, y]).drop_duplicates()
x.equals(y)
```
  ]
]
