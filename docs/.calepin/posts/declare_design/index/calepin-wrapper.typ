#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "742d0a55cbc1df0c-1349cde127705c16"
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

#set document(title: [Simulation-based power calculations and model assessment with R and DeclareDesign], author: "Vincent Arel-Bundock")
#metadata((title: "Simulation-based power calculations and model assessment with R and DeclareDesign", author: "Vincent Arel-Bundock", date: "2021-02-04", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Simulation-based power calculations and model assessment with R and DeclareDesign
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nlibrary(future.apply)\nplan(multicore, workers = 7)\n", block: true, lang: "r"))

The `DeclareDesign` package for `R` is a flexible tool to
#emph[describe] the elements of a research design, and to #emph[assess]
the properties of that design using simulations (power, coverage, etc.).

The authors of this package clearly put in a lot of effort to document
their work. Make sure you
#link("https://declaredesign.org/")[visit their website] and the
#link("https://declaredesign.org/r/designlibrary/")[examples library]
for an in-depth treatment. Also, check out \@BlaCooCopHum2019 for a more
conceptual treatment of the `DeclareDesign` approach.

The present notebook has four goals:

+ Explain how to use the `DeclareDesign` package for `R` to conduct
  simulation-based power analyses and model assessments.
+ Show how to easily compare the performance of several estimators and
  sampling strategies.
+ Work through 3 detailed examples: Two-Arm Trial, Blocking
  vs.~Adjusting, and Cluster Sampling.
+ Illustrate how users can use "custom" estimators and estimands.

= A modular approach
<a-modular-approach>
`DeclareDesign` offers a modular "grammar" to encode the core features
of a research design: data generating process, treatment assignment,
sampling scheme, estimands, and estimators. Each of these features is
specified using a distinct function from the `declare_*` family. This
modular design is powerful, because it allows us to swap out parts of a
research design to, for example, compare the power of different sampling
schemes while keeping everything else constant.

In this notebook, we will use several `declare_*` functions. Their names
are self-explanatory:

- `declare_population`
- `declare_potential_outcomes`
- `declare_inquiry`
- `declare_assignment`
- `declare_sampling`
- `declare_estimator`

Technical note: the `declare_*` functions are in fact "function
factories." They do not simulate data themselves, but rather produce
subsidiary functions that we can call repeatedly to simulate data. This
sounds a bit weird, but the examples below should clarify things.

= Two-arm design
<two-arm-design>
This section illustrates how `DeclareDesign` works in a simple two-arm
experimental design with outcome $Y$, treatment $Z$, covariate $W$, and
noise $e$.

To begin, we use the `declare_population` function to define the basic
structure of the dataset, and to generate exogenous variables. The
`declare_population` function can create hierarchical data (e.g., cities
in counties, or time in unit), but here we build a flat dataset with 100
observations:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(DeclareDesign)\nlibrary(tidyverse)\nset.seed(924033)\n\npopulation = declare_population(\n  N = 100, \n  e = rnorm(N),\n  W = rnorm(N))\n", block: true, lang: "r"))

The code above called the `declare_population` function and assigned the
result to a new object called `population`. This new object is itself a
function that can be used to simulate data. Every time we call
`population()`, we get a new simulated dataset of 100 observations with
different numerical values for $e$ and $W$:

#calepin_runtime.chunk_from_raw_plain("r", raw("population() %>% \n  head()\n", block: true, lang: "r"))

The next step is to assign units to different treatment conditions using
`declare_assignment`. This function can randomize treatment in a variety
of ways, with blocks, clusters, factorial, or multi-arm designs. Here,
we use simple random assignment with a 45% probability of receiving
treatment $Z = 1$:

#calepin_runtime.chunk_from_raw_plain("r", raw("assignment = declare_assignment(Z = conduct_ra(N = N, prob = 0.45))\n", block: true, lang: "r"))

We have now defined a new function called `assignment`. Every time we
call it, we obtain a new simulated dataset with randomly assigned $Z$
treatment:

#calepin_runtime.chunk_from_raw_plain("r", raw("population() %>% \n  assignment() %>%\n  head()\n", block: true, lang: "r"))

