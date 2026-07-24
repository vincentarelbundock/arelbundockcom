#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "b925b408ff154580-1349cde127705c16"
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

#set document(title: [Vincent Arel-Bundock])
#metadata((title: "Vincent Arel-Bundock", lang: "fr", translation_key: "home")) <website-metadata>

= Vincent Arel-Bundock
Je suis professeur à l'Université de Montréal, où j'enseigne l'économie
politique comparée et internationale. Je m'intéresse particulièrement à
la politique de la fiscalité internationale et de l'investissement
direct à l'étranger, mais j'ai aussi travaillé sur la politique
monétaire, l'aide internationale, le vote économique et les méthodes de
recherche.

Voici une photo officielle approuvée par l'université, utile si vous
devez me repérer dans le hall d'un hôtel pendant un congrès:
#link("/files/vincent.jpg")[vincent.jpg]. Et voici comment je prononce
mon nom de famille à trait d'union:
#link("/files/arel-bundock.mp3")[arel-bundock.mp3] ("Arel" comme dans
"barrel"\; "Bundock" comme dans "bun" + "duck").

== Code
<code>
J'écris #link("code.html")[beaucoup de code,] je suis un adepte du
logiciel libre et je crois que les chercheurs devraient
#link("https://doi.org/10.1017/S1049096523000239")[citer les logiciels qu'ils utilisent.]

== Balados
<balados>
Ryan et moi sommes récemment apparus dans un balado pour
#link("https://www.youtube.com/watch?v=ayjjiGXkpCo")[parler de puissance statistique],
et le même projet a été discuté dans
#link("https://open.spotify.com/episode/7frDpbqwOpbpl4CYd5lKwE")[Not Another Political Podcast].
J'ai aussi discuté avec Ellie et Lucy
#link("https://casualinfer.libsyn.com/from-model-to-meaning-with-vincent-arel-bundock-season-6-episode-4")[de l'interprétation des modèles statistiques avec `marginaleffects`]

== Points saillants de ma recherche
<points-saillants-de-ma-recherche>
Mes articles et livres sont disponibles sur
#link("recherche.html")[la page de recherche] et dans
#link("/files/arel-bundock_cv.pdf")[mon CV.] Voici quelques publications
récentes:

- Arel-Bundock, Briggs, Doucouliagos, Avina Mendoza, and Stanley. 2026.
  #link("/research/arel-bundock_briggs_doucouliagos_avina_stanley_2025_quantitative_political_science_research_is_greatly_underpowered.pdf")[Quantitative political science research is greatly underpowered.]
  #emph[Journal of Politics]
- Arel-Bundock, Pelc. 2026.
  #link("/research/arel-bundock_pelc_2025_buy_in_for_buyouts_attitudes_toward_compensation_for_reforms.pdf")[Buy-in for buyouts: attitudes toward compensation for reforms.]
  #emph[Journal of Politics.]
- Arel-Bundock, Blais. 2023.
  #link("/research/arel-bundock_blais_2023_where_should_multinationals_pay_taxes.pdf")[Where Should Multinationals Pay Taxes?]
  #emph[International Studies Quarterly.]
- Arel-Bundock, Greifer, Heiss. 2024.
  #link("/research/arel-bundock_greifer_heiss_2024_how_to_interpret_statistical_models_using_marginaleffects_in_r_and_python.pdf")[How to interpret statistical models using marginal effects in R and Python.]
  #emph[Journal of Statistical Software.]

Quelques articles plus anciens que je trouve toujours utiles:

- Arel-Bundock. 2017.
  #link("/research/arel-bundock_2017_the_unintended_consequences_of_bilateralism_treaty_shopping_and_international_tax_policy.pdf")[The Unintended Consequences of Bilateralism: Treaty Shopping and International Tax Policy.]
  #emph[International Organization.]
- Arel-Bundock, Pelc. 2019.
  #link("/research/arel-bundock_pelc_2018_when_can_multiple_imputation_improve_regression_estimates.pdf")[When Can Multiple Imputation Improve Regression Estimates?]
  #emph[Political Analysis.]
- Arel-Bundock, Peinhardt, Pond. 2020.
  #link("/research/arel-bundock_peinhardt_pond_2020_political_risk_insurance_a_new_firm_level_dataset.pdf")[Political risk insurance: a new firm-level dataset.]
  #emph[Journal of Conflict Resolution.]

Go blue!
