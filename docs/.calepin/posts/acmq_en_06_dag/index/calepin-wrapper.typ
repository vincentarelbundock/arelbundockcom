#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "111839815bc2bdfa-1349cde127705c16"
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
  echo: false,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Directed Acyclic Graphs], author: "Vincent Arel-Bundock")
#metadata((title: "Directed Acyclic Graphs", author: "Vincent Arel-Bundock", date: "2023-08-05", kind: "post", hidden: true)) <website-metadata>

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Directed Acyclic Graphs
This notebook offers an ultra-simple overview of Directed Acyclic Graphs
(DAGs). My goal is to introduce readers who are unfamiliar with DAGs to
tools which can help answer three critical questions:

+ Is it possible to identify the effect of X on Y?
+ What control variables do I need to #emph[include] in my regression
  model?
+ What control variables do I need to #emph[exclude] from my regression
  model?

The presentation is informal; it privileges intuition over rigor. My
target audiences are math-phobic students and researchers who want a
quick introduction to the backdoor criterion.

I include several simulations in R. My experience is that these
simulations reinforce intuitions.

This notebook is a translated copy of Chapter 6 from the French open
access textbook that I published a couple years ago:

#quote(block: true)[
Arel-Bundock, Vincent. Analyse Causale et Méthodes Quantitatives: Une
Introduction Avec R, Stata et SPSS. Presses de l'Université de Montréal,
\2021.
https:/\/www.pum.umontreal.ca/catalogue/analyse\_causale\_et\_methodes\_quantitatives.
]

The translation was made entirely using Chat-GPT 4. I did not really
check it. Please let me know if you find errors.

I may be willing to translate a few more chapters with DAGs and R
simulations, covering topics like omitted variable bias, selection bias,
and measurement error. Tell me if you are interested.

= Introduction
<introduction>
The first part of the \@Are2021 book introduces several descriptive
analysis techniques, including visualization, univariate statistics,
bivariate association measures, and linear regression. Unfortunately,
the results produced by these techniques cannot automatically be
interpreted causally, since causality is not a purely statistical or
mathematical property. To determine whether a relationship is causal, we
must complement the #emph[statistical] analysis with a
#emph[theoretical] analysis.

This chapter introduces the directed acyclic graph (DAG), a tool that
will help us identify the necessary conditions for giving a causal
interpretation to statistical results. DAGs will also help us identify
the control variables that must be included in a multiple regression
model as well as those that must be excluded.

In his book #emph[Causality], \@Pea2000 introduces "Structural Causal
Models" and shows how counterfactual comparisons can be graphically
analyzed with a tool called the "directed acyclic graph." DAGs offer a
powerful and intuitive vocabulary for visually encoding our theories and
research hypotheses.

To draw a DAG, an analyst must first mobilize their knowledge of the
domain of study. This knowledge may be logically derived from a theory,
informed by empirical analysis, or drawn from previous scientific
studies. Based on this background knowledge, a researcher identifies the
variables relevant to their theory and draws arrows to represent the
causal relationships between each variable.

For example, imagine a researcher trying to measure the effect of
education on political ideology. Previous studies suggest that, on
average, (1) education increases individual income; (2) individual
income increases support for political parties promising tax cuts; (3)
parental income increases their children's education; and (4) parental
income increases their children's income.

These causal relationships can be represented by the following DAG:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\usetikzlibrary{graphs,arrows,positioning}\n\\tikzset{main node/.style={circle,draw,minimum size=1cm,inner sep=0pt}}\n\\tikzset{\n    >=stealth',\n    punkt/.style={\n           rectangle,\n           rounded corners,\n           draw=black, very thick,\n           text width=6.5em,\n           minimum height=2em,\n           text centered},\n    pil/.style={\n           ->,\n           thick,\n           shorten <=2pt,\n           shorten >=2pt,\n           sloped,\n           anchor=south,\n           auto=false}\n}\n\n\\begin{tikzpicture}[->, x=3cm, y=2cm]\n\\node (E) at (0,0) {Education};\n\\node (R) at (1,0) [align=center] {Individual\\\\ income};\n\\node (P) at (0,-1) [align=center] {Parental\\\\ income};\n\\node (G) at (2,0) [align=center] {Political\\\\ ideology};\n\\path (E) edge (R);\n\\path (R) edge (G);\n\\path (P) edge (E);\n\\path (P) edge (R);\n\\path (E) edge [bend left=25] (G);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

Drawing a DAG serves three main functions. First, any causal analysis
necessarily relies on theoretical assumptions, not just mathematical or
statistical relationships. Drawing a DAG forces the analyst to reveal
their assumptions and research hypotheses explicitly and transparently.

Next, the formal techniques we will introduce in this chapter allow us
to analyze a DAG and answer the following question: is it possible to
identify the causal effect of the independent variable on the dependent
variable?

Finally, studying a DAG allows us to identify the control variables that
must be #emph[included] in the multiple regression model as well as
those that must be #emph[excluded].

= #emph[Directed] Acyclic Graphs
<directed-acyclic-graphs>
The first notable characteristic of a DAG is that it is a "directed"
graph. A DAG is directed because the arrows that compose it indicate the
direction of the causal relationship between variables.

In a DAG, causal relationships are always unidirectional.#footnote[A
later chapter discusses bidirectional causality.] When drawing an arrow
pointing from $A$ to $B$, we signal that $A$ causes $B$, not the
reverse: $ A arrow.r B $

