#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Distribution regression in R], author: "Vincent Arel-Bundock")
#metadata((title: "Distribution regression in R", author: "Vincent Arel-Bundock", date: "2023-03-04", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Distribution regression in R
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| results: hide\n#| warning: false\n#| message: false\nokabeito <- c('#E69F00', '#56B4E9', '#009E73', '#F0E442', '#0072B2', '#D55E00', '#CC79A7', '#999999', '#000000')\noptions(ggplot2.discrete.fill = okabeito)\noptions(ggplot2.discrete.colour = okabeito)\n# hrbrthemes::import_roboto_condensed()\nlibrary(ggplot2)\nggplot2::theme_set(ggplot2::theme_bw())\n", block: true, lang: "r"))

This notebook introduces "Distribution Regression", an alternative to
quantile regression which can be used to explore treatment effect
heterogeneity.

Warning: This notebook is #emph[not] authoritative. These are
essentially reading/coding notes, written as I was trying to figure this
stuff out for myself. Please report mistakes and send me your comments.

= Case study: restaurant inspections
<case-study-restaurant-inspections>
To illustrate, we will use the restaurant inspections data used in
\@Hun2022. These data are available in the `causaldata` package for `R`,
or in the
#link("https://vincentarelbundock.github.io/Rdatasets/")[`Rdatasets` archive].

#calepin_runtime.chunk_from_raw_plain("r", raw("#| message: false\nlibrary(ggplot2)\nlibrary(marginaleffects)\nlibrary(modelsummary)\n\ndat <- read.csv(\"https://vincentarelbundock.github.io/Rdatasets/csv/causaldata/restaurant_inspections.csv\")\nhead(dat)\n", block: true, lang: "r"))

Our goal is to check if there is a difference in the inspection scores
when the inspection is conducted on a weekday or during the weekend,
controlling for the year of inspection and the number of locations in
the restaurant chain.

A first step can be to plot the empirical cumulative distribution
function for those two groups:

#calepin_runtime.chunk_from_raw_plain("r", raw("ggplot(dat, aes(inspection_score, color = Weekend)) + stat_ecdf()\n", block: true, lang: "r"))

The graph above suggests that restaurants inspected during the weekend
tend to obtain higher scores than restaurants inspected during the week.

To see if this holds after controlling for observables we estimate a
linear regression model with an interaction term to allow the
coefficients on year and number of locations to vary between weekdays
and weekends:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: \"typst\"\nmod <- lm(inspection_score ~ Weekend * (Year + NumberofLocations), data = dat)\nmodelsummary(mod)\n", block: true, lang: "r"))

= Average predictions and contrasts
<average-predictions-and-contrasts>
The interactions make this model a bit difficult to interpret. Using the
`marginaleffects` package, we can easily compute more meaningful
quantities.

To begin, we estimate average predicted scores for restaurants
inspected, by subgroups of our variable of interest:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_predictions(mod, by = \"Weekend\")\n", block: true, lang: "r"))

Under the hood, `avg_predictions()` computed the predicted value for
each of the observations in the original dataset, and took the average
by subgroup. The difference between the predictions in the two rows
above represents the combination of two phenomena: the conditional
association between `Weekend` and `inspection_score`, but also the fact
that the distribution of covariates is different for restaurants
inspected during weekdays or weekends. This is analogous to what
\@Che2013 call the "structural" and the "compositional" effects.

An alternative approach is to compute average #emph[counterfactual]
predictions. We proceed in 3 steps:

+ Replicate the full dataset twice, setting `Weekend=0` in the first
  dataset and `Weekend=1` in the second, while holding all other
  covariates at their original values.
+ Estimate predicted outcomes in both datasets.
+ Report the means in each dataset.

To do this, we can simply add a `variables` argument to the previous
call:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_predictions(mod, variables = \"Weekend\", by = \"Weekend\")\n", block: true, lang: "r"))

Notice that the average counterfactual predictions are slightly
different from our initial estimates. This is because we have now
marginalized over exactly the same distribution of covariates in the
weekday and weekend counterfactual groups.

We can compute these average predictions:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_predictions(mod,\n  variables = \"Weekend\",\n  by = \"Weekend\",\n  hypothesis = ~revpairwise)\n", block: true, lang: "r"))

Equivalently,

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_comparisons(mod, variables = \"Weekend\")\n", block: true, lang: "r"))

= Regression on a quantile of the outcome
<regression-on-a-quantile-of-the-outcome>
Above, we provided one-number summaries with a single focus on the mean.
But instead of modelling the outcome on its natural scale, we could
model the probability that the outcome for a given observation lies
below some quantile threshold. For example, the 30th percentile of
`inspection_score` is:

