# Errata: Nadeau, Daoust and Arel-Bundock (2020), "The Market, the State and Satisfaction with Democracy"

## Verdict

**12 of 16 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** People who think the economy is doing well are more satisfied with democracy, people who want more redistribution are less satisfied, and both links are stronger for low-income citizens: poorer citizens judge democracy by the market's "invisible hand" and the state's "helping hand".

**Verdict.** None of the issues below is material to the core arguments of the article. All three hypotheses hold, with the same signs and significance, both in the 16 established democracies the paper describes and in all elections. The main issue is which sample the text describes: the authors' script never drops the countries outside the 16 democracies, so the p. 5 marginal effects use all elections (I5). In the 16 democracies, the moderating effect of income is about 25% stronger than reported (Income x Redistribution 0.056 → 0.070, Income x Economy -0.047 → -0.060). One robustness claim does not hold as coded (note 8, P3), and two side claims do not reproduce (P2, P4). No number printed in the article changes; the code errors (E1-E4) affect only appendix figures, one control's sign and the Winner control.

## Issues that affect the main argument

None. The three hypotheses reproduce from the authors' data and code in both samples.

## Other substantive issues

### P3. Note 8: the results without fixed effects hold only on the 16 democracies

Note 8 says that removing fixed effects leaves the key results intact. As coded, the Table A2 models run on all elections, where the Income x Redistribution interaction is 0.001 (SE 0.029) in the OLS model without fixed effects (Model 2) and -0.032 (0.223) in the ordered logit without fixed effects (Model 5), against 0.056 with fixed effects. On the 16 democracies, the same models give 0.062 (0.017) and 0.499 (0.154). The claim holds in the paper's target sample but not in the sample the code uses for Table A2. Whether the published Table A2 and Figure A2 used all elections cannot be checked, because the published appendix is not available (I1, I7).

### P2. Note 12: older citizens are not more satisfied in the fixed-effects models

Note 12 says that "older ... citizens are more satisfied with democracy". Age is negative and not significant in every model with election or country fixed effects (main model -0.017, SE 0.017; 16 democracies -0.004, SE 0.022). It is positive and significant only in the models without fixed effects (Table A2, Models 2 and 5).

### P4. The country-by-country estimations point in the same direction in 13 of 16 countries

On p. 6, the marginal effects from the 16 country-by-country estimations (Figure A1) "point in the same direction". The economy effect is positive for low-income citizens in all 16 countries but shrinks with income in 13 (not in Germany, Israel and Switzerland). The redistribution effect is negative for low-income citizens in 13 (not in Japan, Austria and Israel) and grows less negative with income in 13 (not in Japan, Finland and Austria).

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 4, text | Mean SWD = 0.60 | 0.595 (rounds to 0.59) | No code is archived. The text was most likely written with an earlier CSES release and not updated. |
| N2 | p. 4, text | 37% think the economy got worse | 38.6% | See N1; the earlier release gives 37%. |
| N3 | p. 4, text | 21% think the economy got better | 19.3% | See N1; the earlier release gives 21%. |
| N4 | p. 5, text | Marginal effect of Redistribution, low income = -0.071 | -0.0716 | Rounds to -0.072; the published value looks truncated. |
| E1 | Figures A2-A4, "GDP rank" | Countries ranked by GDP | Ranked by sample size | The code ranks GDP within each country, where it is constant, so the rank orders countries by number of respondents. Countries outside the 16 democracies also take ranks (Kenya 4, the Philippines 15), so the models do not drop the countries the legends name. Switzerland and Canada are never dropped in Figures A2 and A4. In Figure A3, the first model ("15th & 16th") drops three core countries (Australia, Switzerland and Canada; N = 12,272), and "3rd & 4th" drops only Israel. With E1 and E2 corrected, Income x Redistribution in Figures A3-A4 ranges from 0.060 to 0.083 and Income x Economy from -0.067 to -0.055; every interval excludes zero, as with the original ranks. |
| E2 | Figure A4 | Four countries dropped per model (legend) | Two | Each model drops two ranks, repeating Figure A3. See E1; no conclusion changes. |
| E3 | "Partisan" control | — | Coded backwards | Equals 1 for respondents not close to any party. Only the sign of that control changes; tables label it "Partisan (coded 1 = not close to a party)". |
| E4 | Winner control, Germany 2013 | CDU/CSU voters not government voters | Government voters | The joint CDU/CSU code (579 respondents) is not marked as a government party; only the separate CDU and CSU codes, which no respondent uses, are. So only SPD voters count: 30% of German respondents with a recorded vote instead of 69%. In the 16-democracy model (Figure 1), Winner 0.033 → 0.042, Income x Redistribution 0.0700 → 0.0706, Income x Economy -0.0604 → -0.0610. On all elections, Winner 0.056 → 0.061 and the p. 5 effects move by at most 0.0012 (high income: Redistribution -0.0152 → -0.0141, Economy 0.1043 → 0.1032). No conclusion changes. |
| P1 | Note 13 | Random effects vary across countries | Across election studies | As in the code; Canada and New Zealand have two elections each. |

## Implementation notes

- **`make fixed`** corrects E1 (the 16 democracies are ranked by GDP per capita; other countries are never dropped), E2 (ranks 13-16, 9-12, 5-8 and 1-4 are dropped), E3 and E4. Outputs are in `output-fixed/`, the report in `check/report-fixed.md`.
- **I1. Appendix not available.** The published online appendix is not in the authors' archive, and the article prints no regression table. The appendix is rebuilt from the authors' final Stata script but cannot be checked against published values. Table A1 (scope conditions), a hand-made table with no code or data, is not reproduced.
- **I2. Stata ported to R.** The authors' code is ported to R and matches their archived Stata output at three decimals. The mixed model (Table A2, Model 6) can differ across installs in the fifth decimal; every table and the comparison report are identical.
- **I3. Which version is published.** The archive holds two versions of the analysis; the package follows the final one, which reproduces the published Figure 1.
- **I4. Appendix numbering.** Outputs follow the article's numbering, not the code's.
- **I5. Two samples.** Both samples are reproduced as published. All elections (N = 26,914 in 37 election studies): the p. 5 marginal effects (-0.071 against -0.015 for Redistribution, 0.151 against 0.104 for Economy, low against high income), the appendix main model, Table A2 and the appendix descriptives. The extract has 45 election studies, but only 37 enter the models; the other 8 lack one model variable entirely. The 16 democracies (N = 17,443, 18 election studies), to which the abstract, the text and Figure 1 refer: Figure 1, Tables A3-A4, Figures A1, A3, A4 and the Table A5 baseline. Signs and significance are the same in both (Income x Redistribution 0.056 against 0.070; Income x Economy -0.047 against -0.060).
- **I6. GDP per capita.** The package ships the World Bank values archived by the authors instead of downloading them. GDP only ranks countries in Figures A2-A4.
- **I7. Specification of some appendix models.** Figure A2 uses all elections without fixed effects, with classical SEs; its Income x Redistribution interaction is close to zero in every model (-0.011 to 0.005, every 95% interval covers zero). Whether the published Figure A2 looked like this cannot be checked. Tables A3-A4 and Figures A3-A4 use country fixed effects and SEs clustered by country. `make fixed` keeps these choices. Table layout and the Figure 1 font differ cosmetically. The Figure A2 legend uses "11th", "12th" and "13th" (the authors' code printed "11st", "12nd" and "13rd").
