# Errata: Clark and Arel-Bundock (2013), "Independent but Not Indifferent"

## Verdict

**1964 of 1987 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** The Fed is partisan despite its independence: the federal funds rate falls as elections approach under Republican presidents and rises under Democrats, and the Fed responds to inflation under Democrats and to the output gap under Republicans (Tables 1 and 2). The pattern survives without the Volcker years (Table 3), while the Fed does not simply accommodate fiscal policy (Table 4).

**Verdict.** None of the issues below is material to the core arguments of the article. No error affects Tables 1, 2 and 4, and Table 3's key interaction keeps its size and significance (0.034 → 0.029). One robustness argument fails: the p. 17 claim that dropping the last pre-election quarters "strengthens" the results comes from three code errors (E4-E6); with all three corrected, the results are weaker.

## Issues that affect the main argument

None. Tables 1-4 reproduce from the authors' data and code, and the corrected Table 3 keeps its key interaction.

## Other substantive issues

### The p. 17 robustness claim (E4-E6): dropping the last pre-election quarters does not strengthen the results

On p. 17 the paper says that the results are "strengthened" when the last one or two quarters before each election are dropped. The published Election x Democrat coefficients in these tables (S14: 0.151, 0.182, 0.090, 0.094; S16: 0.177, 0.203, 0.107, 0.107) are all larger than in Table 1 (0.120, 0.112, 0.068, 0.070). Three code errors drive this. With E4 and E5 corrected, the coefficients are still larger than Table 1 in 6 of 8 models (S14: 0.151, 0.132, 0.055, 0.055; S16: 0.177, 0.157, 0.073, 0.076). With the true lag (E6), S14 gives 0.099, 0.094, 0.024, 0.026 and S16 gives 0.129, 0.119, 0.043, 0.048: smaller than Table 1 in 6 of 8 models, and in all four models with the full set of controls (models 3-4). In S14, models 3-4, they fall to 0.024 and 0.026 (SE 0.024), indistinguishable from zero.
**Does the claim survive?** No: the p. 17 argument that tests on full electoral cycles understate the Fed's partisan bias fails. The main tables are unaffected.

### E6. The lagged federal funds rate skips the dropped quarters
Each model computes the lagged federal funds rate on the rows it uses. When a model drops quarters, the "lag" of the first quarter after a gap is the last quarter before the gap, not the previous quarter. Without the election quarter (S14, S15), 13 of the 203 quarters of S14 get the rate from two quarters back; without the last two quarters (S3, S16, S17), 13 of the 189 quarters of S16 get the rate from three quarters back. Without the Volcker years (Table 3, S1-S3), 1987Q4 gets the 1979Q3 rate (10.95 instead of 6.84). The chairman subsamples of S20 have the same problem.
**Effect:** with E4-E5 also corrected, the Election x Democrat coefficients of S14 go from 0.151, 0.132, 0.055, 0.055 → 0.099, 0.094, 0.024, 0.026, and those of S16 from 0.177, 0.157, 0.073, 0.076 → 0.129, 0.119, 0.043, 0.048 (Table 1: 0.120, 0.112, 0.068, 0.070). The p. 17 claim that dropping the last quarters "strengthens" the results does not hold (see above). In Table 3, column 1, pi goes from 0.137 → 0.108, Surplus/GDP from -0.064 → -0.113, FFR(t-1) from 0.697 → 0.767 and Democrat from 1.643 → 1.338; the key pi x Election x Democrat coefficient goes from 0.034 (0.010) → 0.029 (0.009) and stays significant. Tables 1, 2 and 4 use the full sample and do not change. **Corrected by `make fixed`:** yes.

### E4. Tables S12, S14, S16 and S18 use the wrong inflation variable
Several models use the inflation surprise instead of inflation.
**Effect:** N goes from 192, 180, 168, 192 → 217, 203, 189, 217, and the Election x Democrat coefficients fall by 0.02-0.05 (S14 model 2: 0.182 → 0.132). With E4 and E5 corrected, these coefficients are still larger than in Table 1 in 6 of 8 models of S14 and S16 (S14: 0.151, 0.132, 0.055, 0.055; S16: 0.177, 0.157, 0.073, 0.076; Table 1: 0.120, 0.112, 0.068, 0.070). They become weaker only when the lag is also corrected (E6). **Corrected by `make fixed`:** yes.