When two causal relationships follow each other, we say they form a
"path." For example, if $A$ causes $B$ and $B$ causes $C$, we obtain the
following path: $ A arrow.r B arrow.r C $

We say that a variable is the "descendant" of another variable if it is
downstream in the path. We say that a variable is the "ancestor" of
another variable if it is upstream in the path. In the example above,
$A$ and $B$ are the ancestors of $C$, while $B$ and $C$ are the
descendants of $A$.

In structural causal theory, $A$ causes $C$ if and only if $A$ is an
ancestor of $C$. In other words, $A$ causes $C$ if and only if there is
a path between $A$ and $C$ where all arrows point towards $C$.

In this path, $A$ causes $C$: $ A arrow.r B arrow.r C $

In this path, $A$ does #emph[not] cause $C$: $ A arrow.r B arrow.l C $

When there is no causal path between $A$ and $C$, it means that there is
no causal relationship between these two variables. On average, an
unbiased estimator of the causal effect of $A$ on $C$ should then
produce an estimate equal to zero.

= Directed #emph[Acyclic] Graphs
<directed-acyclic-graphs-1>
The second important characteristic of a DAG is that it is "acyclic". In
this context, the term "acyclic" means that the DAG does not contain a
circular path that takes us back to the starting point, and where all
arrows point in the same direction.

For example, this graph is a valid DAG, as it does not include a cycle:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=1cm, y=1cm]\n\\node (X) at (0,0) {$A$};\n\\node (Z1) at (1,0) {$B$};\n\\node (Z2) at (1,-1) {$C$};\n\\node (Y) at (2,0) {$D$};\n\\path (X) edge (Z1);\n\\path (Z1) edge (Y);\n\\path (Z1) edge (Z2);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

This graph is #emph[not] a valid DAG, as it includes a cycle:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=1cm, y=1cm]\n\\node (X) at (0,0) {$A$};\n\\node (Z1) at (1,0) {$B$};\n\\node (Z2) at (1,-1) {$C$};\n\\node (Y) at (2,0) {$D$};\n\\path (X) edge (Z1);\n\\path (Z1) edge (Y);\n\\path (Z1) edge (Z2);\n\\path (Z2) edge (X);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

This characteristic of the DAG is important because the theoretical
results that we will introduce later have only been mathematically
proven in the context of acyclic graphs \[\@Pea2000\].

= Causal Effect vs Statistical Information
<causal-effect-vs-statistical-information>
To analyze a DAG, it is helpful to distinguish two phenomena: causal
effect and statistical information.

Previously, we saw that a DAG can only represent a unidirectional causal
effect. In a DAG, the causal effect flows from cause to effect, but
never from effect to cause. In contrast, statistical information can
flow in both directions. The cause can give us information about the
effect, and the effect can give us information about the
cause.#footnote[More formally, we say that statistical information flows
between two variables $A$ and $C$ if observing the value of $A$ changes
our estimate of $P\(C = c\)$, and if observing the value of $C$ changes
our estimate of $P\(A = a\)$.]

Consider the following DAG:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm]\n\\node (X) at (0,0) {Rain};\n\\node (Y) at (1,0) {Soil Moisture};\n\\path (X) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

When it rains, the soil becomes moist. In this example, rain causes soil
moisture and not the other way around. The causal relationship is
unidirectional. However, if we see that the soil is moist, we can deduce
that it rained recently. The moist soil gives us relevant information to
deduce (or predict) whether there was rain in the last few hours. The
effect gives us information about the cause. Even if causal
relationships are always unidirectional, statistical information can
sometimes flow in both directions.

