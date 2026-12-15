# Errata: Arel-Bundock & Parinandi (2018), "Conditional Tax Competition in the American States"

## Verdict

**460 of 461 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Tax competition over corporate apportionment formulas is conditional: states respond to the sales weights of nearby states, and highly professional legislatures respond more (the positive W x Professionalism interaction of Table 1). The counterfactual on pp. 19-21 illustrates the size of the difference (New York vs New Hampshire).

**Verdict.** One issue affects a core argument. The W x Professionalism interaction of Table 1 reproduces, so more professional legislatures did move toward sales weighting faster. But the interaction is about as large when states are assigned random locations, and the data cannot separate a response to nearby states from a faster response to the national trend (P10). The conditional argument holds in a broader form; its geographic reading, that states respond to their neighbours, is not established. Three issues qualify the evidence further: the year fixed effects the text describes are not in the models, and with them the main effect of neighbours' formulas turns negative, a result that adding each state's own lagged formula largely removes (P3); the robustness models the text places in the appendix are not there (P1); and the interaction is not significant with the partisan W, mainly because that model loses a quarter of the sample (P5). A corrected counterfactual makes the New York-New Hampshire gap larger (E2).

## Issues that affect the main argument

### P10. The estimates do not show that the response is to nearby states

p. 17 reads the positive W x Professionalism interaction as more professional legislatures responding more to their neighbours' formulas. Two checks show that the estimates cannot separate this from a faster move toward sales weighting by more professional states nationwide. First, assigning states to random locations while keeping the real distances (999 draws) gives FE 1 interactions with a mean of 0.038, about the published 0.036; 622 draws are at least as large (946 of 999 with year fixed effects). Second, in the model with year fixed effects, letting more professional states follow their own linear trend reduces the interaction from 0.026 to 0.004, but its standard error triples (HC3 0.020; state-clustered 0.028), so the data cannot tell the two readings apart; this does not show that there is no local effect. Interactions built from the other weight matrices in the panel are similar in size in FE 1 (0.015 to 0.042).
**Does the claim survive?** Yes, in a broader form. More professional legislatures moved toward sales weighting faster, which fits the argument that they respond more to competition, but the estimates do not show whether the pressure came from nearby states or from the national trend. The random-location check tests whether the result is specific to geography, not whether diffusion occurs: it keeps each state's actual formula history, which includes any real diffusion. `make diagnostics` reproduces these numbers.

## Other substantive issues

### P3. The fixed-effects models have no year fixed effects

p. 17 says some specifications "include state and year fixed effects". The FE models of Table 1 and the appendix have state fixed effects only. With year fixed effects added to FE 1, W x Professionalism is 0.026 (HC3 SE 0.006; clustered by state 0.012) instead of 0.036, and W is -4.57 (HC3 SE 0.38) instead of -0.34. The marginal effect of W is then negative over the whole observed range of professionalism: it would turn positive only at a Squire score of 173, and the sample maximum is 65.9. FE 2 gives the same pattern (0.023 and -4.52).
**Does the claim survive?** Yes for the interaction, which stays positive and significant (state-clustered SE 0.012). The negative main effect is weak evidence that states move against their neighbours. With year fixed effects, the average of the other states' formulas moves inversely with a state's own formula, and formulas are persistent: adding the state's own lagged sales weight changes W from −4.57 to −0.31 and the interaction from 0.026 to 0.008 (HC3 SE 0.005; state-clustered SE 0.003). This accounts for most of the negative estimate, but it cannot separate that mechanism from geographic clustering of policy or earlier diffusion. With states assigned random locations (999 draws, real distances kept), W is negative in 971 draws but as negative as −4.57 in only 10, so the size of the estimate is unusual. The time-trend model shows the same pattern (P4). `make diagnostics` reproduces these numbers.

### P1. The robustness models placed in the appendix are not there

The robustness section says the appendix presents ordinal, Tobit and Cox models, all-states models (no-tax states coded 100), and spatial maximum likelihood estimates; p. 15 mentions Moran's I tests. The published appendix has only Tables A1-A5, so the statement that the effect stays in the expected direction across these models cannot be checked. In the original code, the Cox model is estimated but not reported; the Logit and Tobit lines of `estimate.R` are commented out, while ordinal probit and Tobit models are estimated in `compare_new_old.R` but not reported; the spatial maximum likelihood and Moran's I code is in Stata. None is in this package.

### E2. The counterfactual compares two different spatial lags

In the example on pp. 19-21 and Figure 3, the "after" prediction uses the lagged W x sales(t-1), as in the model, but the "before" prediction uses W x sales(t).
**Effect:** New York's predicted 2000 sales weight goes from 79.5% to 76.0%, and its increase when its neighbours move to sales-only formulas from 15.1 to 18.7 points; New Hampshire barely moves (+2.1 points). With E1 also fixed: New York 76.1 to 94.8 (+18.7), New Hampshire 48.9 to 51.2 (+2.3). The correction widens the gap between the two states and strengthens the result. **Corrected by `make fixed`:** yes.

### P4. The time-trend model is a stronger exception than the one footnote 24 names

