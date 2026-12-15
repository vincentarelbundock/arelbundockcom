# Errata: Rohrer & Arel-Bundock (2025), "Models as Prediction Machines"

## Verdict

**86 of 91 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Researchers should report predictions, comparisons and slopes rather than raw coefficients. The article shows this workflow on two worked examples.

**Verdict.** None of the issues below is material to the core arguments of the article. The quantities the examples interpret reproduce, or differ only in the second decimal, and the text's readings hold; in the p. 31 moderation example, for instance, the published difference (0.02) matches. The code has no errors. The five mismatches are two rounding differences in one printed output, one number the original code does not compute, one coefficient that differs from the authors' own output, and one typo.

## Issues that affect the main argument

None. The worked examples reproduce from the authors' data and code.

## Other substantive issues

None.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 23 | Slope for a 20-year-old man, lower 95% bound -0.2 | -0.2006 | Rounding, probably from a newer marginaleffects version. The estimate, SE, upper bound and p match. |
| N5 | p. 23 | z statistic of the same slope, 0.0318 | 0.0317 | Same origin as N1: the estimate and SE match, and their ratio is 0.03168. |
| N2 | p. 24 | Average comparison of partner about 0.082 of the residual SD | 0.0847 | The original code does not compute this number. Dividing the rounded estimate, 0.07 / 0.85, gives 0.082. |
| N3 | p. 27 | Coefficient of deskmate b = 0.19 | 0.223 (posterior median; mean 0.231) | The original code prints the model's coefficients, and its output gives 0.22-0.23 for deskmate. The nearest printed coefficient, 0.184, is the deskmate × average GPA interaction. |
| N4 | p. 31 | Effect at small GPA difference (-1 SD) 0.14 | 0.119 | Typo for 0.12 (P1). Its interval, the +1 SD effect and the difference all match. |
| P1 | p. 31 | Effect at a small GPA difference 0.14 | 0.12 | 0.12 - 0.10 = 0.02 matches the published difference, so 0.14 is a typo for 0.12 (N4). |
| P2 | pp. 9-12, 19 | Sample restrictions not stated | — | Example 1: the 482 respondents are what remains of 577 after the code drops 5 with sex = 3, 84 aged 60 or more, and 6 with missing values. SOEP example: the model uses respondents younger than 60 and pools all survey years 2015-2019, 16,292 person-years from 4,721 persons. |
| P3 | p. 25 | Printed `brm()` call | — | Differs from the code behind the archived fit, which uses a data set with ordered factors for gender and partner (`dat2`) and 4 chains of 8,000 iterations instead of the defaults. The published numbers come from the archived fit. |
| P4 | p. 27 | "Confidence interval" [0.53; 1.35] for the average effect on the log-odds scale | — | It comes from a Bayesian model and is a credible interval, as footnote 13 says of these models. |

## Implementation notes

- **`make fixed`** has nothing to correct: the original code has no errors.
- **I1. Archived posterior draws.** MCMC results cannot be regenerated bit for bit, so `make` uses the authors' archived posterior draws. `make rerun` refits both models.
- **I2. Example 2 sample.** As in the original code, Example 2 uses the first 60 of the 182 classes and drops pairs with missing values on any column of the file, including variables not in the model. This drops 133 pairs that are complete on the model variables (6,557 → 6,424). Column `complete_original` records this filter.
- **I3. Ordinal refit seed.** The original refit code for the ordinal model has no seed; `make rerun` sets one (20261205).
- **I4. Software versions.** The package uses current versions (marginaleffects 1.0.0 instead of 0.30.0).
- **I5. ROPE (p. 29).** The published "Pr(Equivalence)" is reported by marginaleffects 1.0 as `p.rope.conditional` (0.796, matches).
- **I6. Figures.** The text labels in Figures 2 and 4 were added by hand in the original and are not reproduced.
- **I7. Ordinal model diagnostics.** The archived ordinal fit has 233 divergent transitions among its 16,000 draws (maximum R-hat 1.001). The published numbers come from this fit.
