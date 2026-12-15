# Errata: Arel-Bundock, Blais and Dassonneville (2019), "Do Voters Benchmark Economic Performance?"

## Verdict

**888 of 892 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Once the models are read correctly, Kayser and Peress's evidence does not support the benchmarking hypothesis: voters do not judge incumbents by domestic economic performance relative to international performance. Only 1 of 24 tests (footnote 42) supports benchmarking.

**Verdict.** None of the issues below is material to the core arguments of the article. The one error is in a third-party data file that counts Germany 1972 twice (E1); correcting it moves the aggregate estimates slightly, and still only 1 of the 24 tests supports benchmarking. Two statements in the paper are loose: Table 1's "Global Unemployment" row is not the marginal effect of global unemployment, and none of the corrected marginal effects is significant (P1); and one Figure 2 marginal effect is significantly negative over part of its range, although the text says none is clearly negative (P2).

## Issues that affect the main argument

None. The evidence against benchmarking reproduces from the data and the authors' code.

## Other substantive issues

### P1. Table 1's "Global Unemployment" row is not the marginal effect of global unemployment

Footnote 31 says all models use Equation 5, but Table 1 keeps Kayser and Peress's parametrization for unemployment: "Local Unemployment" is domestic minus global unemployment, and global unemployment enters on its own. Columns 1-4: -0.130, -0.328, -0.327 (p < 0.1), -0.480 published → marginal effects 0.206, -0.287, -0.075, -0.665 (p = 0.42, 0.21, 0.72, 0.16). These marginal effects are the ones printed in Table A2, Model 3, and Table A3, Models 2, 5 and 8. The growth rows follow Equation 5 and are unaffected, and none of the corrected unemployment marginal effects is significant, so the central claim stands.

### P2. One Figure 2 marginal effect is significantly negative

The text (p. 11) says "None of the marginal effects is clearly negative" in Figure 2. In the model with growth over the incumbent's term and education as moderator, the marginal effect of international growth at education = 0.75 is -0.64 (95% CI -1.27 to -0.01, p = 0.045), and it is below zero at p < 0.1 from 0.625 to 0.875, as benchmarking predicts. With trade as moderator, the same curve is -0.56 at 0.75 (p = 0.09). It is one of six curves, and about 23% of the 457 elections in that model have education of 0.75 or more. The authors' archived Stata output gives the same values.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Table A4, Model 4 (Trade), N voters | 40,260 | 38,248 | Typo: the published N repeats Models 1-3, but the trade measure is missing for one election study. Coefficients and SEs match. |
| N2 | Table A4, Model 4 (Trade), N elections | 31 | 30 | Same as N1. |
| N3 | Appendix text, p. 4, Claim #2 (4th of 12 estimates of the Gy - Gi coefficient) | 0.646 | 0.636 | Typo: Table 1 prints the same estimate as 0.636. |
| N4 | Footnote 20, p. 4: correlation between Gy and (Gy - Gi) in KP's data | 0.83 | 0.72 | No code computes it. Other measures and samples give 0.66 to 0.84, so the point it illustrates holds. |
| E1 | Tables 1 and A1-A3, aggregate models | Germany 1972 counted twice | Once | The duplicate is in Kayser and Peress's aggregate file; individual-level and Aytac models are unaffected. Table 1 column 1: Gy 1.261 → 1.282, Gi -1.306 → -1.373 (p = 0.006 → 0.004). No footnote 42 p-value crosses 0.1. |

## Implementation notes

- **`make fixed`** corrects E1. The analysis code has no errors; E1 is in a third-party data file.
- **I1. Stata to R.** The Stata analysis is ported to R; the Figure 2 marginal effects match the authors' archived Stata output.
- **I2. Footnote 42.** The original code does not compute the 24 p-values. They are those of international growth in Tables A2-A5; "supports the theory" means p < 0.1, which gives 1 of 24.
- **I3. Table A3, models 7-9.** R2 is the within R2; adjusted R2 and RMSE use N - k - 1 degrees of freedom.
- **I4. Figure 2.** The authors' private plotting theme is replaced by `theme_bw()`; fonts and spacing differ slightly.
- **I5. Data extracts.** The package ships extracts of third-party files (variables and rows used, values unchanged), with random respondent IDs.
