#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Making Sense of Sensitivity: Extending Omitted Variable Bias], author: "Vincent Arel-Bundock")
#metadata((title: "Making Sense of Sensitivity: Extending Omitted Variable Bias", author: "Vincent Arel-Bundock", date: "2021-01-22", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Making Sense of Sensitivity: Extending Omitted Variable Bias
\@CinHaz2020 ask: How strong do omitted confounders have to be in order
to change our coefficient estimate by q%? To answer this question, we
start with a familiar setup, where we want to estimate the effect of
treatment $D$ on outcome $Y$ in the presence of confounder $Z$. The true
model is:

$ Y = tau D + X beta + gamma Z + epsilon $

The omitted variable bias formula is well-known in the ordinary least
squares context:

$ hat(tau)_(r e s) = hat(tau) + hat(gamma) hat(delta)\, $

where $hat(tau)_(r e s)$ is the observed estimate; $hat(tau)$ is the
desired estimate; $hat(gamma)$ is a measure of the association between
the omitted $Z$ and $Y$ ("impact"); and $hat(delta)$ is a measure of the
association between the omitted $Z$ and the treatment $D$ ("imbalance").

The equivalence above can be seen in a simple simulation:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(modelsummary)\n\nN = 10000\nZ = rbinom(N, 1, prob = .5)\nD = rbinom(N, 1, prob = .8 - .6 * Z)\nY = 1 * D + 3 * Z + rnorm(N)\n\nmod = list(\n  \"Correct\" = lm(Y ~ D + Z),\n  \"Confounded\" = lm(Y ~ D),\n  \"Auxiliary\" = lm(Z ~ D))\n\ncoef(mod$Confounded)[\"D\"] \n\ncoef(mod$Correct)[\"D\"] + coef(mod$Correct)[\"Z\"] * coef(mod$Auxiliary)[\"D\"]\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: \"typst\"\nmodelsummary(mod, gof_omit = \".*\")\n", block: true, lang: "r"))

Knowing the signs of the bias components can be useful, but the
#emph[magnitudes] of $gamma$ and $delta$ obviously matter as well.
Moreover, the omitted variable bias formula with one confounder is of
limited use when several confounders act together, possibly in
non-linear fashion.

To assess how strong #emph[all] omitted confounders need to be to
overturn our conclusions, \@CinHaz2020 recommend reparameterizing the
bias in terms of partial $R^2$. They show that our simple expression of
the bias can be generalized and expressed as:

$ \|accent(b i a s, ̂)\|= sqrt((frac(R_(Y tilde.op Z\|D\,X)^2 R_(D tilde.op med Z\|X)^2, 1 - R_(D tilde.op Z\|X)^2))) frac(s d\(Y^(perp X\,D)\), s d\(D^(perp X)\)) $

where $R_(Y tilde.op Z\|D\,X)^2$ et al.~represent partial $R^2$ values.

The above equation would be sufficient to conduct a full sensitivity
analysis, but it is often convenient to report a single "Robustness
Value". To simplify the interpretation, the authors consider a critical
case where the strength of the impact (effect of Z on Y) and the
strength of the imbalance (effect of Z on D) are equal. This allows them
to define a simple Robustness Value:

$ R V_q = 1 / 2 {sqrt(\(f_q^4 + 4 f_q^2\)) - f_q^2} $

In this equation, $f_q := q\|f_(Y tilde.op D\|X)\|$, where
$f_(Y tilde.op D\|X)$ represents the partial Cohen's $f$ of the
treatment with the outcome,#footnote[This can be computed by dividing
coefficient t-value by $sqrt(d f)$] and $q$ is "the proportion of
reduction q on the treatment coefficient which would be deemed
problematic."

The interpretation is quite straightforward:

#quote(block: true)[
"Confounders that explain $R V_q$% both of the treatment and of the
outcome are sufﬁciently strong to change the point estimate in
problematic ways, whereas confounders with neither association greater
than $R V_q$% are not."
]

If $R V_q$ is close to 1, the estimate can sustain confounding: the
counfounders would need to explain nearly 100% of both the treatment and
the outcome to be problematic. In contrast, if $R V_q$ is close to 0,
then our estimate cannot sustain confounding.

In `R`, we can calculate $R V_q$ like this:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(broom)\n\nget_RV = function(mod, treatment = \"D\", q = 1) {\n  ti = tidy(mod)\n  gl = glance(mod)\n  tvalue = ti$statistic[ti$term == treatment]\n  df = gl$df.residual\n  fq = abs(tvalue / sqrt(df)) * q\n  RV = 1/2 * (sqrt(fq^4 + 4 * fq^2) - fq^2)\n  RV\n}\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nRV100 = get_RV(mod$Confounded, treatment = \"D\", q = 1) * 100\nRV25 = get_RV(mod$Confounded, treatment = \"D\", q = .25) * 100\n", block: true, lang: "r"))

For example, the $R V_1$ for the confounded model that we estimated at
the top of this notebook is:

#calepin_runtime.chunk_from_raw_plain("r", raw("get_RV(mod$Confounded, treatment = \"D\", q = 1)\n", block: true, lang: "r"))

Confounders which explain `r sprintf("%.0f%%", RV100)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
100%.

The $R V_(1\/4)$ is:

#calepin_runtime.chunk_from_raw_plain("r", raw("get_RV(mod$Confounded, treatment = \"D\", q = .25)\n", block: true, lang: "r"))

Confounders which explain `r sprintf("%.0f%%", RV25)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
25%.

The `sensemakr` package allows us to compute $R V_q$ easily, without
having to cook up our own functions:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(sensemakr)\n\ns = sensemakr(mod$Confounded, treatment = \"D\", q = .25)\n\ns\n", block: true, lang: "r"))

As stated above, $R V_q$ characterizes the special, critical case where
the impact and imbalance are equal. To see what happens for different
combinations of impact and imbalance, the `sensemakr` package allows us
to draw nice contour plots. The red line shows us the combinations of
confounding magnitude that would allow a change of 25% in the estimate
(as determined by the `q` argument in the `sensemakr` call above).

#calepin_runtime.chunk_from_raw_plain("r", raw("plot(s)\n", block: true, lang: "r"))
