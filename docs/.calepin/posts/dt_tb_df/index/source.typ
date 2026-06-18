#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [`data.table` vs. `base` vs. `dplyr`], author: "Vincent Arel-Bundock")
#metadata((title: "`data.table` vs. `base` vs. `dplyr`", author: "Vincent Arel-Bundock", date: "2025-05-23", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= `data.table` vs. `base` vs. `dplyr`
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nknitr::opts_chunk$set(echo = TRUE)\nlibrary(knitr)\nlibrary(tinytable)\ncode = knitr::read_chunk(\"dt_df_tb.R\")\n# for some reason, knitr seems to require a second read, sometimes\nif (is.null(code[[1]])) {\n  code = knitr::read_chunk(\"dt_df_tb.R\")\n}\n\nget_table = function(label) {\n  ca = code[[paste0(label, \".caption\")]]\n  dt = paste(code[[paste0(label, \".datatable\")]], collapse = \"\\n\")\n  ba = paste(code[[paste0(label, \".base\")]], collapse = \"\\n\")\n  dp = paste(code[[paste0(label, \".dplyr\")]], collapse = \"\\n\")\n  out = sprintf(\"\n%s\n\n\n## `data.table`\n\n\\`\\`\\`r\n%s\n\\`\\`\\`\n## `base`\n\\`\\`\\`r\n%s\n\\`\\`\\`\n## `dplyr`\n\\`\\`\\`r\n%s\n\\`\\`\\`\n\", ca, dt, ba, dp)\n  return(knitr::asis_output(out))\n}\n", block: true, lang: "r"))

This page presents a side-by-side comparison of common data manipulation
operations in R in three idioms: `data.table`, `base`, and `dplyr`. This
allows you to compare syntax and understand how to accomplish tasks
across these popular frameworks.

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

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\n#| message: false\nlibrary(data.table)\nlibrary(dplyr)\n\nrefresh_data = function() {\n    DT <<- data.table(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    DF <<- data.frame(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    TB <<- tibble(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = rep(c(0.5, 1.0, 1.5), 3),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n}\n\nrefresh_data()\n", block: true, lang: "r"))

When using the `let()` and `set*()` functions or `:=` operator modifies
a `data.table` "in place," which means that it does not copy the object
at all. This is more efficient than re-assigning the entire data set.
However, when modified in place, the data table will not be printed
immediately to the console after modification. You must call the object
again to see the changes.

{% include "posts/dt\_tb\_df/side\_by\_side\_sections/filter.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/sort.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/select.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/summarize.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/modify.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/chain.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/join.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/reshape.kmd" %} {%
include "posts/dt\_tb\_df/side\_by\_side\_sections/set\_operations.kmd"
%} {% include
"posts/dt\_tb\_df/side\_by\_side\_sections/read\_write.kmd" %}
