#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "23c65330bff5ca4c-1349cde127705c16"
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

#set document(title: [Marginal Structural Models: A Simulation With `R` and `data.table`], author: "Vincent Arel-Bundock")
#metadata((title: "Marginal Structural Models: A Simulation With `R` and `data.table`", author: "Vincent Arel-Bundock", date: "2021-01-15", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Marginal Structural Models: A Simulation With `R` and `data.table`
Andrew Heiss recently published a series of
#link("https://www.andrewheiss.com/blog/2020/12/03/ipw-tscs-msm/")[cool blog posts]
about his
#link("https://www.andrewheiss.com/blog/2021/01/15/msm-gee-multilevel/")[exploration of inverse probability weights for marginal structural models (MSM)].
Inspired by his work, I decided to look into this a bit too. This
notebook has four objectives:

+ Replicate the simulation from an article by \@BlaGly2018 who advocate
  the use of MSM for causal inference with panel data.
+ Extend their simulation by adding a simple fixed effects model.
+ Provide well-annotated code for readers who may want to estimate their
  own MSMs.
+ Illustrate an easy way to run simulations in parallel using `R`'s
  `mcMap` function.

This image is taken from \@BlaGly2018 and describes the data generating
process that the authors consider in their simulations:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| fig-width: 85%\n#| fig-align: center\nknitr::include_graphics(\"BlaGly_dag.png\")\n", block: true, lang: "r"))

In this DAG, $Y$ is the dependent variable, $X$ is the explanator, $Z$
is a time-varying confounder, and $U$ is a time-invariant unit-specific
and unmeasured confounder.

Our goal is to estimate two quantities: (1) the lagged effect of
$X_(t - 1)$ on $Y_t$, and (2) the contemporaneous effect of $X_t$ on
$Y_t$. The DAG shows that the former should be zero: there are no arrows
from $X_(t - 1)$ to $Y_t$, except through $X_t$.

As \@BlaGly2018 point out, in order to estimate the effect of $X_t$ on
$Y_t$, we must adjust for $Z_t$, otherwise $U$ will confound the results
(there is a backdoor path through $U$). Unfortunately, when there is a
relationship between $X_(t - 1)$ and $Z_t$ (the red dotted arrow),
adjusting for $Z_t$ also introduces a bias because $Z_t$ is
post-treatment with respect to $X_(t - 1)$. As a result, the standard
autoregressive distributed lag model (ADL) will often produce bad
results.

The solution recommended by \@BlaGly2018 is to use a Marginal Structural
Model (MSM) or a Structural Nested Mean Model (SNMM). The authors do a
good job of describing both approaches, and interested readers should
refer to the article for background. But roughly speaking, the MSM
approach involves estimating a weighted regression model of $Y_t$ on
$X_t$ and $X_(t - 1)$, with weights defined as:

$ w_(i t) = product_(t = 1)^t frac(P\(X_(i t)\|X_(i t - 1)\), P\(X_(i t)\|X_(i t - 1)\,Z_(i t)\,Y_(i t - 1)\)) $

The SNMM approach involves estimating an auxiliary model, using that
model to transform the dependent variable, and then estimating the final
SNMM model (see pp.7-9 or the code below).

To organize our simulation, we will use three functions:

+ `sim`: a function to simulate data that conform to the DAG.
+ `fit`: a function that estimates 5 models and returns the estimated
  effect of $X_(t - 1)$ for each model in a named list.
+ `montecarlo`: a wrapper function that calls both `sim` and `fit`.

This setup will allow us to run simulations in parallel for many
replications and many different data generating processes.

We will use only two packages for this:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\nlibrary(data.table)\nlibrary(ggplot2)\n", block: true, lang: "r"))