Statistical information can also flow along more complex paths. For
example, individuals with risky sexual behaviors are more likely to
contract a sexually transmitted infection (STI) and experience a burning
sensation during urination:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm]\n\\node (X) at (0,0) [align=center] {Risky\\\\Behavior};\n\\node (Y) at (1,0) {Infection};\n\\node (Z) at (2,0) {Burning};\n\\path (X) edge (Y);\n\\path (Y) edge (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In this DAG, the relationship is unidirectional, going from "Risky
Behavior" to "Infection" to "Burning", in that order. However,
statistical information flows in both directions.

The left end of the path allows us to better predict the right end of
the path: individuals with risky sexual behavior are more likely to
experience symptoms of an STI. A friend who notices Alexandre's risky
behavior warns him that he might feel a burning sensation soon.

The right end of the path allows us to better predict the left end of
the path: individuals who experience a burning sensation during
urination are more likely to have contracted an STI by engaging in risky
activities. A doctor who notices that Alexandre experiences a burning
sensation during urination asks him about his sexual behavior and
recommends a blood test for screening.

When statistical information flows between $A$ and $C$, we say that the
path between these two variables is "open". When information does not
flow between $A$ and $C$, we say that the path between these two
variables is "closed".

= Typology of Paths
<typology-of-paths>
What determines whether a path is open or closed? To answer this
question, we introduce a typology of paths. There are three basic causal
structures:

+ Fork: $A arrow.l B arrow.r C$
+ Chain: $A arrow.r B arrow.r C$
+ Collider: $A arrow.r B arrow.l C$

The rest of this section describes the characteristics of these three
types of paths. Two conclusions will be particularly important: (1)
chains and forks are open, but colliders are closed; (2) when a
regression model controls for the central link of a path, it reverses
the flow of information: a closed path becomes open, and an open path
becomes closed.

== Fork: $A arrow.l B arrow.r C$
<fork-a-leftarrow-b-rightarrow-c>
A fork is composed of a cause $B$ and two effects $A$ and $C$. For
example, a heatwave has two consequences: it raises the mercury level in
the thermometer and increases ice cream sales.

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm]\n\\node (X) at (0,0) {Mercury};\n\\node (Y) at (1,0) {Temperature};\n\\node (Z) at (2,0) {Ice cream};\n\\path (Y) edge (X);\n\\path (Y) edge (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#emph[A fork is open] because statistical information flows between its
two endpoints: the left endpoint of the fork allows us to better predict
the right endpoint, and vice versa. When we see the mercury rise, we can
predict that ice cream sales will increase. Conversely, if ice cream
sales are high, we can predict that the mercury level in the thermometer
is high. Observing one end of the fork gives us information about the
other end. The fork is open.

In a previous chapter, we studied the linear regression model using
least squares. This model allowed us to analyze data by "controlling" or
"holding constant" certain variables. Intuitively, when we control a
variable in a regression model, it is as if we fix that variable to a
single constant and known value. Controlling a variable in a regression
model is like observing that variable take a given value. This control
has a decisive effect on the flow of information in a DAG.

#emph[Controlling the central link of a fork closes the path.] For
example, if we already know that the outside temperature is 35 °C, it is
useless to look at the mercury to predict ice cream sales. If we already
know the exact temperature, the height of the mercury column does not
give us any additional information to better predict; knowing the
central link of the fork is enough. When we fix the central link of a
fork, the two endpoints no longer "communicate".

== Chain: $A arrow.r B arrow.r C$
<chain-a-rightarrow-b-rightarrow-c>
A chain is a sequence of two causal relationships: $A$ causes $B$, and
$B$ causes $C$. We have already considered an example of a chain in the
previous section: risky sexual behaviors increase the likelihood of
contracting an STI, and an infection increases the risk of feeling a
burning sensation during urination.

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm]\n\\node (X) at (0,0) [align=center] {Risky behavior};\n\\node (Y) at (1,0) {Infection};\n\\node (Z) at (2,0) {Burning sensation};\n\\path (X) edge (Y);\n\\path (Y) edge (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#emph[A chain is open] because statistical information flows between its
two endpoints: knowing the cause gives us relevant information to
predict the effect, and knowing the effect gives us relevant information
to predict the cause. Observing one end of the chain gives us
information about the other end. The chain is open.

#emph[Controlling the central link of a chain closes the path.] For
example, Alexander's doctor could directly measure the central link of
the chain ("Infection") by administering a blood test. Imagine that this
test reveals that Alexander has #emph[not] contracted an STI. After
directly measuring the infection, the left endpoint of the chain no
longer helps us predict the right endpoint of the chain. Knowing
Alexander's sexual habits does not help us predict whether he feels a
burning sensation since the doctor already knows that Alexander has
#emph[not] contracted an STI. After directly measuring the infection,
the right endpoint of the chain no longer helps us predict the left
endpoint of the chain. Since the burning sensation is #emph[not] linked
to an STI, this symptom does not give us any clues to predict
Alexander's sexual behavior.

After observing the central link of a chain, the effect no longer helps
us predict the cause. When we fix the central link of a chain, its two
endpoints no longer "communicate". When we control the variable in the
middle of a chain, the path becomes closed.

== Collider: $A arrow.r B arrow.l C$
<collider-a-rightarrow-b-leftarrow-c>
A collider is composed of two variables $A$ and $C$ that contribute to
causing the same effect $B$. For example, a hockey team is more likely
to win if it plays well and if the referee is biased in its favor.

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm]\n\\node (X) at (0,0)  [align=center] {Team\\\\Performance};\n\\node (Y) at (1,0)  [align=center] {Victory};\n\\node (Z) at (2,0)  [align=center] {Referee\\\\Bias};\n\\path (X) edge (Y);\n\\path (Z) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#emph[A collider is closed] because statistical information does not
flow between its two endpoints. The fact that a referee is biased in
favor of a team does not give us any information about the quality of
the team's play.#footnote[This requires that referees do not
systematically try to help winning or losing teams.] Likewise, a team's
performance tells us little about the potential bias of the referee.
Observing one end of the collider does not give us any information about
the other end. The path is closed.

#emph[Controlling the central link of a collider opens the path.] If we
know that a team won even though they played poorly, the chances that
the referee was biased are higher. On the other hand, if we know that a
team won even though the referee was not biased, the chances that the
team played well are higher. Knowing the central link of a collider
allows us to make the connection between its endpoints. When we fix the
central link, the two endpoints "communicate".

== Forks, chains, and collisions
<forks-chains-and-collisions>
In summary, the three causal structures have the following properties:
$ A arrow.l B arrow.r C &  & upright("Open")\
A arrow.r B arrow.r C &  & upright("Open")\
A arrow.r B arrow.l C &  & upright("Closed") $

