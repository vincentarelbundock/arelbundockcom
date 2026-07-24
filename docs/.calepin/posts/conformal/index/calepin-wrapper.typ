#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "26abb34b8af55aee-1349cde127705c16"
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

#set document(title: [Distribution-Free Prediction Intervals with Conformal Inference using `R`], author: "Vincent Arel-Bundock")
#metadata((title: "Distribution-Free Prediction Intervals with Conformal Inference using `R`", author: "Vincent Arel-Bundock", date: "2022-09-09", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Distribution-Free Prediction Intervals with Conformal Inference using `R`
Warning: This notebook is #emph[not] authoritative. I am very new to
conformal inference, and this is just my attempt to work things out (in
public). Let me know if you spot mistakes.

Conformal prediction is

#quote(block: true)[
"a user-friendly paradigm for creating statistically rigorous
uncertainty sets/intervals for the predictions of such models.
Critically, the sets are valid in a distribution-free sense: they
possess explicit, non-asymptotic guarantees even without distributional
assumptions or model assumptions (Angelopoulos & Bates, 2022)"
]

This is kind of amazing. As I show below, we can get prediction sets
with good coverage #emph[even if our model is misspecified!] The main
caveats appear to be that we need iid (or exchangeable) data, and that
the tightness of the prediction set will be determined by the quality of
a "conformity score" function and of the initial estimator.

This notebook shows several worked examples of split conformal
inference, using different score functions to build predictions sets
about a mean, linear regression, logitistic regression, and quantile
regression. We will only focus on computation; for theory and intuition,
interested readers can turn to the reference list at the end of this
notebook.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(ggplot2)\nlibrary(insight)\nlibrary(quantreg)\nlibrary(patchwork)\nlibrary(marginaleffects)\n", block: true, lang: "r"))

= Mean
<mean>
Take two samples $X$ and $Z$ of length $n$, produced by the same data
generating process. Our goal is to use the information in $X$ to build a
prediction set which will cover a proportion of $Z$ equal to
$1 - alpha$, for a user-specified error rate $alpha$. To achieve this,
we proceed as follows:

+ Split $X$ into two roughly equal-sized training and calibration
  datasets.
+ Using the training set, estimate the mean $macron(X)_t$.
+ Using the calibration set, estimate the "conformity score" of each
  observation.
  - The conformity score measures the extent to which observations in
    the calibration set "conform" to the model estimated in the training
    set.
  - More "informative" conformity score functions tend to produce
    tighter prediction sets.
  - In this example, we use the squared deviation from the training mean
    as the score.
+ Sort observations in the calibration set by their score and let $d$
  equal the absolute residual of the $k^(t h)$ element of the
  calibration set, with $k =\(n\/2 + 1\)\(1 - alpha\)$.
+ Prediction set: $\[macron(X)_t - d\,macron(X)_t + d\]$

==== Code
<code>
#calepin_runtime.chunk_from_raw_plain("r", raw("conformal <- function(X, alpha = 0.05) {\n    # split the original data randomly in two roughly equal parts\n    idx <- sample(c(rep(FALSE, floor(length(X) / 2)), rep(TRUE, ceiling(length(X) / 2))))\n    X_train <- X[idx]\n    X_calib <- X[!idx]\n    # fit a new model in the training set\n    X_bar <- mean(X_train)\n    # conformity score in calibration set: squared residual\n    # d: absolute residual\n    conf <- data.frame(\n        d = abs(X_calib - X_bar),\n        score = (X_calib - X_bar)^2)\n    # nth conformity score and d\n    conf <- conf[order(conf$score), ]\n    idx <- ceiling(((length(X) / 2) + 1) * (1 - alpha))\n    d <- conf$d[idx]\n    # bounds\n    out <- c(X_bar - d, X_bar + d)\n    return(out)\n}\n", block: true, lang: "r"))

