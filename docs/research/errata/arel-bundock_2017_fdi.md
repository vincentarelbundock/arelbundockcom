# Errata: Arel-Bundock (2017), "The Political Determinants of Foreign Direct Investment"

## Verdict

**1,377 of 1,395 checked numbers match** (rounded to the published precision; full comparison in `check/report.md`). 1,392 checked numbers come from the article and its online appendix; 3 come from the archived output behind Figure 3, which prints no numbers.

**Core arguments.** Political variables add little to the prediction of where FDI goes, in country-level regressions and in firm-level classifiers. Governments therefore retain room to move in the face of globalization.

**Verdict.** None of the issues below is material to the core arguments of the article. The main claim holds where it can be checked: adding a political variable to the Busse and Hefeker model never raises the adjusted R-squared by more than 0.013 (N3), and in the baseline random forest political variables raise accuracy from 90.6% to 90.9% (Table 6; 88.6% → 88.7% with 31 variables). The support is thinner than described: a motivating fact does not hold in the analysis sample (N4), and two of the eight firm-level robustness checks do not test what the text says (E1, E3), so the statement that none of the eight checks alters the conclusion rests on six. How E3 and E4 change the accuracies was not computed.

## Issues that affect the main argument

None. The firm-level and country-level results that carry the argument reproduce from the author's data and code.

## Other substantive issues

### N4. Within-country variation in politics is not small in the analysis sample
p. 17 says Bureaucracy Quality varies little within countries: a mean within-country SD of 0.37 against an SD of country means of 1.06, "in the sample of 89 developing countries". In that sample the values are 0.47 and 0.67 (0.47 and 0.68 over all hosts). The text probably used all ICRG countries, developed ones included (same code: 0.39 and 1.05). This weakens one reason the paper gives for turning to firm-level data, that country fixed-effects models miss most of the variation in politics because it lies between countries. The results do not change.

### E1. The "stratified" sample is really the baseline sample, and the intended one is degenerate
The script drew a sample weighted by home-country GDP but saved the baseline sample under its name, so the "Stratified" rows of Table 22 repeat the Baseline rows of Table 21. The intended sample does not work either. It keeps only firms whose home country has no missing World Bank variable, and internet use is missing for 159 of 212 countries, so 1,684 of 206,061 firms from 25 home countries remain. In that sample the non-investments come from 911 firms in 15 home countries (55% from South Africa), while the investments are all realized pairs of all firms; 215,970 of 639,158 rows are duplicates.
**Effect:** neither version is the stratified check the text describes (p. 33). With the intended sample, accuracy rises to about 99% for tree-based classifiers (Random Forest 98.7 apolitical vs 98.9 political, against 90.6 vs 90.9 in the baseline) and 85.9 vs 87.1 for the logit. The models only need to tell these few firms apart from the rest, so the numbers say nothing about representativeness. **Corrected by `make fixed`:** partly. `make fixed` uses the intended sample instead of the baseline, but keeps its missing-data filter, so the result is not a valid stratified check.

### E3. The "Outliers" sample keeps only the outliers
The text (p. 33) re-estimates the models "while excluding" five outlier countries (Cyprus, Germany, Italy, the Netherlands, Romania). The code draws the sample from those five hosts only: 213,314 rows, and four hosts once Romania drops for lack of distance data (E4).
**Effect:** the "Outliers" rows of Tables 21-22 describe the outliers, not the other 130 hosts. With four hosts, host GDP already identifies each host, so political variables cannot add information: the random forest scores 79.0% with and without them. The intended check was not computed. **Corrected by `make fixed`:** no.