Footnote 24 calls the model with a lagged dependent variable and state fixed effects (Table A2) the "one noteworthy exception", where W's marginal effect is negative for many values of professionalism (36% of observations). The time-trend model in the same table is a stronger exception: W = -2.527 and W x Professionalism = 0.031, so W's marginal effect turns positive only at a Squire score of 81.4, above the sample maximum of 65.9, and is negative for every observation.

### P5. The interaction is not significant with the partisan W

p. 19 says the results are "robust to eight alternative specifications" of W, and p. 24 that they remain "statistically significant". With the partisan W (Table A1), W x Professionalism is 0.015 (SE 0.009, t = 1.80), not significant at the 5% level. That model also has N = 872 instead of 1,153: the 281 state-years whose partisan W row sums to zero (no state qualifies as an influencer) drop out, which the text does not mention. On the same 872 observations, the proximity W gives 0.017 (HC3 SE 0.010), also not significant at the 5% level, so the smaller sample accounts for most of the drop (`make diagnostics`).

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 15, share of states with a sales-only formula in 2013 | "above 40%" | 38.1% (16 of 42 states) | No archived code computes it; the package divides by states with a sales weight that year, which matches the 1986 figure (7%, 3 of 44). Without Alaska: 39.0% (16 of 41). |
| E1 | Footnote 14; all models | Alaska excluded | Alaska included (27 state-years) | Alaska's weights are coded, so it enters every model, the spatial lags and the published Figure 3. Dropping it: N 1,153 → 1,126 (1,126 → 1,099 with political controls); W x Professionalism 0.0408 → 0.0406 (OLS 1) and 0.0364 → 0.0374 (FE 1); standard errors barely move. The 2013 sales-only share becomes 39.0% (16 of 41), the drop in the share of equal-weight states 55.0 points instead of 53.7, and Figure 1 changes slightly. |
| E3 | Table A3, "White" column | SE 0.012 | SE 0.006 | For `plm` models the code returns the Arellano estimator clustered by state, so "White" equals "Clust.State". 0.006 is White's HC0 estimator for W x Professionalism. |
| E4 | Code | — | — | Minor code slips: an unused line refers to a missing model, `state` enters one formula twice, and `year` is rescaled (0 = 1986) in the archived replication data. No effect on results. |
| E5 | Data, Texas 1986 | — | — | Footnote 14 excludes Texas, which has no corporate income tax, but the data give it a sales weight of 33 in 1986. That value enters the 1986 denominator of the text shares, Figure 1, and the lagged spatial lag of Texas's neighbours in 1987; Texas itself never enters a model. Setting it to missing moves W x Professionalism 0.0408 → 0.0406 (OLS 1) and 0.0364 → 0.0362 (FE 1), N unchanged; the 1986 sales-only share stays at 7% (3 of 43 instead of 3 of 44). |
| E6 | Table A4, "PCSE" column | SE 0.014 | 0.0035 with conventional PCSE | The code calls `plm::vcovBK()` with its default `cluster = "group"`, which allows serial correlation within states. Beck and Katz's panel-corrected SEs allow contemporaneous correlation across states (`cluster = "time"`); with that estimator the interaction is more significant (published 0.014 reproduces as 0.0136). |
| P2 | Footnote 14 | Alaska excluded | — | Does not describe the code; see E1. |
| P6 | Footnote 19 | Desmarais, Harden and Boehmke ties averaged "over our sampling period" (1986-2013) | — | The code averages them over 1983-2009, the years available in their data. |
| P7 | p. 14, Pennsylvania | Sales weight 50 → 60 in 1999, then 60 → 100 gradually over 2005-2013 | — | The coded data have 33 until 1994, 50 from 1995, 60 from 2000, and the first increase after that in 2007 (70, 83, 90, then 100 in 2013). |
| P8 | Footnote 24 | "we rarely observe more than one change within a state" | 14 of 29 changing states | In the coded data, 14 of the 29 states that change their sales weight change it more than once (up to eight times). |
| P9 | pp. 21-22, Figure 3 | "almost a one-to-one relationship" for highly professional states | +31 to +34 points | A 25-point shock moves New York, Michigan and California by +31 to +34 points, more than one-to-one. |

## Implementation notes

- **`make fixed`** corrects E1 (models, spatial lags, Figures 1 and 3, and the text shares), E2 and E3; not E4 (no effect on results), E5 or E6. Under `make fixed`, 85 of 461 numbers match, mostly because removing Alaska changes N and the last digits of many coefficients.
- **I1. Variance estimator.** HC3 (`sandwich::vcovHC()`'s default) reproduces all 50 standard errors of Table 1; for `plm` models the same call gives the clustered estimator behind E3.
- **I2. Reimplemented functions.** Tables use `modelsummary()` (same numbers, different layout); the spatial lag `get_Wy()` is ported to `code/_common.R`.
- **I3. Spatial lags treat missing neighbours as zeros.** W is row-normalized before dropping states without a sales weight, so weights sum to less than one near excluded states. Kept as in the original.
- **I4. Table A5** describes all 1,400 state-years, not the estimation sample.
- **I5. Intermediate files** match the authors' archived ones to within 1e-13.
- **I6. Figures.** Figures 1 and 3 are identical to the published ones; Figure 2 has the same values in a different map projection and font.
- **I7. Archived inputs.** `politics_20151022.csv`, `os_variables.csv` and `inverse_distance_2000.xlsx` are shipped as in the archive; their sources are not documented.