==== Prediction sets
<prediction-sets>
Now we can call the `conform()` function to compute prediction sets for
arbitrary $X$ vectors. Of course, the results will differ based on the
mean and standard deviation of our datasets:

#calepin_runtime.chunk_from_raw_plain("r", raw("conformal(rnorm(100, mean = 0, sd = 1))\nconformal(rnorm(100, mean = 10, sd = 1))\nconformal(rnorm(100, mean = 0, sd = 10))\n", block: true, lang: "r"))

==== Coverage
<coverage>
We can check the coverage of those bounds by running some simulations.
The next function generates two separate samples: $X$ and $Z$. Then, it
builds prediction sets using $X$, and checks if the values in $Z$ fall
within the bounds of that set. Finally, we report the mean covedrage
across 1000 simulations. We repeat the experiment a few times with
different parameters of the data generation function, and with :

#calepin_runtime.chunk_from_raw_plain("r", raw("simulate <- function(mean = 0, sd = 1, N = 1000, alpha = .05) {\n    X <- rnorm(N, mean = mean, sd = sd)\n    Z <- rnorm(N, mean = mean, sd = sd)\n    bounds <- conformal(X, alpha = alpha)\n    out <- Z > bounds[1] & Z < bounds[2]\n    return(out)\n}\n\n# Different DGP parameters\nmean(replicate(1000, simulate()))\n\nmean(replicate(1000, simulate(mean = 10, sd = 1)))\n\nmean(replicate(1000, simulate(mean = 0, sd = 10)))\n\n# Different error rate\nmean(replicate(1000, simulate(alpha = .1)))\n", block: true, lang: "r"))

In all cases, the average coverage hovers around $1 - alpha$.

= Linear regression
<linear-regression>
To build prediction sets for a linear regression model, we proceed in
the same was as above. Fit a model in the training set, and use
quantiles of the residuals in the calibration set to construct bounds.

==== Code
<code-1>
#calepin_runtime.chunk_from_raw_plain("r", raw("conformal <- function(model, newdata, alpha = 0.05) {\n    # compute bounds using the original data and model\n    dat <- insight::get_data(model)\n    response <- insight::find_response(model)\n    # split the original data randomly in two roughly equal parts\n    idx <- sample(c(rep(FALSE, floor(nrow(dat) / 2)), rep(TRUE, ceiling(nrow(dat) / 2))))\n    dat_train <- dat[idx, ]\n    dat_calib <- dat[!idx, ]\n    # fit a new model in training split\n    mod <- update(model, data = dat_train)\n    # conformity score in calibration split: squared residuals\n    # d: absolute residuals\n    conf <- predictions(\n        mod,\n        vcov = FALSE,\n        newdata = dat_calib)\n    conf$score <- residuals(mod)^2\n    conf$d <- abs(residuals(mod))\n    # nth conformity score and d\n    conf <- conf[order(conf$score), ]\n    idx <- ceiling(((nrow(dat) / 2) + 1) * (1 - alpha))\n    d <- conf$d[idx]\n    # add bounds around predictions made on new data\n    out <- predictions(\n        mod,\n        vcov = FALSE,\n        newdata = newdata)\n    out$conf.low <- out$estimate - d\n    out$conf.high <- out$estimate + d\n    return(out)\n}\n", block: true, lang: "r"))

==== Illustration
<illustration>
Consider a correctly-specified linear regression model with polynomial
terms, fit on simulated data:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\nset.seed(1024)\n\n# simulate two datasets\nN <- 100\n\nX <- rnorm(N)\npast <- data.frame(\n    X = X,\n    Y = X + X^2 + X^3 + rnorm(N))\n\nX <- rnorm(N)\nfuture <- data.frame(\n    X = X,\n    Y = X + X^2 + X^3 + rnorm(N))\n\n# fit model\nmodel <- lm(Y ~ X + I(X^2) + I(X^3), data = past)\n", block: true, lang: "r"))

