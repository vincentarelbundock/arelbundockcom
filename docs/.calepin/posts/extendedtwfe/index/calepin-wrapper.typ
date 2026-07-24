#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "1b2144fd9ab4ad4d-1349cde127705c16"
#let _calepin-verify-generation() = {
  let path = sys.inputs.at("calepin-results", default: none)
  if path != none and path != "" {
    let actual = json(path).at("generation", default: "")
    if actual != _calepin-expected-generation {
      panic("Calepin results changed while this render was starting; Typst will retry with the completed build")
    }
  }
}
#_calepin-verify-generation()



#let _raw-chunk-langs = ("python", "r", "mermaid", "dot", "tikz", "d2")
#show raw.where(block: true, lang: "typ", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "typst", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "python", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("python", it) }
#show raw.where(block: true, lang: "r", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("r", it) }
#show raw.where(block: true, lang: "mermaid", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("mermaid", it) }
#show raw.where(block: true, lang: "dot", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("dot", it) }
#show raw.where(block: true, lang: "tikz", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("tikz", it) }
#show raw.where(block: true, lang: "d2", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("d2", it) }

#show raw.where(block: true, theme: auto): it => {
  if _is-query() {
    it
  } else if _disable-raw-chunk-transforms.get() {
    _html-themed-raw-block(it)
  } else if it.has("lang") and it.lang != none and _raw-chunk-langs.contains(it.lang) and _fenced-chunks-runs(
    it.lang,
    _resolve-options(it.lang, _call-defaults).at("fenced-chunks"),
  ) {
    chunk_from_raw_plain(it.lang, it)
  } else {
    _html-themed-raw-block(it)
  }
}

#show heading: it => {
  if _is-html() and "label" in it.fields() {
    std.html.elem("calepin-heading-anchor", attrs: (data-id: str(it.label)))
  }
  it
}

// Notebook theme
#import "/.calepin/calepin.typ": _html-themed-raw-block, _is-query, chunk_from_raw_plain
#import "/.calepin/calepin.typ" as calepin
#import "@preview/marginalia:0.3.1" as marginalia

#let _superscript-numbering(pattern, ..i) = super(numbering(pattern, ..i))

// Place margin elements with marginalia in paged output. Page geometry stays
// under author control; add `marginalia.setup` in the document or a local theme
// when you want to reserve margin space.
#calepin.elements.set-margin-impl(
  note: (body, numbering: auto, side: auto) => {
    let note-numbering = if numbering == auto { "1" } else { numbering }
    let marker-numbering = if type(note-numbering) == str {
      (..i) => _superscript-numbering(note-numbering, ..i)
    } else if type(note-numbering) == function {
      (..i) => super(note-numbering(..i))
    } else {
      note-numbering
    }
    let args = (numbering: marker-numbering)
    if marker-numbering != none {
      args.insert("anchor-numbering", marker-numbering)
    }
    if side != auto { args.insert("side", side) }
    marginalia.note(body, ..args)
  },
  figure: (body, caption: none, side: auto) => {
    let args = (:)
    if side != auto { args.insert("side", side) }
    marginalia.notefigure(body, caption: caption, ..args)
  },
)

// Body text size, captured below at document-body level. Code blocks are sized
// relative to this rather than to `1em`, which would compound: a literal
// ```typ block is rendered by replacing its source `raw` element, so it renders
// inside Typst's already-reduced raw text context, whereas executed chunks are
// emitted as ordinary calls at body size. Anchoring to the captured body size
// gives both paths a single, matching reduction instead of shrinking twice.
#let _calepin-body-size = std.state("calepin-body-size", 11pt)

#show raw.where(block: true): it => {
  if it.theme != auto {
    context {
      set text(size: _calepin-body-size.get() * 0.8)
      it
    }
  } else if it.lang != none and (_is-query() or _raw-chunk-langs.contains(it.lang)) and _fenced-chunks-runs(
    it.lang,
    _resolve-options(it.lang, _call-defaults).at("fenced-chunks"),
  ) {
    chunk_from_raw_plain(it.lang, it)
  } else {
    _html-themed-raw-block(it)
  }
}

