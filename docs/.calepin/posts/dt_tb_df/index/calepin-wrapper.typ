#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "392cf8e5b9158766-1349cde127705c16"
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
#show: calepin.document

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [`data.table`, `base`, `dplyr`, `pandas`, and `polars`], author: "Vincent Arel-Bundock")
#metadata((title: "`data.table`, `base`, `dplyr`, `pandas`, and `polars`", author: "Vincent Arel-Bundock", date: "2025-05-23", kind: "post", hidden: true, toc: (enabled: true))) <website-metadata>

#title()

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nlibrary(data.table)\nlibrary(dplyr)\n", block: true, lang: "r"))

This page presents a side-by-side comparison of common data manipulation
operations in five idioms: `data.table`, `base`, `dplyr`, `polars`, and
`pandas`. This allows you to compare syntax and understand how to
accomplish tasks across these popular frameworks.

This reference guide covers everything from basic filtering and sorting
to advanced operations like joins and reshaping data. Many of these
examples were originally
#link("https://atrebas.github.io/post/2019-03-03-datatable-dplyr/")[crafted by Atrebas].
They were then reorganized and augmented with `base` examples by a team
of contributors.

To begin, we create example data. The base `R` data frame is called
`DF`, the `data.table` table is called `DT`, and the `dplyr` tibble is
called `TB`. Data creation is wrapped in a `refresh_data()` function,
which is called periodically throughout the document to ensure that the
data is reset after modifications.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\n#| message: false\nrefresh_data = function() {\n    DT <<- data.table(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    DF <<- data.frame(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = c(0.5, 1.0, 1.5),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n\n    TB <<- tibble(\n        V1 = rep(1:2, 5)[-10],\n        V2 = 1:9,\n        V3 = rep(c(0.5, 1.0, 1.5), 3),\n        V4 = rep(LETTERS[1:3], 3)\n    )\n}\n\nrefresh_data()\n", block: true, lang: "r"))

The Python tabs use `PL` and `PD` for Polars and pandas data frames with
the same columns and values:

#calepin_runtime.chunk_from_raw_plain("python", raw("import numpy as np\nimport pandas as pd\nimport polars as pl\n\ndef refresh_python():\n    global PL, PD\n    data = {\n        \"V1\": [1, 2, 1, 2, 1, 2, 1, 2, 1],\n        \"V2\": range(1, 10),\n        \"V3\": [0.5, 1.0, 1.5] * 3,\n        \"V4\": list(\"ABC\") * 3,\n    }\n    PL = pl.DataFrame(data)\n    PD = pd.DataFrame(data)\n\nrefresh_python()\n", block: true, lang: "python"))

When using the `let()` and `set*()` functions or `:=` operator modifies
a `data.table` "in place," which means that it does not copy the object
at all. This is more efficient than re-assigning the entire data set.
However, when modified in place, the data table will not be printed
immediately to the console after modification. You must call the object
again to see the changes.

#include "/posts/dt_tb_df/side_by_side_sections/filter.typ"
#include "/posts/dt_tb_df/side_by_side_sections/sort.typ"
#include "/posts/dt_tb_df/side_by_side_sections/select.typ"
#include "/posts/dt_tb_df/side_by_side_sections/summarize.typ"
#include "/posts/dt_tb_df/side_by_side_sections/modify.typ"
#include "/posts/dt_tb_df/side_by_side_sections/chain.typ"
#include "/posts/dt_tb_df/side_by_side_sections/join.typ"
#include "/posts/dt_tb_df/side_by_side_sections/reshape.typ"
#include "/posts/dt_tb_df/side_by_side_sections/set_operations.typ"
#include "/posts/dt_tb_df/side_by_side_sections/read_write.typ"