We first use the `predictions()` function from the `marginaleffects`
package to build the usual confidence interval around fitted values
(displayed in orange below). This interval captures uncertainty around
the conditional mean function, but #emph[not] the irreducible noise that
is contained in individual observations. As such, this interval will
undercover the predictions by a considerable amount. In contrast, the
conformal sets provide adequate coverage for predicted values in new
datasets.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\n# predictions on a grid of predictions, using the original model\npred <- predictions(model)\n\n# use conformal inference to build prediction sets\nconf <- conformal(model, newdata = future)\n\n# display results\nggplot(pred) +\n    geom_ribbon(data = conf, aes(x = X, ymin = conf.low, ymax = conf.high), alpha = .1, fill = \"black\") +\n    geom_ribbon(aes(x = X, ymin = conf.low, ymax = conf.high), fill = \"orange\") +\n    geom_point(aes(X, Y), alpha = .5) +\n    geom_line(aes(X, estimate)) +\n    xlim(-2, 2)\n", block: true, lang: "r"))

==== Coverage and Misspecification
<coverage-and-misspecification>
One great benefit of conformal inference is that it can yield prediction
sets with valid coverage under very minimal assumptions, and even when
the model is misspecified. The function below simulates data based on a
linear model with polynomial terms. Then, it constructs bounds using two
different models: a correctly specified model and a misspecified model
without polynomial terms.

#calepin_runtime.chunk_from_raw_plain("r", raw("simulate <- function(misspecified = FALSE, N = 1000) {\n    # past: data used to compute bounds \n    X <- rnorm(N)\n    past <- data.frame(\n        X = X,\n        Y = X + X^2 + X^3 + rnorm(N))\n    # future: data we want to predict on\n    X <- rnorm(N)\n    future <- data.frame(\n        X = X,\n        Y = X + X^2 + X^3 + rnorm(N))\n    # misspecified model excludes polynomial terms\n    if (isTRUE(misspecified)) {\n        model <- lm(Y ~ X + I(X^2) + I(X^3), data = past)\n    } else {\n        model <- lm(Y ~ X, data = past)\n    }\n    pred <- conformal(\n        model = model,\n        newdata = future,\n        alpha = .05)\n    coverage <- pred$Y > pred$conf.low & pred$Y < pred$conf.high\n    return(coverage)\n}\n\n# correct model\ncoverage <- replicate(1000, simulate())\nmean(coverage)\n\n# misspecified model\ncoverage <- replicate(1000, simulate(misspecified = TRUE))\nmean(coverage)\n", block: true, lang: "r"))

The coverage rate is about correct, even when the model is misspecified.

= Logistic regression
<logistic-regression>
We can build prediction intervals for GLM models as well. For a logistic
regression model, we modify the procedure above in 3 ways:

+ Use the absolute deviance residuals for conformity scores.
+ Use the $k^(t h)$ quantile of the partial residuals as $d$ value to
  build the bounds.
+ Make predictions on the link scale and backtransform them to make sure
  that the bounds stay in the $\[0\,1\]$ interval.

Warning: I am not 100% confident in the choice of partial residuals for
$d$ (mostly because I'm too lazy to read the `residuals.glm`
documentation). If you can confirm or recommend something else, please
let me know.

