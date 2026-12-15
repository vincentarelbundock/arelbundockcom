# Errata: Arel-Bundock, Peinhardt & Pond (2020), "Political Risk Insurance"

## Verdict

**1,692 of 1,778 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). Every number in Table 1 (92 of 92) matches.

**Core arguments.** The article introduces a firm-level data set of political risk insurance contracts and claims. It uses regressions only as a check of construct validity: claims should be rarer where governments face political constraints and more common after coalition turnover (Table 1).

**Verdict.** None of the issues below is material to the core arguments of the article. Table 1 reproduces exactly, no significance star in it changes when the imputations are pooled correctly (E1), and the value of the data set is unaffected. The most notable lesser issue: the imputation does not "preserve all observations", so the models use 19% fewer observations than the text implies and cover 1961-2007, not 1961-2017 (P1).

## Issues that affect the main argument

None. Table 1's construct-validity patterns reproduce from the authors' data and code, and hold with the corrected pooling.

## Other substantive issues

### P1. The imputation does not preserve all observations

The text (p12) says the imputation preserves all observations. The 3-year moving average of coalition turnover was never imputed, so the 19,797 investor-country-years where it is missing drop out of every model: N = 82,536 out of 102,333 insured investor-country-years (19%). Of these, 17,765 are every investor-country-year from 2008 to 2017 (with 15 claims): the CHISOLS data end in 2008 and the centred average also needs the following year. The models therefore cover 1961-2007, while the article presents the data for 1961-2017, and the regressions say nothing about the decade after 2007. The other 2,032 rows are in 29 countries without CHISOLS data or have no country code. No published result changes.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Appendix Table 12 (logit, checks), 76 of 92 numbers | N = 67,970; Check = -0.33, -0.27, -0.43, -0.06 | N = 82,536; -0.28, -0.19, -0.37, -0.23 | The published appendix has an older run of this table. This package exactly reproduces the later version in the authors' archive. |
| N2 | Appendix Tables 19-21, 5 numbers | e.g. Table 19 "Collider bias": investment = 2.16, RMSE = 1.32 | 2.168, 1.315 | Monte Carlo noise: the original simulation set no seed. |
| N3 | p2: host countries | 162 | 161 | Counting the missing country code as a country gives 162. |
| N4 | Footnote 7: claims by type | 60 expropriation, 98 inconvertibility, 48 political violence | 70, 174, 63 (48 political violence + 15 war damage) | Counts in the January 2019 claims file. No code in the archive computes them. |
| N5 | p6: "over half of awards total less than US$400,000 (in 2005 USD)" | median < 400,000 | 492,491 | Median settlement in the claims file. No code in the archive computes it. The p6 statement that "firms receive around 90 percent of total claims on average" cannot be checked: the claims file has no claimed amounts. |
| E1 | Table 1 and appendix: imputations pooled | 10 imputations | 9 pooled | Stata took the first imputation as the observed data and pooled imputations 2-10 only. Pooling all 10: Table 1 estimates change by at most 0.07, political constraints by at most 0.04 (inconvertibility: -3.58 → -3.62); no significance star in Table 1 changes. In the appendix tables the largest change is 0.20, and 19 stars move by one level (for example, Table A6, Check for inconvertibility: ** → ***). |
| E2 | Appendix Cox models | — | — | The duration variable restarts at 1 with each new contract, so the Cox models drop the records of investors with overlapping contracts in a country (about 10% of the observations). Effect not estimated. |
| E3 | `merge.R`; firm names | — | — | The unused `conflict_ma5` is computed with a window of 3. Two firm names differ only by a trailing space ("PARSONS & WHITTEMORE INC"), so the panel treats them as two investors. No effect on the published results. |
| P2 | Appendix Tables 4, 10, 16 | — | — | The liberal democracy row is labelled with the variable name `liberaldem`. |
| P3 | p. 11, covariates | — | — | Three covariates differ from the text. "Conflict intensity over the last five years" is the UCDP/PRIO intensity in the same year (0, 1 or 2); no five-year window is computed. GDP and resource rent enter as inverse hyperbolic sines (asinh), not logs or percentages. Economic crisis is described as binary, but it is imputed as a continuous variable: in the estimation sample it ranges from -1.6 to 2.9, and 22% of its values are neither 0 nor 1. |
| P4 | Sample definition | — | — | The text does not say which years count as insured. An investor-country enters the sample with its first contract and stays for 35 years after its most recent contract (`insurance_duration` < 36). The data have no contract end dates. |
| P5 | Capital intensity | Firm attribute | — | The code uses the sector of the investor's most recent project in the country, so the variable switches back to 0 when a later project is in another sector: 1,420 rows (1.7% of the estimation sample) are coded 0 although the investor had an earlier capital-intensive project there. |
| P6 | Data coverage | 1961-2017 | No contracts in 1972-1973 | The USAID list ends in 1971 and the OPIC records start in 1974, so the records for those two years are missing. The text presents the data as covering 1961-2017 without mentioning the gap. |

## Implementation notes

- **`make fixed`** corrects E1; not E2 (reproduced as published) or E3 (no effect).
- **I1. Stata code ported to R.** `code/_common.R` ports the original `estimate.do`, with Stata's definitions of the models, clustered standard errors and Rubin's rules. Significance stars use t tests with Rubin's degrees of freedom, as Stata's `mi estimate` does.
- **I2. Archived imputations.** The authors imputed the covariates with Amelia without a seed, so `make` uses their 10 archived imputations. `make rerun` re-imputes with a fixed seed; Table 1 is then close to the published one but not identical (largest difference 0.49).
- **I3. Simulation.** Appendix Tables 19-21 use a fixed seed (the original had none); see N2.
- **I4. OPIC files.** The package starts from the authors' published clean OPIC files (their construction is documented in the authors' GitHub repository). A commercial ICRG/PRS data set is not used in any published result and is not included.
