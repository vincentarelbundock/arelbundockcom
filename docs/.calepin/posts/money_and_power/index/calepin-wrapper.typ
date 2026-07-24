#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "1c073b54c4a317c6-1349cde127705c16"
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

#set document(title: [Sample Size Calculations in `R`: Money vs. Power], author: "Vincent Arel-Bundock")
#metadata((title: "Sample Size Calculations in `R`: Money vs. Power", author: "Vincent Arel-Bundock", date: "2024-11-29", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Sample Size Calculations in `R`: Money vs. Power
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nknitr::opts_chunk$set(warning = FALSE)\noptions(marginaleffects_print_style = \"data.frame\")\noptions(width = 200)\nlibrary(future)\nlibrary(DeclareDesign)\nlibrary(ggplot2)\nplan(multisession)\ndiagnose_design = function(...) {\n  DeclareDesign::diagnose_design(..., sims = 500, bootstrap_sims = 0)\n}\ntheme_set(theme_bw())\n", block: true, lang: "r"))

My colleagues and I have argued that
#link("https://doi.org/10.31219/osf.io/7vy2f")[Quantitative Research in Political Science is Greatly Underpowered].
Since we posted that paper, a lot of colleagues have asked me how big
their sample needs to be to have sufficient statistical power. How many
observations must one collect to have a good chance of rejecting the
null hypothesis where it is false?

As always with such questions, the answer is: it depends. In theory, the
appropriate sample size for a research project depends on the strength
of the effect, the measurement instrument, the amount of noise, and
numerous other features of the research design.

In practice, though, my honest answer to the "how big?" question is
usually: "You need a bigger sample than you can afford." Since the
binding constraint in research design is often funding, I would argue
that it is crucial to tackle this problem head-on, and integrate cost
explicitly in sample size calculations and power analyses.

In this post, I illustrate how researchers can study the trade-off
between money and power in research design. To do this, we will use the
`DeclareDesign` package for `R`.

#link("https://declaredesign.org/")[`DeclareDesign` is an extremely powerful package]
to conduct simulations and assess the properties of a research design:
power, bias, RMSE, etc. The amount of flexibility afforded by
`DeclareDesign` is impressive, but it necessarily comes with some
complexity. To people like me, that complexity can feel intimidating.

This notebook strips out most of the package's bells and whistles, and
uses only its most basic functionality. I hope it will serve as both a
self-contained introduction to `DeclareDesign`, and as a case study on
the trade-off between money and power in research design.

Before jumping in, we load some `R` packages.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\n#| message: false\nlibrary(MASS)\nlibrary(ggplot2)\nlibrary(fabricatr)\nlibrary(patchwork)\nlibrary(DeclareDesign)\nlibrary(marginaleffects)\n", block: true, lang: "r"))

== Two-Arm Randomized Controlled Trial
<two-arm-randomized-controlled-trial>
The first data generating process that we consider is an ultra-simple
randomized experiment with binary treatment $D$, outcome $Y$, and noise
$epsilon$.

$ Y = beta_0 + beta_1 D + epsilon $ {\#eq-two-arm}

Our objective is to estimate the treatment effect $beta_1$, and to see
how the statistical power of our research design varies as a function of
sample size and treatment effects size.

To simulate data that conform to \@eq-two-arm, we call the
`declare_model()` function. `declare_model()` is a convenience wrapper
around the `fabricate()` function from
#link("https://declaredesign.org/r/fabricatr/")[the `fabricatr` package].
It allows researchers to simulate very complex datasets, with
hierarchical structures, weird sampling strategies, and complex
treatment assignment schemes (e.g., blocks and/or clusters). In our
case, the DGP is so simple that the code below is self-explanatory.

#calepin_runtime.chunk_from_raw_plain("r", raw("sample_size = 100\ntreatment_effect = 0.2\n\ndgp = declare_model(\n  N = sample_size,\n\n  # standard normal noise\n  e = rnorm(N, mean = 0, sd = 1),\n\n  # random dummy treatment with equal probability of treatment and control\n  D = rbinom(N, size = 1, prob = 0.5),\n\n  # intercept\n  b0 = 0,\n\n  # outcome equation\n  Y = b0 + treatment_effect * D + e\n)\n", block: true, lang: "r"))

Our ultimate goal is to study how the statistical power of the research
design varies when the sample size and treatment effect change. In
`DeclareDesign`, the parameters that we intend to vary---like the
`sample_size` and `treatment_effect` variables---must be defined
#emph[before] and #emph[outside] the `declare_model()` call. See the
code block above for an example.

`declare_model()` is what we call a "function factory": it is a function
that returns another function. Indeed, the `dgp` object that we created
above can be called repeatedly to simulate new datasets from the same
DGP.

Three rows from one simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("d = dgp()\nhead(d, 3)\n", block: true, lang: "r"))

