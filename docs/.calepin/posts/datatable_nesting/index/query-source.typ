#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Nesting with data.table and tidyverse], author: "Vincent Arel-Bundock")
#metadata((title: "Nesting with data.table and tidyverse", author: "Vincent Arel-Bundock", date: "2020-08-17", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Nesting with data.table and tidyverse
The `nest`/`unnest` programming pattern can be a useful way to organize
your data analyses in `R`. The idea is to store a series of objects
(e.g., datasets, models, summaries) in a "list-column." A list-column is
simply a column in your data frame where each entry is a list. Each of
the lists in your list-column can itself contain any object you want,
including other datasets or statistical model objects. The benefit of a
list columns is that analysts can operate on them using standard tools
such as `lapply` or `purrr::map`.

One common use-case is to split a dataset into subgroups, and to "nest"
those subgroups of the data into a list-column. Then, we can estimate
models and summarize the data easily by operating on that list column.

I could not find an easy introductory tutorial for nesting list-columns
in `data.table`, so I decided to write this notebook. In it, I compare
how list-columns can be created in both `data.table` and `tidyverse`.

To begin, we load libraries and download the Guerry data from
#link("vincentarelbundock.github.io/Rdatasets/")[Rdatasets]:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(data.table)\nlibrary(tidyverse)\nlibrary(broom)\nlibrary(modelsummary)\nlibrary(microbenchmark)\n\nurl <- \"https://vincentarelbundock.github.io/Rdatasets/csv/HistData/Guerry.csv\"\ndat <- fread(url)\ndat <- na.omit(dat)\n", block: true, lang: "r"))

== `data.table`
<data.table>
In `data.table`, we can split our dataset using the `by` argument, and
return any summary of the data we want inside a list object. For
instance, we calculate the standard deviation of the "Clergy" variable
for each region by typing:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat[, list(clergy_sd=sd(Clergy)), by=Region]\n", block: true, lang: "r"))

To create a list-column, we use the same syntax, but instead of
returning a single numeric value (`sd(Clergy)`), we return a list with
the
#link("https://cran.r-project.org/web/packages/data.table/vignettes/datatable-sd-usage.html")["Subset of Data"]
special object (`.SD`) inside:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat = dat[, list(data=list(.SD)), by=Region]\n", block: true, lang: "r"))

The result is a data table with a new list-column called `data`. Each
element of the `data` column is now a list, with a data table inside,
and each of those data tables has 17 rows and 23 columns:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat\n", block: true, lang: "r"))

This is a convenient data structure, because it allows us to operate on
the data subsets with standard commands like `lapply` or `purrr::map`.
For instance, this estimates a separate linear regression model in each
subset of the data:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat[, model := lapply(data, function(x) lm(Donations ~ Clergy, x))]\ndat\n", block: true, lang: "r"))

Above, we see that the dataset now includes a new list-column called
"model". Each element of that column is a list, with a `lm` object
inside. We can do cool things with this list-column. For example, we can
pass it directly to `modelsummary`:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: \"typst\"\nmodelsummary(dat$model)\n", block: true, lang: "r"))

We could also use the `broom::tidy` function to extract model estimates
in a tidy format:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat[, result := lapply(model, tidy)]\ndat\n", block: true, lang: "r"))

In this new "result" list-column, each entry is a list with a data
frame-like object inside (a `tibble`). This data frame includes
information about coefficient estimates, standard errors, etc. To
extract that information from the list-column we move to the final step
of today's demonstration: unnesting.

Since each element of the `result` column is a list with a single data
frame inside, we simply extract that single element with brackets
`[[1]]`:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat[, result[[1]], by=Region]\n", block: true, lang: "r"))

Putting everything together, we have:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\n# Nest\ndat = dat[, list(data=list(.SD)), by=Region]\n\n# Operations\ndat[, model := lapply(data, function(x) lm(Donations ~ Clergy, x))]\ndat[, result := lapply(model, tidy)]\n\n# Unnest\ndat[, result[[1]], by=Region]\n", block: true, lang: "r"))

== `tidyverse`
<tidyverse>
The same result can be achieved in a `tidyverse` style:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\ndat <- \"https://vincentarelbundock.github.io/Rdatasets/csv/HistData/Guerry.csv\" %>%\n       read_csv %>%\n       drop_na %>%\n       nest_by(Region) %>%\n       mutate(model = list(lm(Donations ~ Clergy, data)),\n              result = list(tidy(model))) %>%\n       unnest(result)\ndat\n", block: true, lang: "r"))

== Benchmarking
<benchmarking>
Admittedly, benchmarks are pretty useless in this context, because
unnesting is unlikely to be your major bottleneck unless you are dealing
with a ton of subgroups. Still, it is interesting to note that unnesting
`data.table` is about 8x faster than `tidyverse` in my naive tests:

#calepin_runtime.chunk_from_raw_plain("r", raw("fit = function(k) lm(y ~ x, k)\ndat_dt = data.table(group=sample(1:5000, 1e4, replace=TRUE),\n                    y=rnorm(1e4), \n                    x=rnorm(1e4))\ndat_dt = dat_dt[, .(data=.(.SD)), by=group][\n                , model := lapply(data, fit)][\n                , result := lapply(model, tidy)]\ndat_tb = tibble(dat_dt)\n\nunnest_dt = function() {\n  dat_dt[, result[[1L]], by=group][dat_dt, on='group']\n}\nunnest_tb = function() {\n  dat_dt %>% unnest(result)\n}\n\nmicrobenchmark(unnest_dt(), unnest_tb(), times=5)\n", block: true, lang: "r"))

Note that in the code above, I merged the original dataset back into
data.table for a fairer comparison (`tidyr::unnest` returns all the
original data).