When the analyst controls for a variable in a multiple regression model,
we draw a frame around the variable. For example, if the analyst
controls for variable $B$, we write:
$#box(stroke: black, inset: 3pt, [$ B $])$. As we have already seen, a
statistical model that controls for the central link of the path
reverses the flow of information: the fork and the chain become closed,
and the collision becomes open:
$ A arrow.l #box(stroke: black, inset: 3pt, [$ B $]) arrow.r C &  & upright("Closed")\
A arrow.r #box(stroke: black, inset: 3pt, [$ B $]) arrow.r C &  & upright("Closed")\
A arrow.r #box(stroke: black, inset: 3pt, [$ B $]) arrow.l C &  & upright("Open") $

Finally, it is useful to highlight a counterintuitive phenomenon:
controlling the descendant of a collision opens the path. For example,
in the following DAG, the path between $A$ and $C$ is closed by the
collision $A arrow.r B arrow.l C$. However, if we control $D$, the flow
of information is reversed, and the path between $A$ and $C$ becomes
open:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=1cm, y=1cm]\n\\node (X) at (0,0) {$A$};\n\\node (Y) at (1,0) {$B$};\n\\node (Z) at (2,0) {$C$};\n\\node[draw,rectangle] (W) at (1,-1) {$D$};\n\\path (X) edge (Y);\n\\path (Z) edge (Y);\n\\path (Y) edge (W);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

== Combinations of forks, chains, and collisions
<combinations-of-forks-chains-and-collisions>
A path can be composed of several forks, chains, or collisions. A
complex path is open if, and only if, all the links that make it up are
open. As soon as a single link is closed, the path as a whole is closed.

For example, this path between $A$ and $E$ is open because all the links
that make it up are forks or chains:
$ A arrow.l B arrow.l C arrow.l D arrow.r E #h(2em) upright("Open") $

In contrast, this path between $A$ and $E$ is closed because it contains
a collision:
$ A arrow.r B arrow.l C arrow.r D arrow.r E #h(2em) upright("Closed") $

If at least one of the links in the path between $A$ and $E$ is closed,
the entire path is closed. For example:
$ A arrow.l B arrow.l C arrow.l #box(stroke: black, inset: 3pt, [$ D $]) arrow.r E &  & upright("Closed")\
A arrow.l #box(stroke: black, inset: 3pt, [$ B $]) arrow.l #box(stroke: black, inset: 3pt, [$ C $]) arrow.l #box(stroke: black, inset: 3pt, [$ D $]) arrow.r E &  & upright("Closed")\
A arrow.r #box(stroke: black, inset: 3pt, [$ B $]) arrow.l C arrow.r D arrow.r E &  & upright("Open") $

Since controlling the descendant of a collision reverses the flow of
information, this path is open:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=1cm, y=1cm]\n\\node (V) at (0,0) {$A$};\n\\node (W) at (1,0) {$B$};\n\\node (X) at (2,0) {$C$};\n\\node (Y) at (3,0) {$D$};\n\\node (Z) at (4,0) {$E$};\n\\node [draw,rectangle] (K) at (1,-1) {$F$};\n\\path (V) edge (W);\n\\path (X) edge (W);\n\\path (X) edge (Y);\n\\path (Y) edge (Z);\n\\path (W) edge (K);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

= Causal Identification
<causal-identification>
We now have the necessary tools to dissect a DAG and determine under
what conditions a statistical model allows for the identification of
causal effects. The following two conditions are sufficient for the
causal effect of $X$ on $Y$ to be identifiable:

+ The statistical model does not control for a descendant of $X$.
+ All "backdoor paths" between $X$ and $Y$ are closed.

Identification condition 1 identifies the variables that should be
excluded from a statistical model, and identification condition 2
identifies the control variables that should be included. We will now
consider these two fundamental conditions in sequence.

== Condition 1: Do not control for descendants of $X$
<condition-1-do-not-control-for-descendants-of-x>
The first rule of causal identification is to avoid controlling for a
variable that is downstream of the cause of interest (i.e., a
descendant). In general, a statistical model that controls for a
descendant of $X$ will not identify the total causal effect of $X$ on
$Y$.#footnote[Sometimes, when a descendant is #emph[not] on a path that
connects cause $X$ to effect $Y$, controlling for this variable will not
affect the estimates produced by our model. This control would then be
harmless but unnecessary.]

To understand the intuition behind this rule, consider a DAG
representing a theoretical model of wage determination based on gender:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (G) at (0,0) {Gender};\n\\node (O) at (1,-1) {Occupation};\n\\node (S) at (2,0) {Wage};\n\\path (G) edge (O);\n\\path (G) edge (S);\n\\path (O) edge (S);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In this DAG, gender can have an effect on wages through two paths.
First, there could be direct discrimination in wage determination.
Second, there could be an indirect mechanism of structural
discrimination that goes through occupation. For example, if women or
transgender people are less likely to be promoted to management
positions within a company, their wages will be lower. A study on
discrimination "at comparable occupation," that is, a statistical
analysis that controls for the occupation of individuals, would ignore
one of the main mechanisms that link gender and wages. In this type of
study, the total causal effect of gender on wages is not
identified.#footnote[In a later chapter, we will see how to study
"partial" effects, which we will then call "direct" and "indirect"
effects.]