==== Code
<code-2>
#calepin_runtime.chunk_from_raw_plain("r", raw("conformal <- function(model, newdata, alpha = 0.05) {\n    dat <- insight::get_data(model)\n    # split the original data randomly in two roughly equal parts\n    idx <- sample(c(rep(FALSE, floor(nrow(dat) / 2)), rep(TRUE, ceiling(nrow(dat) / 2))))\n    dat_train <- dat[idx, ]\n    dat_calib <- dat[!idx, ]\n    # fit a new model on split 1\n    mod <- update(model, data = dat_train)\n    # conformity score in split 2: absolute residuals\n    conf <- predictions(\n        mod,\n        vcov = FALSE,\n        newdata = dat_calib)\n    conf$score <- abs(residuals(mod, type = \"deviance\"))\n    conf$d <- abs(residuals(mod, type = \"partial\"))\n    # nth conformity score and d\n    conf <- conf[order(conf$score), ]\n    idx <- ceiling(((nrow(dat) / 2) + 1) * (1 - alpha))\n    d <- conf$d[idx]\n    # bounds around link scale predictions on `newdata`\n    out <- predictions(\n        mod,\n        type = \"link\",\n        vcov = FALSE,\n        newdata = newdata)\n    out$conf.low <- out$estimate - d\n    out$conf.high <- out$estimate + d\n    # backtransform\n    link_inv <- insight::link_inverse(model)\n    out$conf.low <- link_inv(out$conf.low)\n    out$conf.high <- link_inv(out$conf.high)\n    return(out)\n}\n", block: true, lang: "r"))

==== Illustration
<illustration-1>
We now simulate data for a simple logistic regression model, and build a
standard confidence interval around fitted values, as well as prediction
intervals using split conformal inference.

#calepin_runtime.chunk_from_raw_plain("r", raw("N <- 1000\nX <- rnorm(N)\nZ <- rnorm(N)\nY <- rbinom(N, 1, plogis(5 * X))\ndat <- data.frame(Y, X)\nmodel <- glm(Y ~ X, data = dat, family = binomial)\nnewdata <- data.frame(Y, X)\n\n# conformal inference\nconf <- conformal(model, newdata = newdata)\n\n# confidence intervals around predicted values\npred <- predictions(model, newdata = datagrid(X = seq(-3, 3, length.out = 200)))\n\np1 <- ggplot(conf, aes(x = X, y = Y, ymin = conf.low, ymax = conf.high)) + \n    geom_ribbon(aes(x = X, ymin = conf.low, ymax = conf.high), alpha = .2) +\n    geom_point(alpha = .1) +\n    ylab(\"Conformal interval\")\n\np2 <- ggplot(pred, aes(x = X, y = estimate, ymin = conf.low, ymax = conf.high)) +\n    geom_ribbon(alpha = .2) +\n    geom_line() +\n    ylab(\"Confidence interval\")\n\np1 / p2\n", block: true, lang: "r"))

= Quantile regression
<quantile-regression>
The code below is an attempt to apply the procedure and check the bounds
suggested in:

- Romano, Yaniv, Evan Patterson, and Emmanuel Candes. "Conformalized
  Quantile Regression." In Advances in Neural Information Processing
  Systems, Vol. 32. Curran Associates, Inc., 2019.
  https:/\/proceedings.neurips.cc/paper/2019/hash/5103c3584b063c431bd1268e9b5e76fb-Abstract.html.

