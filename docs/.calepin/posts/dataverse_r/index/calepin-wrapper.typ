#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "14e572268f24d333-1349cde127705c16"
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

#set document(title: [Which `R` packages do scientists use?], author: "Vincent Arel-Bundock")
#metadata((title: "Which `R` packages do scientists use?", author: "Vincent Arel-Bundock", date: "2023-01-13", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Which `R` packages do scientists use?
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\npkgs = c(\n    \"renv\",\n    \"ggplot2\",\n    \"anytime\",\n    \"DT\",\n    \"here\",\n    \"parallel\",\n    \"patchwork\",\n    \"data.table\"\n)\nsapply(pkgs, require, character.only = TRUE)\ntheme_set(theme_minimal())\ndat = readRDS(\"usage.rds\")\nn_projects = 4539\nn_scripts = 19162\n# n_projects = length(Sys.glob(\"~/Dropbox/research/dataverse/archive/*\"))\n# n_scripts = length(Sys.glob(\"~/Dropbox/research/dataverse/archive/**/*R\"))\n", block: true, lang: "r"))

I downloaded `r n_scripts` `R` scripts from `r n_projects` projects
hosted by the #link("https://dataverse.org/")[The Dataverse Project.]
This notebook reports usage statistics for `R` packages in this large
sample of real-life scientific applications.

To download data from Dataverse, I adapted a script from Trisovic et
al.~(2022) and wrote original Python code. Then, I used the
#link("https://rstudio.github.io/renv/reference/dependencies.html")[`renv::dependencies()` function]
from the `renv` package for `R` (Ushey, 2022) to extract the names of
`R` packages used in each script.#footnote[`renv` was not able to parse
every script.]

WARNING: This was a very quick job and I did very little quality control
on the data. Please take all this with a grain of salt.

#quote(block: true)[
Trisovic, A., Lau, M.K., Pasquier, T. et al.~A large-scale study on
research code quality and execution. Sci Data 9, 60 (2022).
https:/\/doi.org/10.1038/s41597-022-01143-6
]

#quote(block: true)[
Ushey K (2022). #emph[renv: Project Environments]. R package version
0.16.0, #link("https://rstudio.github.io/renv/").
]

= Number of projects and packages over time
<number-of-projects-and-packages-over-time>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-caption: Number of projects uploaded to Dataverse and number of packages used in those projects, by month.\ndat = dat[date > anytime(\"2013-12-31 UTC\")]\ndat[, month := anytime(format(date, \"%Y-%m-15\"))]\n\nprojects = dat[, .(N = length(unique(dataset_id))), by = \"month\"]\npackages = dat[, .N, by = \"month\"]\n\np1 = ggplot(projects, aes(month, N)) + \n    geom_line() +\n    labs(x = \"\", y = \"\", title = \"Projects\")\np2 = ggplot(packages, aes(month, N)) + \n    geom_line() +\n    labs(x = \"\", y = \"\", title = \"Packages\")\np1 + p2\n", block: true, lang: "r"))

= Usage statistics for `R` packages loaded at least twice
<usage-statistics-for-r-packages-loaded-at-least-twice>
#calepin_runtime.chunk_from_raw_plain("r", raw("# count only one use per project\ndat_count = dat[, .(date = min(date)), by = c(\"dataset_id\", \"Package\")]\n\ndat_count = dat_count[, .(`Number of times loaded` = .N), by = \"Package\"]\ndat_count = dat_count[order(-`Number of times loaded`)]\ndat_count = dat_count[`Number of times loaded` > 1]\n\nDT::datatable(dat_count, options = list(pageLength = 50), rownames = FALSE, width = 300)\n", block: true, lang: "r"))