#context _calepin-body-size.update(text.size)

#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Staggered Difference-in-Differences with Two-Way Fixed Effects and Interactions], author: "Vincent Arel-Bundock")
#metadata((title: "Staggered Difference-in-Differences with Two-Way Fixed Effects and Interactions", author: "Vincent Arel-Bundock", date: "2021-09-30", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Staggered Difference-in-Differences with Two-Way Fixed Effects and Interactions
Recently, Wooldridge shared a working paper titled
#link("https://www.researchgate.net/publication/353938385_Two-Way_Fixed_Effects_the_Two-Way_Mundlak_Regression_and_Difference-in-Differences_Estimators.")[Two-Way Fixed Effects, the Two-Way Mundlak Regression, and Difference-in-Differences Estimators.]
He also shared a video, slides, and code to accompany to paper
#link("https://twitter.com/jmwooldridge/status/1427472491367305219")[on his Twitter account.]

The paper does #emph[a ton of stuff], and I will not attempt to go
through or summarize it all. Instead, I will focus on just one part: the
equivalence between an "extended" Two-Way Fixed Effects estimator and
some recent alternative strategies for analyzing policy interventions in
a Difference-in-Differences (DiD) framework.

As I noted
#link("http://arelbundock.com/posts/panel_heterogeneous_effects/")[in a previous post],
there has been a lot of recent development in econometrics on the
analysis of policy interventions using panel data. The "standard"
approach for many analysts has been to use Two-Way Fixed Effects (TWFE).
However, several authors have pointed out that in the presence of
treatment effect heterogeneity -- when treatment effect varies over time
or by treatment "cohort" -- TWFE can do weird stuff. In recent years,
#emph[many] papers have been written to explain exactly what quantities
get estimated, and to propose alternative strategies \[\@Goo2021;
\@BorJarSpi2021; \@CalSan2021; \@Str2018; \@Liu\_Wang\_Xu\_2020\].

In his paper, Wooldridge acknowledges that TWFE can produce weird
results in such settings, but counters that

#quote(block: true)[
there is nothing inherently wrong with TWFE, which is an estimation
method. The problem with how TWFE is implemented in DiD settings is that
it is applied to a restrictive model.
]

He then goes on to describe a couple equivalent ways to make the model
more flexible and account for heterogeneity, using Mundlak devices or an
"extended" TWFE.

The extended TWFE approach is the one I focus on below. It can be very
simple: Interact the treatment indicator with time and/or group-time
dummies.

The rest of this notebook gives a "Proof by `R`" that TWFE with
interactions can produce estimates of the Group-Time ATT which are very
similar to those produced by the `did` software package by \@CalSan2021.

= Simulation
<simulation>
I begin by simulating data using a data generating process similar to
(identical to?) "Simulation 6" from \@BakLarWan2021. The simulated data
have a few interesting features:

- 1000 firms, located in 50 states, observed every year between 1980 to
  \2015.
- Staggered treatment cohorts: Firms from states 1-17 are treated in
  \1989. Firms from states 18-34 are treated in 1998. Firms from states
  35-50 are treated in 2015.
- Treatment effects are heterogeneous across treatment cohorts: Effects
  are strongest in the 1989 cohort and smallest in the 2007 cohort.