In a very simple simulation the coverage seems fine, but I make no
guarantees that the code works as intended. Please let me know if you
spot mistakes.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\nset.seed(1024)\n\nconformal <- function(model, newdata, alpha = 0.05) {\n    # get the original data and the name of the response variable\n    dat <- insight::get_data(model)\n    response <- insight::find_response(model)\n    # split the original data randomly in two roughly equal parts\n    idx <- sample(c(rep(FALSE, floor(nrow(dat) / 2)), rep(TRUE, ceiling(nrow(dat) / 2))))\n    dat_train <- dat[idx, ]\n    dat_calib <- dat[!idx, ]\n    # fit two conditional quantile functions in the training split\n    mod.low <- update(model, tau = alpha / 2, data = dat_train)\n    mod.high <- update(model, tau = (1 - alpha / 2), data = dat_train)\n    # conformity score in calibration split: absolute residuals\n    # d and score are the same\n    pred.low <- predictions(mod.low, vcov = FALSE, newdata = dat_calib)\n    pred.high <- predictions(mod.high, vcov = FALSE, newdata = dat_calib)\n    conf <- predictions(model, vcov = FALSE, newdata = dat_calib)\n    conf$predicted.low <- pred.low$estimate\n    conf$predicted.high <- pred.high$estimate\n    conf$d <- conf$score <- pmax(\n        conf[[\"predicted.low\"]] - conf[[response]],\n        conf[[response]] - conf[[\"predicted.high\"]])\n    # nth conformity score and d\n    conf <- conf[order(conf$score), ]\n    idx <- ceiling(((nrow(dat) / 2) + 1) * (1 - alpha))\n    d <- conf$d[idx]\n    # bounds around predictions on `newdata`\n    conf$conf.low <- conf$predicted.low - d\n    conf$conf.high <- conf$predicted.high + d\n    return(conf)\n}\n\nsimulate <- function(N = 1000) {\n    # data used to compute bounds \n    X <- rnorm(N)\n    dat_past <- data.frame(\n        X = X,\n        Y = X + X^2 + X^3 + rnorm(N))\n    # data we want to predict on\n    X <- rnorm(N)\n    dat_future <- data.frame(\n        X = X,\n        Y = X + X^2 + X^3 + rnorm(N))\n    model <- rq(Y ~ X + I(X^2) + I(X^3), data = dat_past)\n    pred <- conformal(\n        model = model,\n        newdata = dat_future,\n        alpha = .05)\n    coverage <- pred$Y > pred$conf.low & pred$Y < pred$conf.high\n    return(coverage)\n}\n\ncoverage <- replicate(1000, simulate())\nmean(coverage)\n\nN <- 1000\nX <- seq(-3, 3, length.out = N)\npast <- data.frame(\n    X = X,\n    Y = X + X^2 + X^3 + rnorm(N))\n\nX <- seq(-3, 3, length.out = N)\nfuture <- data.frame(\n    X = X,\n    Y = X + X^2 + X^3 + rnorm(N))\nmodel <- rq(Y ~ X + I(X^2) + I(X^3), data = past)\nconf <- conformal(model, newdata = future)\n\nggplot(conf) +\n    geom_ribbon(aes(x = X, ymin = conf.low, ymax = conf.high), alpha = .3) +\n    geom_ribbon(aes(x = X, ymin = predicted.low, ymax = predicted.high), fill = \"orange\") +\n    geom_point(aes(x = X, y = Y), alpha = .3) +\n    ggtitle(\"Grey: Conformal prediction set\\nOrange: Quantile regression interval\")\n", block: true, lang: "r"))

= References
<references>
- Samii, Cyrus. "Conformal Inference Tutorial."
  https:/\/cdsamii.github.io/cds-demos/conformal/conformal-tutorial.html
- Angelopoulos, Anastasios N., and Stephen Bates. "A Gentle Introduction
  to Conformal Prediction and Distribution-Free Uncertainty
  Quantification." arXiv, September 3, 2022.
  https:/\/doi.org/10.48550/arXiv.2107.07511.
- Lei, Jing, Max G'Sell, Alessandro Rinaldo, Ryan J. Tibshirani, and
  Larry Wasserman. "Distribution-Free Predictive Inference for
  Regression." Journal of the American Statistical Association 113, no.
  523 (July 3, 2018): 1094--1111.
  https:/\/doi.org/10.1080/01621459.2017.1307116.
- Romano, Yaniv, Evan Patterson, and Emmanuel Candes. "Conformalized
  Quantile Regression." In Advances in Neural Information Processing
  Systems, Vol. 32. Curran Associates, Inc., 2019.
  https:/\/proceedings.neurips.cc/paper/2019/hash/5103c3584b063c431bd1268e9b5e76fb-Abstract.html.
- Shafer, Glenn, and Vladimir Vovk. "A Tutorial on Conformal
  Prediction." arXiv, June 21, 2007.
  https:/\/doi.org/10.48550/arXiv.0706.3188.