#calepin_runtime.chunk_from_raw_plain("r", raw("qtile <- quantile(dat$inspection_score, prob = .30)\nqtile\n", block: true, lang: "r"))

We can predict the probability that any given observation will fall
below that threshold using a logit model:

#calepin_runtime.chunk_from_raw_plain("r", raw("mod <- glm(inspection_score < qtile ~ Weekend * (Year + NumberofLocations), data = dat, family = binomial)\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| results: \"typst\"\nmodelsummary(mod)\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("predictions(mod)\n", block: true, lang: "r"))

And we can estimate the average probability that inspection scores fall
below `r qtile`:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_predictions(mod, by = \"Weekend\", type = \"response\")\n", block: true, lang: "r"))

The average effect of `Weekend` on the probability that
`inspection_score` falls below its 30th percentile value is:

#calepin_runtime.chunk_from_raw_plain("r", raw("avg_comparisons(mod, variables = \"Weekend\")\n", block: true, lang: "r"))

Notice that this is very different from the contrast that we computed in
the previous section.

= Distribution regression
<distribution-regression>
The "distribution regression" approach is just a repeated application of
the strategy in the previous section. It allows us to measure the
association between the predictor of interest and the outcome at
different quantiles of the outcome. This approach is a simple and
convenient alternative to quantile regression.

What makes distribution regression especially attractive is that since
we can apply it by repeated application of simple regression models, it
is easy to customize for specific quantities of interest or
identification assumptions.

For example, we could define 4 distinct quantities of interest using
`marginaleffects` function:

#calepin_runtime.chunk_from_raw_plain("r", raw("# Average predictions for Weekend=TRUE and Weekend=FALSE\n# Covariates held at their subgroup-specific observed values\nFUN_pred_observed <- function(x) avg_predictions(x, by = \"Weekend\")\n\n# Average predictions for Weekend=TRUE and Weekend=FALSE\n# Covariates held at counterfactual values, identical in both subgroups\nFUN_pred_counterfactual <- function(x) avg_predictions(x, variables = \"Weekend\", by = \"Weekend\")\n\n# Average predictions for Weekend=TRUE and Weekend=FALSE\n# Covariates held at Year=2010 and NumberofLocations=30\nFUN_pred_fixed <- function(x) avg_predictions(x,\n  by = \"Weekend\",\n  newdata = datagrid(Weekend = c(TRUE, FALSE), NumberofLocations = 30, Year = 2010))\n\n# Average contrast between Weekend=TRUE and Weekend=FALSE\nFUN_comp <- function(x) avg_comparisons(x, variables = \"Weekend\")\n", block: true, lang: "r"))

Now we can apply these functions to a series of regression models with
quantiles of `inspection_score` and plot the results:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\ndistreg <- function(FUN) {\n  out <- NULL\n  for (qtile in 1:9 / 10) {\n    # find quantile value\n    threshold <- quantile(dat$inspection_score, prob = qtile, na.rm = TRUE)\n    # model with binary dependent variable\n    f <- inspection_score < threshold ~ Weekend * (Year + NumberofLocations)\n    model <- glm(f, data = dat, family = binomial)\n    # quantity of interest\n    tmp <- FUN(model) \n    # save quantile for plotting\n    tmp$quantiles <- qtile\n    out <- rbind(out, tmp)\n  }\n  if (!\"Weekend\" %in% colnames(out)) out[[\"Weekend\"]] <- \"Difference\"\n  ggplot(out, aes(x = quantiles, y = estimate, ymin = conf.low, ymax = conf.high, fill = Weekend)) +\n    geom_ribbon(alpha = .3) +\n    geom_line()\n}\n", block: true, lang: "r"))

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\ndistreg(FUN_pred_observed)\n", block: true, lang: "r"))

The curves above can be interpreted as CDFs. They suggest that when we
hold covariates at subgroup-specific observed values, the probability of
obtaining higher scores are greater on a weekend than on a weekday. This
observation holds at all nearly all quantiles of the outcome variable,
except at the very top of the evaluation scale, where the day of
inspection does not appear to make a difference.

Note that the CDFs do vary quite a bit depending on the quantity of
interest:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| warning: false\ndistreg(FUN_pred_counterfactual)\n\ndistreg(FUN_pred_fixed)\n\ndistreg(FUN_comp)\n", block: true, lang: "r"))

= Going further
<going-further>
\@Che2013 discuss inference for distribution regression, describe a
bootstrap strategy, and explain how to construct simultaneous confidence
sets.

\@Che2007 explain how one can rearrange estimates to ensure that the CDF
is weakly increasing. (h/t Apoorva Lal.)
