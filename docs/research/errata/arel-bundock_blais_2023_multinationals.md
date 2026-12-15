# Errata: Arel-Bundock & Blais (2023), "Where Should Multinationals Pay Taxes?"

## Verdict

**438 of 444 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** In Brazil, France and the United States, people want multinationals to pay some tax where they hold capital and employ workers, but give the most weight to where they make sales, and they favour their own government. The public would therefore support sales-based (market-based) apportionment.

**Verdict.** None of the issues below is material to the core arguments of the article. The allocation experiments reproduce: the Sales effect is 1.7 to 2.3 times the Capital and Labor effects, clearly the largest, though not always "about twice" (N3). Two statements about the digital services tax (DST) are overstated. Support is high but lower than reported once "Don't know" answers count (P4), and one counterargument has a statistically significant effect in France (P5).

## Issues that affect the main argument

None. The allocation results reproduce from the authors' data and code.

## Other substantive issues

- **P4. DST support (p. 10).** The shares ("over 75 percent" favorable in Brazil and the US) exclude respondents who answered "Don't know", about one in six in Brazil (310 of 2,003) and the US (321 of 2,023); the paper does not say so. Among all respondents, support is 66.2% in Brazil and 64.8% in the US, about two thirds (78.3% and 77.0% without "Don't know"). France has no "Don't know" answers (91.4% either way). The package reproduces the published shares.
- **P5. DST counterarguments (p. 10).** The paper says the DST treatment groups are "statistically indistinguishable" and reports no test. In France, the Industry counterargument lowers support on the four-point scale by 0.094 (SE 0.037, p = 0.012; joint test of both treatments, p = 0.042); the drop in the share favorable is 3.0 points (p = 0.052). Counterarguments have small effects, as the paper says, but this one is statistically significant.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 8 | Moving all sales to the US raises the tax allocated to it "by nearly two million" | 1.758 million | 12% below 2. The same coefficient in appendix Table 5 matches exactly. |
| N2 | p. 8 | People allocate "about 6 percent more taxes to their own government" | 6.61% | No code computes this number; here, the average of the three home-bias coefficients as a share of the 10 million allocated (10.1% above 6). Read as the home government's allocation relative to a foreign government's, the gap is larger: 27.7% (Brazil), 18.9% (France), 17.1% (US). |
| N3 | p. 8 | The Sales effect is "about twice as large as the effects of Capital or Labor" | Sales/Capital 1.77, 1.83, 1.71; Sales/Labor 2.35, 1.67, 1.80 (Brazil, France, US) | Four of the six ratios are more than 10% away from 2. In the pooled model (appendix Table 6) the ratios are 1.78 and 1.86. |
| P1 | Text | Figure numbers | — | The text calls Figure 4 "Figure 2", Figure 2 "Figure 3" and Figure 3 "Figure 4". This package follows the captions. |
| P2 | Appendix Table 8 | Caption: controls for feelings toward the firm's headquarters country | — | The models use feelings toward the country of the recipient government. |
| P3 | Balance tables | — | — | The original code says they were "changed manually after" being generated. Every published number in them matches, so the changes were presentational. |
| P6 | Footnote 17 | Data collected 23 July to 8 August 2020 | — | In Brazil, fieldwork ran to 11 August; 110 respondents in the analysis sample started on 9-11 August. |
| P7 | Footnote 23, appendix 1.6 | "The caveat from footnote 18"; Zara text labelled as the DST vignette | — | The caveat is in footnote 15. The Zara text introduces the allocation experiment, not the DST experiment. |

## Implementation notes

- **`make fixed`.** No errors in the original code; `make fixed` prints "No errors to fix (see ERRATA.md)". Two features of the code are reproduced as published: the survey fixed effects in appendix Table 6 are 0.000 by construction, since every respondent allocates exactly 10 million; and incomplete surveys are dropped according to whether the respondent reached the last block of the questionnaire (France, US) or answered the DST question (Brazil).
- **I1. Standard errors.** HC3 robust standard errors, as in the original (HC1 for appendix Table 10). The package uses `lm()` and `sandwich` instead of `fixest`, with the same estimates.
- **I2. Cleaned data.** `code/01_clean.R` follows the authors' cleaning code and reproduces the authors' cleaned data exactly.
- **I3. Figure 1.** The ten values are built from the IRS table and are identical to the authors' hand-made file.
- **I4. "Over 75 percent" (p. 9).** Checked on all respondents pooled (78.2%), because the sentence names no country. This reading was chosen after seeing the country shares; two of the three countries fall below 75%. By country: 87.7% (Brazil), 72.5% (France), 74.4% (US).
- **I5. Presentation.** Table layout differs cosmetically from the published version; the numbers are the same.
- **I6. Sample.** As in the original, the analysis sample keeps three respondents who appear twice (same panel ID, IP address and age; two in France, one in the US) and 15 respondents flagged as not finished (two in France, 13 in the US).