- Treatment effects are heterogeneous across time: Effects increase
  cumulatively from the year of treatment (see `cumsum` in the code
  below).

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(\"did\")\nlibrary(\"broom\")\nlibrary(\"fixest\")\nlibrary(\"ggplot2\")\nlibrary(\"data.table\")\n\nsimulation6 = function() {\n  dat = CJ(firm = 1:1000, year = 1980:2015)     [\n    , time_fe := rnorm(1, sd = .5), by = \"year\"][\n    , unit_fe := rnorm(1, sd = .5), by = \"firm\"][\n    , state := sample(1:50, 1), by = \"firm\"    ]\n\n  setkey(dat, state, firm, year)\n\n  treatment_groups = data.table(\n    state = c(1, 18, 35),\n    cohort = c(1989, 1998, 2007),\n    hat_gamma = c(.5, .3, .1))\n  dat = treatment_groups[dat, roll = TRUE, on = \"state\"]\n\n  dat                                                [\n    , treat  := as.numeric(year >= cohort)          ][\n    , gamma  := rnorm(.N, mean = hat_gamma, sd = .2)][\n    , tau    := fifelse(treat == 1, gamma, 0)       ][\n    , cumtau := cumsum(tau), by = \"firm\"            ][\n    , error  := rnorm(.N, 0, .5)                    ][\n    , y := unit_fe + time_fe + cumtau + error       ][\n    , time_to_treat := year - cohort                ]\n\n  return(dat)\n}\n\ndat = simulation6()\n", block: true, lang: "r"))

= Estimation
<estimation>
With the dataset in hand, we use the `fixest` package to estimate a TWFE
model in which the treatment indicator is interacted with both
time-to-treatment dummies and cohort dummies:

#calepin_runtime.chunk_from_raw_plain("r", raw("etwfe = feols(y ~ treat : factor(time_to_treat) : factor(cohort) | firm + year, data = dat)\n\n# Clean the results\netwfe = as.data.table(tidy(etwfe))\netwfe = etwfe[\n    , .(term = term, etwfe = estimate)][\n    , group := as.numeric(gsub(\".*cohort.\", \"\", term))][\n    , year := as.numeric(gsub(\".*time_to_treat.(\\\\d+).*\", \"\\\\1\", term)) + group][\n    , .(group, year, etwfe)]\n", block: true, lang: "r"))

We use the `did` package to apply the Callaway and Sant'Anna (2021)
strategy to estimate group-time ATT:

#calepin_runtime.chunk_from_raw_plain("r", raw("csa = att_gt(\n    yname = \"y\",\n    gname = \"cohort\",\n    idname = \"firm\",\n    tname = \"year\",\n    control_group = \"notyettreated\",\n    data = dat)\n\n# Clean the results\ncsa = data.table(group = csa$group, year = csa$t, csa = csa$att)\n", block: true, lang: "r"))

Finally, we merge the results from those two strategies and plot
group-time ATT estimates across time for two cohorts:

#calepin_runtime.chunk_from_raw_plain("r", raw("# merge the TWFE and CSA results\nresults = merge(etwfe, csa, by = c(\"group\", \"year\"))\ncolnames(results) = c(\"Cohort\", \"Year\", \"TWFE w/ interactions\", \"CSA (2021)\")\nresults[, Cohort := factor(Cohort)]\n\ndat_plot = melt(results, id.vars = c(\"Cohort\", \"Year\"))\nggplot(dat_plot, aes(Year, value, color = variable, linetype = Cohort)) +\n  geom_line(size = 1.4) +\n  theme_minimal() +\n  labs(x = \"Year\", y = \"ATT\", color = \"Estimator\", linetype = \"Cohort\")\n", block: true, lang: "r"))

The estimates are so similar that lines are hard to distinguish
visually. But we can see how close the two sets of results really are by
plotting them against each other:

#calepin_runtime.chunk_from_raw_plain("r", raw("ggplot(results, aes(`TWFE w/ interactions`, `CSA (2021)`, color = Cohort)) +\n  geom_point(size = 2) +\n  geom_abline(intercept = 0, slope = 1) +\n  labs(title = \"On the 45 degree line, estimates of the group-time ATT\\nare identical under the two strategies.\") +\n  theme_minimal()\n", block: true, lang: "r"))

That's all I have to show you today. To reiterate, there is a bunch more
stuff in the Wooldridge paper and, frankly, I haven't digested all of it
yet. Make sure you click on the links above to learn more, and get in
touch with if you want to share your different interpretation, or if you
feel like different points should have been emphasized.

= More on the Baker simulation
<more-on-the-baker-simulation>
== Simulated data
<simulated-data>
Adapted from Baker via Chabé-Ferret:

\/https:/\/chabefer.github.io/STCI/NE.html\#difference-in-differences-with-instrumental-variables

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\nlibrary(fixest)\nlibrary(broom)\nlibrary(tidyverse)\nlibrary(ggokabeito)\ntheme_set(theme_minimal())\nscale_colour_discrete <- scale_colour_okabe_ito\nscale_fill_discrete <- scale_fill_okabe_ito\n\n# set seed\nset.seed(20200403)\n# Fixed Effects ------------------------------------------------\n# unit fixed effects\nunit <- tibble(\nunit = 1:1000, \nunit_fe = rnorm(1000, 0, 1),\n# generate state\nstate = sample(1:40, 1000, replace = TRUE),\n# generate treatment effect\nmu = rnorm(1000, 0.3, 0.2))\n\n# year fixed effects \nyear <- tibble(\nyear = 1980:2010,\nyear_fe = rnorm(31, 0, 1))\n\n# Trend Break -------------------------------------------------------------\n# Put the states into treatment groups\ntreat_taus <- tibble(\n  # sample the states randomly\n  state = sample(1:40, 40, replace = FALSE),\n  # place the randomly sampled states into five treatment groups G_g\n  cohort_year = sort(rep(c(1982, 1991, 1998, 2004), 10)))\n\n# make main dataset\n# full interaction of unit X year \ndat <- expand_grid(unit = 1:1000, year = 1980:2010) %>% \n  left_join(., unit, by = \"unit\") %>% \n  left_join(., year, by = \"year\") %>% \n  left_join(., treat_taus, by = \"state\") %>% \n  # make error term and get treatment indicators and treatment effects\n  mutate(error = rnorm(31000, 0, 0.5),\n         treat = ifelse(year >= cohort_year, 1, 0),\n         tau = ifelse(treat == 1, mu, 0)) %>% \n  # calculate cumulative treatment effects\n  group_by(unit) %>% \n  mutate(tau_cum = cumsum(tau)) %>% \n  ungroup() %>% \n  # calculate the dep variable\n  mutate(dep_var = unit_fe + year_fe + tau_cum + error,\n         w = as.numeric(year >= cohort_year))\n", block: true, lang: "r"))

== Model
<model>
Adapted from Wooldridge (2021)

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\nmod <- feols(dep_var ~\n             w : i(cohort_year, i.year) +\n             i(year) |\n             unit,\n             data = dat)\n", block: true, lang: "r"))

== Results
<results>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\ncohorts <- c(as.character(sort(unique(dat$cohort_year))), NA)\n\nres <- mod %>%\n    # extract\n    tidy(conf.int = TRUE) %>%\n    # ignore year dummies\n    filter(grepl(\"^w\", term)) %>%\n    # cleanup\n    separate(term, sep = \"::\", into = c(NA, \"cohort\", \"year\")) %>%\n    mutate(cohort = gsub(\":.*\", \"\", cohort),\n           year = as.numeric(year),\n           time_to_treatment = year - as.numeric(cohort)) %>%\n    # ATTs are available for a cohort only until the next cohort gets treated\n    mutate(cohort_next = as.numeric(cohorts[match(cohort, cohorts) + 1])) %>%\n    filter(year < cohort_next)\n\nggplot(res, aes(x = time_to_treatment,\n                y = estimate,\n                ymin = conf.low,\n                ymax = conf.high,\n                color = cohort)) +\n    # Baker simulation:\n    # tau is a random variable equal with mean 0.3\n    # cumsum(tau) = ATT\n    geom_abline(intercept = .3, slope = .3) +\n    geom_pointrange() +\n    labs(x = \"Time to treatment\",\n         y = \"ATT\",\n         color = \"Cohort\",\n         title = \"Group-Time ATTs estimated using TWFE & Interactions.\",\n         subtitle = \"The black line shows the truth.\")\n", block: true, lang: "r"))

Notes:

- The ATTs for the final cohort (2004) are not identified.
- We only get Group-Time ATTs for group #emph[j] for the years before
  the next cohort gets treated. This explains why there are more
  estimates for certain cohorts in the Figure above.