To define the potential outcomes, we use `declare_potential_outcomes`.
This function takes two main arguments: (1) a formula to link treatment,
exogenous variables, and potential outcomes; and (2) the list of
conditions that we want to consider. In principle, we could consider
several conditions (and their interactions) in some kind of factorial
design. Here we only consider treatment $Z in { 0\,1 }$ in a linear data
generating process:

$ Y = 0.31416 dot.op X + W + e\, $

#calepin_runtime.chunk_from_raw_plain("r", raw("potential_outcomes = declare_potential_outcomes(\n  Y ~ 0.31416 * Z + W + e,\n  conditions = list(Z = 0:1)\n)\n\npopulation() %>% \n  assignment() %>%\n  potential_outcomes() %>%\n  head()\n", block: true, lang: "r"))

Our data generation process is now fully specified. Now, we need to
declare the estimand, that is, the quantity that we are trying to
estimate. To do this, we use the `declare_inquiry` function.

Technical note: `declare_inquiry` evaluates in the scope of an input
data frame called `data`, so we can take the average difference without
having to use `$`.

#calepin_runtime.chunk_from_raw_plain("r", raw("inquiry = declare_inquiry(\n  mean(Y_Z_1 - Y_Z_0)) \n\npopulation() %>% \n  assignment() %>%\n  potential_outcomes() %>% \n  inquiry()\n", block: true, lang: "r"))

The last thing we need to define is the estimation strategy using
`declare_estimator`. This function is flexible enough to accomodate
pretty much any estimator (see the last section of this notebook). Here,
we will use the `lm` model from Base `R`:

#calepin_runtime.chunk_from_raw_plain("r", raw("estimator = declare_estimator(\n  formula = Y ~ Z, \n  model = lm)\n", block: true, lang: "r"))

It's now time for the big payoff! We can chain all our functions to run
a simulation, power analysis, and model assessment automatically:

#calepin_runtime.chunk_from_raw_plain("r", raw("design = population +\n         assignment +\n         potential_outcomes +\n         declare_reveal(Y, Z) +\n         inquiry +\n         estimator\n\ndiagnose_design(design)\n", block: true, lang: "r"))

Our simulation suggests power and coverage of about 0.20 and 0.95 (for
$alpha = 0.05$).

Here's a compact version of what we have done so far:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\ndesign = \n  declare_population(N = 100, e = rnorm(N), W = rnorm(N)) +\n  declare_assignment(assignment_variable = \"Z\", prob = 0.45) +\n  declare_potential_outcomes(Y ~ 0.31416 * Z + W + e) +\n  declare_inquiry(mean(Y_Z_1 - Y_Z_0)) +\n  declare_estimator(formula = Y ~ Z, model = lm)\n\ndiagnose_design(design)\n", block: true, lang: "r"))

= Comparing estimators
<comparing-estimators>
One benefit of the modular `DeclareDesign` approach is that we can
easily compare different estimators. For instance, to see what happens
when I adjust for $W$ (a cause of outcome $Y$), I define a new estimator
and simply add it to the chain:

#calepin_runtime.chunk_from_raw_plain("r", raw("estimator = declare_estimator(\n  formula = Y ~ Z, \n  model = lm, \n  label = \"LM\")\n\nestimator_w = declare_estimator(\n  formula = Y ~ Z + W, \n  model = lm, \n  label = \"LM w/ W\")\n\ndesign = population +\n         assignment +\n         potential_outcomes +\n         declare_reveal(Y, Z) +\n         inquiry +\n         estimator +\n         estimator_w\n\ndiagnose_design(design)\n", block: true, lang: "r"))

Controlling for $W$ increases power and decreases RMSE.

= Blocking vs.~adjusting
<blocking-vs.-adjusting>
In experimental settings, researchers often try to improve the precision
of their estimates by using "block" randomization or by adjusting for
pre-treatment covariates in a regression framework. We can use
`DeclareDesign` to compare those two strategies in a two-arm design with
outcome $Y$, treatment $Z in { 0\,1 }$, blocking covariate
$W in { 0\,1 }$ and noise $e$.

First, we declare the data generation mechanism and estimand:

