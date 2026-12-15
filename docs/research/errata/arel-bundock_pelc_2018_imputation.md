# Errata: Arel-Bundock and Pelc (2018), "When Can Multiple Imputation Improve Regression Estimates?"

## Verdict

**199 of 204 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Listwise deletion is unbiased when missingness does not depend on the outcome given the regressors, so multiple imputation is no panacea. Lall's (2016) divergent results in the re-analysis of Pelc (2011) come from imputing tariff commitments that never existed (supplement Tables 1-2).

**Verdict.** None of the issues below is material to the core arguments of the article. The argument about bias holds, and the re-analysis of Pelc (2011) reproduces and survives the Regime Type coding error (E3). The most notable lesser issue: the supplement says imputation does not materially improve on listwise deletion when data are missing completely at random, but its own Figure 2 shows imputation cutting the error by a third to three fifths when the control variable is missing (P1). That gain is in precision, not bias, and it strengthens the case for imputation in that setting.

## Issues that affect the main argument

None. The bias results and the re-analysis of Pelc (2011) reproduce from the authors' data and code.

## Other substantive issues

### P1. The supplement understates the precision gain from imputing a missing control

Supplement p. 12 says multiple imputation "does not materially improve upon" listwise deletion when data are missing completely at random (MCAR), and footnote 14 says gains appear only at very high missingness (about 85%) when the control is missing. Supplement Figure 2 shows that imputing a missing control (x2) lowers the mean absolute deviation from the full-data estimate at every MCAR level: by 57-59% for the multivariate normal data (1.55 vs 3.62 at 12% missing, 11.98 vs 28.13 at 88%) and by 31-35% for the copula data. For a missing outcome or main regressor, the statement holds: the gain is at most 7%, or negative. The gain is in precision, not bias: under MCAR both estimators are unbiased. Imputation therefore pays off whenever a regressor, especially a control, is incomplete, even when listwise deletion is unbiased; the claim about bias is untouched.

### P4. The normal and copula designs differ in strength of dependence, not only shape

The text (supplement p. 11) describes the copula designs as differing from the normal design in the shape of dependence. The multivariate normal data use correlations of 1/3, while the Gumbel, Clayton and Frank draws have correlations of 0.61-0.64. The gap between the normal and copula rows of Figure 2 therefore cannot be attributed to non-normality alone. Supplement Figure 1b, which illustrates the normal design, uses correlations of 0.61, not the 1/3 of the simulation.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Supplement: Bangladesh unbound on products | 696 | 3,766 | 3,766 Bangladesh rows lack the dependent variable. No archived code computes 696. |
| N2 | Supplement: average Bangladeshi bound rate, imputed data | 80% | 79.5% | Mean over the 14 imputations. No archived code computes it. |
| N3 | Supplement Figure 1b, normal panel correlations | 0.62, 0.582, 0.627 | 0.603, 0.590, 0.636 | `MASS::mvrnorm()` draws differ across linear algebra libraries; the distribution does not. |
| E1 | Supplement Table 1 | — | — | The "Complete" and "Incomplete" columns are swapped; the text's reading (the two samples are similar) is unaffected. |
| E2 | Supplement Figure 2, x-axis | "Missing share" | — | Should be "Share of incomplete observations". Cosmetic. |
| E3 | Supplement Tables 1-2, Regime Type | — | — | Regime Type should run from −10 to 10, but Pelc's data hold −88 (Burundi), −77 (Côte d'Ivoire) and 20 (Iceland, European Union). These codes enter supplement Table 1 (range 108) and every model of supplement Table 2 as if they were democracy scores; Lall's imputations inherit them. Dropping the four reporters: Model 1 (listwise deletion) Floating Currency −9.909 → −8.384 and Trade Remedy −16.168 → −14.606, both still significant at 5%; Model 3 −7.758 → −7.341 and −11.084 → −12.040; Model 4 −10.356 → −9.038 and −12.866 → −13.477. No conclusion changes. |
| P2 | Supplement p. 12, Equation 1 | — | — | Equation 1 gives the probability that a unit is completely observed. The simulation code uses the same expression as the probability that a unit is incomplete, so the signs of θ1, θx and θy in the text are reversed; the classification of the designs (MCAR, MAR, outcome-dependent) is not affected. |
| P3 | Supplement p. 12, MAR design | "MAR" | — | The design with θx1 = θx2 = 1 and θy = 0 is MAR when the outcome is erased, but when x1 or x2 is erased, missingness depends on the erased value itself, so those data are not missing at random. |
| P5 | Supplement, smaller slips | — | — | Footnote 5 (p. 4) says Floating Currency was filled in for ten countries or regions, but footnote 8 and the code fill twelve; the Taiwan fill never enters Models 3-4, because Taiwan has no observed dependent variable; footnote 9 (p. 6) mentions "all nine" very small countries without Polity data, but the data have 12 reporters without Regime Type; the "over 36,000 observations" excluded for lack of Regime Type (p. 4) include 9,434 that also lack the dependent variable, and only 21,443 are complete on every other variable; the Figure 1 caption (p. 11) mentions three copulas, but the figure shows one copula and the normal. |

## Implementation notes

- **`make fixed`** corrects E1 and E2; not E3. 177 of 204 numbers then match, since Table 1's columns move.
- **I1. Stata to R.** The Stata analysis of supplement Table 2 is ported to R and matches the authors' Stata log.
- **I2. Archived Monte Carlo results.** `make` plots the authors' 2017-06-27 results, which match the published Figure 2; `make rerun` reruns the simulation (many CPU hours).
- **I3. Lall's imputations** treat binary variables as continuous, so values such as -0.03 occur. Reproduced as is.
- **I4. Model 4** drops five East Caribbean states and uses clustered standard errors, as in the text.
- **I5. Data extract.** The package ships an extract of Lall's 1.9 GB imputed file; `load_stacked()` rebuilds it for every variable used.
- **I6. Layout.** Tables differ in layout only. Article Figure 1 and supplement Figure 1a show the published points.
- **I7. Checked numbers.** All 204 checked numbers come from the article and its supplement. One is a loose check: the "about 85%" missingness in footnote 14 is an example level, compared with the average missing share of the highest-missingness designs (81.5%), which passes the 10% tolerance.
