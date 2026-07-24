#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "ee65dea353495253-1349cde127705c16"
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

#set document(title: [Regression adjustment in experiments], author: "Vincent Arel-Bundock")
#metadata((title: "Regression adjustment in experiments", author: "Vincent Arel-Bundock", date: "2021-02-07", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Regression adjustment in experiments
The other day,
#link("https://twitter.com/jondr44/status/1357766518021345282")[Jonathan Roth]
asked why the interacted regression adjustement strategy advocated by
\@Lin\_2013 was not more popular in experimental settings. In that
thread, #link("https://lihualei71.github.io/")[Lihua Lei] pointed
readers to an interesting new paper on the topic by
\@Negi\_Wooldridge\_2020. The present notebook has three objectives:

+ Briefly summarize the headline claims from \@Freedman\_2008a,
  \@Freedman\_2008b, \@Lin\_2013, \@Negi\_Wooldridge\_2020
+ Show how to estimate the interacted regression adjustement model
  advocated by Lin and N&W using `R`.
+ Replicate a Monte Carlo simulation from N&W to illustrate the finite
  sample properties of the estimator in question.

= Three estimators
<three-estimators>
In the simulations below, we will consider a case with an outcome $Y$
and two covariates $X_1\,X_2$. The treatment $W$ is a Bernoulli random
variable, so it is independent of the covariates and potential outcomes:
$W perp { X_1\,X_2\,Y\(0\)\,Y\(1\)}$. We want to estimate the Average
Treatment Effect of $W$ on $Y$ using linear regression. The questions
are:

#quote(block: true)[
Should our linear regression model adjust for $X_1$ and $X_2$? If so,
how?
]

The primary goal of regression adjustment in experimental settings is to
improve the precision of our estimate of the treatment effect. However,
in a pair of widely read papers, David Freedman argued that regression
adjustment can be unwise \[\@Freedman\_2008a; \@Freedman\_2008b\]. His
abstracts are rather brutal:

#quote(block: true)[
"Regression adjustments are often made in experimental data. Since
randomization does not justify the models, bias is likely; nor are the
usual variance estimates to be trusted" \[…\] "Adjustment may improve
precision, or make precision worse; standard errors computed according
to usual procedures may overstate the precision, or understate, by quite
large factors."
]

\@Negi\_Wooldridge\_2020 summarize the two main issues raised by
Freedman as follows:

+ With randomization, the simple difference in means estimator is
  unbiased, as long as there are some units in both the control and
  treatment groups. In contrast, regression adjusted estimators are only
  guaranteed to be consistent, and they can be biased in small samples
  unless the conditional expectation function is correctly specified and
  linear in parameters.
+ The regression adjusted estimator may not always improve over the
  simple difference in means in terms of asymptotic efficiency.

In practice, these problems are likely to be worse when the number of
subjects in the treatment and control groups differ, when treatment
effects are heterogenous at different levels of the covariates, and if
the linear model is misspecified.

