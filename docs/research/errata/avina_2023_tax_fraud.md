# Errata: Aviña et al. (2023), "Outgroup Bias and the Unacceptability of Tax Fraud"

## Verdict

**669 of 671 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** In France and the United States, the culprit's minority status does not affect judgments of tax fraud, and respondents' predispositions (including being on the right) do not condition this null effect.

**Verdict.** None of the issues below is material to the core arguments of the article. All treatment effects and moderation models reproduce, and the original code has no errors. The two mismatches concern a descriptive aside: 27.7% (France) and 22.2% (United States) of answers call tax fraud "completely unacceptable", close to "around a quarter" (N1, N2). A few statements in the paper are loose (P2-P5).

## Issues that affect the main argument

None. All treatment effects and moderation models reproduce from the authors' data and code.

## Other substantive issues

None.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 4 | "around a quarter" of respondents said tax fraud was "completely unacceptable" (0), France | 27.7% | Share of answers equal to 0, pooled over the three vignettes; just outside 22.5%-27.5%. By vignette: 23%-34%. |
| N2 | p. 4 | Same statement, United States | 22.2% | As N1. By vignette: 22%-23%. |
| P1 | Supplement, treatment label | "Foreign" | — | The archived `appendix.Rmd` labels the treatment "Minority"; the published supplement labels it "Foreign". This package follows the published supplement. |
| P2 | Note 5, p. 8; Table 11 | Clustered SEs and Hochberg-adjusted p values "yield more conservative conclusions" than IID SEs | Clustered p values smaller than IID in 9 of 12 tests | The two differ only in the third or fourth decimal. Only the Hochberg adjustment is more conservative. The null result is unchanged. |
| P3 | p. 5; Figure 3 caption | Negligible effects smaller than \|0.05\|; dotted lines "bound the region of negligible effects" | Lines drawn at ±0.10 | 11 of the 12 90% confidence bands in Figure 3 extend beyond ±0.05, and one (France, car dealership, acceptability) reaches −0.105. The article makes no formal equivalence claim for Figure 3; it says only that predispositions do not condition the effects "in any meaningful way". |
| P4 | Supplemental Appendix F (pre-analysis plan) | — | — | Two departures from the plan. The plan specifies heteroskedasticity-consistent SEs for the ATEs; Figure 2 and Table 11 (IID column) use classical ones (the 90% intervals agree to the fourth decimal). The plan codes the US moderator −1/0/1 (Democrat, independent, Republican); the article uses 0/0.5/1, a linear rescaling that changes the size of the interaction coefficients but not their tests. |
| P5 | p. 3 | "4000 respondents (2000 per country)" | 4,015 (France 1,998; United States 2,017) | Survey file count. |

## Implementation notes

- **`make fixed`**: the original code has no errors to correct.
- **I1. Standard errors, Tables 7-10.** HC2 robust SEs. The archived `appendix.Rmd` uses classical SEs, which reproduce only 42 of the 72 published ones; HC1-HC3 reproduce all 72 (HC0: 70).
- **I2. Figure 2 and Table 11.** Classical OLS SEs, as in the original code; Table 11's clustered column clusters by respondent.
- **I3. Balance tables (Tables 1-6).** The SE of the difference in means allows unequal variances.
- **I4. Figure 3.** Delta-method SEs, as in the original code.
- **I5. Power curves (Figures E.1-E.2).** The original simulations set no seed, so `make` copies the archived figures. `make rerun` reruns them with a seed; the curves differ only by Monte Carlo error.
- **I6. Survey data.** A de-identified extract (France and United States only, US states coarsened to Census regions). Apart from respondent IDs, it is identical to the authors' analysis file.
- **I7. Tables.** LaTeX; layout differs cosmetically, numbers are the same.
