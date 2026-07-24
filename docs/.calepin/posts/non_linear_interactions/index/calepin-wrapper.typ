#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "f49b2862f6e64103-1349cde127705c16"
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

#set document(title: [Notes on Hainmueller, Mummolo & Xu: How Much Should we Trust Estimates from Multiplicative Interaction Models?], author: "Vincent Arel-Bundock")
#metadata((title: "Notes on Hainmueller, Mummolo & Xu: How Much Should we Trust Estimates from Multiplicative Interaction Models?", author: "Vincent Arel-Bundock", date: "2023-01-24", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Notes on Hainmueller, Mummolo & Xu: How Much Should we Trust Estimates from Multiplicative Interaction Models?
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nokabeito <- c('#E69F00', '#56B4E9', '#009E73', '#F0E442', '#0072B2', '#D55E00', '#CC79A7', '#999999', '#000000')\noptions(ggplot2.discrete.fill = okabeito)\noptions(ggplot2.discrete.colour = okabeito)\noptions(width = 120)\nlibrary(ggplot2)\nggplot2::theme_set(theme_bw())\n", block: true, lang: "r"))

Political Scientists absolutely looove regression models with
multiplicative interactions \[\@brambor2006;\@Bra2004\]. In "How Much
Should we Trust Estimates from Multiplicative Interaction Models?"
Hainmueller, Mummolo, and Xu (HMX) criticize the standard practice of
entering these interactions linearly, and they propose two alternative
strategies, using binning or kernel estimation \[\@hmx2019\].

These two approaches are pretty straightforward to implement, but the
specifications can be a little finicky to code up. And while
#link("https://cran.r-project.org/web/packages/interflex/index.html")[the authors generously published an `R` package to implement their recommendations,]
the objects produced by this package are a little "non standard", which
makes them hard to use with packages to draw regression tables, etc.

These are my reading notes on HMX, showing how to estimate and interpret
the recommended interaction models with standard `R` commands and the
`marginaleffects` package. Very similar code could be used in `Stata`
using the `margins` command.

To start, we load a few libraries:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\nlibrary(mgcv)\nlibrary(ggplot2)\nlibrary(data.table)\nlibrary(marginaleffects)\nset.seed(1024)\n", block: true, lang: "r"))

= Simulated data
<simulated-data>
Consider this data generating process:

$ Y = 2.5 + - X^2 - 5 dot.op D + 2 dot.op D dot.op X^2 + zeta\, $

with 1000 observations, $X tilde.op U\(- 3\,3\)$,
$D tilde.op B e r n o u l l i\(.5\)$, and $zeta tilde.op N\(0\,2\)$.

We can simulate a dataset which conforms to this process as follows:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nN <- 1e3\nFUN <- function(D, X) 2.5 - X^2 - 5 * D + 2 * D * X^2\n\ndat <- data.table(\n    X = runif(N, min = -3, max = 3),\n    D = rbinom(N, size = 1, prob = .5),\n    z = rnorm(N, mean = 0, sd = 2))[\n    , truth := FUN(D, X)           ][\n    , Y := truth + z               ]\n\nhead(dat)\n", block: true, lang: "r"))

The effect of $D$ on $Y$ depends on $X$, and the moderating effect of
$X$ is non-linear. As such, fitting a simple model like this would
probably generate less than useful results:

$ Y = beta_0 + beta_1 X + beta_2 D + beta_3 X dot.op D + epsilon $

Indeed, a simple plot (HMX call this a "Linear Interaction Diagnostic
Plot") shows that the slope estimated by linear regression is
essentially the same in the $D = 0$ and $D = 1$, even if the
relationship is completely different:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nggplot(dat, aes(X, Y)) +\n    geom_point(alpha = .2) +\n    geom_smooth(se = FALSE, method = \"lm\", color = \"#E69F00\") +\n    geom_smooth(se = FALSE, color = \"#56B4E9\") +\n    facet_wrap(~ D)\n", block: true, lang: "r"))

= Bins
<bins>
The first estimation strategy that HMX propose is reasonably simple:
Split the moderator into bins, and estimate a model with carefully
selected interactions and de-meaned (de-binned?) versions of the
moderator. Say we decide to use 3 equal-sized bins. We then estimate:

$ Y = sum_(j = 1)^3 { mu_j + alpha_j D + eta_j\(X - x_j\)+ beta_j\(X - x_j\)D } G_j + epsilon\, $

where $x_j$ are the midpoints of each bin.

The clever thing about this specification is that the $alpha_j$
coefficients can immediately be interpreted as the marginal effects
(partial derivatives) of $D$ on $Y$, when the moderator $X$ is equal to
$x_1$, $x_2$, or $x_3$.

How would we do this in `R`? First, we create three bins on the
moderator $X$, and we calculate the midpoint value for each bin:

#calepin_runtime.chunk_from_raw_plain("r", raw("# create equal-sized bins \nbin <- seq(0, 1, length.out = 4)\ndat[, bin := cut(X, quantile(X, prob = bin), include.lowest = TRUE)]\n\n# midpoints of each bin\nmid <- dat[, .(X = median(X), D = 0), by = \"bin\"]\ndat <- merge(dat, mid[, .(mid = X, bin)])\n", block: true, lang: "r"))

Then, we estimate the model in the equation above using `lm()` and lots
of parentheses and interaction terms:

#calepin_runtime.chunk_from_raw_plain("r", raw("lm(Y ~ (1 + D + I(X - mid) + D:I(X - mid)) : bin + bin,\n   data = dat)\n", block: true, lang: "r"))

Success! Three of the coefficients above correspond to the marginal
effects (or slopes, or partial derivatives) we are looking for. But
which ones, specifically? And did we include all the correct interaction
terms? ¯\\\_(ツ)\_/¯️

Here's an alternative that I personally (100% subjective) find simpler:

+ Interact everything.
+ Call the the `slopes()` function (or `margins, dydx at()` in Stata) to
  compute marginal effects at the midpoints of each bin:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- lm(Y ~ D * X * bin, data = dat)\n\nslopes(mod,             # model with interactions\n       variables = \"D\", # slope of Y with respect to D: dY/dD\n       newdata = mid)   # values of the bin midpoints where we want to evaluate dY/dD\n", block: true, lang: "r"))

These are these are exactly the same results that we obtain with
`interflex`, the package written by HMX:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\n#| warning: false\nlibrary(interflex)\nint <- interflex(\n    Y = \"Y\",\n    D = \"D\",\n    X = \"X\",\n    data = data.frame(dat),\n    estimator = \"binning\",\n    X.eval = mid$X)\nint$est.bin[[1]]\n", block: true, lang: "r"))

= Kernel estimator
<kernel-estimator>
In the next part of their paper, HMX recommend using a kernel estimator
to more flexibly estimate the non-linear relationship between $D$, $X$,
and $Y$. Frankly, I did not read that section very attentively, and I
don't know exactly what kernel and cross-validation magic `interflex`
does under the hood.

That said, it seems useful to know that there are tons of off-the-shelf
software to estimate very flexible models with interactions and smooths.
For example, a very simple GAM model can easily match the true data
generating process simulated by HMX very closely. And since GAM-fitting
packages like `mgcv`, are supported by `marginaleffects`, analysts can
easily report useful quantities and plots.

First, estimate a GAM model with a smooth term of interaction between
$X$ and $D$:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat$D <- factor(dat$D)\nmod <- gam(Y ~ s(X, by = D) + D, data = dat)\n", block: true, lang: "r"))

Estimate the average marginal effects for different values of $X$ (the
midpoints of the bins we used above):

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_slopes(mod, by = \"mid\", variables = \"D\")\n", block: true, lang: "r"))

Use the `plot_predictions()` function to plot the predictions of our GAM
model against the true data generating process. Note that GAM (colors)
predictions match the true curves (black dots) very closely:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\nplot_predictions(mod, condition = c(\"X\", \"D\")) +\n    geom_line(data = dat, aes(x = X, y = truth, group = D), linetype = 3)\n", block: true, lang: "r"))

We can also use the `plot_slopes()` function to plot the marginal
effects ($partial Y\/partial D$) at different values of $X$:

#calepin_runtime.chunk_from_raw_plain("r", raw("plot_slopes(mod, variables = \"D\", condition = \"X\")\n", block: true, lang: "r"))