Three different rows from another simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("d = dgp()\nhead(d, 3)\n", block: true, lang: "r"))

Now, we define a `fit()` function:

- Input:
  - Data frame called `data`
- Output:
  - 1-row data frame with mandatory and optional columns.
    - Mandatory: `term`, `estimate`
    - Optional: `std.error`, `conf.low`, `conf.high`, `p.value`, `cost`,
      etc.

The `fit()` function defined below accepts a data frame, fits a linear
regression model, and return a 1-row data frame as results.

#calepin_runtime.chunk_from_raw_plain("r", raw("fit = function(data) {\n  model = lm(Y ~ D, data = data)\n  out = data.frame(\n    \"term\" = \"OLS\",\n    \"estimate\" = coef(model)[\"D\"]\n  )\n  return(out)\n}\n\n# simulate\nd = dgp()\n\n# estimate\nfit(d)\n", block: true, lang: "r"))

Instead of extracting the estimates from the `lm()` model manually, we
can use the `avg_comparisons()` function from the `marginaleffects`
package. In this simple model, the estimate produced by
`avg_comparisons()` will identical to the coefficient estimated by OLS.
In more complex models, with interactions or non-linear components,
`avg_comparisons()` will be a convenient way to estimate the average
treatment effect (ATE), and to return results in the "tidy" format
required by `DeclareDesign`.

#calepin_runtime.chunk_from_raw_plain("r", raw("fit = function(data) {\n  model = lm(Y ~ D, data = data)\n  out = marginaleffects::avg_comparisons(model, variables = \"D\")\n  return(out)\n}\n\nfit(d)\n", block: true, lang: "r"))

Now, we use `DeclareDesign` to create an `R` object that represents a
complete "research design". This object is created by "adding" or
"chaining" together calls to different `DeclareDesign` functions, using
the `+` operator. In particular, we will call three functions:

+ `declare_model()`
  - Data generating process
+ `declare_inquiry()`
  - True value of the quantity of interest
+ `declare_estimator()`
  - Estimation procedure

Finally, once we have defined the research design, we can call the
`diagnose_design()` function to assess its properties. This function
will run simulations, estimate the treatment effect, and compute power,
bias, etc.

