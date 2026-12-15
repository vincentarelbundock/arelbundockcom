# Errata: Arel-Bundock (2017), "The Unintended Consequences of Bilateralism"

## Verdict

**836 of 840 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). 704 of the 840 numbers are printed in the article or its supplementary material; 136 come from the author's archived files (the data behind Figures 1 and 2, and six Table 1 statistics the article does not print).

**Core arguments.** Treaty-shopping opportunities constrain governments and keep bilateral withholding tax rates low. The evidence is the positive indirect-rate coefficients for interest, royalties and dividends in Table 1 ("a cut of about 0.3").

**Verdict.** None of the issues below is material to the core arguments of the article. All three indirect-rate coefficients stay positive and significant under every correction, and the "cut of about 0.3" (royalties) holds (0.295 → 0.285-0.294). The most notable issue is how the contagion term treats hosts without a neighbour (E3): handled differently, the dividend coefficient can fall by half. The claim that most pairs can route funds tax-free holds only for interest and royalties among treaty pairs (P5).

## Issues that affect the main argument

None. The indirect-rate coefficients that carry the argument reproduce from the author's data and code and survive every correction.

## Other substantive issues

### E3. Contagion is 0, not missing, for hosts without a neighbour
The contagion term averages the rates of a host's contiguous competitors. When none has an observed rate (63 of the 219 countries have no contiguous neighbour at all), the code divides by 1 instead of 0 and sets the term to 0. In Table 1, this affects 487 / 500 / 497 pairs (interest, royalties, dividends). These pairs are treated as if their neighbours charged a 0% rate.
**Effect:** in the Table 1 sample:

| | Interest | Royalties | Dividends |
|---|---|---|---|
| Indirect rate, as published | 0.439 | 0.295 | 0.169 |
| Indirect rate, with a no-neighbour dummy | 0.414 | 0.285 | 0.177 |
| Indirect rate, pairs dropped | 0.407 | 0.291 | 0.091 |
| Contagion, as published | 0.141 | 0.062 | 0.166 |
| Contagion, with a no-neighbour dummy | 0.228 | 0.155 | 0.125 |
| Contagion, pairs dropped | 0.240 | 0.173 | 0.150 |

Dropping the pairs leaves N = 3,484 / 3,614 / 3,518. The indirect rate stays positive and significant in every version; the dividend coefficient roughly halves when the pairs are dropped, so it is the least robust of the three. The published contagion coefficients understate contagion (royalties 0.062 → 0.155-0.173). Which treatment is right depends on how one reads the contagion argument for countries without neighbours. **Corrected by `make fixed`:** no (neither alternative is in `make fixed`).

- **P5. Tax-free routing (p. 14).** Firms can "route funds between most pairs of countries without paying any withholding tax at all". The indirect rate is 0 for 37% (interest), 39% (royalties) and 37% (dividends) of all pairs. Among pairs with a treaty, it is 0 for 57%, 57% and 41%. "Most" holds only for interest and royalties among treaty pairs: tax-free routing is available for a large minority of all pairs.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 7 | Real growth of US-source income to foreigners, 1989-2011: 545 percent | 543.7 | Not rounding: 543.7 rounds to 544. The cause is unknown. The Figure 2 legend prints +544%, which matches. |
| N2 | p. 7 | Increase in "taxes collected": 118 percent | 117.1 | Not rounding: 117.1 rounds to 117. The cause is unknown. The Figure 2 legend prints "Taxable +117%", which matches. See P2. |
| N3 | Abstract, pp. 3 and 13 | 164 countries | 163 | The data cover 164 host countries, but one has no domestic royalty rate, so the author's code counts 163. |
| N4 | p. 14 | Average within-host variance of interest rates dips "from about five to one" | 5.09 to 1.39 | 1.39 is more than 10% away from one. |
| E1 | `merge.R`, every model | Table 1 N 3,971 / 4,114 / 4,015 | 4,277 / 4,427 / 4,323 | The contagion terms are missing for pairs where either country lacks WDI sector-share data, so these pairs drop out. Restored, the indirect-rate coefficients go from 0.439, 0.295, 0.169 to 0.429, 0.294, 0.173. Conclusions are unchanged. |
| E2 | Supplement, "no BTT control" check | Indirect rates 0.379, 0.274, 0.168 | 0.433, 0.303, 0.176 | Besides dropping the BTT control, the code replaces the contiguity contagion term with the distance one. Corrected values also correct E1. |
| P1 | p. 7 vs Figure 2 | 545 and 118 percent | +544%, +117% | The legend and the text disagree by one point (N1, N2). |
| P2 | p. 7 | "Taxes collected" grew 118 percent | — | Wording error: 118 percent is the growth of taxable income, not of tax withheld ("Paid", +165%). The motivating fact survives: income paid to foreigners grew far faster (544 percent) than tax withheld (165%). |
| P3 | Figure 7 | LOESS curves | — | With more than 1,000 points per panel, the code fits a GAM. |
| P4 | p. 17 | "A cut of about 0.3 in bilateral rates" | — | Names no flow. Table 1 gives 0.439 (interest), 0.295 (royalties), 0.169 (dividends); the check uses royalties, which match. |
| P6 | p. 18 | GDP/capita asymmetry = squared difference in GDP per capita | — | The code uses the log of the squared difference. |
| P7 | p. 18 | Between model re-estimates "the baseline models using country-wise averages of each variable" | — | The code drops the Contagion term, and each variable is averaged over the host's rows where it is observed, so the averages cover different sets of pairs. |
| P8 | p. 14, Figure 6 | Indirect rates when a random subset of BTTs is in force | — | The code removes a random subset of directed host-home rows, not of treaties, so a treaty can stay in force in one direction and not the other. The 25% and 50% subsets are drawn independently, so they are not nested. |

## Implementation notes

- **`make fixed`** corrects E1 and E2; not E3 (two defensible treatments, neither in the original). Under `make fixed`, 309 of 840 numbers match, because the corrections change Table 1 and most supplementary tables.
- **I1. Standard errors** are HC0, as in the original; they reproduce all 24 standard errors of Table 1 and the nine OLS supplementary tables. The Tobit table uses VGAM's model-based standard errors.
- **I2. Reimplemented helpers.** Two functions from the author's private `vincent` package are reimplemented in `code/_common.R`; every intermediate file matches the author's archived file.
- **I3. Random draws.** Figure 6 uses `set.seed(1024)` with R 3.2's sampling method; the counterfactual rates are identical to the archived ones.
- **I4. Figures 5 and 6** are wider than published: current ggplot2 rejects the original `coord_fixed()`.
- **I5. CEPII filter** (`dyad.R`). A filter meant for five small territories uses `|` instead of `&`, so it drops only pairs in which both countries are among them. Kept as is, also in `make fixed`, because `&` would remove distance data for Macao and Montserrat, which are in the analysis.
- **I6. Between model** (supplement). The host mean of partners' GDP per capita is collinear with the host's own, so it is dropped, as in the published table.
- **I7. IBFD data** are shipped as derived numbers; the treaty parser needs the licensed IBFD texts and is not included. Treaty dates are shipped as years only.
- **I8. Software.** Current R packages reproduce every published table number (the original used R 3.2). Table layout differs cosmetically.
- **I9. Checked numbers.** Of the 840 numbers in `check/expected.csv`, 71 are printed in the article (67 in the text and tables, 4 in the Figure 2 legend) and 633 in the supplementary material. The other 136 come from the author's archived files: the data behind Figures 1 and 2 (130), and the adjusted R² and RMSE of Table 1 (6), which the article does not print.
