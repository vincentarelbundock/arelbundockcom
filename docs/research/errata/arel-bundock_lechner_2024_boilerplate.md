# Errata: Arel-Bundock and Lechner (2024), "The Power of Boilerplate"

## Verdict

**196 of 196 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** OECD members were the first movers in tax treaty making (p. 9, Figure 2). In the network model of Figure 3, OECD dyads are more likely to sign tax treaties, this advantage declines over time, and treaty ties follow network patterns (positive 2-path and Triangle terms). Treaty texts converge toward the OECD model over time (Figure 4).

**Verdict.** None of the issues below is material to the core arguments of the article. All four expectations hold, including after repairing the 331 treaty pairs a data-preparation bug drops from the Figure 3 networks (E2) and replacing a mostly imputed Alliance control with the observed alliance data (E3). The most notable lesser issues: the text says the OECD advantage "becomes indistinguishable" over time, but the model implies a significant reversal after about 1990 (P6), and with both corrections the OECD Dyad coefficient is about 20% smaller than published (0.772 → 0.624; E3).

## Issues that affect the main argument

None. The Figure 2 first-mover pattern, the Figure 3 OECD Dyad, OECD Dyad × Time, 2-path and Triangle results, and the Figure 4 convergence reproduce from the authors' data and code, and hold when the code errors below are corrected.

## Other substantive issues

### E2. 1,204 treaty rows record the same country twice

When the authors' `prep_treaties.R` puts the two country codes of a treaty in alphabetical order, it overwrites the first code before using it. In 1,204 of 8,853 bilateral treaty rows (about 14%), both codes became the second country's (a France-UAE treaty is stored as ARE-ARE).
**Effect:** p. 9 shares 93.9% → 94.2% and 37.8% → 36.5%; the Figure 2 line moves by at most 0.039. The network code drops same-country pairs, so 331 treaty pairs are missing from the Figure 3 networks. The missing treaties are disproportionately between OECD members: restoring them adds 12% more treaty pairs by 2016 (2,719 → 3,050) and 34% more in 1960 (71 → 95). Re-estimated with the repaired networks, OECD Dyad goes from 0.772 [0.329, 1.237] → 0.729 [0.298, 1.191] and OECD Dyad × Time from −0.034 [−0.045, −0.025] → −0.031 [−0.041, −0.021]; the odds ratio for an OECD dyad in 1961 goes from 2.02 → 1.95, so an additional OECD member still "nearly doubles" the odds, and 99.96% of the bootstrap draws of the coefficient are positive. The advantage reaches zero around 1983 instead of 1981. The 2-path and Triangle terms stay positive and significant. Among the controls, Trade Agreement becomes statistically significant (0.243 → 0.339), which the text does not discuss, and Competition shrinks (0.446 → 0.351) but stays significant. **Corrected by `make fixed`:** yes (1,185 rows repaired). For Figure 3, together with E3, from the archived draws of the corrected model; `FIX_KNOWN_ISSUES=TRUE make rerun` re-estimates it (about 7 hours on 16 cores).

### E3. The Alliance control is imputed for about 95% of country pairs

