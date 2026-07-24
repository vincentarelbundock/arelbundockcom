#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "2c6c998f629edc6b-1349cde127705c16"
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

#set document(title: [What to do with age? Linear, Discrete, Both, or Spline], author: "Vincent Arel-Bundock")
#metadata((title: "What to do with age? Linear, Discrete, Both, or Spline", author: "Vincent Arel-Bundock", date: "2024-06-19", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= What to do with age? Linear, Discrete, Both, or Spline
In
#link("https://statmodeling.stat.columbia.edu/2024/06/19/what/")[a blog post],
Andrew \@gelman\_what\_2024 relays this question:

#quote(block: true)[
"The subgroups they examine are 65-74 years old, 75-84, and \>85. I've
seen these types of binning common in medical studies. But why? The
actual ages are certainly known, so why not treat age as a continuous
variable?"
]

Gelman's answer is:

#quote(block: true)[
"Discrete binning isn't perfect, but it's transparent and can be better
than a simple linear model."
]

The idea is that fitting a model with multiple coefficients associated
with bin-specific binary variables allows more flexibility than a model
where age is entered purely linearly, with a single coefficient. The
downsides of this strategy are that binning "wastes" information by
coarsening a fine-grained measure and that the cutpoints of the age bins
can sometimes feel arbitrary.

As Gelman notes, however, analysts can get the best of both worlds by
including age as #emph[both] a set of bins and as a single continuous
variable.

Here, I use the `marginaleffects` package to illustrate four different
approaches to modeling age:

+ Linear
+ Discrete
+ Linear and discrete
+ Spline (via a Generalized Additive Model)

First, we load libraries and the Titanic data from
#link("https://vincentarelbundock.github.io/Rdatasets/")[the Rdatasets archive:]

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nlibrary(marginaleffects)\nlibrary(patchwork)\nlibrary(ggplot2)\nlibrary(mgcv)\ntheme_set(theme_bw())\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("library(marginaleffects)\nlibrary(patchwork)\nlibrary(ggplot2)\nlibrary(mgcv)\ntheme_set(theme_bw())\n\ndat <- \"https://vincentarelbundock.github.io/Rdatasets/csv/Stat2Data/Titanic.csv\"\ndat <- read.csv(dat)\n", block: true, lang: "r"))

Then, we fit 4 different logistic regression models.

To create bins, we manually enter the cutpoints in the model-fitting
formula, using the `I()` syntax. This will allow us to work with
`marginaleffects` functions later for plotting and interpretation. For
somewhat arbitrary reasons, we use quartiles as cutpoints for our bins:

#calepin_runtime.chunk_from_raw_plain("r", raw("summary(dat$Age)\n", block: true, lang: "r"))

For the model with a spline, we use the `gam()` function from the `mgcv`
package:

#calepin_runtime.chunk_from_raw_plain("r", raw("# Linear\nm1 <- glm(\n    Survived ~ Age,\n    family = binomial,\n    data = dat)\n\n# Discrete\nm2 <- glm(\n    Survived ~ I(Age <= 21) + I(Age > 21 & Age <= 30) + I(Age > 30 & Age <= 39),\n    family = binomial,\n    data = dat)\n\n# Linear & Discrete\nm3 <- glm(\n    Survived ~ Age + I(Age <= 21) + I(Age > 21 & Age <= 30) + I(Age > 30 & Age <= 39),\n    family = binomial,\n    data = dat)\n\n# Spline\nm4 <- gam(\n    Survived ~ s(Age),\n    family = binomial,\n    data = dat)\n", block: true, lang: "r"))

After fitting the models, we can plot the predicted probability of
survival for different ages using the `plot_predictions()` function. As
Gelman notes, the

#quote(block: true)[
"fitted model looks kind of goofy: it's a step function with a slope, so
it has a bit of a sawtooth appearance"
]

#calepin_runtime.chunk_from_raw_plain("r", raw("p1 <- plot_predictions(m1, condition = \"Age\") + ggtitle(\"Linear\")\np2 <- plot_predictions(m2, condition = \"Age\") + ggtitle(\"Discrete\")\np3 <- plot_predictions(m3, condition = \"Age\") + ggtitle(\"Linear + Discrete\")\np4 <- plot_predictions(m4, condition = \"Age\") + ggtitle(\"Spline\")\n\np1 + p2 + p3 + p4\n", block: true, lang: "r"))

We can also use the `avg_comparisons()` function to compute the average
effect of increasing the `Age` variable by 1 unit on the predicted
probability of survival. As you can see, there appear to be meaningful
differences in the estimates:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_comparisons(m1)\n\navg_comparisons(m2)\n\navg_comparisons(m3)\n\navg_comparisons(m4)\n", block: true, lang: "r"))