== Condition 2: Close the backdoor paths
<condition-2-close-the-backdoor-paths>
The second rule of causal identification is that all backdoor paths must
be closed. A "backdoor path" is a path that meets two conditions:

+ The path connects cause $X$ to effect $Y$.
+ One end of the path points to $X$.

Intuitively, a backdoor path represents "causes of the cause" (the path
points to $X$). When factors determining the value of $X$ are related to
$Y$ (the path is open), condition 2 of causal identification is
violated, and it is impossible to estimate the causal effect of $X$ on
$Y$.

To check if condition 2 of causal identification is met, proceed in
three steps:

+ list all paths that connect cause $X$ to effect $Y$, i.e., the list of
  all paths where the cause and effect are at different ends;
+ identify paths with one end pointing to $X$\;
+ check if these paths are open.

For example, imagine a researcher is interested in the causal effect of
family breakdown (e.g., divorce) on the likelihood of a person becoming
homeless:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=2cm]\n\\node (X) at (0,0) [align=center] {Family Breakdown};\n\\node (Y) at (2,0) [align=center] {Homelessness};\n\\node (Z) at (0,-1) [align=center] {Mental Health};\n\\path (X) edge (Y);\n\\path (Z) edge (Y);\n\\path (Z) edge (X);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

This DAG posits that family breakdown causes homelessness. It also
suggests that a mental health disorder could be a common cause of the
other two phenomena; this disorder could increase the likelihood of
family breakdown and homelessness. This third factor opens a backdoor
path between the cause and the effect of interest to the researcher.
$ upright("Family Breakdown") arrow.l #box(stroke: black, inset: 3pt, [$ upright("Mental Health") $]) arrow.r upright("Homelessness") $

To estimate the causal effect of family breakdown on homelessness,
mental health disorders that could have caused the other two variables
must be controlled. To estimate the causal effect, the backdoor path
must be closed.

Intuitively, rule 2 of causal identification indicates how to eliminate
spurious relationships or other possible explanations.

= Examples
<examples>
To illustrate how the rules of causal identification can be deployed in
practice, we revisit the DAG with which we opened the chapter:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=3cm, y=2cm]\n\\node (E) at (0,0) {Education};\n\\node (R) at (1,0) [align=center] {Individual\\\\ Income};\n\\node (P) at (0,-1) [align=center] {Parents'\\\\ Income};\n\\node (G) at (2,0) [align=center] {Political\\\\ Ideology};\n\\path (E) edge (R);\n\\path (R) edge (G);\n\\path (P) edge (E);\n\\path (P) edge (R);\n\\path (E) edge [bend left=25] (G);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In this example, the researcher is trying to estimate the causal effect
of "Education" on "Political Ideology". Rule 1 of causal identification
tells us not to control the descendants of the cause of interest.
Therefore, our statistical model should #emph[not] control the variable
"Individual Income."

Rule \#2 of causal identification tells us to close all backdoor paths.
In this case, there is a backdoor path between the cause and effect:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->, x=2.8cm]\n\\node (E) at (0,0) {Education};\n\\node (P) at (1,0) [align=center] {Parents'\\\\ Income};\n\\node (R) at (2,0) [align=center] {Individual\\\\ Income};\n\\node (G) at (3,0) [align=center] {Political\\\\ Ideology};\n\\path (R) edge (G);\n\\path (P) edge (E);\n\\path (P) edge (R);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

To close this path, we could control the variable "Parents' Income" or
the variable "Individual Income." However, since "Individual Income" is
a descendant of "Education," controlling this variable would violate
condition 1 of causal identification. Therefore, identifying the causal
effect of "Education" on "Political Ideology" requires us to control the
variable "Parents' Income" and #emph[not] control the variable
"Individual Income."

This strategy could be operationalized by a linear model:
$ upright("Ideology") = beta_0 + beta_1 upright("Education") + beta_2 upright("Parents’ Income") + epsilon $

The next figure shows six additional examples. In each of these GOAs,
the framed variables need to be controlled if we want to estimate the
causal effect of $X$ on $Y$.

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0,-1) {$Z$};\n\\path (X) edge (Y);\n\\path (Z) edge (X);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0,-1) {$Z$};\n\\path (X) edge (Y);\n\\path (Z) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0,-1) {$Z$};\n\\path (X) edge (Y);\n\\path (X) edge (Z);\n\\path (Y) edge (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0,-1) {$\\boxed{Z}$};\n\\path (X) edge (Y);\n\\path (Z) edge (X);\n\\path (Z) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (2,0) {$Y$};\n\\node (Z1) at (1,0) {$Z_1$};\n\\node (Z2) at (0,-1) {$\\boxed{Z_2}$};\n\\path (X) edge (Z1);\n\\path (Z1) edge (Y);\n\\path (Z2) edge (X);\n\\path (Z2) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (2,0) {$Y$};\n\\node (Z1) at (1,0) {$Z_1$};\n\\node (Z2) at (1,-1) {$Z_2$};\n\\path (X) edge (Z1);\n\\path (Z1) edge (Y);\n\\path (Z2) edge (Z1);\n\\path (Z2) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (2,0) {$Y$};\n\\node (Z1) at (1,1) {$\\boxed{Z_1}$};\n\\node (Z2) at (1,0) {$Z_2$};\n\\node (Z3) at (1,-1) {$Z_3$};\n\\path (X) edge (Z2);\n\\path (Z1) edge (X);\n\\path (Z1) edge (Y);\n\\path (Z2) edge (Y);\n\\path (Z2) edge (Z3);\n\\path (Y) edge (Z3);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In panel (A), there is no backdoor path, so we don't need to control
anything. In order to estimate the causal effect of $X$ on $Y$, it is
enough to measure the bivariate association between these variables.

