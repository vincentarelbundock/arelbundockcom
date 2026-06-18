#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Frontdoor adjustment for causal inference: A primer with examples in `R`], author: "Vincent Arel-Bundock")
#metadata((title: "Frontdoor adjustment for causal inference: A primer with examples in `R`", author: "Vincent Arel-Bundock", date: "2021-01-24", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Frontdoor adjustment for causal inference: A primer with examples in `R`
This notebook has 3 objectives:

+ Offer some intuition about the "frontdoor" criterion and adjustment
  formula for causal inference.
+ Show how to derive the frontdoor both algebraically and
  algorithmically using the `dosearch` package for `R`.
+ Show how to apply the frontdoor adjustment formula in simulated data.

I assume that you know what a DAG and a backdoor path are.#footnote[Les
lecteurs francophones peuvent se référer au chapitre 6 de mon livre
"Analyse Causale et Méthodes Quantitatives", disponible gratuitement en
PDF:
https:/\/www.pum.umontreal.ca/catalogue/analyse\_causale\_et\_methodes\_quantitatives]
The data I will consider follows this data generating process, with a
cause $X$, a mediator $Z$, an outcome $Y$, and an unobserved confounder
$U$:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| fig-device-width: 5\n#| fig-device-aspect: .7\n#| fig-width: 80%\n#| message: false\n#| echo: false\n#| fig-align: center\nlibrary(ggdag)\n#theme_set(theme_dag_blank())\nco = read.table(header = TRUE, text = \"\n  x y name\n  0 0 X\n  1 0 Z\n  2 0 Y\n  1 1 U\")\nd = dagify(\n  X ~ U,\n  Z ~ X,\n  Y ~ Z,\n  Y ~ U,\n  coords = co)\nggdag(d)\n", block: true, lang: "r"))

\@Pea2009 uses the $d o\(\)$ operator to represent variables on which we
intervene or that we manipulate.#footnote[The manipulation could be
hypothetical or counterfactual.] For instance, the expression
$P\(Y\|d o\(X = x\)\)$ represents the distribution of the $Y$ when we
manipulate the treatment variable $X$ to give it a specific value $x$.

Our goal is to estimate $P\(Y\|d o\(X\)\)$. Unfortunately, this
relationship between $X$ and $Y$ is confounded by the unobserved
variable $U$, via this backdoor path: $X arrow.l U arrow.r Y$.
Therefore, we cannot estimate the causal quantity of interest directly.

Instead, we will estimate the effect of $X$ on $Y$ #emph[indirectly] via
frontdoor adjustment. The key intuition behind this approach is this:

#quote(block: true)[
In a causal chain with three nodes $X arrow.r Z arrow.r Y$, we can
estimate the effect of $X$ on $Y$ indirectly by combining two distinct
quantities: (1) an estimate of the effect of $X$ on $Z$, and (2) an
estimate of the effect of $Z$ on $Y$.
]

Roughly speaking, frontdoor adjustment thus proceeds in 3 steps:

+ Estimate $P\(Z\|d o\(X\)\)$
+ Estimate $P\(Y\|d o\(Z\)\,X\)$
+ Combine the two

To illustrate these steps, I will use a simulated dataset that conforms
to the DAG above, and where the true effect of $X$ on $Y$ is equal to
0.25:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(data.table)\nset.seed(731460)\n\nN = 1e5\nU = rbinom(N, 1, prob = .2)\nX = rbinom(N, 1, prob = .1 + U * .6)\nZ = rbinom(N, 1, prob = .3 + X * .5)\nY = rbinom(N, 1, prob = .1 + U * .3 + Z * .5)\ndat = data.table(X, Z, Y)\n", block: true, lang: "r"))

In the simplest case, we can estimate the effect of $X$ on $Y$ by
multiplying two linear regression coefficients.

Frist we estimate the effect of $Z$ on $X$. Since there is no open
backdoor, we do not need to control for other variables:

#calepin_runtime.chunk_from_raw_plain("r", raw("step1 = lm(Z ~ X, dat)\n", block: true, lang: "r"))

Then, we estimate the effect of $Z$ on $Y$, controlling for $X$ to close
the backdoor:

#calepin_runtime.chunk_from_raw_plain("r", raw("step2 = lm(Y ~ Z + X, dat)\n", block: true, lang: "r"))

Finally, we combine the two estimates by multiplication:

#calepin_runtime.chunk_from_raw_plain("r", raw("coef(step1)[\"X\"] * coef(step2)[\"Z\"] \n", block: true, lang: "r"))

Why did this produce the correct result (0.25)? To answer this question,
we can use do-calculus to derive a frontdoor adjustment formula, or we
can use an `R` package called `dosearch` to derive the formula
automatically. The algorithmic approach is very useful in more
complicated cases, but the algebraic approach helps us understand the
assumptions that underlie the method.

= Algebraic frontdoor
<algebraic-frontdoor>
I borrow notation from
#link("https://stats.stackexchange.com/questions/312992/causal-effect-by-back-door-and-front-door-adjustments")[a nice Cross Validated answer],
and make the following assumptions:

+ #emph[Full mediation:] there is no directed path from $X$ to $Y$,
  except through $Z$.
+ #emph[Unconfoundedness 1:] There is no open backdoor from $X$ to $Z$.
+ #emph[Unconfoundedness 2:] All backdoors from Z to Y are blocked by X.