\@Lin\_2013 acknowledges the possibility of small sample bias (problem
\#1), but argues that the problem "diminishes rapidly with the number of
randomly assigned units" (order 1/n). According to Lin, problem \#2 is
no big deal either: regression adjustment cannot hurt asymptotic
efficiency, as long as the model includes a full set of
treatment-covariates interactions (with de-meaned covariates). Moreover,
Lin also argues that Huber-White sandwich standard errors allow us to
construct confidence intervals with adequate coverage.

\@Negi\_Wooldridge\_2020 revisit the interacted model advocated by Lin
in a context with heterogenous treatment effects, and assess its
asymptotic properties. They conclude that the interacted model is no
less efficient than the simple difference-in-means or standard linear
regression adjustment, and that including interactions is usually
strictly more efficient with heterogenous treatment effects.

Putting this all together, and going back to our example with two
covariates and a randomized treatment, we can consider three strategies.

Simple difference in means:

$ Y = alpha_0 + alpha_1 W + epsilon $

Conventional regression adjustment:

$ Y = beta_0 + beta_1 W + beta_2 X_1 + beta_3 X_2 + nu $

Regression adjustment with demeaned interactions:

$ Y = gamma_0 + gamma_1 W + gamma_2 X_1 + gamma_3 W dot.op\(X_1 - macron(X)_1\)+ gamma_4 X_2 + gamma_5 W dot.op\(X_2 - macron(X)_2\)+ eta\, $

where $macron(X)_1\,macron(X)_2$ are the covariates' means. All of these
models are very easy to estimate in `R`:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nlm(Y ~ W)\nlm(Y ~ W + X1 + X2)\nlm(Y ~ W * I(X1 - mean(X1)) + W * I(X2 - mean(X2)))\n", block: true, lang: "r"))

Packages like `estimatr` allow users to estimate the interacted and
demeaned specification even more easily:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nlibrary(estimatr)\nlm_lin(Y ~ W, ~X1 + X2)\n", block: true, lang: "r"))

= Simulation replication
<simulation-replication>
To illustrate the benefits of regression adjustment with interactions,
we can replicate (and extend slightly) the Monte Carlo simulation in
\@Negi\_Wooldridge\_2020. Treatment $Z$ is drawn from a Bernoulli
distribution with probability $rho$. Covariates $X_1$ and $X_2$ are
drawn from a bivariate normal distribution and are correlated at about
$r = 0.2$. The main parameters that we manipulate across simulations
are:

+ Sample size: $N in { 100\,500\,1000 }$
+ Proportion of subjects in the treatment group: $rho in\[0.1\,0.9\]$
+ Degree of heterogeneity in treatment effects: None, Mild, Strong.

The degree of heterogeneity is determined by the potential outcome
equations. In the "Strong" heterogeneity case, potential outcomes are
defined as:

\$\$
Y(0) = 0 + 1 X\_1 - 1 X\_2 -.05 X\_1^2 + .02 X\_2^2 + .6 X\_1X\_2 \\\\
Y(1) = 1 - 1 X\_1 - 1.5 X\_2 + .03 X\_1^2 - .02 X\_2^2 - .6 X\_1X\_2
\$\$

The coefficient values in the "None" and "Mild" cases are given in code
below.

Figure 1 shows the results of this simulation. For nearly all parameter
configurations, the interacted regression adjustment performs best in
terms of Root Mean Squared Error. With low levels of heterogeneity, the
standard regression adjustment tends to outperform the simple difference
in means, but the situation is reversed when there is strong
heterogeneity.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| label: fig-negiwooldridge\n#| fig-device-aspect: 1.3\n#| echo: false\n#| fig-width: 100%\n#| fig-caption: Replication of the Monte Carlo simulation in Negi and Wooldridge (2020).\nlibrary(data.table)\nlibrary(ggplot2)\nlibrary(wesanderson)\n\ndat = fread(\"regression_adjustment.csv\")[\n  , N := factor(paste0(\"N = \", N), \n                c(\"N = 100\", \"N = 500\", \"N = 1000\"))][\n  , heterogeneity := factor(heterogeneity, \n                            c(\"None\", \"Mild\", \"Strong\"))][\n  , model := fcase(model == \"sdim\", \"Difference in Means\",\n                   model == \"ra\", \"Regression Adjustment\",\n                   model == \"lin\", \"Lin (2013)\")]\n\nggplot(dat, aes(rho, rmse, color = model)) +\n  geom_line() +\n  facet_grid(heterogeneity ~ N, scales = \"free_y\") +\n  labs(x = \"ρ\", y = \"RMSE\", color = \"\") +\n  theme_minimal() +\n  theme(legend.position = \"top\") +\n  scale_color_manual(values = wes_palette(\"BottleRocket2\"))\n", block: true, lang: "r"))

= Simulation code
<simulation-code>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nlibrary('MASS')\nlibrary('estimatr')\nlibrary('data.table')\nlibrary('future.apply')\nplan(multicore, workers = 5)\n\nsimulate = function(\n  N = 100,\n  rho = 0.1,\n  heterogeneity = \"Strong\") {\n\n  # coefficient heterogeneity\n  gamma = list(\n    None = list(\n      Y0 = c(2, 2, -2, -.05, -.02, .3),\n      Y1 = c(3, 2, -2, -.05, -.02, .3)),\n    Mild = list(\n      Y0 = c(2, 2, -2, -.05, -.02, .3),\n      Y1 = c(3, 1, -1, -.05, -.03, -.6)),\n    Strong = list(\n      Y0 = c(0, 1, -1, -.05, .02, .6),\n      Y1 = c(1, -1, 1.5, .03, -.02, -.6)))\n\n  g0 = gamma[[heterogeneity]]$Y0\n  g1 = gamma[[heterogeneity]]$Y1\n\n  # correlated covariates\n  dat = data.table(mvrnorm(\n    n = N, \n    mu = c(1, 2), \n    Sigma = matrix(c(2, .5, .5, 3), ncol = 2)))\n  colnames(dat) = c(\"X1\", \"X2\")\n\n  # treatment \n  dat[, W := rbinom(N, 1, prob = rho)]\n\n  # outcome\n  Z = model.matrix(~X1 + X2 + I(X1^2) + I(X2^2) + X1:X2, dat)\n  dat[, Y0 := Z %*% g0 + rnorm(N)][\n      , Y1 := Z %*% g1 + rnorm(N)][\n      , Y  := W * Y1 + (1 - W) * Y0]\n\n  return(dat)\n}\n\n\nfit = function(dat) {\n  out = data.table(\n    sdim = dat[, mean(Y[W == 1]) - mean(Y[W == 0])],\n    ra = coef(lm(Y ~ W + X1 + X2, dat))[\"W\"],\n    lin = coef(lm_lin(Y ~ W, ~X1 + X2, dat))[\"W\"]\n  )\n  return(out)\n}\n\n\nmontecarlo = function(\n  nsims = 1000,\n  N = 100,\n  rho = 0.1,\n  heterogeneity = \"Strong\") {\n\n  results = list()\n\n  for (i in 1:nsims) {\n    dat = simulate(\n      N = N,\n      rho = rho, \n      heterogeneity = heterogeneity)\n\n    out = fit(dat)\n\n    out$idx = i\n    out$N = N\n    out$rho = rho\n    out$heterogeneity = heterogeneity\n\n    results[[i]] = out\n  }\n\n  results = rbindlist(results)\n\n  return(results)\n}\n\nparams = CJ(\n  N = c(100, 500, 1000),\n  rho = seq(.1, .9, length.out = 20),\n  heterogeneity = c(\"Strong\", \"Mild\", \"None\"))\n\nresults = future_Map(\n  montecarlo,\n  nsims = 1000,\n  N = params$N,\n  rho = params$rho,\n  heterogeneity = params$heterogeneity,\n  future.seed = TRUE)\n\nresults = rbindlist(results)\n\nresults = melt(results,\n  id.vars = c(\"idx\", \"N\", \"rho\", \"heterogeneity\"),\n  variable.name = \"model\")\n\nresults = results[!value %in% c(-Inf, Inf), .(\n  rmse = sqrt(mean((value - 1)^2)),\n  bias = mean(value - 1),\n  sd = sd(value)),\n  by = .(model, N, rho, heterogeneity)]\n\nresults[\n  , rmse_relative := rmse / min(rmse),\n  by = .(N, rho, heterogeneity)]\n", block: true, lang: "r"))