In panel (B), there is no backdoor path. Once again, it is unnecessary
to control for third factors; bivariate regression is sufficient.

In panel (C), there are two paths connecting $X$ to $Y$. First, there is
the causal path of interest: $X arrow.r Y$. Next, there is a non-causal
path: $X arrow.r Z arrow.l Y$. This path is not a backdoor path since
its end does not point into $X$. Therefore, we don't need to act to
close this path. In fact, as $Z$ is a descendant of $X$, controlling $Z$
would violate the first condition of causal
identification.#footnote[Since $X arrow.r Z arrow.l Y$ is a collider,
controlling $Z$ would open the flow of information on this non-causal
path and bias our results.]

In panel (D), there is an open backdoor path: $X arrow.l Z arrow.r Y$.
It is therefore essential to control $Z$ if we want to estimate the
causal effect of $X$ on $Y$.

In panel (E), there is a backdoor path: $X arrow.l Z_2 arrow.r Y$. In
this context, it is essential to control $Z_2$ if we want to estimate
the causal effect of $X$ on $Y$. It is also important not to control
$Z_1$, as this variable is a descendant of $X$.

In panel (F), there is no open backdoor path. The effect of $X$ on $Y$
is identifiable, even if we do not control any variables.

Panel (G) shows a slightly more complex theoretical model. In this
model, three paths connect variables $X$ and $Y$:
$ X arrow.r Z_2 arrow.r Y\
X arrow.r Z_2 arrow.r Z_3 arrow.l Y\
X arrow.l Z_1 arrow.r Y $

In the first two paths, variables $Z_2$ and $Z_3$ are both descendants
of $X$. Following the first condition of causal identification, we know
not to control these variables. The third path is open and ends with an
arrow pointing towards $X$. The second condition of causal
identification states that it is essential to close this backdoor path
by controlling $Z_1$. To estimate the causal effect of $X$ on $Y$, we
must therefore control $Z_1$, but avoid controlling $Z_2$ or $Z_3$.

= Lessons
<lessons>
Graphical causal analysis allows us to draw several practical lessons
for the analysis of quantitative data and causal inference. In
particular, causal graphs demonstrate the usefulness of randomized
experiments, highlight the dangers associated with post-treatment bias,
and reveal an important limitation of multiple regression models.

== Randomized experiments
<randomized-experiments>
The second condition of causal identification shows why randomized
experiments are often considered the "gold standard" for causal
inference. If the treatment value is determined purely randomly, then
the treatment has no ancestors. By construction, none of the arrows in
the causal graph point to the cause, and there is no backdoor path. In
an experiment where the treatment value is random, the second condition
of causal identification is automatically satisfied. This is why
randomized experiments are often considered a privileged method for
studying causal relationships.

== Post-treatment bias
<post-treatment-bias>
The first condition of identification helps us understand a problem that
many methodologists call "post-treatment bias." This type of bias occurs
when an analyst controls for a descendant of the cause. This violates
the first condition of causal identification and risks introducing
post-treatment bias. This type of bias can take two specific forms:
closing a causal path and opening a non-causal path.

=== Closing a causal path
<closing-a-causal-path>
The first form of post-treatment bias is illustrated by this causal
graph:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0.5,-1) {$\\boxed{Z}$};\n\\path (X) edge (Y);\n\\path (X) edge (Z);\n\\path (Z) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In this case, there are two causal paths through which variable $X$
influences $Y$: $X arrow.r Y$ and $X arrow.r Z arrow.r Y$. The variable
$Z$ is posterior to the cause $X$, as it is downstream in the causal
chain. Controlling the variable $Z$ in a regression model would close
one of the two causal paths and produce a biased estimate of the "total"
effect of $X$ on $Y$.#footnote[For more details on the concept of
"total" effect, see the chapter on mediation analysis.]

