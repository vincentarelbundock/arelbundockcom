#import "/.calepin/calepin.typ" as calepin_runtime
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

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nlibrary(data.table)\nlibrary(dplyr)\n", block: true, lang: "r"))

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

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\n#| message: false\nrefresh_data = function() {\n    DT <<- data.table(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    DF <<- data.frame(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    TB <<- tibble(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = rep(c(0.5, 1.0, 1.5), 3),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n}\n\nrefresh_data()\n", block: true, lang: "r"))

The Python tabs use `PL` and `PD` for Polars and pandas data frames with
the same columns and values:

#calepin_runtime.chunk_from_raw_plain("python", raw("import numpy as np\nimport pandas as pd\nimport polars as pl\n\ndef refresh_python():\n    global PL, PD\n    data = {\n        \"V1\": [1, 2, 1, 2, 1, 2, 1, 2, 1],\n        \"V2\": range(1, 10),\n        \"V3\": [0.5, 1.0, 1.5] * 3,\n        \"V4\": list(\"ABC\") * 3,\n    }\n    PL = pl.DataFrame(data)\n    PD = pd.DataFrame(data)\n\nrefresh_python()\n", block: true, lang: "python"))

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
