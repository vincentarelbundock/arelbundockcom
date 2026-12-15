# Errata: Arel-Bundock & Pelc (2026), "Buy-in for Buyouts"

## Verdict

**128 of 132 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). With the two Survey 3 coding errors corrected (`make fixed`), 111 of 132 match.

**Core arguments.** Buyouts find more support when they target workers rather than companies; moral aversion to paying those who block reform is the chief objection; reform supporters are more likely to back reneging. These rest on the unweighted models (Tables 1 and 2, Figures 2-4).

**Verdict.** None of the issues below is material to the core arguments of the article. No error touches Tables 1 and 2 or Figures 2-4, and the robustness checks in Tables 8-10 keep the same signs under every correction. The most notable issue is in the text: the claim that a majority would not oppose reneging on a buyout holds for the tax reform but not for coal (P2), which weakens one support for the credibility argument. The coding and census errors move only Table 7 and the appendix robustness tables (E1-E4).

## Issues that affect the main argument

None. Tables 1 and 2 and Figures 2-4 reproduce from the authors' data and code.

## Other substantive issues

### P2. "A majority would not be opposed" to reneging holds for tax, not coal

pp. 5, 29 and 31 say that, for both reforms, a majority of respondents is not opposed to reneging on the buyout. In Survey 3, 45.3% answer 5 or more on the 0-10 scale for coal (45.9% with survey weights) and 52.1% for tax. The claim holds for tax only. The published shares that leave out neutral answers (43% for coal, 50% for tax) match.
**Does the claim survive?** For tax only. The paper uses the result to argue that targets of buyouts have good reason to fear reneging; for coal, most respondents oppose reneging.

### P3. Democrats and Republicans differ on tax simplification

p. 21 says Democrats and Republicans "are no different" in their approval of tax simplification. In Survey 3 they differ: 8.79 vs 8.39 on the 0-10 scale, p = 0.0002.

### P4. "Across the partisan spectrum" is not tested

p. 5 says worker buyouts enjoy more support than company buyouts "across the partisan spectrum". The paper does not test this by party. Among Republicans in Survey 1, the worker effect is positive but not significant (coal 0.37, p = 0.13; tax 0.21, p = 0.39).

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 42 (App. F) | Correlation between redistribution approval and coal buyout support = 0.51 | 0.54 | The original code does not compute this number. |
| N2 | p. 43 (App. F) | 71% of respondents asked received a Covid check | 72.3% | See P1. |
| N3 | p. 43 (App. F) | 29% did not | 27.7% | See P1. |
| N4 | p. 45 (App. G) | Effect of early exposure to the buyout, p = 0.16 | p = 0.12 | The original code does not include this test. |
| E1 | Survey 3, incomplete-survey filter | — | — | The filter drops no one; one respondent who answered no buyout question is kept. They are in no regression and get no survey weight (Prolific has no age or sex for them); they enter only the descriptive statistics and Table 7. On its own, none of the 132 checked numbers changes at the printed precision (Table 7, less than high school in August 2022: 2.00% → 1.95%). |
| E2 | Survey 3, hand-corrected ages; Tables 7-10 | N = 1,972 | N = 1,979 | Prolific had deleted the age of seven participants; the code applies the hand-coded age groups too early, so they are lost and the seven drop out of Table 8 and get no weight in Tables 9-10. With E1, `make fixed` matches 111 of 132 instead of 128. Thirteen coefficients and one SE change at the printed precision, by at most 0.005 (largest: Table 10, Model I, deontological −0.114 → −0.109). Table 8, Model IV, consequentialist 0.078 → 0.075, no longer significant at 5% (t = 1.99 → 1.92). Table 7, 18-34 in August 2022: 32.59 → 32.53. No sign changes; Tables 1 and 2 unchanged. |
| E3 | Census targets for the raking weights (Table 7 census column; Tables 9-10) | Less than high school 13.8% | 9.6% with 18+ targets | Age targets are for adults 18+, education and sex for everyone 15+; the 15-17 group inflates "less than high school". 18+ targets: high school 27.1% → 28.3%, some college 25.8% → 27.1%, university 33.4% → 35.0%, men 48.6% → 48.5%. Re-weighting moves Tables 9-10 by up to 0.041 (Table 9, Model II, consequentialist 0.154 → 0.130; Table 10, Model IV, baseline support 0.165 → 0.124); SEs fall, no sign changes; two tax-model moral coefficients become significant at 5% (Table 9, Model IV, 0.144 → 0.151; Table 10, Model III, −0.127 → −0.117). The weights rest on few respondents: the 17 with less than high school carry 13.8% of the total weight, and the effective sample size of the weighted Tables 9-10 is about 644 of 1,972. |
| E4 | Table 7, less than high school (August 2022) | 2% (40 of 2,003) | 0.86% (17 of 1,980 with known education) | 23 Survey 3 respondents with no Prolific education record are put in the default category. They have no age or sex either, so they get no weight and are in no model with demographic controls. Only Table 7 changes. |
| P1 | p. 43 | 71% / 29% | 72.3% / 27.7% | The published Table 6 counts (725 yes, 278 no), which this package reproduces, give 72.3% and 27.7% (N2, N3). |
| P5 | p. 45 | All Survey 2 respondents saw the same lobbying information before the treatment | — | In the questionnaire, only the Early exposure group sees the lobbying text, together with the buyout proposal. The early-exposure effect (N4) therefore combines the two. |
| P6 | Appendix J (p. 55); Appendix M (p. 60) | Tables 9 and 10 include demographic controls and survey weights | Weights only | The controls are in Table 8. Appendix M likewise says Table 9 shows the models with demographic controls. |
| P7 | Appendix M (p. 60) | Table 2 "controlling for partisan identification" | — | Table 2 has no party control. |
| P8 | Appendix K (p. 59) | Baseline support of exactly 7.5 in the "weak support" bin | "Strong support" | The code puts it in "strong support" (34 coal and 24 tax answers). |
| P9 | p. 21; Figure 1 (p. 22) | Full text of the vignettes and counter-arguments in Figure 1 | — | Figure 1 prints no counter-arguments, and its Dictator vignette leaves out the opening paragraph that every respondent read ("In many countries, dictators brutally repress their citizens in order to stay in power. [...] would use less violence to crack down against their citizens."), which is also in the pre-registration (#67047). |
| P10 | Appendix M (p. 60) | — | — | Two more wrong cross-references. "Figures 4a and 4b: Support for coal and tax buyouts, by level of baseline support and moral dimension" are Figures I.4 and I.5; Figure 4 ranks the reasons to oppose a buyout. Table 11 is described as "the level of support for buyouts by partisan identification", but it reports support for the reforms themselves (coal shutdown, tax simplification). |

## Implementation notes

- **`make fixed`** corrects E1 and E2; not E3 or E4 (by default the package reproduces the published results, errors included).
- **I1. Figures F.1 and F.2.** As published, they omit the gender coefficient (it is in the models) because of a mislabeled name in the original code.
- **I2. Tables 5 and 6.** As published, percentages use all respondents, including missing values, as the denominator.
- **I3. Data.** The survey files are de-identified extracts. Survey 1 is also the data of St-Georges et al. (2023), with the same random IDs.
- **I4. Software.** The package uses current versions (marginaleffects 1.0.0 instead of 0.17.0). Table layout differs cosmetically; the numbers are the same.
- **I5. Checked numbers.** All 132 checked numbers come from the published article and its appendix. They cover the key coefficient, standard error and N of each model in Tables 1, 2 and 8-10, and selected numbers from Tables 3-7, 11 and the text; not every number in every table.
