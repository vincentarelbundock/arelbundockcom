#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Which `R` packages do scientists use?], author: "Vincent Arel-Bundock")
#metadata((title: "Which `R` packages do scientists use?", author: "Vincent Arel-Bundock", date: "2023-01-13", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Which `R` packages do scientists use?
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\npkgs = c(\n    \"renv\",\n    \"ggplot2\",\n    \"anytime\",\n    \"DT\",\n    \"here\",\n    \"parallel\",\n    \"patchwork\",\n    \"data.table\"\n)\nsapply(pkgs, require, character.only = TRUE)\ntheme_set(theme_minimal())\ndat = readRDS(\"usage.rds\")\nn_projects = 4539\nn_scripts = 19162\n# n_projects = length(Sys.glob(\"~/Dropbox/research/dataverse/archive/*\"))\n# n_scripts = length(Sys.glob(\"~/Dropbox/research/dataverse/archive/**/*R\"))\n", block: true, lang: "r"))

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
#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-caption: Number of projects uploaded to Dataverse and number of packages used in those projects, by month.\ndat = dat[date > anytime(\"2013-12-31 UTC\")]\ndat[, month := anytime(format(date, \"%Y-%m-15\"))]\n\nprojects = dat[, .(N = length(unique(dataset_id))), by = \"month\"]\npackages = dat[, .N, by = \"month\"]\n\np1 = ggplot(projects, aes(month, N)) + \n    geom_line() +\n    labs(x = \"\", y = \"\", title = \"Projects\")\np2 = ggplot(packages, aes(month, N)) + \n    geom_line() +\n    labs(x = \"\", y = \"\", title = \"Packages\")\np1 + p2\n", block: true, lang: "r"))

= Usage statistics for `R` packages loaded at least twice
<usage-statistics-for-r-packages-loaded-at-least-twice>
#calepin_runtime.chunk_from_raw_plain("r", raw("# count only one use per project\ndat_count = dat[, .(date = min(date)), by = c(\"dataset_id\", \"Package\")]\n\ndat_count = dat_count[, .(`Number of times loaded` = .N), by = \"Package\"]\ndat_count = dat_count[order(-`Number of times loaded`)]\ndat_count = dat_count[`Number of times loaded` > 1]\n\nDT::datatable(dat_count, options = list(pageLength = 50), rownames = FALSE, width = 300)\n", block: true, lang: "r"))
