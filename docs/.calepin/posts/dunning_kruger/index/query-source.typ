#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Is Dunning-Kruger a statistical artefact?], author: "Vincent Arel-Bundock")
#metadata((title: "Is Dunning-Kruger a statistical artefact?", author: "Vincent Arel-Bundock", date: "2020-12-27", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Is Dunning-Kruger a statistical artefact?
In a seminal study, \@Kruger\_Dunning\_1999 found that:

#quote(block: true)[
"participants scoring in the bottom quartile on tests of humor, grammar,
and logic grossly overestimated their test performance and ability."
]

The key result from this paper is illustrated by this graph, which shows
a large gap between the perceived and actual skills in people from the
lowest skill quartiles.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| fig-width: 50%\nknitr::include_graphics(\"dunning_kruger.png\")\n", block: true, lang: "r"))

In a
#link("https://www.mcgill.ca/oss/article/critical-thinking/dunning-kruger-effect-probably-not-real")[recent article from McGill University's Office for Science and Society],
Jonathan Jarry reports on simulations conducted by Patrick McKnight
purporting to show that the Dunning-Kruger effect could be an artefact
of noisy data.

The simulation was apparently done in `R`, but the (popular press)
article included too little detail for my taste, so this is my attempt
at a replication.

We will make four assumptions about the relationship between actual and
perceived skills:

+ The more actual skills you have, the higher your perceived skills.
+ The more actual skills you have, the less error you make when
  assessing your own (perceived) skills.
+ Measurement error is symmetric; everyone is as likely to underestimate
  as to overestimate their own actual skills, regardless of skill level.
+ We do #emph[not] assume that actual skills or perceived skills are
  bounded, in order to distinguish the phenomenon under study from pure
  ceiling/floor effects.#footnote[In conclusion, we'll see that using
  quartiles to draw the plot re-introduces a kind of ceiling/floor
  effect.]

To begin, we load the `data.table` library, define the sample size, and
create a convenience function to assign quantile labels.

#calepin_runtime.chunk_from_raw_plain("r", raw("library(data.table)\n\nset.seed(1024)\n\n# utility function to assign quantile labels\nget_quantiles = function(x, ngroups) {\n  cut(x, quantile(x, probs=seq(0, 1, length.out=ngroups+1)), \n      include.lowest=TRUE, labels=FALSE)\n}\n", block: true, lang: "r"))

Then, we simulate 1000 data points and plot them:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-device-aspect: .7\nN = 1000\nSkill = rnorm(N)\ngroups = get_quantiles(Skill, 50)\nPerception = rnorm(N, \n                    mean = Skill,                   \n                    sd = .3 * (max(groups)-groups+3))\n\nplot(Skill, Perception, \n     main = sprintf(\"Correlation between actual and perceived skills: %s\", \n                    round(cor(Skill, Perception), 2)))\n", block: true, lang: "r"))

Using these data, we compute group averages:

#calepin_runtime.chunk_from_raw_plain("r", raw("cols = c(\"Skill\", \"Perception\")\ndat = data.table(Skill, Perception)                         [\n  , x := get_quantiles(Skill, 4)                            ][\n  , (cols) := lapply(.SD, get_quantiles, 100), .SDcols=cols ][\n  , lapply(.SD, mean), by = .(x)                            ][\n  order(x)                                                  ]\n", block: true, lang: "r"))

Finally, we plot the results:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-device-aspect: .7\nplot(\n  x    = dat$x,\n  y    = dat$Skill,\n  type = \"b\",\n  xaxt = \"n\",\n  xlab = \"Skill\",\n  ylab = \"Percentiles\")\nlines(\n  x    = dat$x,\n  y    = dat$Perception,\n  type = \"b\",\n  col  = \"red\")\naxis(1, at=c(1, 2, 3, 4), labels=c(\"Q1\", \"Q2\", \"Q3\", \"Q4\"), las=1) \ntext(3, 70, labels=\"Actual\")\ntext(3.5, 58, labels=\"Perceived\", col=\"red\")\n", block: true, lang: "r"))

=== Conclusion
<conclusion>
The Dunning-Kruger could potentially be explained by the fact that
high-skill people make smaller errors in self-assessment. This
explanation could hold even if self-assesment errors are symmetric, that
is, even if everyone is as likely to overestimate or underestimate their
own skills.

One piece of the intuition behind this weird result is that even if
people in the bottom quartile are as likely to underestimate as they are
to overestimate their skill level in absolute terms, they #emph[cannot]
underestimate their relative position in the quartile ranks. They can
either be right or overestimate it. Likewise, people at the very top of
the actual skill distribution cannot overestimate their rank.
Accordingly, the graph shows that low-rank people overestimate whereas
high rank people underestimate.
