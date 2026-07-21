#import "/.calepin/calepin.typ" as calepin
#show: calepin.document

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [`data.table`, `base`, `dplyr`, `pandas`, and `polars`], author: "Vincent Arel-Bundock")
#metadata((title: "`data.table`, `base`, `dplyr`, `pandas`, and `polars`", author: "Vincent Arel-Bundock", date: "2025-05-23", kind: "post", hidden: true, toc: (enabled: true))) <website-metadata>

#title()

```r
#| echo: false
#| results: hide
#| warning: false
#| message: false
library(data.table)
library(dplyr)
```

This page presents a side-by-side comparison of common data manipulation
operations in five idioms: `data.table`, `base`, `dplyr`, `polars`, and
`pandas`. This allows you to compare syntax and understand how to
accomplish tasks across these popular frameworks.

This reference guide covers everything from basic filtering and sorting
to advanced operations like joins and reshaping data. Many of these
examples were originally
#link("https://atrebas.github.io/post/2019-03-03-datatable-dplyr/")[crafted by Atrebas].
They were then reorganized and augmented with `base` examples by a team
of contributors.

To begin, we create example data. The base `R` data frame is called
`DF`, the `data.table` table is called `DT`, and the `dplyr` tibble is
called `TB`. Data creation is wrapped in a `refresh_data()` function,
which is called periodically throughout the document to ensure that the
data is reset after modifications.

```r
#| warning: false
#| message: false
refresh_data = function() {
    DT <<- data.table(
        V1 = rep(1:2, 5)[-10],
        V2 = 1:9,
        V3 = c(0.5, 1.0, 1.5),
        V4 = rep(LETTERS[1:3], 3)
    )

    DF <<- data.frame(
        V1 = rep(1:2, 5)[-10],
        V2 = 1:9,
        V3 = c(0.5, 1.0, 1.5),
        V4 = rep(LETTERS[1:3], 3)
    )

    TB <<- tibble(
        V1 = rep(1:2, 5)[-10],
        V2 = 1:9,
        V3 = rep(c(0.5, 1.0, 1.5), 3),
        V4 = rep(LETTERS[1:3], 3)
    )
}

refresh_data()
```

The Python tabs use `PL` and `PD` for Polars and pandas data frames with
the same columns and values:

```python
import numpy as np
import pandas as pd
import polars as pl

def refresh_python():
    global PL, PD
    data = {
        "V1": [1, 2, 1, 2, 1, 2, 1, 2, 1],
        "V2": range(1, 10),
        "V3": [0.5, 1.0, 1.5] * 3,
        "V4": list("ABC") * 3,
    }
    PL = pl.DataFrame(data)
    PD = pd.DataFrame(data)

refresh_python()
```

When using the `let()` and `set*()` functions or `:=` operator modifies
a `data.table` "in place," which means that it does not copy the object
at all. This is more efficient than re-assigning the entire data set.
However, when modified in place, the data table will not be printed
immediately to the console after modification. You must call the object
again to see the changes.

#include "/posts/dt_tb_df/side_by_side_sections/filter.typ"
#include "/posts/dt_tb_df/side_by_side_sections/sort.typ"
#include "/posts/dt_tb_df/side_by_side_sections/select.typ"
#include "/posts/dt_tb_df/side_by_side_sections/summarize.typ"
#include "/posts/dt_tb_df/side_by_side_sections/modify.typ"
#include "/posts/dt_tb_df/side_by_side_sections/chain.typ"
#include "/posts/dt_tb_df/side_by_side_sections/join.typ"
#include "/posts/dt_tb_df/side_by_side_sections/reshape.typ"
#include "/posts/dt_tb_df/side_by_side_sections/set_operations.typ"
#include "/posts/dt_tb_df/side_by_side_sections/read_write.typ"
