#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "cdf8069f5c4a102f-1349cde127705c16"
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

#set document(title: [Livres])
#metadata((title: "Livres", lang: "fr", translation_key: "books", slug: "livres")) <website-metadata>

= Livres
== Model to Meaning
<model-to-meaning>
#figure(image("/files/model_to_meaning_cover.png", width: 14em, alt: "Model to Meaning cover"),
  caption: [
    Model to Meaning cover
  ]
)

#emph[How to Interpret Statistical Models in R and Python]

Arel-Bundock, Vincent. 2026. CRC Press.
#link("https://www.routledge.com/9781032908724")[Version papier chez Routledge.]

#link("https://marginaleffects.com")[Version HTML gratuite sur marginaleffects.com]

Ce livre propose un cadre conceptuel simple mais puissant pour donner un
sens aux modèles complexes. Il offre des tutoriels détaillés sur
`marginaleffects`, un progiciel libre pour R et Python qui permet de
calculer et de visualiser des prédictions, des comparaisons (contrastes,
rapports de risque, etc.), des pentes, et de réaliser des tests
d'hypothèses et d'équivalence pour
#link("https://marginaleffects.com/bonus/supported_models.html")[plus de 100 types de modèles].

- #link("https://marginaleffects.com/data/model_to_meaning_r_scripts.zip")[Scripts R complets]
- #link("https://marginaleffects.com/chapters/python.html")[Code Python]
- #link("https://marginaleffects.com/bonus/get_started.html")[Démarrage rapide]
- #link("https://www.jstatsoft.org/article/view/v111i09")[Article dans le Journal of Statistical Software (libre accès)]

Les redevances sont versées au
#link("https://www.nwsm.info/")[Foyer pour femmes autochtones de Montréal]
et à
#link("https://www.againstmalaria.com/")[Against Malaria Foundation].

== Analyse Causale et Méthodes Quantitatives
<analyse-causale-et-méthodes-quantitatives>
#figure(image("/files/acmq_couverture.png", width: 14em, alt: "ACMQ cover"),
  caption: [
    ACMQ cover
  ]
)

#emph[Une introduction avec R, Stata et SPSS]

- #link("https://www.pum.umontreal.ca/catalogue/analyse_causale_et_methodes_quantitatives")[Version électronique #emph[gratuite] en libre accès]
- #link("https://www.leslibraires.ca/livres/analyse-causale-et-methodes-quantitatives-une-vincent-arel-bundock-9782760643215.html")[Version papier à prix raisonnable]
  (redevances versées à une #link("http://www.nwsm.info/")[OSBL])
- #link("/files/acmq_ch1.pdf")[Chapitre 1 en format PDF]
- #link("https://youtube.com/playlist?list=PLwV5Cyu4EJ1BviLt-nWJFSTjW30Tawv2R")[Capsules vidéo sur Youtube (13 heures)]
- #link("https://github.com/vincentarelbundock/ACMQ")[Diapositives sous licence "Creative Commons"]
- #link("https://github.com/vincentarelbundock/ACMQ")[Exercices]
- #link("https://github.com/vincentarelbundock/ACMQ")[Tutoriel R interactif]

=== Les Presses de l'Université de Montréal écrivent:
<les-presses-de-luniversité-de-montréal-écrivent>
#quote(block: true)[
Ce livre offre une introduction intégrée à la théorie de l'analyse
causale et aux méthodes quantitatives qui permettent d'évaluer les
relations de cause à effet en sciences sociales. Il présente les outils
classiques de l'analyse descriptive (visualisation, probabilités,
statistiques descriptives, inférence statistique et régression
linéaire), les cadres théoriques qui facilitent le saut entre
description et causalité (modèle Neyman-Rubin et graphes orientés
acycliques), les défis de l'inférence causale (biais par variable omise,
de sélection, de mesure et de simultanéité) ainsi que les stratégies
pour les déjouer. Les exemples tirés de plusieurs disciplines en
sciences sociales sont accompagnés de syntaxes informatiques complètes
pour R, Stata et SPSS, et des annexes de mathématiques et de
statistiques viennent ici soutenir les explications données.
]

=== Table des matières
<table-des-matières>
==== Partie I: Analyse descriptive
<partie-i-analyse-descriptive>
+ Visualisation
+ Probabilités
+ Statistiques descriptives
+ Inférence statistique
+ Régression linéaire

==== Partie II: Analyse causale
<partie-ii-analyse-causale>
#block[
#set enum(numbering: "1.", start: 6)
+ Graphes orientés acycliques
+ Problème fondamental de l'inférence causale (modèle Neyman-Rubin)
]

==== Partie III: Problèmes
<partie-iii-problèmes>
#block[
#set enum(numbering: "1.", start: 8)
+ Biais par variable omise
+ Biais de sélection
+ Biais de mesure
+ Biais de simultanéité
]

==== Partie IV: Solutions
<partie-iv-solutions>
#block[
#set enum(numbering: "1.", start: 12)
+ Expériences
+ Expériences naturelles
+ Variables instrumentales
+ Observations répétées ou hiérarchiques
+ Modèle linéaire généralisé
+ Modération: effets hétérogènes
+ Médiation: mécanisme causal
]

==== Partie V: Annexes
<partie-v-annexes>
#block[
#set enum(numbering: "1.", start: 19)
+ Mathématiques
+ Statistiques
+ R
+ Stata
+ SPSS
]

=== Errata
<errata>
- p.65 Tableau 4.1: La variance entre échantillon devrait être égale à
  6.68. Dans `R` nous avons: `var(c(96.6, 98.4, 102.6, 98))` Par défaut,
  `R` applique
  #link("https://en.wikipedia.org/wiki/Bessel%27s_correction")[la correction de Bessel]
  au calcul de la variance. Sans cette correction, l'estimé de la
  variance échantillonale serait 5.
- Dans la version papier je recommande un livre de Monogan. L'auteur a
  depuis plaidé coupable d'un crime grave. Je ne recommande #emph[pas]
  d'acheter ou de consulter son livre.