### E5. Tables S14 and S15 do not drop the last pre-election quarter
Model 4 of S14 and all of S15 are full-sample models, so S15 is identical to S13.
**Effect:** the pi x Election x Democrat coefficients of S15 go from 0.067, 0.081, 0.081 → 0.061, 0.068, 0.072 (0.039, 0.065, 0.051 with the lag also corrected, E6). They remain positive and significant. **Corrected by `make fixed`:** yes.

### P5. Robustness models described but not reported

p. 18 says all models were re-estimated with an AR(1) term and with ARMA terms, with full results in the web appendix. The appendix reports only the models with additional lags (S10, S11). Re-estimated here with an AR(1) term, base model 4 gives Election -0.042 (0.017) and Election x Democrat 0.077 (0.030), consistent with the claim. p. 22 says the Table 4 null result survives the Abrams and Iossifov sample (1957-2004), but every model of Table S21 uses all 217 quarters.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Table 2, col. 3, Resid. sd | 40.732 | 0.732 | Typesetting error; the authors' manuscript has 0.732. |
| N2 | Text p. 13, sum of two pi x Election terms | 0.052 | 0.0514 | The text adds rounded coefficients. The Wald test is reproduced. |
| N3 | Figure 7, panel titles (Ns) | 196, 110, 107 | 192, 106, 103 | The titles give the Ns of other models (Table S8; see E2). |
| N4 | Table S21, model M4 (ARIMA), 18 numbers | ARIMA(1,0,3) errors | ARIMA(0,0,4) errors | `auto.arima` picks another order with the current forecast package. Fitting ARIMA(1,0,3) reproduces every published number. |
| E1 | Figure 6 (and S1 model 4, S2, S7 model 4, S8) | expenditure/GDP | surplus/GDP | Figure 6 does not plot the Table 3 models, which use surplus/GDP. Effect small. |
| E2 | Figure 7 (and S9, S10) | — | — | Two of the three panels use expenditure/GDP, unlike Table S9; the titles give the wrong Ns (N3). No conclusion changes. |
| E3 | Table S3, fiscal control | expenditure/GDP | surplus/GDP | The pi x Election x Democrat coefficients change by at most 0.002. |
| P1 | — | — | — | Table 4 reports the usual R-squared; Tables 1-3 report the uncentered R-squared of a model without intercept (0.983 vs 0.934 for Table 1, Model 1). Reproduced as published. |
| P2 | — | — | — | Table S19 uses expenditure/GDP as the fiscal control. Reproduced as published. |
| P3 | — | — | — | p. 9 says the federal funds rate ends lower than it started in every Republican term. It ends higher in Eisenhower's first term (1.03 → 2.93, from 1954Q3, when the series starts) and is flat in Reagan's second term (8.48 → 8.47). |
| P4 | — | — | — | p. 15 says column 2 of Table 2 measures the inflation surprise against "the Fed's forecast". The code uses the Michigan survey of households' expectations, as p. 17 says ("Households"). |
| P6 | — | — | — | Minor text slips. p. 21: the Table 4 interaction becomes positive once the output gap is added (Model 3: 0.018), not only with the fiscal control (Model 4: 0.008). p. 11: under Democrats the marginal effect of Election in Model 2 is called positive, but its 90% interval includes zero (0.050, from -0.001 to 0.101). p. 15: under Democrats the output gap is significant in quarters 0-9 of Figure 5, not only in the post-election honeymoon. p. 14: inflation is significant under Democrats from Election = 12, not "Election > 12". p. 11: the "median quarterly change" of two basis points is the median of signed changes; the median absolute change is 40 basis points. |

## Implementation notes

- **`make fixed`** corrects E1-E6; `check/report-fixed.md` shows the true-lag numbers above, with the lag taken from consecutive quarters of the full series. By default the package reproduces the published results, errors included. The original script redefined the inflation variable and the fiscal control (surplus/GDP to expenditure/GDP) partway through, and later models silently used the new definitions.
- **I1. Archived data.** FRED has since revised its series, so the data downloaded by the authors in 2011-2012 are shipped as archived.
- **I2. `fed_chairs.csv` rewritten.** The archived copy had garbled dates; the rewritten file rebuilds the authors' analysis file exactly.
- **I3. Re-implemented functions.** `code/_common.R` replaces `Hmisc::Lag`, `car::hccm` (HC3) and `TTR::SMA`.
- **I4. Fixed merge date** (2012-10-17). It changes nothing.
- **I5. One data file.** The original used two analysis files that agree on every variable used.
- **I6. Appendix numbering** follows the archived `appendix.pdf`.
- **I7. Layout.** Tables differ in layout only; figures were compared visually with the published ones.