=== Opening a non-causal path.
<opening-a-non-causal-path.>
The second form of post-treatment bias is illustrated by this causal
graph:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0.5,-1) {$\\boxed{Z}$};\n\\path (X) edge (Y);\n\\path (Y) edge (Z);\n\\path (X) edge (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

In this case, there is only one causal path between the two variables of
interest: $X arrow.r Y$. The second path linking $X$ and $Y$ is
non-causal since the arrows do not all point from $X$ to $Y$. Moreover,
the path $X arrow.r Z arrow.l Y$ is closed because it is a collision.
However, if the analyst estimates a multiple regression model that
controls for $Z$, the non-causal path becomes open and allows
statistical information to pass through:
$X arrow.r #box(stroke: black, inset: 3pt, [$ Z $]) arrow.l Y$. This
#emph[non-causal] statistical information biases our estimate of the
effect of $X$ on $Y$.

In general, we should avoid controlling for descendants of the cause we
are interested in. Violating the first condition of identification risks
introducing post-treatment bias and distorting our conclusions.

== Interpretation of control variables
<interpretation-of-control-variables>
Causal graph analysis also helps develop an important reflex: in a
multiple regression model, it is often preferable #emph[not] to directly
interpret the coefficients associated with control variables. In
general, these coefficients do not estimate causal relationships. The
following causal graph illustrates the problem well:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (1,0) {$Y$};\n\\node (Z) at (0,-1) {$Z$};\n\\path (X) edge (Y);\n\\path (Z) edge (X);\n\\path (Z) edge (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

To identify the causal effect of $X$ on $Y$, we must close the backdoor
path by controlling for $Z$ (identification condition 2). To estimate
the causal effect of $X$ on $Y$, we could estimate the following linear
regression model: $ Y = beta_0 + beta_1 X + beta_2 Z + epsilon $

In contrast, to identify the causal effect of $Z$ on $Y$, we must avoid
controlling for $X$, since $X$ is a descendant of $Z$ (identification
condition 1). To estimate the causal effect of $Z$ on $Y$, we could
estimate the following linear regression model:
$ Y = alpha_0 + alpha_1 Z + nu $

The first model allows estimating the causal effect of $X$, but not the
causal effect of $Z$. The second model allows estimating the causal
effect of $Z$, but not the causal effect of $X$. In general, it is
therefore prudent not to interpret the coefficients associated with
control variables in a multiple regression model. Ideally, each research
question should be tested using a separate model.

= Simulations
<simulations>
To reinforce our intuition about the rules of causal identification, it
is useful to proceed with simulations. The objective of this exercise is
to create an artificial dataset that conforms exactly to the causal
theory encoded by a DAG. Since we have created this dataset ourselves,
we know precisely the true value of the causal effect that a good
statistical model should estimate. We can thus compare the performance
of different empirical approaches.

== Simulation 1: Simple causal relationship
<simulation-1-simple-causal-relationship>
In the following model, an increase of one unit in $X$ causes an
increase of 1.7 units in $Y$:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\tikzset{pil/.style={->,thick,shorten <=2pt,shorten >=2pt,sloped,anchor=south,auto=false}}\n\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (2,0) {$Y$};\n\\path (X) edge node[pil] {1.7} (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

To create synthetic data that conforms to this model, we use the
`rnorm(n)` function, which draws $n$ random numbers from a normal
distribution. Since $X$ has no ancestors, this variable is purely
random. $Y$, on the other hand, is equal to $1.7 dot.op X$, plus a
random component:

#calepin_runtime.chunk_from_raw_plain("r", raw("n <- 100000\nX <- rnorm(n)\nY <- 1.7 * X + rnorm(n)\n", block: true, lang: "r"))

Un bon modèle statistique devrait estimer que l'effet causal de $X$ sur
$Y$ est (approximativement) égal à 1,7. Comme prévu, le modèle de
régression linéaire estime le bon coefficient:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- lm(Y ~ X)\ncoef(mod)\n", block: true, lang: "r"))

== Simulation 2: Chain
<simulation-2-chain>
The previous example consisted of a single causal relationship. When we
study a chain of causal relationships, where each component of the chain
is linear, the causal effect is equal to the product of the individual
effects. For example, the true effect of $X$ on $Y$ in this DAG is
$3 dot.op 0.5 = 1.5$:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\tikzset{pil/.style={->,thick,shorten <=2pt,shorten >=2pt,sloped,anchor=south,auto=false}}\n\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Z) at (2,0) {$Z$};\n\\node (Y) at (4,0) {$Y$};\n\\path (X) edge node[pil] {3} (Z);\n\\path (Z) edge node[pil] {0.5} (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

It is easy to verify this result by simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("X <- rnorm(n)\nZ <- 3 * X + rnorm(n)\nY <- 0.5 * Z + rnorm(n)\nmod <- lm(Y ~ X)\n\ncoef(mod)\n", block: true, lang: "r"))

== Simulation 3: Collider
<simulation-3-collider>
Now, consider a DAG with a collider:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\tikzset{pil/.style={->,thick,shorten <=2pt,shorten >=2pt,sloped,anchor=south,auto=false}}\n\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (4,0) {$Y$};\n\\node (Z) at (2,-2) {$Z$};\n\\path (X) edge node[pil] {1.7} (Y);\n\\path (X) edge node[pil] {1.2} (Z);\n\\path (Y) edge node[pil] {0.8} (Z);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

We can simulate data that conforms to this DAG as follows:

#calepin_runtime.chunk_from_raw_plain("r", raw("X <- rnorm(n)\nY <- 1.7 * X + rnorm(n)\nZ <- 1.2 * X + 0.8 * Y + rnorm(n)\n", block: true, lang: "r"))

In this model, there is no backdoor path. Therefore, we do not need to
control for anything. In fact, since $Z$ is a descendant of $X$, it is
important not to control for this variable. The model without a control
variable produces a good estimate of the causal effect of $X$ on $Y$,
which is about 1.7:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- lm(Y ~ X)\ncoef(mod)\n", block: true, lang: "r"))

The model with the control variable produces a biased estimate of the
causal effect of $X$ on $Y$, which is about 0.45:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- lm(Y ~ X + Z)\ncoef(mod)\n", block: true, lang: "r"))

== Simulation 4: Fork
<simulation-4-fork>
This DAG encodes relations between 4 variables:

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\tikzset{pil/.style={->,thick,shorten <=2pt,shorten >=2pt,sloped,anchor=south,auto=false}}\n\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Z1) at (2,0) {$Z_1$};\n\\node (Y) at (4,0) {$Y$};\n\\node (Z2) at (0,-2) {$Z_2$};\n\\path (X) edge node[pil] {2} (Z1);\n\\path (Z1) edge node[pil] {0,25} (Y);\n\\path (Z2) edge node[pil] {1} (X);\n\\path (Z2) edge node[pil] {1} (Y);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

These commands simulate data which conform to the DAG above:

#calepin_runtime.chunk_from_raw_plain("r", raw("Z2 <- rnorm(n)\nX <- Z2 + rnorm(n)\nZ1 <- 2 * X + rnorm(n)\nY <- 0.25 * Z1 + Z2 + rnorm(n)\n", block: true, lang: "r"))

In this DAG, we need to close the backdoor path by controlling for $Z_2$
and avoid controlling for the descendant $Z_1$:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- lm(Y ~ X + Z2)\ncoef(mod)\n", block: true, lang: "r"))

== Simulation 5: Complex Model
<simulation-5-complex-model>
The following DAG reproduces the structure studied in panel (G).

#calepin_runtime.chunk_from_raw_plain("tikz", raw("\\tikzset{pil/.style={->,thick,shorten <=2pt,shorten >=2pt,sloped,anchor=south,auto=false}}\n\\begin{tikzpicture}[->]\n\\node (X) at (0,0) {$X$};\n\\node (Y) at (4,0) {$Y$};\n\\node (Z1) at (2,2) {$Z_1$};\n\\node (Z2) at (2,0) {$Z_2$};\n\\node (Z3) at (2,-2) {$Z_3$};\n\\path (X) edge node[pil] {2} (Z2);\n\\path (Z1) edge node[pil] {1} (X);\n\\path (Z1) edge node[pil] {1} (Y);\n\\path (Z2) edge node[pil] {0.5} (Y);\n\\path (Z2) edge node[pil] {1} (Z3);\n\\path (Y) edge node[pil] {1} (Z3);\n\\end{tikzpicture}\n", block: true, lang: "tikz"))

This code simulates data that conforms to the theoretical model:

#calepin_runtime.chunk_from_raw_plain("r", raw("Z1 <- rnorm(n)\nX <- Z1 + rnorm(n)\nZ2 <- 2 * X + rnorm(n)\nY <- 0.5 * Z2 + Z1 + rnorm(n)\nZ3 <- Z2 + Y + rnorm(n)\n", block: true, lang: "r"))

Since we created this dataset ourselves, following exactly the
relationships encoded in the DAG, we know that the true causal effect of
$X$ on $Y$ in this data is equal to $2 dot.op 0.5 = 1$. The theoretical
analysis of the DAG that we conducted earlier also showed that an
unbiased statistical model should #emph[include] $Z_1$, but
#emph[exclude] $Z_2$ and $Z_3$.

To verify the conclusion of our theoretical analysis, we estimate eight
models with different combinations of the three control variables $Z_1$,
$Z_2$, and $Z_3$:

#calepin_runtime.chunk_from_raw_plain("r", raw("M1 <- lm(Y ~ X + Z1)\nM2 <- lm(Y ~ X)\nM3 <- lm(Y ~ X + Z2)\nM4 <- lm(Y ~ X + Z3)\nM5 <- lm(Y ~ X + Z1 + Z2)\nM6 <- lm(Y ~ X + Z1 + Z3)\nM7 <- lm(Y ~ X + Z2 + Z3)\nM8 <- lm(Y ~ X + Z1 + Z2 + Z3)\n", block: true, lang: "r"))

The next table shows the results of these eight models. As expected, the
model with control over the variable $Z_1$ only is accurate (coefficient
of 1 for the variable $X$). On the other hand, #emph[the other seven
models produce incorrect results.] Choosing the right variables to
include and exclude from our statistical model is crucial.

#calepin_runtime.chunk_from_raw_plain("r", raw("#| label: tbl-gao-complex\n#| message: false\n#| echo: false\n#| warning: false\nlibrary(tidyverse)\nlibrary(broom)\nmodels <- list(M1, M2, M3, M4, M5, M6, M7, M8)\ntab <- models %>% map(~ tidy(.)[, 1:2])\nfor (i in seq_along(tab)) {\n    tab[[i]][[2]] = sprintf('%.1f', tab[[i]][[2]])\n    colnames(tab[[i]])[2] = i\n}\ntab <- tab %>% reduce(full_join, by='term')\ntab$term <- c('Constant', '$X$', '$Z_1$', '$Z_2$', '$Z_3$')\ncolnames(tab) <- c('Coefficients', paste0('M', 1:8))\noptions(knitr.kable.NA = '')\nknitr::kable(tab, digits = 2, booktabs=TRUE, escape=FALSE, caption=\"Results of eight linear regression models in a dataset where the true coefficient associated with variable $X$ is equal to 1.\")\n", block: true, lang: "r"))

= References
<references>