#calepin_runtime.chunk_from_raw_plain("r", raw("population = declare_population(\n  N = 1000,\n  W = rbinom(N, 1, .5),\n  e = rnorm(N))\n\n\npotential_outcomes = declare_potential_outcomes(\n  Y ~ 0.31416 * Z + 2 * W + e)\n\nestimand = declare_inquiry(\n  mean(Y_Z_1 - Y_Z_0))\n", block: true, lang: "r"))

Second, we declare two alternative assignment mechanisms: blocking
vs.~no blocking.

#calepin_runtime.chunk_from_raw_plain("r", raw("assignment = declare_assignment(\n  Z = conduct_ra(N = N, prob = .5))\n\nassignment_block = declare_assignment(\n  Z = block_ra(blocks = W, prob = .5))\n", block: true, lang: "r"))

Third, we declare two alternative estimators: linear regression models
with or without control for $W$.

#calepin_runtime.chunk_from_raw_plain("r", raw("estimator = declare_estimator(\n  formula = Y ~ Z, \n  model = lm, \n  label = \"LM\")\n\nestimator_control = declare_estimator(\n  formula = Y ~ Z + W, \n  model = lm, \n  term = \"Z\", \n  label = \"LM + control\")\n", block: true, lang: "r"))

Finally, we combine all the steps to create two distinct designs:
`design` and `design_block`. Since the two designs are identical except
for one "step," we use the `replace_step` function to avoid code
duplication:

#calepin_runtime.chunk_from_raw_plain("r", raw("design = population +\n         assignment + \n         potential_outcomes +\n         declare_reveal(Y, Z) +\n         estimand +\n         estimator +\n         estimator_control\n\ndesign_block = replace_step(\n  design, assignment, assignment_block)\n", block: true, lang: "r"))

At this stage, we could use the `diagnose_design` function to compare
power, coverage and other diagnostics. A useful alternative is to run
the simulations with `simulate_design`, and to plot the results with
`ggplot2`:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| fig-width: 100%\n#| fig-device-aspect: .3\nsims = simulate_design(design, design_block) \n\nggplot(sims, aes(estimate)) +\n  geom_histogram() +\n  geom_vline(xintercept = 0.31416, color = \"red\") +\n  facet_grid(~design + estimator) +\n  theme_minimal()\n", block: true, lang: "r"))

The histograms show that simulations are more spread-out (i.e., less
precise) in the left-most panel, which is the design with linear
regression, no blocking, and no adjustement. In this context, it seems
useful to block or adjust.

= Cluster sampling design
<cluster-sampling-design>
This example is copied almost line-for-line from the
#link("https://declaredesign.org/r/designlibrary/")[DeclareDesign library.]
I think it is useful to describe it here as a contrast to the other
examples.

We want to estimate the mean of an outcome $Y$ in some large population
(e.g., the population of Canada). For practical reasons, we cannot take
a simple random sample. Instead, we draw a sample of 600 subjects in two
steps:

+ Sample 30 clusters from the larger populations (e.g., 30 districts).
+ Sample 20 subjects within each cluster.

One problem with this strategy is that observations on $Y$ might be
correlated within clusters. To simulate this, we use `draw_normal_icc`
to create a latent outcome variable with intra-cluster correlation, and
`draw_ordered` to convert the latent into an ordinal variable. We also
use the `add_level` function to create a nested data structure.

#calepin_runtime.chunk_from_raw_plain("r", raw("population_total = declare_population(\n  block = add_level(N = 1),\n  cluster = add_level(N = 1000),\n  subject = add_level(\n    N = 50,\n    latent = draw_normal_icc(mean = 0, N = N, clusters = cluster, ICC = 0.5),\n    Y = draw_ordered(x = latent, breaks = qnorm(seq(0, 1, length.out = 10)))))\n\npopulation_total() %>% \n  head\n\npopulation_total() %>%\n  nrow\n", block: true, lang: "r"))

Our total population has 50000 observations: 1000 clusters of 50
individuals.

In this application, we want to treat the total population as
#emph[fixed], and to simulate what happens when different clusters are
sampled. To do this, we create a single data.frame to hold
population-level information. Then, we tell the `declare_population`
function to draw from that fixed population:

