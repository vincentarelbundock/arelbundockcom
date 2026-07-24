#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "94dbcec08c048792-1349cde127705c16"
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

#set document(title: [Code])
#metadata((title: "Code", lang: "fr", translation_key: "code")) <website-metadata>

= Code
- #link("https://marginaleffects.com")[marginaleffects]: Extension R
  pour calculer et visualiser des prédictions, des pentes, des moyennes
  marginales et des comparaisons (contrastes, rapports de risque,
  rapports de cotes, etc.) pour plus de 70 classes de modèles
  statistiques en R. Permet de réaliser des tests d'hypothèses linéaires
  et non linéaires, ainsi que des tests d'équivalence par la méthode
  delta.
- #link("https://modelsummary.com")[modelsummary]: Résumés de données et
  de modèles élégants, personnalisables et prêts à publier en R.
- #link("https://vincentarelbundock.github.io/tinytable/")[tinytable]:
  Une petite mais puissante extension R pour créer de beaux tableaux
  dans plusieurs formats: HTML, LaTeX, Word, PDF, PNG, Markdown et
  Typst. L'interface est minimaliste et facile à apprendre, tout en
  donnant accès à des outils puissants pour créer des tableaux
  infiniment personnalisables.
- #link("http://vincentarelbundock.github.io/countrycode")[countrycode]:
  Extension R pour convertir les codes et les noms de pays.
- #link("https://cran.r-project.org/package=softbib")[softbib]:
  Bibliographies logicielles pour les projets R. Détection automatique
  des bibliothèques utilisées dans un projet et création de
  bibliographies logicielles en PDF, Word, Rmarkdown et BibTeX.
- #link("https://altdoc.etiennebacher.com")[altdoc]: Une extension
  simple et puissante pour créer des sites web de documentation pour les
  extensions R.
- #link("http://vincentarelbundock.github.io/vincentarelbundock/WDI")[WDI]:
  Extension R pour rechercher et télécharger des milliers de séries de
  données de panel à partir des Indicateurs du développement dans le
  monde de la Banque mondiale.
- #link("https://github.com/vincentarelbundock/tinysnapshot")[tinysnapshot]:
  Instantanés pour les tests unitaires utilisant le cadre tinytest pour
  R.
- #link("https://github.com/vincentarelbundock/regrets")[regrets]:
  Extension R pour afficher des faits et des photos d'aigrettes (h/t
  Jane Sumner)
- #link("https://github.com/vincentarelbundock/violets")[violets]: Les
  violettes sont BLEUES. Les MCO aussi. Une extension R qui ré-estime
  des modèles statistiques sophistiqués avec de simples MCO. (h/t Alton
  BH Worthington)
