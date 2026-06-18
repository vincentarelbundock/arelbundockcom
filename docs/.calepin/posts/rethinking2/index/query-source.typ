#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Statistical Rethinking 2 with Stan and the tidyverse], author: "Vincent Arel-Bundock")
#metadata((title: "Statistical Rethinking 2 with Stan and the tidyverse", author: "Vincent Arel-Bundock", date: "2020-08-02", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Statistical Rethinking 2 with Stan and the tidyverse
I've been trying to replicate (nearly) all the models in Richard
McElreath's
#link("https://xcelab.net/rm/statistical-rethinking/")[#emph[Statistical Rethinking (2nd ed.)]]
book using `Stan`, `R`, `rstan`, `tidybayes`, and `ggplot2`. #emph[This
is work in progress.]

Rendered `Rmarkdown` notebooks can be viewed here:

- #link("https://vincentarelbundock.github.io/rethinking2/04.html")[Chapter 04]
- #link("https://vincentarelbundock.github.io/rethinking2/05.html")[Chapter 05]
- #link("https://vincentarelbundock.github.io/rethinking2/06.html")[Chapter 06]
- #link("https://vincentarelbundock.github.io/rethinking2/07.html")[Chapter 07]
- #link("https://vincentarelbundock.github.io/rethinking2/08.html")[Chapter 08]
- #link("https://vincentarelbundock.github.io/rethinking2/09.html")[Chapter 09]
- #link("https://vincentarelbundock.github.io/rethinking2/11.html")[Chapter 11]
- #link("https://vincentarelbundock.github.io/rethinking2/12.html")[Chapter 12]
- #link("https://vincentarelbundock.github.io/rethinking2/13.html")[Chapter 13]
- #link("https://vincentarelbundock.github.io/rethinking2/14.html")[Chapter 14]
- #link("https://vincentarelbundock.github.io/rethinking2/15.html")[Chapter 15]
- #link("https://vincentarelbundock.github.io/rethinking2/16.html")[Chapter 16]

All data and code can be downloaded from Github:
#link("https://github.com/vincentarelbundock/rethinking2")

= Caveat
<caveat>
I make no claim to expertise. This project was started as a way to learn
Stan and Bayesian statistics. If you find bad code or inacurate content,
please send me an email or file an issue on Github.