= Data simulation
<data-simulation>
The data generating process follows these rules:#footnote[This is a
screenshot from the supplementary materials available at DataVerse.]

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| fig-width: 70%\n#| fig-align: center\nknitr::include_graphics(\"BlaGly_equations.png\")\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\n#| fig-width: 100%\n#| fig-align: center\nsim = function(\n  N       = 10,     # number of units\n  T       = 10,     # number of time periods\n  gamma   = -0.5) { # effect of X on Z\n\n  # hardcoded values from Blackwell and Glynn's replication file\n  mu_1_1   = 0               # effect of X_l1 on Y\n  mu_2_01  = -0.1            # effect of X on Y\n  mu_2_11  = -0.1            # effect of X * X_l1 on Y\n  alpha1 = c(-0.23, 2.5)     # initial value of X\n  alpha2 = c(-1.3, 2.5, 1.5) # subsequent values of X\n\n  # store panel data as a bunch of NxT matrices\n  Y = X = Z = matrix(NA_real_, nrow = N, ncol = T)\n\n  # time invariant unit effects\n  U = rnorm(N, sd = .1)\n  eps1 = .8 + .9 * U\n\n  # first time period of each unit\n  Y_00 = eps1 + rnorm(N, sd = .1)\n  Y_01 = eps1 + mu_2_01 + rnorm(N, sd = .1)\n  Y_10 = Y_11 = Y_00\n  Z[, 1] = 1.7 * U + rnorm(N, .4, .1)\n  X_p = boot::inv.logit(alpha1[1] + alpha1[2] * Z)\n  X[, 1] = rbinom(N, 1, prob = X_p)\n  Y[, 1] = Y_01 * X[, 1] + Y_00 * (1 - X[, 1])\n\n  # recursive data generating process\n  for (i in 2:T) {\n\n    # potential outcomes\n    Y_11 = eps1 + mu_1_1 + mu_2_11 + rnorm(N, sd = .1)\n    Y_10 = eps1 + mu_1_1 + rnorm(N, sd = .1)\n    Y_01 = eps1 + mu_2_01 + rnorm(N, sd = .1)\n    Y_00 = eps1 + rnorm(N, sd = .1)\n\n    # potential confounders\n    Z_1 = 1 * gamma + 0.5 + 0.7 * U + rnorm(N, sd = .1)\n    Z_0 = 0 * gamma + 0.5 + 0.7 * U + rnorm(N, sd = .1)\n    Z[, i] = X[, i - 1] * Z_1 + (1 - X[, i - 1]) * Z_0\n    \n    # treatment\n    X_pr = alpha2[1] + alpha2[2] * Z[, i] + alpha2[3] * Y[, i - 1] + rnorm(N)\n    X[, i] = 1 * (X_pr > 0)\n\n    # outcome\n    Y[, i] = # control\n             Y_00 +\n             # effect of lagged X\n             X[, i - 1] * (Y_10 - Y_00) +\n             # effect of contemporaneous X\n             X[, i] * (Y_01 - Y_00) + \n             # effect of both (TODO: why is it \"-\"?)\n             X[, i - 1] * X[, i] * ((Y_11 - Y_01) - (Y_10 - Y_00)) \n  }\n\n  # reshape and combine matrices\n  out = list(X, Y, Z)\n  for (i in 1:3) {\n    out[[i]] = as.data.table(out[[i]])\n    out[[i]][, unit := 1:.N]\n    out[[i]] = melt(out[[i]], id.vars = \"unit\", variable.name = \"time\")\n    out[[i]] = out[[i]][, time := as.numeric(gsub(\"V\", \"\", time))]\n  }\n  colnames(out[[1]])[3] = \"X\"\n  colnames(out[[2]])[3] = \"Y\"\n  colnames(out[[3]])[3] = \"Z\"\n  out = Reduce(function(x, y) merge(x, y, by = c(\"unit\", \"time\")), out)\n\n  # lags\n  out[, `:=` (\n    Y_l1 = shift(Y),\n    Y_l2 = shift(Y, 2),\n    X_l1 = shift(X),\n    Z_l1 = shift(Z))]\n\n  return(out)\n\n}\n", block: true, lang: "r"))

