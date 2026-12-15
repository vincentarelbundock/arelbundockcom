# Errata: Roland et al. (2025), "What do citizens in tax havens think?"

## Verdict

**101 of 109 checked numbers match** (rounded to the published precision; full comparison in `check/report.md`). Only 15 of the 109 numbers are printed in the published article, and 7 of these match. The other 94 come from two tables of the accepted manuscript that the published article does not print (the balance table and the appendix regression table); all 94 match.

**Core arguments.** Both treatments, naming and shaming and the threat of economic sanctions, raise Swiss respondents' support for tax reform by a modest, statistically significant amount, and the two effects are close to each other. Blacklisting threats can therefore shift public opinion in a tax haven.

**Verdict.** None of the issues below is material to the core arguments of the article. In both survey exports, both treatments raise support by about 0.7 to 0.8 points on a 0-10 scale, both effects are significant, and they are close to each other; "modest" still describes them. The most notable issue is that the text and the published Figure 2 come from two different versions of the data (N4, P2).

## Issues that affect the main argument

None. The treatment effects reproduce from the authors' data.

## Other substantive issues

### N4. Figure 2 and the text come from different survey exports

The text (pp. 3, 13) and Figure 1 match the 7 March 2022 export (N = 1,178): naming and shaming 0.786 [0.34, 1.23], economic sanctions 0.712 [0.25, 1.17]. The published Figure 2 shows 0.74 [0.30, 1.18] and 0.71 [0.26, 1.16] (read from the pixels of the figure, precision about 0.002). These match the 5 April export (N = 1,205, with 27 more complete responses): 0.740 [0.299, 1.180] and 0.712 [0.261, 1.163]. This package uses the 7 March export, like the text, so it reproduces the text and Figure 1 but not Figure 2.

### P2. The text and Figure 2 report different estimates

The text reports 0.79 for naming and shaming (7 March export, N = 1,178); Figure 2 shows 0.74 (5 April export, N = 1,205). See N4.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | pp. 3, 11 | "1200 Swiss respondents" | 1,178 | 1,200 is the target sample size of the panel; the analysis sample is 1,178, as in the tables. |
| N2 | p. 13 | 0.79 is "about 1/5th of a standard deviation" | 0.24 SD | The estimate matches; it is closer to 1/4 SD. |
| N3 | p. 13 | 0.71 is "about 1/5th of a standard deviation" | 0.22 SD | As N2. |
| P1 | p. 12 | Refers to a balance table | — | The table is not printed in the PDF. The package rebuilds it (`output/tables/table_blacklist_balance.tex`). |
| P3 | p. 11 | Survey ran "in February 2022" | — | In the 7 March export, 418 of the 1,178 respondents started the survey between 1 and 7 March 2022. |
| P4 | — | No appendix | — | The published article has no appendix and refers to a balance table it does not print (P1). The regression table (manuscript appendix) and the balance table checked here (94 numbers) come from the accepted manuscript. |

## Implementation notes

- **`make fixed`** has nothing to correct: the original code has no errors.
- **I1. Survey export.** The 7 March 2022 export reproduces the text, Figure 1 and the manuscript tables (N = 1,178; 0.786 and 0.712). The 5 April export (more responses) gives 0.740 and 0.712 (N = 1,205), as in the published Figure 2, or 0.761 (N = 1,215) without the completeness filter. This package ships the 7 March export.
- **I2.** Five respondents with gender "Other" are kept so the balance table reproduces.
- **I3.** OLS with HC3 standard errors, as in the authors' code. The script computes the F statistic of the manuscript's regression table (HC3 Wald test), which current modelsummary no longer prints.
- **I4.** Balance-table percentages include missing values (3 respondents lack education).
- **I5.** Tables are LaTeX (tinytable). Figure 2's gridlines differ cosmetically; its estimates differ from the published figure because of the data version (N4).
