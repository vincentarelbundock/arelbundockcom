# Errata: Blais et al. (2022), "Party Preference Representation"

## Verdict

**312 of 318 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). Of the 318, 156 are printed in the article and 162 come from the authors' archived appendix tables, because the published online appendix is not in the archive (I5).

**Core arguments.** Socio-economic groups are not systematically over- or underrepresented in parties' and cabinets' positions; right-wing citizens are better represented because there are more right-wing governments (the +.84 correlation of Figure 2); proportional systems do not raise average representation.

**Verdict.** None of the issues below is material to the core arguments of the article. All three findings reproduce: the corrected income coefficients are smaller with the same pattern, the +.84 correlation reproduces, and so do the mean government ideology of .55 and the 63% of governments above 0.5 when government ideology is on its original 0-10 scale (N2). The issues are two coding errors in the online appendix (E1, E2), a mislabelled Figure 2 panel (E3), and six in-text numbers that no archived code computes (two of them, footnote 7, come from the full CSES file rather than the analysis sample). The only change of reading is that the link between government ideology and the left-right gap is shown for cabinet representation, not legislative representation.

## Issues that affect the main argument

None. The three main findings reproduce from the authors' data and code.

## Other substantive issues

None.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 7 | 1 SD increase in income: +0.017 (cabinet) | 0.0165 | Uses the SD of income in the estimation sample; the SD among all respondents rounds to the published value. The effect is in units of the score, not standard deviations as the text says. |
| N2 | p. 9 | Mean government ideology .55; 63% of governments above 0.5 | 0.476; 50% | Computed on the rescaled variable of Figure 2. The original 0-10 scale divided by 10 matches (0.551; 62.5%). |
| N3 | p. 11, n. 7 | Days between election and interview: mean 50, median 23 | 53.2; 22 | The footnote describes the full CSES IMD (all 174 election studies): there the mean is 49.9 and the median 23. The package's extract holds only the 111 analysed elections, so it cannot reproduce these numbers. |
| N4 | p. 11, n. 10 | Mean cabinet ideology "0.5 in each of the four modules" | 0.50, **0.41**, 0.49, 0.51 | Neither scale gives 0.5 in all four modules. The rescaled variable of Figure 2 (shown) comes closest; on the 0-10 scale divided by 10 the means are 0.57, 0.50, 0.56, 0.58. |
| E1 | Appendix, "unstandardized" Tables 1 and 2 | Income 0.026 (legislative), 0.048 (cabinet) | 0.012; 0.028 with the unstandardized measure | The appendix versions meant to use the unstandardized measure use the standardized one, so they copy Tables 1 and 2. The pattern is the same. |
| E2 | Appendix, `tablei` Models 3-4 (district-magnitude split) | Left-right 0.332 (high magnitude), 0.135 (low) | 0.177; 0.229 when split on district magnitude | The split compares the Gallagher index with the median of log district magnitude. The larger right-wing advantage moves from high- to low-magnitude districts; the article's text makes no claim about this split. |
| E3 | Figure 2, left panel | "Legislative" | Cabinet | The axis label and the text say legislative; the data, and the +.84 correlation in the text, are cabinet. Label only. |
| P1 | Table 2 | "DV = legislative representation" | — | The column header is wrong; the table is about cabinet representation. |
| P2 | Table 3 | "CAbinet representation" | — | The code title is wrong; the table has legislative and cabinet columns. |
| P3 | Figure 2 | — | — | The Figure 2 label (see E3). |
| P4 | p. 9 | Predicted left-right coefficient exactly 0 at government ideology 0.5 | +0.22 on the plotted rescaled scale (zero at 0.40); −0.004 on the 0-10 scale divided by 10 (zero at 0.50) | Supports the reading of N2: the text uses the 0-10 scale, the figure the rescaled one. |

## Implementation notes

- **`make fixed`** corrects E1, E2 and E3 (by default the published Figure 2 label is kept); report in `check/report-fixed.md`. Only appendix numbers change; no number in the article changes.
- **I1. Data.** The data built by `make` match the authors' archived analysis file and election-level estimates.
- **I2. Changes from the original code** (none affects the results): tables are Markdown; individual-level SEs are clustered by election (the fixest default in 2020); country-level models, which fed no published output, are not estimated. The data are the 2018-12-04 CSES IMD advance release; later releases differ slightly.
- **I3. Multiple imputation (Online Appendix E).** The original set no seed, so `make` uses the archived imputations, which reproduce all 84 numbers. `make rerun` reruns the imputation with a seed; estimates differ by at most 0.0015.
- **I4. In-text numbers that match under a stated definition.** "150 of the 1,072 coefficients" (p. 7): Holm adjustment across all election-level coefficients. "+.84" (p. 8): cabinet measure (E3). "51 ... 9" elections (p. 8): standardized legislative measure. "160,000 individuals": 160,999 with a legislative score. "38 countries": Flanders and Wallonia count as one.
- **I5. Appendix.** The published online appendix is not in the authors' archive, so appendix numbers are checked against the archived output tables. Appendix letters follow the article text (B histograms, C multivariate models, D coefficients by election, E multiple imputation, F election means and SDs, G means vs electoral system, H SDs vs electoral system). The article does not give the letters for the unstandardized Tables 1-2 (`table1raw`, `table2raw`), `table6` and `tablei`.
