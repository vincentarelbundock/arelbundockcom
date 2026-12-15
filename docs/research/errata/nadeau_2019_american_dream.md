# Errata: Nadeau, Arel-Bundock & Daoust (2019), "Satisfaction with Democracy and the American Dream"

## Verdict

**565 of 565 checked numbers match** (rounded to the published precision; full comparison in `check/report.md`). 466 come from the authors' LaTeX source of the online appendix (dated August 2018), 96 from the authors' Stata output behind Figure 1, which prints no numbers, and 3 from the article text.

**Core arguments.** Hope for a better economic future raises satisfaction with democracy more among the poor and in less affluent countries (Figure 1), so support for democracy may rest on a coalition between the wealthy and those who expect to become wealthy.

**Verdict.** None of the issues below is material to the core arguments of the article. Figure 1 matches exactly, and the robustness checks still support it after correction. The code errors are in appendix robustness models: a control uses the wrong survey question (E1), and the "drop a region" models leave out countries that belong to the region (E2, E3). The one weaker case is the corrected "No Asian" model, whose interaction coefficients are no longer significant (E3).

## Issues that affect the main argument

None. Figure 1 reproduces exactly from the authors' data and code.

## Other substantive issues

### E3. The region lists of appendix Table 4 are incomplete

The "No Asian" list omits the Philippines (2016), and the "No East Europe" list omits Romania and Slovakia, although all three are in the sample.
**Effect:** dropping Japan (E2) and the Philippines from the "No Asian" model gives MWB × Prospects -1.46 (0.87) and MWB × GDP × Prospects 1.03 (1.00), both not significant (published: -2.12 and 1.86). The effect of material well-being on the Prospects coefficient stays negative and significant at 29 of the 30 GDP values in that sample, so the robustness check still supports the claim. Dropping the Czech Republic, Romania and Slovakia from the "No East Europe" model gives MWB × GDP × Prospects 1.63 (0.88) (published: 1.61). **Corrected by `make fixed`:** yes.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| E1 | Appendix Table 3 ("More controls"), "Political efficacy 2" | MWB × Prospects -2.56; MWB × GDP × Prospects 2.40 | -2.52; 2.34 | The code keeps respondents who answered Q07 but uses Q08, the first efficacy measure, so the model and the descriptives use Q08 twice. Q08's missing-data codes (7-9) are kept for 500 respondents, and the rescaling puts the valid answers between 0 and 0.5 and these codes between 0.75 and 1. The efficacy 2 coefficient goes from 1.19 (0.27) to 0.38 (0.10), but the two are not comparable. Descriptives: mean 0.36 → 0.71, SD 0.16 → 0.32. No conclusion changes. |
| E2 | Appendix Table 4, "No Asian", "No East Europe", "No West Europe" | MWB × GDP × Prospects 1.86; 1.61; 2.33 | 1.73 (0.84); 1.60 (0.87); 2.40 (0.86) | A stray quote in their names keeps Japan, the Czech Republic and France in these models; N falls by 1,241, 637 and 1,458 when they are dropped. Same significance levels; see E3 for the "No Asian" model. |
| E4 | All models, education | Code 96 ("none") missing | Lowest level | 989 respondents (455 in the baseline model). Baseline N 29,026 → 29,481; MWB × Prospects -2.19 (0.77) → -2.28 (0.74); MWB × GDP × Prospects 1.91 (0.89) → 2.00 (0.85). No conclusion changes. |
| P1 | Text | Elections held between 2011 and 2015 | — | The sample includes the Philippines 2016 and Slovakia 2016. |
| P2 | Text | Random intercepts per country-election | One per country | As in the code. |
| P3 | Appendix Table 2 | Constant of the OLS + FE model labelled "Cut1" | — | Label. |
| P4 | Marginal effects | GDP values 0.547 and 0.864 (Brazil 2014, Canada 2011) | 75th percentile 0.869 in the estimation sample | The printed values are the exact 25th and 75th percentiles over all respondents in the CSES file. |
| P5 | Appendix Table 4 | Ireland | In two exclusion lists | Anglo-Saxon and West European. |
| P6 | Text; appendix Table 2 ("OLS + FE") | Election fixed effects | Country dummies (35 for 37 elections) | As in the code. |
| P7 | Appendix | Winner = vote for the party with the most votes in the last lower-house election | All governing parties (up to six in Brazil 2014) | The code follows the main text ("a party of government"). |

## Implementation notes

- **`make fixed`** corrects E1, E2, E3 and E4. With all four corrected, 223 of 565 numbers match: E4 changes the estimation sample of every model, so Figure 1 and appendix Table 2 move too. The effects listed above are for each correction alone; combined values differ (e.g. the fixed "No Asian" model gives MWB × Prospects -1.52 (0.85), N = 24,039).
- **I1. Stata to R.** `code/_meologit.R` translates Stata's mixed-effects ordered logit and `margins` to R; it matches the authors' archived Stata output.
- **I2. GDP per capita.** The package ships the 38 GDP values from the authors' archived analysis file, because current World Bank figures are revised. The source of the Taiwan 2012 value is not documented in the authors' archive.
- **I3. "34 countries" (pp. 1080-1081).** The sample has 35 polities; the package counts 34 by leaving out Hong Kong, the one most likely not counted.
- **I4. 53% optimists (footnote 4).** Computed on the baseline estimation sample (53.1%); all valid answers give 51.1%. The tau_b = .10 in the same footnote uses all valid answers (0.102).
- **I5. Figure 1.** Its 48 marginal effects and 48 SEs are checked against the authors' archived Stata output.
- **I6. Presentation.** Table layout and the Figure 1 font differ cosmetically; country names are current (e.g. "Czechia").