#calepin_runtime.chunk_from_raw_plain("r", raw("population_fixed = population_total()\n\npopulation = declare_population(\n  data = population_fixed)\n", block: true, lang: "r"))

We declare the two stages of our sampling strategy using the
`declare_sampling` function. When we apply those two stages to a
simulated data, we obtain a dataset with 600 observations (30 clusters
and 20 subjects per cluster):

#calepin_runtime.chunk_from_raw_plain("r", raw("sampling_stage1 <- declare_sampling(\n  Population = draw_rs(N = N, strata = block, clusters = cluster, n = 30),\n  filter = Population == 1)\n\nsampling_stage2 <- declare_sampling(\n  Cluster = draw_rs(N = N, strata = cluster, n = 20),\n  filter = Cluster == 1)\n\npopulation() %>%\n  sampling_stage1 %>%\n  sampling_stage2 %>%\n  nrow\n", block: true, lang: "r"))

We wish to estimate the mean of outcome $Y$:

#calepin_runtime.chunk_from_raw_plain("r", raw("estimand = declare_inquiry(\n  mean(Y), label = \"Ybar\")\n", block: true, lang: "r"))

Finally, we check the coverage of confidence intervals computed using
classical or clustered standard errors.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-width: 100%\n#| fig-device-aspect: .5\nestimator_cluster = declare_estimator(\n  formula = Y ~ 1, \n  model = lm_robust, \n  clusters = cluster,\n  label = \"Clustered\")\n\nestimator_classical = declare_estimator(\n  formula = Y ~ 1, \n  model = lm,\n  label = \"Classical\")\n\ndesign = \n  population + \n  sampling_stage1 + \n  sampling_stage2 + \n  estimand + \n  estimator_classical + \n  estimator_cluster\n\nsim = simulate_design(design)\n\nsim %>%\n  mutate(Covered = conf.low < 5 & conf.high > 5) %>%\n  arrange(estimator, conf.low) %>%\n  mutate(sim_ID = factor(sim_ID, unique(sim_ID))) %>%\n  ggplot(aes(x = sim_ID, ymin = conf.low, ymax = conf.high, color = Covered)) +\n    geom_linerange() +\n    geom_hline(yintercept = 5, color = \"red\") +\n    facet_wrap(~estimator) +\n    theme_minimal() +\n    theme(axis.text.x = element_blank(),\n          axis.ticks.x = element_blank(),\n          panel.grid = element_blank()) +\n    scale_colour_grey() +\n    xlab(\"500 Simulations\")\n", block: true, lang: "r"))

= Custom estimands and estimators
<custom-estimands-and-estimators>
Above, we saw how to use built-in estimation and estimand functions from
the `DeclareDesign` package. Now, we'll see how to easily define custom
estimands and estimators.

This function has a nice shortcut syntax, but to properly understand
what it does, I think it is useful to use the more flexible (and
verbose) `handler` argument.

The `handler` argument accepts a function that takes our simulated
dataset as a `data.frame`, and returns a `data.frame` with two entries.
Here, the "handler" takes `data` and calcualtes the average of the
difference between potential outcomes. This is the average treatment
effect that we ultimately want to estimate:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nestimand = declare_inquiry(\n  handler = function(data) {\n    data.frame(\n      estimand_label = \"ATE\",\n      estimand = mean(data$Y_Z_1 - data$Y_Z_0)\n    )\n  },\n  label = \"ATE\")\n", block: true, lang: "r"))

The "handler" argument of the `declare_estimator` function accepts a
simulated dataset, and returns a `data.frame` that conforms to the
#link("https://broom.tidymodels.org/")[tidy `broom` package format.]
This is nice, because it means that `DeclareDesign` can easily
accomodate pretty much any estimation strategy.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nestimator = declare_estimator(\n  handler = label_estimator(function(data) {\n    mod = lm(Y ~ Z, data)\n    out = broom::tidy(mod, conf.int = TRUE)\n    out[out$term == \"Z\",]\n  }),\n  label = \"LM\")\n", block: true, lang: "r"))

These functions can be plugged in to any of the workflows described
above and should work immediately. I hope these examples make clear that
`DeclareDesign` can accept pretty much any estimator or quantity of
interest.