Putting it all together:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(DeclareDesign)\nlibrary(marginaleffects)\n\nsample_size = 100\ntreatment_effect = 0.2\n\ndgp = declare_model(\n  N = sample_size,\n  e = rnorm(N, mean = 0, sd = 1),\n  D = rbinom(N, size = 1, prob = 0.5),\n  Y = treatment_effect * D + e\n)\n\nestimator = declare_estimator(handler = \n  function(data) {\n    model = lm(Y ~ D, data = data)\n    out = marginaleffects::avg_comparisons(model, variables = \"D\")\n    return(out)\n  }\n)\n\ntruth = declare_inquiry(ATE = treatment_effect)\n\ndesign = dgp + estimator + truth\n\ndiagnose_design(design)\n", block: true, lang: "r"))

These simulation results suggest that our estimation strategy yields
unbiased estimates. Unfortunately, the statistical power of our research
design is #emph[very] low.

== Comparing DGPs
<comparing-dgps>
The statistical power of the research design we studied in the previous
section is woefully low. To increase the power, we can increase the
sample size, the treatment effect, or both.

To see this, we use the `redesign()` function from `DeclareDesign` to
create a list of new research designs, with different combinations of
effect and sample sizes. We then call the `diagnose_design()` function
to compare the power of the different research designs.

#calepin_runtime.chunk_from_raw_plain("r", raw("design_list = redesign(design,\n  sample_size = c(100, 500),\n  treatment_effect = c(0.2, 0.5)\n)\n\ndiagnose_design(design_list)\n", block: true, lang: "r"))

Clearly, designs with larger effect and/or sample sizes are better
powered.

== Comparing estimators
<comparing-estimators>
The data generating process that we consider follows this equation:

$ Y = beta_0 + beta_1 D + beta_2 X_1 + beta_3 X_3 + epsilon\, $

where $Y$ is the outcome, $D$ a randomized binary treatment, $X_1$ and
$X_2$ are covariates drawn from a multivariate normal distribution, and
$epsilon$ is a standard normal noise term.

#calepin_runtime.chunk_from_raw_plain("r", raw("sample_size = 100\ntreatment_effect = 0.2\n\ndgp = declare_model(\n  N = sample_size,\n  e = rnorm(N, mean = 0, sd = 1),\n  D = rbinom(N, size = 1, prob = 0.5),\n\n  # random normal covariates\n  fabricatr::draw_multivariate(c(X1, X2) ~ MASS::mvrnorm(\n    n = N,\n    mu = c(0, 0),\n    Sigma = matrix(c(1, 0.5, 0.5, 1), 2, 2)\n  )),\n\n  Y = 1 + treatment_effect * D + 1 * X1 + 1 * X2 + e\n)\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("fit = function(data) {\n  # Linear model with regression adjustement for covariates\n  adjusted =  lm(Y ~ D * (X1 + X2), data = data)\n  adjusted = marginaleffects::avg_comparisons(adjusted, variables = \"D\", vcov = \"HC3\")\n\n  # Linear model with a single binary predictor\n  unadjusted =  lm(Y ~ D, data = data)\n  unadjusted = marginaleffects::avg_comparisons(unadjusted, variables = \"D\", vcov = \"HC3\")\n\n  # Combine the results\n  out = rbind(adjusted, unadjusted)\n\n  # Label the results\n  out$term = c(\"Adjusted\", \"Unadjusted\")\n  return(out)\n}\n", block: true, lang: "r"))

We can fit this model directly to the output of `dgp()`:

#calepin_runtime.chunk_from_raw_plain("r", raw("dgp() |> fit()\n", block: true, lang: "r"))

And we can diagnose the research design as before:

#calepin_runtime.chunk_from_raw_plain("r", raw("truth = declare_inquiry(ATE = treatment_effect)\nestimators = declare_estimator(handler = fit)\ndesign = dgp + truth + estimators\ndiagnose_design(design)\n", block: true, lang: "r"))

== Cost (\$) vs.~Power
<cost-vs.-power>
In practice, the main constraint on research design is often the budget.
To assess the trade-off between statistical power and cost, we start
with the same data generating process as before:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(DeclareDesign)\nlibrary(marginaleffects)\n\nsample_size = 100\ntreatment_effect = 0.2\n\ndgp = declare_model(\n  N = sample_size,\n  e = rnorm(N, mean = 0, sd = 1),\n  D = rbinom(N, size = 1, prob = 0.5),\n  Y = treatment_effect * D + e\n)\n", block: true, lang: "r"))

Now, we modify the `declare_estimator()` call used above, by adding a
new column called `cost` to the output data frame. For each simulated
dataset, this function will compute the total cost of data collection
based on:

- Fixed data collection costs: 1000\$
- Marginal cost of a unit in the treatment group: 10\$
- Marginal cost of a unit in the control group: 5\$

The cost of data collection will vary from dataset to dataset, depending
on the number of units assigned to the treatment and control groups, and
depending on the size of the datset we collect.

#calepin_runtime.chunk_from_raw_plain("r", raw("estimator = declare_estimator(handler = \n  function(data) {\n    # average treatment effect\n    model = lm(Y ~ D, data = data)\n    out = marginaleffects::avg_comparisons(model, variables = \"D\")\n\n    # fixed cost\n    fixed = 1000\n\n    # marginal cost\n    marginal_0 = 5\n    marginal_1 = 10\n\n    # total cost\n    out$cost = fixed + sum(ifelse(data$D == 1, marginal_1, marginal_0))\n\n    return(out)\n  }\n)\n", block: true, lang: "r"))

Our goal is to contrast the statistical power of a design, to the
maximum cost of dataset collection, for a range of potential sample
sizes. `DeclareDesign` does not have a cost calculator built-in, so we
must define one. In the language of `DeclareDesign`, the cost calculator
is called a "diagnosand", that is, a feature of the research design that
we wish to diagnose.

To define diagnosands, we use the `declare_diagnosands()` function.

#calepin_runtime.chunk_from_raw_plain("r", raw("diagnosands = declare_diagnosands(\n  power = mean(p.value <= 0.05),\n  cost = max(cost)\n)\n", block: true, lang: "r"))

Finally, we build the design as before, and run simulations for many
sample sizes.

#calepin_runtime.chunk_from_raw_plain("r", raw("truth = declare_inquiry(ATE = treatment_effect)\n\ndesign = dgp + estimator + truth\n\ndesign_list = redesign(\n  design, \n  sample_size = round(seq(100, 3000, length.out = 25))\n)\n\nresults = diagnose_design(design_list, diagnosands = diagnosands)\n\np = results$diagnosands_df\n\npar(mfrow = 1:2)\nplot(power ~ sample_size, data = p, type = \"l\")\nplot(cost ~ sample_size, data = p, type = \"l\")\n", block: true, lang: "r"))

This graph shows that the costs increase linearly in sample size, but
that the gains in terms of statistical power flatten out. After about
1500 observations, statistical power does not increase much anymore,
even if we pour more money into data collection.