The Correlates of War directed alliance file lists only allied pairs. The authors' dyad-year code joins it without setting the missing pairs to 0 (it does so for trade agreements), so 95.3% of dyad-years have no alliance value, and the multiple imputation fills them in. In the 1989 network, 1,144 pairs are coded 1, 2 are coded 0, and 22,110 get imputed values (mean 0.97, SD 0.10). The alliance data end in 2012, so every value for 2013-2016 is imputed. The article describes Alliance as binary. Trade volume has a milder version of the problem: it is missing for 38% of dyad-years and imputed without bounds, so some trade flows in the networks are negative (33% of pairs in 1961, 22% in 1989). Imputed values of both variables also differ between the two directions of a pair.
**Effect:** The Alliance estimate in Figure 3 (−0.02 [−0.48, 0.42]) does not measure alliances. Re-estimated with a binary Alliance variable built from the Correlates of War Formal Alliances v4.1 file (non-allied pairs set to 0, the 2012 values carried forward to 2013-2016), together with the repaired treaties (E2), Alliance becomes large and positive: 1.10 [0.51, 1.68]. Because alliances overlap with OECD membership (NATO), the OECD Dyad coefficient shrinks, from 0.772 [0.329, 1.237] (published) and 0.729 [0.298, 1.191] (E2 only) to 0.624 [0.203, 1.094]; 99.88% of its bootstrap draws are positive. OECD Dyad × Time is −0.028 [−0.039, −0.019]. The odds ratio for an OECD dyad in 1961 drops from 2.02 to 1.76, so "nearly doubles" overstates the effect somewhat. The advantage reaches zero around 1981. The 2-path (0.027 [0.019, 0.035]) and Triangle (0.013 [0.010, 0.016]) terms stay positive and significant, and Competition is unchanged (0.344). Among the controls, Trade Agreement shrinks (0.339 → 0.201 [0.027, 0.384]) but stays significant, and Polyarchy becomes barely significant (0.340 [0.047, 0.634]). **Corrected by `make fixed`:** yes, together with E2 (Figure 3 from the archived draws of the corrected model).

### E4. Figure 2 and p. 9 count language versions and revisions as treaties

Each IBFD file is one observation. The 8,380 dated bilateral files correspond to 4,066 distinct agreements: each language version and each later revision of a text is a separate file (the 1964 Belgium-France treaty has 16 files), and 49% of the 7,256 files in Figure 2 are not in English. Agreements with an OECD member have more files (2.3 vs 1.8 per agreement), so they weigh more.
**Effect:** Counting each pair and signing date once, with E2 repaired, the p. 9 shares go from 94.2% → 90.0% (pre-1980, with an OECD member) and 36.5% → 42.3% (post-1980, without one); without the E2 repair, 93.9% → 89.6% and 37.8% → 43.7%. Counting each pair's first treaty only, the post-1980 share is 47.9%. The first-mover pattern holds. The ranking of the most active negotiators before 1980 changes: by distinct agreements (E2 repaired) it is Great Britain (76), France (65), Norway (53), Denmark (51) and Germany (49); the text's Belgium and Switzerland rank high only because of their many language versions. Figure 4 has the same feature: 432 of its 3,761 points are second or later versions of a text. **Corrected by `make fixed`:** no.

### E5. OECD membership is miscoded for several countries

Both the country-year membership file (Figure 2, p. 9) and the Figure 3 networks code the Czech Republic as joining in 2010; it joined in 1995, so Czech pairs have the wrong OECD Dyad value for 1996-2009. In the country-year file, Chile, the Czech Republic, Estonia, Israel and Slovenia are members only in 2010-2015 and revert to non-members in 2016-2018, and Latvia (a member from 2016) is never coded as one. The file omits Iceland (a founding member), Malta, Serbia, Hong Kong and other territories (49 codes in the treaty data), so 957 treaty files (106 of them Icelandic) silently drop out of Figure 2 and p. 9. Eighteen founding members are coded as members from 1946, 15 years before the OECD existed; the article does not say so.
**Effect:** Correcting the Czech Republic (from 1996), the post-2015 reverts and Latvia, the post-1980 share without an OECD member goes from 37.8% → 36.6%; the pre-1980 share does not change. Without the backdating (members from 1961 only), the pre-1980 share with an OECD member is 80.2% instead of 93.9%. The effect of the Czech coding on Figure 3 is untested. **Corrected by `make fixed`:** no.

### P6. The OECD advantage reverses rather than "becomes indistinguishable"

