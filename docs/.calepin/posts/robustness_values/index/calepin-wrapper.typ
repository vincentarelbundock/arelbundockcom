#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "6d3bfec4f6f9d322-1349cde127705c16"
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

#set document(title: [Making Sense of Sensitivity: Extending Omitted Variable Bias], author: "Vincent Arel-Bundock")
#metadata((title: "Making Sense of Sensitivity: Extending Omitted Variable Bias", author: "Vincent Arel-Bundock", date: "2021-01-22", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Making Sense of Sensitivity: Extending Omitted Variable Bias
\@CinHaz2020 ask: How strong do omitted confounders have to be in order
to change our coefficient estimate by q%? To answer this question, we
start with a familiar setup, where we want to estimate the effect of
treatment $D$ on outcome $Y$ in the presence of confounder $Z$. The true
model is:

$ Y = tau D + X beta + gamma Z + epsilon $

The omitted variable bias formula is well-known in the ordinary least
squares context:

$ hat(tau)_(r e s) = hat(tau) + hat(gamma) hat(delta)\, $

where $hat(tau)_(r e s)$ is the observed estimate; $hat(tau)$ is the
desired estimate; $hat(gamma)$ is a measure of the association between
the omitted $Z$ and $Y$ ("impact"); and $hat(delta)$ is a measure of the
association between the omitted $Z$ and the treatment $D$ ("imbalance").

The equivalence above can be seen in a simple simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(modelsummary)\n\nN = 10000\nZ = rbinom(N, 1, prob = .5)\nD = rbinom(N, 1, prob = .8 - .6 * Z)\nY = 1 * D + 3 * Z + rnorm(N)\n\nmod = list(\n  \"Correct\" = lm(Y ~ D + Z),\n  \"Confounded\" = lm(Y ~ D),\n  \"Auxiliary\" = lm(Z ~ D))\n\ncoef(mod$Confounded)[\"D\"] \n\ncoef(mod$Correct)[\"D\"] + coef(mod$Correct)[\"Z\"] * coef(mod$Auxiliary)[\"D\"]\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: \"typst\"\nmodelsummary(mod, gof_omit = \".*\")\n", block: true, lang: "r"))

Knowing the signs of the bias components can be useful, but the
#emph[magnitudes] of $gamma$ and $delta$ obviously matter as well.
Moreover, the omitted variable bias formula with one confounder is of
limited use when several confounders act together, possibly in
non-linear fashion.

To assess how strong #emph[all] omitted confounders need to be to
overturn our conclusions, \@CinHaz2020 recommend reparameterizing the
bias in terms of partial $R^2$. They show that our simple expression of
the bias can be generalized and expressed as:

$ \|accent(b i a s, ̂)\|= sqrt((frac(R_(Y tilde.op Z\|D\,X)^2 R_(D tilde.op med Z\|X)^2, 1 - R_(D tilde.op Z\|X)^2))) frac(s d\(Y^(perp X\,D)\), s d\(D^(perp X)\)) $

where $R_(Y tilde.op Z\|D\,X)^2$ et al.~represent partial $R^2$ values.

The above equation would be sufficient to conduct a full sensitivity
analysis, but it is often convenient to report a single "Robustness
Value". To simplify the interpretation, the authors consider a critical
case where the strength of the impact (effect of Z on Y) and the
strength of the imbalance (effect of Z on D) are equal. This allows them
to define a simple Robustness Value:

$ R V_q = 1 / 2 {sqrt(\(f_q^4 + 4 f_q^2\)) - f_q^2} $

In this equation, $f_q := q\|f_(Y tilde.op D\|X)\|$, where
$f_(Y tilde.op D\|X)$ represents the partial Cohen's $f$ of the
treatment with the outcome,#footnote[This can be computed by dividing
coefficient t-value by $sqrt(d f)$] and $q$ is "the proportion of
reduction q on the treatment coefficient which would be deemed
problematic."

The interpretation is quite straightforward:

#quote(block: true)[
"Confounders that explain $R V_q$% both of the treatment and of the
outcome are sufﬁciently strong to change the point estimate in
problematic ways, whereas confounders with neither association greater
than $R V_q$% are not."
]

If $R V_q$ is close to 1, the estimate can sustain confounding: the
counfounders would need to explain nearly 100% of both the treatment and
the outcome to be problematic. In contrast, if $R V_q$ is close to 0,
then our estimate cannot sustain confounding.

In `R`, we can calculate $R V_q$ like this:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(broom)\n\nget_RV = function(mod, treatment = \"D\", q = 1) {\n  ti = tidy(mod)\n  gl = glance(mod)\n  tvalue = ti$statistic[ti$term == treatment]\n  df = gl$df.residual\n  fq = abs(tvalue / sqrt(df)) * q\n  RV = 1/2 * (sqrt(fq^4 + 4 * fq^2) - fq^2)\n  RV\n}\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nRV100 = get_RV(mod$Confounded, treatment = \"D\", q = 1) * 100\nRV25 = get_RV(mod$Confounded, treatment = \"D\", q = .25) * 100\n", block: true, lang: "r"))

For example, the $R V_1$ for the confounded model that we estimated at
the top of this notebook is:

#calepin_runtime.chunk_from_raw_plain("r", raw("get_RV(mod$Confounded, treatment = \"D\", q = 1)\n", block: true, lang: "r"))

Confounders which explain `r sprintf("%.0f%%", RV100)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
100%.

The $R V_(1\/4)$ is:

#calepin_runtime.chunk_from_raw_plain("r", raw("get_RV(mod$Confounded, treatment = \"D\", q = .25)\n", block: true, lang: "r"))

Confounders which explain `r sprintf("%.0f%%", RV25)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
25%.

The `sensemakr` package allows us to compute $R V_q$ easily, without
having to cook up our own functions:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(sensemakr)\n\ns = sensemakr(mod$Confounded, treatment = \"D\", q = .25)\n\ns\n", block: true, lang: "r"))

As stated above, $R V_q$ characterizes the special, critical case where
the impact and imbalance are equal. To see what happens for different
combinations of impact and imbalance, the `sensemakr` package allows us
to draw nice contour plots. The red line shows us the combinations of
confounding magnitude that would allow a change of 25% in the estimate
(as determined by the `q` argument in the `sensemakr` call above).

#calepin_runtime.chunk_from_raw_plain("r", raw("plot(s)\n", block: true, lang: "r"))
