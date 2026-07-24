#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "73b001ac89e2a233-1349cde127705c16"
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

#set document(title: [Consistent figures in Quarto], author: "Vincent Arel-Bundock")
#metadata((title: "Consistent figures in Quarto", author: "Vincent Arel-Bundock", date: "2024-07-23", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Consistent figures in Quarto
I've been struggling to correctly size my `ggplot2` or `base` plots in
Quarto documents. The main problem I encounter is that when I change the
width or size of a figure, the text in figures also changes in size,
which makes the document look very inconsistent.

This post documents
#link("https://r4ds.had.co.nz/graphics-for-communication.html#figure-sizing")[the (awesome) solution]
I stumbled upon and settled on. There is no explanation, just a series
of steps. For discussion, see the links at the bottom of the post.

= Step 1: Defaults
<step-1-defaults>
Set reasonable document-wide defaults:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nknitr::opts_chunk$set(\n    out.width = \"70%\", # enough room to breath\n    fig.width = 6,     # reasonable size\n    fig.asp = 0.618,   # golden ratio\n    fig.align = \"center\" # mostly what I want\n)\n", block: true, lang: "r"))

= Step 2: Aspect ratio
<step-2-aspect-ratio>
For each figure, adjust the `fig-asp` code chunk as appropriate. For
example:

#raw("{verbatim} ```r #| fig-device-aspect: .7 plot(hp ~ mpg, data = mtcars) ```")

`fig-asp` is a "free" parameter. You can adjust it as you please without
a second thought.

= Step 3: Width
<step-3-width>
Finally, set the width of your figure. This is a two step process:

+ Set `out-width`
+ Set `fig-width` based on the value of `out-width`

First, you decide what percentage of the horizontal space you want the
figure to take. This is defined in terms of percentage by the
`out-width` chunk option.

Second, use the `out2fig()` calculator to figure out what value of
`fig-width` to select:

#calepin_runtime.chunk_from_raw_plain("r", raw("out2fig = function(out.width, out.width.default = 0.7, fig.width.default = 6) {\n    fig.width.default * out.width / out.width.default \n}\n", block: true, lang: "r"))

For example, if you use the same defaults as me and want a figure to
take up 95% of horizontal space in your document, set the `fig-width`
chunk option to:

#calepin_runtime.chunk_from_raw_plain("r", raw("out2fig(0.95)\n", block: true, lang: "r"))

#raw("{verbatim} ```r #| fig-device-aspect: .7 #| fig-width: 95% #| fig-device-width: 8.142857 plot(hp ~ mpg, data = mtcars) ```")

= References
<references>
- #link("https://r4ds.had.co.nz/graphics-for-communication.html#figure-sizing")[Figure sizing in R for Data Science]
- #link("https://www.tidyverse.org/blog/2020/08/taking-control-of-plot-scaling/")[Taking control of plot scaling]