= Fit function
<fit-function>
We estimate five different models. Four of them were already reported in
the original paper. The last is a simple fixed effects model with a
dummy variable for each unit. In principle, adjusting for unit fixed
effects should close the backdoor through $U$ and reduce bias.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\nfit = function(dat) {\n\n  results = list()\n\n  # 1. ADL (t-1)\n  pols = lm(Y ~ X + X_l1 + Y_l1 + Y_l2 + Z + Z_l1, data = dat)\n  co = coef(pols)\n  results[[\"ADL (t-1)\"]] = co[\"X_l1\"] + co[\"Y_l1\"] * co[\"X\"]\n\n  # 2. SNMM (t-1)\n  dat$Ytil = dat$Y - dat$X * coef(pols)[\"X\"]\n  pols2 = lm(Ytil ~ Y_l2 + X_l1 + Z_l1, data = dat) \n  results[[\"SNMM (t-1)\"]] = coef(pols2)[\"X_l1\"]\n\n  # 3. MSM (t-1)\n  ps.mod = glm(X ~ Y_l1 + Z + X_l1, data = dat, \n               na.action = na.exclude, family = binomial())\n  num.mod = glm(X ~ X_l1, data = dat, \n                na.action = na.exclude, family = binomial())\n  pscores = fitted(ps.mod) * dat$X + (1 - fitted(ps.mod)) * (1 - dat$X)\n  nscores = fitted(num.mod) * dat$X + (1 - fitted(num.mod)) * (1 - dat$X)\n  dat[, ws := nscores / pscores][\n      , cws := cumprod(ws), by = unit]\n  msm = lm(Y ~ X + X_l1, data = dat, weights = cws)\n  results[[\"MSM (t-1)\"]] = coef(msm)[\"X_l1\"]\n\n  # 4. Raw (t-1)\n  mod.raw = lm(Y ~ X + X_l1, data = dat)\n  results[[\"Raw (t-1)\"]] = coef(mod.raw)[\"X_l1\"]\n\n  # Extension: Fixed effects\n  mod.fe = lm(Y ~ X + X_l1 + factor(unit), data = dat, warn = FALSE)\n  results[[\"FE (t-1)\"]] = coef(mod.fe)[\"X_l1\"]\n\n  return(results)\n\n}\n", block: true, lang: "r"))

= Run the simulation
<run-the-simulation>
First, we use a `data.frame` store the parameter values that we want to
use for generating data. The `ID` column creates an identifier for the
100 replications of the simulation experiment. If we wanted to run the
experiment 5000 times, we would simply change that variable.
`expand.grid` create a `data.frame` with all the possible combinations
of the supplied arguments:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\n# simulation parameters\nparams <- expand.grid(\n  ID = 1:100,\n  N = c(20, 30, 50, 100),\n  T = c(20, 50),\n  gamma = c(0, -.5))\n\nhead(params)\n", block: true, lang: "r"))

Then we define a wrapper function to do all the steps for us and record
the DGP parameters for each simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\nmontecarlo = function(N, T, gamma) {\n  dat = sim(N = N, T = T, gamma = gamma)\n  res = fit(dat)\n  res[[\"N\"]] = N\n  res[[\"T\"]] = T\n  res[[\"gamma\"]] = ifelse(gamma == 0, \n                          \"Z exogenous\", \n                          \"Z endogenous\")\n  res\n}\n", block: true, lang: "r"))

Finally, we use the `mcMap` function from the `parallel` package (part
of base `R`) to run the simulation using 8 cores:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\nresults = parallel::mcMap(\n  montecarlo, \n  N = params$N, \n  T = params$T, \n  gamma = params$gamma, \n  mc.cores = 8)\n\n# combine and reshape results\nresults = rbindlist(results)\n\nresults = melt(\n  results, \n  id.vars = c(\"N\", \"T\", \"gamma\"), \n  variable.name = \"Model\")\n\n# calculate RMSE\ntruth = 0\nresults = results[\n  , .(rmse = sqrt(mean((value - truth)^2))), by = .(N, T, gamma, Model)][\n  , T := paste(\"T =\", T)]\n", block: true, lang: "r"))

= Results
<results>
When we plot the results, we find that our simulation results come very
close to those in the original article. Success!

Also, as expected, the fixed effects model seems to perform well.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\n#| fig-caption: New simulation results.\n# plot results\nggplot(results, aes(N, rmse, color = Model)) +\n  geom_line() +\n  geom_point() +\n  facet_grid(T ~ gamma, scales = \"free\") + \n  theme_classic() +\n  labs(y = \"RMSE\", x = \"Number of units\") +\n  scale_y_continuous(breaks = c(0, .05, .1, .15), limits = c(0, .15)) +\n  scale_color_manual(values = c(\"#CC6677\", \"#332288\", \"#DDCC77\", \"#117733\",\n                                \"#88CCEE\", \"#882255\", \"#44AA99\", \"#999933\",\n                                \"#AA4499\", \"#DDDDDD\"))\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| fig-width: 100%\n#| fig-align: center\n#| fig-caption: Original simulation reported by Blackwell and Glynn (2018)\nknitr::include_graphics(\"BlaGly_replication.png\")\n", block: true, lang: "r"))
