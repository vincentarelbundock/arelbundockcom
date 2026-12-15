# Errata: Arel-Bundock et al. (2026), "Quantitative Political Science Research Is Greatly Underpowered"

## Verdict

**85 of 86 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). Of the 86, 47 are printed in the article and 39 in its online appendix.

**Core arguments.** Political science research is greatly underpowered: the median test has about 10% power, and only about 1 test in 10 reaches 80% power. Political methodologists greatly overestimate power.

**Verdict.** None of the issues below is material to the core arguments of the article. Median power stays at about 10% under every correction (9.92% to 10.13%), and the experts' overestimates grow slightly when the excluded experts are kept (E1). One secondary sentence overstates how many research areas have very low power (N1). The paper's recommendations are unaffected.

## Issues that affect the main argument

None. Median power, the share of well-powered tests and the experts' overestimates reproduce from the authors' data and code and survive every correction.

## Other substantive issues

### N1. Fewer than half of research areas have median power below 10%
p. 7 says "most research areas have median power below 10%"; 38.7% of the 351 meta-analytic estimates do. The code computes no number for this sentence. It describes Figure 4, where the lowest bins are the tallest but hold fewer than half of the meta-analyses. Counting articles instead (22 of 46, 47.8%) or using WAAP (41%) also gives less than half. Power still varies a lot across research areas.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| E1 | Expert survey | 131 respondents; mean guesses 66% and 43%; overestimates 48 and 32 points | 134; 66.9% and 44.5%; 49 and 34 points | The paper excludes respondents "who stated that more studies have at least 80% than 50% power"; the code also excludes 3 who gave the same answer to both. With E2 also corrected, as in `make fixed`, the share of tests with 80% power rounds to 10% instead of 11%, and the second overestimate becomes 35. |
| E2 | All power results | 16,649 tests, 351 estimates; median power 9.99%; 10.6% with 80% power | 16,537, 350; 9.92%; 10.1% | Efendic, Pugh & Adnett (2011) is in both data sources, so its 112 estimates enter twice. Other shares move by less than one point. |
| E3 | 1,842 of 16,649 tests | Significant tests 7,775; median power 9.99%; ≥ 50% power 18.28%; ≥ 80% power 10.60%; estimate-to-UWLS ratio 2.96 (published 3.0) | 7,813; 10.07%; 18.48%; 10.31%; 3.00 | For Phi2016 and HeiMoeYet2018, the standard errors of partial correlations use sqrt((1 − r)/df) instead of sqrt((1 − r²)/df). |
| E4 | Appendix Figure D.3 | Median power without Tukey outliers 9.99% | 10.05% | The code computes outlier-robust power only for non-outliers, then places this shorter vector into the full column with `ifelse()`; R recycles it, so values land on the wrong rows (11,718 of 15,355 after Tukey outliers in estimates, 11,071 in standard errors, 314 after DFBeta outliers). Curves move by at most 0.44 points. |
| E5 | Appendix Figure D.3 | Without DFBeta outliers: median power 9.9%; 10.6% with 80% power | 11.9%; 9.2% | The rule compares raw DFBetas with 2/sqrt(n), a cutoff meant for standardized DFBetas (339 tests flagged; the standardized rule flags 972). The robustness conclusion holds. |
| E6 | All power results | 351 meta-analyses; median power 9.99% | 358 and 10.04% (3 articles split); 368 and 10.13% (all 9) | The subgroup (`subset`) of each estimate is recorded for 9 articles but never used, so subgroups are pooled into one estimate. Three of these articles (BlaChrRud2020, Ger2016, Inc2020) report no overall effect; in Inc2020, field experiments (UWLS −0.002) are pooled with survey experiments (−0.32). The paper does not say whether pooling was intended. |
| P1 | Appendix | "Data for 14 separate meta-analytic papers ... a dataset of 46 (32 + 12) papers" | — | Inconsistent about the Efendic overlap (E2). |
| P2 | Footnote 7 | Median publication year "of the meta-analyses": 2010 | 2010 | 2010 is the median year of the primary studies, which is what the code computes; the 46 meta-analyses have a median year of 2019. Counted as a match. |
| P3 | Text vs Figure 6 | 1990-1994 vs 2015-2019: mean power 16% → 28%, median 7% → 12% | — | Figure 6 bins years differently (1991-1995, ..., 2016-2020), so its bars differ slightly (e.g., median 6.2% in the first bar and 11.7% in the last). |
| P4 | Table 1 vs appendix balance table | 7 American politics, 11 political economy articles | 8 and 10 | ColRosMag2020 is political economy in Table 1 and comparative politics in the balance table; SchCop2021 is comparative politics in Table 1 and American politics in the balance table. Each table reproduces from its own data file. The two files also use different IDs for two articles (KalBro2017 vs KalBro2018, LauSigBro2007 vs LauSigRov2007). |
| P5 | p. 4, n. 14, p. 6 | 131 methodologists "answered all of our questions", a 27% response rate; "75%" think studies in meta-analyses have about the same or higher power | — | 137 finished the survey (28.7% of 478); 131 remain after the exclusions (27.4%; see E1), and each mean guess rests on the 91 of them who gave a number (40 answered "don't know"). The "75%" is a share of the 97 who did not answer "I don't know"; it is 56% (73 of 131) of all analysed respondents. |
| P6 | WAAP method, Figure 3 | — | 46.4% vs 51.1% | The paper describes WAAP in three steps but does not say that the code uses the UWLS when fewer than two estimates are adequately powered (a common rule): 213 of the 351 meta-analyses (none adequately powered in 181, one in 32). For the "5 times larger" WAAP of Figure 3, the code selects the adequately powered estimates again against 5 times the UWLS rather than multiplying the WAAP by 5. With 5 times the WAAP, the share of tests with at least 80% power is 46.4% instead of 51.1%. |
| P7 | p. 3 | Articles not in the sample published "in 2014" on average | 2014.6 | The balance table gives 2014.6, which rounds to 2015. |

## Implementation notes

- **`make fixed`** corrects E1 and E2; not E3-E6, whose effects come from separate recomputations. Each moves median power by less than 0.2 points, except the DFBeta rule in Figure D.3 (E5), which moves it from 9.9% to 11.9% in that robustness check.
- **I1. Code.** Ports the authors' journal replication package, including the inline R code that produces the numbers in the text. Figures use R's default font instead of Minion Pro, which cannot be redistributed.
- **I2. Extracts.** `data-raw/meta_analyses/` holds the exact inputs of the authors' package; the scripts in `code/extraction/` need third-party files that are not shipped.
- **I3. Earlier run.** An earlier run of the authors' package differs from the final one in ways that affect no printed number; the package reproduces the final version.
- **I4. Expert overestimation.** As in the manuscript, the overestimates (48 and 32 points) are the mean expert guess minus the rounded share of tests above 50% (18%) or 80% (11%) power.
- **I5. Andrews-Kasy.** `code/metastudiesfunctions.R` (Andrews and Kasy, CC BY-NC-SA 4.0) is shipped unchanged. The estimation fails for 1 of the 84 meta-analyses large enough to run it; that one drops out of Figure E.1, as in the original.
- **I6. Survey.** The step that de-identified the survey file is not part of this package. Rows are in random order.
- **I7. Dropped estimates.** The data preparation drops, without a message, estimates with missing, zero or negative standard errors (including 133 negative standard errors in TriWen2020 and 1 in Inc2020) and meta-analyses with fewer than 5 estimates.
- **I8. Number of articles.** The abstract's "about 2,000 articles" is not checked: study labels are not standardized across meta-analyses. The data hold 2,281 distinct meta-analysis and study label pairs.
