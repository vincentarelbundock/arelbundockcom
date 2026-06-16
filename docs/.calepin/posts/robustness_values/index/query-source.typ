#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Making Sense of Sensitivity: Extending Omitted Variable Bias], author: "Vincent Arel-Bundock")
#metadata((title: "Making Sense of Sensitivity: Extending Omitted Variable Bias", author: "Vincent Arel-Bundock", date: "2021-01-22", kind: "post", hidden: true)) <website-metadata>
```r
#| echo: false
noalign <- function(x) {
    x <- tinytable::theme_tinytable(x)
    fn <- function(table) {
        if (table@output != "typst") {
            return(table)
        }
        tab <- unlist(strsplit(table@table_string, "\\n"))
        idx <- grepl("^\\s*#align\\(center, \\[\\s*$|^\\s*\\]\\) // end align\\s*$", tab)
        table@table_string <- paste(tab[!idx], collapse = "\n")
        return(table)
    }
    x <- tinytable::style_tt(x, finalize = fn)
    return(x)
}
options(tinytable_tt_theme = noalign)
```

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

```r
library(modelsummary)

N = 10000
Z = rbinom(N, 1, prob = .5)
D = rbinom(N, 1, prob = .8 - .6 * Z)
Y = 1 * D + 3 * Z + rnorm(N)

mod = list(
  "Correct" = lm(Y ~ D + Z),
  "Confounded" = lm(Y ~ D),
  "Auxiliary" = lm(Z ~ D))

coef(mod$Confounded)["D"] 

coef(mod$Correct)["D"] + coef(mod$Correct)["Z"] * coef(mod$Auxiliary)["D"]
```

```r
#| results: "typst"
modelsummary(mod, gof_omit = ".*")
```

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

```r
library(broom)

get_RV = function(mod, treatment = "D", q = 1) {
  ti = tidy(mod)
  gl = glance(mod)
  tvalue = ti$statistic[ti$term == treatment]
  df = gl$df.residual
  fq = abs(tvalue / sqrt(df)) * q
  RV = 1/2 * (sqrt(fq^4 + 4 * fq^2) - fq^2)
  RV
}
```

```r
#| echo: false
#| results: hide
#| warning: false
#| message: false
RV100 = get_RV(mod$Confounded, treatment = "D", q = 1) * 100
RV25 = get_RV(mod$Confounded, treatment = "D", q = .25) * 100
```

For example, the $R V_1$ for the confounded model that we estimated at
the top of this notebook is:

```r
get_RV(mod$Confounded, treatment = "D", q = 1)
```

Confounders which explain `r sprintf("%.0f%%", RV100)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
100%.

The $R V_(1\/4)$ is:

```r
get_RV(mod$Confounded, treatment = "D", q = .25)
```

Confounders which explain `r sprintf("%.0f%%", RV25)` of both $X$ and
$Z$ are sufficiently strong to change the estimated treatment effect by
25%.

The `sensemakr` package allows us to compute $R V_q$ easily, without
having to cook up our own functions:

```r
#| message: false
library(sensemakr)

s = sensemakr(mod$Confounded, treatment = "D", q = .25)

s
```

As stated above, $R V_q$ characterizes the special, critical case where
the impact and imbalance are equal. To see what happens for different
combinations of impact and imbalance, the `sensemakr` package allows us
to draw nice contour plots. The red line shows us the combinations of
confounding magnitude that would allow a change of 25% in the estimate
(as determined by the `q` argument in the `sensemakr` call above).

```r
plot(s)
```
