#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Prior Predictive Checks with `marginaleffects` and `brms`], author: "Vincent Arel-Bundock")
#metadata((title: "Prior Predictive Checks with `marginaleffects` and `brms`", author: "Vincent Arel-Bundock", date: "2023-05-01", kind: "post", hidden: true)) <website-metadata>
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

= Prior Predictive Checks with `marginaleffects` and `brms`