### E4. Romania, Serbia and DR Congo have no distance data
CEPII codes Romania ROM, DR Congo ZAR and Serbia YUG. None of these converts to the ISO code used in the samples, so the three hosts have no distance and drop from every model that uses it (Tables 4 and 24, and every random forest except "No distance").
**Effect:** Romania is the largest host in the data (13.4% of realized pairs). Together with three hosts without GDP data (North Korea, Myanmar, Somalia), the baseline loses 10.5% of its rows (639,158 → 572,204). The samples are drawn balanced, with as many non-investments as investments (p. 20), but the data the models use are 47.3% investments (39.6% in the low-income sample, 42.1% in the outliers sample). How the accuracies change was not computed. **Corrected by `make fixed`:** no.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 45 (Table 1) | SE of Year, Accountability model: 3.585 | 3.58551 | Rounding flip: the model is ill-conditioned (year and year-squared), so R versions differ in the fifth decimal. |
| N2 | p. 52 (Table 8) | R-squared 0.68-0.70 (11 values) | 0.667-0.691 | The current Amelia draws different imputations with the same seed. Other seeds give a baseline of 0.663 to 0.678; the ranking of variables is the same. |
| N3 | pp. 4, 12 | Adding a PRS variable never raises the adjusted R-squared by "more than 0.013" | Largest gain 0.0124 | The claim holds; the text subtracts rounded values (0.721 - 0.708), and the unrounded gain rounds to 0.012. |
| N5 | p. 18 | "about 193,000 foreign subsidiaries and 157,000 parent companies" | 628,859 and 206,061 | Probably an earlier Orbis export; the raw export used here gives 799,425 and 153,397. See P3. |
| N6 | p. 20 | "just under 2%" of GUO-host observations are investments | 1.08% | Realized pairs divided by all possible firm-host pairs in the baseline data; over all firms and the 135 hosts the share is 1.15%. Neither is close to 2%. Footnote 15's "about 98%" (98.9%) is consistent with either. |
| E2 | Tables 21-22, Figure 4 | Logit accuracies | -0.7 to +5.3 points (apolitical), -0.2 to +0.6 (political) | The "Logistic" classifier is fitted without a constant. With one, the political-apolitical gap narrows in most samples. |
| E5 | Tables 17-18 | "Region fixed effects" | — | Region dummies are added to a model that already has country dummies, so every region coefficient is dropped (NA). The tables are the model of Tables 1-2 without its year trend (baseline adjusted R-squared 0.647 instead of 0.708), not a region fixed-effects check. |
| P1 | Table 4 | N | — | Reports the N of the training half (276,477 of 552,954 complete cases); accuracy is computed on the other half. |
| P2 | Table 24 | No N | — | All its models, thin and thick, political and apolitical, use the same 572,204 cases. |
| P3 | p. 18 | Firm counts | — | Match neither the analysis data nor the raw export (N5). |
| P4 | pp. 27, 32 | Baseline adds 31 political variables; row 2 of Table 6 uses 16 | — | The code does the reverse: the baseline, also plotted in Figure 3, uses the 16 variables observed in all 135 hosts, and "Many predictors" uses all 31 in the 63 hosts observed on all of them. |
| P5 | Table 7 | Column headers | — | Swapped: the "Variable" column lists the sources and the "Source" column lists the variables. |
| P6 | Table 3 | Caption: foreign subsidiaries | — | Its Orbis columns count firm-host pairs (inward) and parent companies (outward). |
| P7 | Regression tables, footnote 8 | "Ln GDP growth" | — | The models use GDP growth untransformed. |
| P8 | Footnote 22 | Political variables averaged over 2002-2012 | — | The ICRG data end in 2009, so the 10 PRS variables are 2002-2009 means. |
| P9 | pp. 32-33 | One "thicker" model (urban population, telephones, GDP per capita, population size; economic, administrative and demographic distance) | — | Tables 21-22 report two separate models ("Host characteristics" and "Alt. Distance"). The first also includes population density; the second omits demographic distance. |
| P10 | p. 21, Table 4 | Gap "less than 0.5 percentage point" | 0.48 | Table 4 prints 77.9% and 78.4%, a gap of 0.5. |
| P11 | Firm-level predictors | Internationalization | — | The number of host countries where the firm has a subsidiary includes the outcome: in every realized pair, the host itself adds one to the count. |

## Implementation notes

- **`make fixed`** corrects E2 and partly E1 (intended stratified sample, missing-data filter kept); not E3, E4 or E5. E1 and E2 are in the Python machine-learning script, whose archived output `make` reads.
- **I1. Code.** Ports the author's 2016 code, whose tables match the published manuscript, to current R packages.
- **I2. Standard errors.** HC0, as in the original; all published SEs match.
- **I3. Random draws.** `RNGkind(sample.kind = "Rounding")` makes the original seeds give the original samples and splits.
- **I4. countrycode.** Codes for the Netherlands Antilles and Yugoslavia are restored by hand, as the original version of countrycode converted them. Serbia, Romania and DR Congo still get no distance (E4).
- **I5. Firm identifiers and inputs.** Firms carry integer codes (1..206,061) in the order of the original hashed identifiers, so results are unchanged. Steps that need the raw Orbis export or online APIs are not included; their output (World Bank and UNCTAD data of January 2016) is in `data-raw/`.
- **I6. Machine-learning output.** `make` reads archived results (Python 3.5, scikit-learn 0.16.1) from `data-raw/archived_ml/`. Figure 3 has no printed numbers; the check compares its three top importance values with the archive.
- **I7. Rerun.** `make rerun` reruns the models with scikit-learn 1.9.1 (`check/report-rerun.md`). Excluding AdaBoost, 78 of 80 accuracies and 71 of 72 tuning accuracies match the archived output; AdaBoost differs by 0.1 to 3.6 points because its original algorithm was removed.