The estimation proceeds in three steps.

#emph[Step 1:] Under assumption 2, the relationship between $X$ and $Z$
#emph[is not] confounded (see DAG at the top). As a result, we have:

$ P\(Z\|d o\(X\)\)= P\(Z\|X\) $

#emph[Step 2:] In contrast, the relationship between $Z$ and $Y$ is
confounded. Thankfully, adjusting for $X$ suffices to estimate the
effect of $Z$ on $Y$, because it blocks the backdoor path. As a result,
we can use the backdoor adjustment formula#footnote[See \@Pea2009 for a
detailed treatment of backdoor adjustment, and \@Pea2016 for an
accessible primer.] to get:

$ P\(Y\|d o\(Z\)\)= sum_X P\(Y\|X\,Z\)P\(X\) $

#emph[Step 3:] Back out the effect of $X$ on $Y$ by combining what we
obtained above:

$ P\(Y\|d o\(X\)\) & = sum_Z P\(Y\|Z\,d o\(X\)\)P\(Z\|d o\(X\)\) &  & upright("(1)")\
 & = sum_Z P\(Y\|d o\(Z\)\)P\(Z\|d o\(X\)\) &  & upright("(2)")\
 & = sum_Z P\(Y\|d o\(Z\)\)P\(Z\|X\) &  & upright("(3)")\
 & = sum_Z sum_X P\(Y\|X\,Z\)P\(X\)P\(Z\|X\) &  & upright("(4)")\
 & = sum_Z P\(Z\|X\)sum_X P\(Y\|X\,Z\)P\(X\) &  & upright("(5)") $

Equation (1) conditions on Z and sums over its values. Equation (2) is
allowed because the effect of $X$ is entirely mediated by $Z$, and
because $X$ blocks the backdoor path from $Z$ to $Y$. Intuitively, if we
manipulate $Z$, it no longer matters what happened to $X$. Equation (3)
is allowed because the relationship between $X$ and $Z$ is unconfounded.
Equation (4) applies the backdoor adjustment formula to estimate the
effect of $Z$ on $Y$ by conditioning on $X$.

Equation (5) is the frontdoor adjustment formula. The left part is the
effect of $X$ on $Z$. The right part is the effect of $Z$ on $Y$.

= Algorithmic frontdoor: `R` & `dosearch`
<algorithmic-frontdoor-r-dosearch>
The `dosearch` package for `R` includes an algorithm that can
automatically apply the rules of do-calculus to convert DAGs to
adjustment formulas. Instead of manipulating equations ourselves like we
did above, we can simply call the `dosearch` function to obtain the
frontdoor adjustment formula automatically:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: typst\nlibrary('dosearch')\n\ndata1 = \"P(X, Y, Z)\"\n\nquery1 = \"P(Y | do(X))\"\n\ngraph1 = \"\nU -> X\nU -> Y\nX -> Z\nZ -> Y\n\"\n\n# compute\nfrontdoor = dosearch(data1, query1, graph1)\n\n# convert to Rmarkdown equation\ncat(paste(\"$$\", frontdoor$formula, \"$$\"))\n", block: true, lang: "r"))

Which is equivalent to the formula we obtained above.

= Example: Frontdoor simulation
<example-frontdoor-simulation>
With the frontdoor adjustment formula in hand, we can finally estimate
the causal effect of $X$ in our simulated data. We will work with this
version fo the formula:

$ P\(Y\|d o\(X\)\)= sum_Z P\(Z\|X\)sum_X P\(Y\|X\,Z\)P\(X\) $

#calepin_runtime.chunk_from_raw_plain("r", raw("\ndat[, `P(X)`     := fifelse(X == 1, mean(X), 1 - mean(X)) ][\n    , `P(Z|X)`   := mean(Z), by = X                       ][\n    , `P(Y|Z,X)` := mean(Y), by = .(Z, X)                 ][\n    , `P(Z|X)`   := mean(Z), by = X                       ][\n    , Y := NULL                                           ]\ndat = unique(dat)\ndat[, `P(Y|do(Z))` := sum(`P(Y|Z,X)` * `P(X)`), by = Z]\n\n`P(Y|do(X=0))` = with(dat[X == 0], \n  `P(Z|X)`           [Z == 1] * \n  `P(Y|do(Z))`       [Z == 1] +\n  (1 - `P(Z|X)`)     [Z == 0] * \n  `P(Y|do(Z))`       [Z == 0]\n)\n\n`P(Y|do(X=1))` = with(dat[X == 1], {\n  `P(Z|X)`           [Z == 1] * \n  `P(Y|do(Z))`       [Z == 1] +\n  (1 - `P(Z|X)`)     [Z == 0] * \n  `P(Y|do(Z))`       [Z == 0]\n})\n\n`P(Y|do(X=1))` - `P(Y|do(X=0))`\n", block: true, lang: "r"))

As shown above, we can get essentially the same result using regression
and multiplication:

#calepin_runtime.chunk_from_raw_plain("r", raw("coef(lm(Y ~ Z + X))[\"Z\"] * coef(lm(Z ~ X))[\"X\"]\n", block: true, lang: "r"))

Or by estimating an impossible model (remember that $U$ is
unobservable):

#calepin_runtime.chunk_from_raw_plain("r", raw("coef(lm(Y ~ X + U))[\"X\"]\n", block: true, lang: "r"))
