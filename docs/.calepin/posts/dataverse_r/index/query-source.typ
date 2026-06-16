#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Which `R` packages do scientists use?], author: "Vincent Arel-Bundock")
#metadata((title: "Which `R` packages do scientists use?", author: "Vincent Arel-Bundock", date: "2023-01-13", kind: "post", hidden: true)) <website-metadata>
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

= Which `R` packages do scientists use?
```r
#| echo: false
#| results: hide
#| warning: false
#| message: false
pkgs = c(
    "renv",
    "ggplot2",
    "anytime",
    "DT",
    "here",
    "parallel",
    "patchwork",
    "data.table"
)
sapply(pkgs, require, character.only = TRUE)
theme_set(theme_minimal())
dat = readRDS("usage.rds")
n_projects = 4539
n_scripts = 19162
# n_projects = length(Sys.glob("~/Dropbox/research/dataverse/archive/*"))
# n_scripts = length(Sys.glob("~/Dropbox/research/dataverse/archive/**/*R"))
```

I downloaded `r n_scripts` `R` scripts from `r n_projects` projects
hosted by the #link("https://dataverse.org/")[The Dataverse Project.]
This notebook reports usage statistics for `R` packages in this large
sample of real-life scientific applications.

To download data from Dataverse, I adapted a script from Trisovic et
al.~(2022) and wrote original Python code. Then, I used the
#link("https://rstudio.github.io/renv/reference/dependencies.html")[`renv::dependencies()` function]
from the `renv` package for `R` (Ushey, 2022) to extract the names of
`R` packages used in each script.#footnote[`renv` was not able to parse
every script.]

WARNING: This was a very quick job and I did very little quality control
on the data. Please take all this with a grain of salt.

#quote(block: true)[
Trisovic, A., Lau, M.K., Pasquier, T. et al.~A large-scale study on
research code quality and execution. Sci Data 9, 60 (2022).
https:/\/doi.org/10.1038/s41597-022-01143-6
]

#quote(block: true)[
Ushey K (2022). #emph[renv: Project Environments]. R package version
0.16.0, #link("https://rstudio.github.io/renv/").
]

= Number of projects and packages over time
<number-of-projects-and-packages-over-time>
```r
#| fig-caption: Number of projects uploaded to Dataverse and number of packages used in those projects, by month.
dat = dat[date > anytime("2013-12-31 UTC")]
dat[, month := anytime(format(date, "%Y-%m-15"))]

projects = dat[, .(N = length(unique(dataset_id))), by = "month"]
packages = dat[, .N, by = "month"]

p1 = ggplot(projects, aes(month, N)) + 
    geom_line() +
    labs(x = "", y = "", title = "Projects")
p2 = ggplot(packages, aes(month, N)) + 
    geom_line() +
    labs(x = "", y = "", title = "Packages")
p1 + p2
```

= Usage statistics for `R` packages loaded at least twice
<usage-statistics-for-r-packages-loaded-at-least-twice>
```r
# count only one use per project
dat_count = dat[, .(date = min(date)), by = c("dataset_id", "Package")]

dat_count = dat_count[, .(`Number of times loaded` = .N), by = "Package"]
dat_count = dat_count[order(-`Number of times loaded`)]
dat_count = dat_count[`Number of times loaded` > 1]

DT::datatable(dat_count, options = list(pageLength = 50), rownames = FALSE, width = 300)
```
