#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "7c6efae15197aabb-1349cde127705c16"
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

#set document(title: [Event-study DiD with staggered treatment design], author: "Vincent Arel-Bundock")
#metadata((title: "Event-study DiD with staggered treatment design", author: "Vincent Arel-Bundock", date: "2020-08-02", kind: "post", hidden: true)) <website-metadata>

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Event-study DiD with staggered treatment design
This is another post in my series of attempts to learn the `data.table`
package for `R` and to get more comfortable with base `R` graphics.
Today, I reimplement the data generating process and one of the models
in this excellent blog post by Andrew Baker:
#link("https://andrewcbaker.netlify.app/2020/06/27/how-to-create-relative-time-indicators/")[How to create relative time indicators.]
I also strongly recommend watching Andrew's talk on
#link("https://youtu.be/mCOzQxJuvZk")[Difference-in-Differences staggered treatment designs.]

For this exercise, we will only use two libraries:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: true\nlibrary(data.table)\nlibrary(fixest)\n", block: true, lang: "r"))

As in the original post, the data generating process includes unit and
time fixed effects, as well as unit-specific treatment effects.

$ y_(i t) = alpha_i + alpha_t + tau_(i t) + epsilon_(i t) $
$ alpha_i\,alpha_t tilde.op N\(0\,1\) $
$ epsilon_(i t) tilde.op N\(0\,0.5\) $
$ mu_(i t) tilde.op N\(0.3\,0.2^2\) $

and $tau_(i t)$ is equal to the sum of each firm-specific $mu_(i t)$
since the start of the treatment period.

We have 1000 firms split into 4 cohorts which receive treatment in 1986,
1992, 1998, and 2004.

#calepin_runtime.chunk_from_raw_plain("r", raw("make_data = function() {\n\n  # unit fixed effects\n  unit = data.table(\n    unit    = 1:1000,\n    unit_fe = rnorm(1000, 0, 1),                # unit fe\n    state   = sample(1:40, 1000, replace=TRUE), # state id\n    mu      = rnorm(1000, .3, .2)               # treatment effect\n  )                \n\n  # year fixed effects\n  year = data.table(\n    year    = 1980:2010,\n    year_fe = rnorm(31, 0, 1)\n  )\n\n  # treatment groups by state\n  treat_taus = data.table(\n    state       = sample(1:40, 40),\n    cohort_year = sort(rep(c(1986, 1992, 1998, 2004), 10))\n  )\n\n  # full interaction of unit X year\n  out = CJ(\n    unit = 1:1000,\n    year = 1980:2010\n  )\n  out = merge(out, unit, by=\"unit\")\n  out = merge(out, year, by=\"year\")\n  out = merge(out, treat_taus, by=\"state\")\n\n  # error term, treatment indicator, and treatment effects\n  out[, error := rnorm(31000, 0, .5)][\n      , treat := fifelse(year >= cohort_year, 1, 0)][\n      , tau   := fifelse(treat == 1, mu, 0)]\n\n  # cumulative treatment effects\n  setkey(out, unit, year)\n  out[, tau_cum := cumsum(tau), by=\"unit\"]\n\n  # dependent variable\n  out[, dep_var := unit_fe + year_fe + tau_cum + error]\n\n  return(out)\n\n}\n", block: true, lang: "r"))

= Plot data from a single simulation
<plot-data-from-a-single-simulation>
#calepin_runtime.chunk_from_raw_plain("r", raw("dat = make_data()\n\n# empty plot window\nplot(0,\n     type = \"n\",\n     ylim = c(-8, 20),\n     xlim = c(1980, 2010),\n     xlab = \"\",\n     ylab = \"Outcome variable\")\n\n# one line per firm\nfor (i in 1:1000) {\n  lines(x   = dat[unit==i]$year,\n        y   = dat[unit==i]$dep_var,\n        col = adjustcolor(\"grey\", alpha=.1))\n}\n\n# means by treatment cohort\ncohorts = dat[, .(dep_var = mean(dep_var)), by=.(cohort_year, year)]\n\nyears <- c(\n  \"#CC6677\" = 1986,\n  \"#332288\" = 1992,\n  \"#DDCC77\" = 1998,\n  \"#117733\" = 2004\n) \n\nfor (y in years) {\n  abline(v   = y,\n         col = names(years)[years==y],\n         lwd = 3)\n  lines(x   = cohorts[cohort_year==y]$year,\n        y   = cohorts[cohort_year==y]$dep_var,\n        col = names(years)[years==y],\n        lwd = 3)\n}\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("# simulate data\ndat = make_data()\n\n# drop 2004 treatment\ndat = dat[year <= 2003]\n\n# years since/to treatment\ndat[, rel_year := year - cohort_year]\nmin_year = dat[cohort_year==2004, min(rel_year)]\nmax_year = dat[cohort_year==2004, max(rel_year)]\n\n# identification requires dropping two dummies\n# dat[, rel_year := fifelse(!rel_year %in% c(min_year, -1), as.character(rel_year), \"omitted\")][\n    # , rel_year := factor(rel_year)][\n    # , rel_year := relevel(rel_year, ref=c(\"omitted\")]\ndat[, rel_year := factor(rel_year, sort(unique(rel_year)))]\n\n# regression model\nf = dep_var ~ rel_year | unit + year\nmod = feols(f, data=dat)\n\n# clean results\nout = data.table(\"term\" = names(coef(mod)), \"estimate\" = coef(mod))\nout = out[ , term := as.numeric(gsub(\".*year\", \"\", term))]\nout = out[term %in% -5:5]\n", block: true, lang: "r"))

= Plot results
<plot-results>
#calepin_runtime.chunk_from_raw_plain("r", raw("# event study estimates\nplot(x    = out$term,\n     y    = out$estimate, \n     pch=20,\n     xlim = c(-5, 5),\n     ylim = c(-.5, 1.5),\n     xlab = \"Relative time\",\n     ylab = \"Estimate\")\n\n# truth\ntruth = data.table(term=-5:5)\ntruth[, estimate := fifelse(term >= 0, (term + 1) * .3, 0)]\nlines(x   = truth$term,\n      y   = truth$estimate,\n      col = \"#CC6677\",\n      lty = \"dashed\")\n", block: true, lang: "r"))