The text (p. 13) says that over time the propensity of OECD members to sign treaties "becomes indistinguishable" from that of non-members. The linear interaction in Figure 3 implies a reversal: the OECD Dyad effect is −0.30 [−0.53, −0.04] in 1990 and −1.19 [−1.49, −0.90] in 2016 (odds ratio 0.30), and its 95% interval lies below zero from 1989 on. With the repaired treaties (E2): −0.22 [−0.44, 0.01] in 1990 and −1.02 [−1.30, −0.75] in 2016, below zero from 1991. With the observed alliance data as well (E3): −0.25 [−0.46, −0.02] in 1990 and −0.98 [−1.27, −0.70] in 2016, below zero from 1990. Whether the reversal is real or a product of the linear time trend is not tested.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| E1 | Figure 4 | 3,761 points; mean similarity 0.700 | 4,060 points; 0.702 | The code compares a document with the OECD models only if it comes before them in the document-feature matrix, so 302 later documents (299 treaties and 3 US model conventions) drop out. The smoothed line moves by at most 0.017; conclusions unchanged. |
| P1 | Figure 2, y-axis | "Average number of OECD members" | — | The plot shows the share of new treaties with at least one OECD member (0 to 1). |
| P2 | Figures 2 and 4, axis labels | "LOESS" | — | `geom_smooth()` fits a generalized additive model on more than 1,000 observations. Reproduced as published. |
| P3 | Data section | Treaties downloaded from IBFD on 2016-06-02 | — | The code reads an IBFD export dated 2019-11-07. |
| P4 | Text | "over 3200 tax treaties" | — | The data hold 8,911 treaty files; Figure 2 uses 7,256 signatures and Figure 4 plots 3,761 treaties. |
| P5 | Text | Online appendix | — | The online appendix the manuscript refers to is not in the archive. |
| P7 | Methods | — | — | Several methods differ from their description. Text processing also removes numbers, symbols, English stopwords and words shorter than four characters, and keeps only English texts longer than 4,000 characters. A treaty's similarity in Figure 4 is its maximum over all 10 OECD model versions, including versions published after the treaty. The exclusions in footnote 6 (treaties that do not cover corporate income tax; non-English treaties treated as not OECD-compliant) are not in the code. Footnote 4 lists Serbia and Montenegro as Eastern Bloc members, but Serbia is coded 0 and Montenegro is not in the sample. The TERGM sample is 153 countries with at least one million inhabitants (Luxembourg, Iceland and Malta are out), which the article does not state. GDP and FDI enter as inverse hyperbolic sines, not logs. The network is directed, so each treaty is two ties. Trade volume is negative and significant in Figure 3 (−0.00004 [−0.00005, −0.00003]), which the plot's scale hides. The Memory term (about 36) is not identified, because no treaty tie ever dissolves. |

## Implementation notes

- **`make fixed`** corrects E1, E2 and E3 (Figure 3 from archived draws of the model re-estimated with both corrections); not E4 or E5.
- **I1. Digitized figures.** The figures print no numbers, so 193 values were digitized from them (smoothed lines, points of Figure 4, confidence bounds of Figure 3). They match within 0.001 (lines) or 0.01 (bounds); approximate statements in the text match within 10%. All 196 checked numbers come from the article. The 0.01 tolerance is wider than some Figure 3 intervals (Triangle, Trade volume); the current values differ from the digitized ones by at most 0.0001.
- **I2. In-text numbers.** No original script computes them. p. 9 averages the Figure 2 share before 1980 (93.9%) and after 1980 (37.8%); p. 13 is the odds ratio for an OECD dyad in the first modelled year, 1961 (2.02, "nearly doubles"). The networks start in 1960, which serves only as the lagged network, and the time trend keeps its original index, so 1961 has t = 2.
- **I3. Figure 3.** The original estimation set no seed; the package ships the published bootstrap draws and their random-number state. `make rerun` re-estimates the model.
- **I4. Networks.** The networks are shipped, trimmed to the model's variables; the code that built them from public sources is not included.
- **I5. 3-gram matrix.** IBFD subscribers can rebuild `data-raw/dfm_3grams.rds` with `code/rerun/rebuild_from_ibfd/build_dfm.R`; Figure 4 from the rebuilt matrix is practically identical.
- **I6. SpatialHelper.** `code/rerun/tergm.R` reimplements one function of the authors' SpatialHelper package (GPL-3).
