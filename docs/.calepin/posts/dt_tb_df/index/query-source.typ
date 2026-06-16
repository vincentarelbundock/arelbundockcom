#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [`data.table` vs. `base` vs. `dplyr`], author: "Vincent Arel-Bundock")
#metadata((title: "`data.table` vs. `base` vs. `dplyr`", author: "Vincent Arel-Bundock", date: "2025-05-23", kind: "post", hidden: true)) <website-metadata>
```r
#| echo: false
noalign <- function(x) {
    x <- tinytable::theme_tinytable(x)
    fn <- function(table) {
        if (table@output != "typst") {
            return(table)
        }
        tab <- unlist(strsplit(table@table_string, "\\n"))
        idx <- grepl("^\\s*#align\\(center, \\[\\s*$|^\\s*\\]\\) // end align\\s*$", tab)
        table@table_string <- paste(tab[!idx], collapse = "\n")
        return(table)
    }
    x <- tinytable::style_tt(x, finalize = fn)
    return(x)
}
options(tinytable_tt_theme = noalign)
```

= `data.table` vs. `base` vs. `dplyr`
```r
#| echo: false
#| results: hide
#| warning: false
#| message: false
knitr::opts_chunk$set(echo = TRUE)
library(knitr)
library(tinytable)
code = knitr::read_chunk("dt_df_tb.R")
# for some reason, knitr seems to require a second read, sometimes
if (is.null(code[[1]])) {
  code = knitr::read_chunk("dt_df_tb.R")
}

get_table = function(label) {
  ca = code[[paste0(label, ".caption")]]
  dt = paste(code[[paste0(label, ".datatable")]], collapse = "\n")
  ba = paste(code[[paste0(label, ".base")]], collapse = "\n")
  dp = paste(code[[paste0(label, ".dplyr")]], collapse = "\n")
  out = sprintf("
%s


## `data.table`

\`\`\`r
%s
\`\`\`
## `base`
\`\`\`r
%s
\`\`\`
## `dplyr`
\`\`\`r
%s
\`\`\`
", ca, dt, ba, dp)
  return(knitr::asis_output(out))
}
```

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

```r
#| warning: false
#| message: false
library(data.table)
library(dplyr)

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
