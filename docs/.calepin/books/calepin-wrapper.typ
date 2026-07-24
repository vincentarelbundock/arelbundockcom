#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "c14c34a61f046aeb-1349cde127705c16"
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

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Books])
#metadata((title: "Books", lang: "en", translation_key: "books")) <website-metadata>

= Books
== Model to Meaning
<model-to-meaning>
#figure(image("/files/model_to_meaning_cover.png", width: 14em, alt: "Model to Meaning cover"),
  caption: [
    Model to Meaning cover
  ]
)

#emph[How to Interpret Statistical Models in R and Python]

Arel-Bundock, Vincent. 2026. CRC Press.
#link("https://www.routledge.com/9781032908724")[Available in print from Routledge.]

#link("https://marginaleffects.com")[Free HTML version at marginaleffects.com]

Our world is complex. To make sense of it, data analysts routinely fit
sophisticated statistical or machine learning models. Interpreting the
results produced by such models can be challenging, and researchers
often struggle to communicate their findings to colleagues and
stakeholders.

This book presents a simple but powerful conceptual framework to help
analysts make sense of complex models. It offers detailed tutorials on
`marginaleffects`, a free software library for R and Python that can
compute and plot predictions, comparisons (contrasts, risk ratios,
etc.), slopes, and conduct hypothesis and equivalence tests for
#link("https://marginaleffects.com/bonus/supported_models.html")[over 100 different types of models].

- #link("https://marginaleffects.com/data/model_to_meaning_r_scripts.zip")[Full R scripts for the book]
- #link("https://marginaleffects.com/chapters/python.html")[Python code]
- #link("https://marginaleffects.com/bonus/get_started.html")[Quick Start vignette]
- #link("https://www.jstatsoft.org/article/view/v111i09")[Journal of Statistical Software article (open access)]
- #link("https://github.com/vincentarelbundock/marginaleffects-SKILL")[LLM-friendly documentation]

Author royalties are donated to the
#link("https://www.nwsm.info/")[Native Women's Shelter of Montreal] and
the
#link("https://www.againstmalaria.com/")[Against Malaria Foundation].

== Analyse Causale et Methodes Quantitatives
<analyse-causale-et-methodes-quantitatives>
#figure(image("/files/acmq_couverture.png", width: 14em, alt: "ACMQ cover"),
  caption: [
    ACMQ cover
  ]
)

#emph[Une introduction avec R, Stata et SPSS]

This French-language textbook introduces causal analysis and
quantitative methods for social science. It covers descriptive
statistics, causal inference (Neyman-Rubin framework, DAGs), common
biases, and strategies to address them, with complete code examples in
R, Stata, and SPSS.

- #link("https://www.pum.umontreal.ca/catalogue/analyse_causale_et_methodes_quantitatives")[Free electronic version]
- #link("https://www.leslibraires.ca/livres/analyse-causale-et-methodes-quantitatives-une-vincent-arel-bundock-9782760643215.html")[Paper version]
- #link("https://youtube.com/playlist?list=PLwV5Cyu4EJ1BviLt-nWJFSTjW30Tawv2R")[Video lectures on Youtube (13 hours)]
- #link("https://github.com/vincentarelbundock/ACMQ")[Slides and exercises]
