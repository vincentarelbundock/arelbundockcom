# Errata: Sevi, Arel-Bundock and Blais (2018), "Do Women Get Fewer Votes? No."

## Verdict

**69 of 69 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Women candidates get about as many votes as men once party, riding and election are taken into account (a gap of about half a point); the gap was larger in the 1920s and is now indistinguishable from zero. Parties should therefore recruit more women candidates, because voters do not penalise them.

**Verdict.** None of the issues below is material to the core arguments of the article. The regression models reproduce exactly, and every number in the text and tables matches. The three code errors affect only the figures (E1-E3). Two time-trend statements are worded more strongly than the estimates support (P4, P5).

## Issues that affect the main argument

None. The models behind the main finding reproduce exactly.

## Other substantive issues

### P4. "Now statistically indistinguishable from zero"

This holds only for the last election in the data: the Equation 5 marginal effect has p = 0.053 at 2015 and p = 0.008 at 2011 (-0.49 points).

### P5. "About 2.5 points in the 1920s"

The estimated gap is at most 2.40 points (in 1921; 2.32 at 1925). The model sample has only 6 observations of women candidates in the 1920s, so this value is an extrapolation of a linear trend fitted mostly to later decades.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| E1 | Figure 2 | Average number of candidates per riding, averaged over candidates | Averaged over ridings: 5.58 → 5.30 (2015), 4.00 → 3.86 (1962) | Ridings with many candidates count more. The trend is unchanged. |
| E2 | Figures 1-3 | Recent elections missing | — | Axis limits remove data before plotting and smoothing: Figures 1 and 2 omit 2015, although the text quotes 2015 shares; the Figure 3 smoother omits 2011 and 2015 (3,355 observations). Only the figures change. |
| E3 | Figure 4 | 95% intervals with a Bonferroni correction for 10 provinces | 99% intervals (z = 2.58 instead of 2.81) | The intervals that excluded zero (ON, NL) still exclude zero. |
| P1 | Table 2 | "All federal elections, 1993–2015" | — | The table also includes 72 by-election candidacies from 2016–2017. Restricting it to 1993–2015 changes none of the 16 printed values. |
| P2 | p. 6 | Controls for "whether a party is the district-level incumbent" | — | The code sets the variable to 1 when any of the party's candidates is the incumbent MP in the riding. Of the 6,624 party-riding rows where the party won the riding at the previous election, 1,227 are coded 0. |
| P3 | — | Lagged vote share "in the last election" | — | The code uses the party's previous contest in the riding, however long ago: the lag is more than 6 years old for 1,501 of the 23,903 observations in Table 1, columns 4-5 (6.3%), and more than 10 years old for 843. |
| P6 | Figure 5 | Logit re-estimates "our core time-varying specification" | — | The logit drops the lagged vote share and adds the incumbency control. |
| P7 | — | Treatment of independent candidates not stated | — | All candidates labelled "Independent", "No affiliation to a recognised party" or "Unknown" are treated as one party (1,475 of 33,981 panel rows). Several independents in the same riding become one row with a fractional Woman value (33 of the 38 fractional rows), and they share one party-riding fixed effect. |

## Implementation notes

- **`make fixed`** corrects E1, E2 and E3 (outputs in `output-fixed/`, report in `check/report-fixed.md`); all 69 numbers still match. By default the package reproduces the published results, errors included.
- **I1. Stata ported to R.** The estimates match the authors' archived Stata output (`check/stata/`) to within 3e-7.
- **I2. Table 1, column 3, R2.** The published R2 (0.11) is the "overall" R2 (0.113), not the within R2 (0.065). Both are in `output/numbers/02_models.csv`.
- **I3. Lagged variables.** As in the published models, a lagged result can come from a by-election. Using general elections only gives Woman coefficients of -0.49 and -0.46 instead of -0.48 and -0.45 (Table 1, columns 4-5; `output/tables/sensitivity_lags_general_elections_only.csv`).
- **I4. Cleaning rules kept from the original code.** A riding-election is dropped as an acclamation when any candidate has `acclamation = 1` or when `acclamation` is missing for one candidate. When a party ran several candidates in a riding, `elected` is missing unless all or none were elected.
- **I5. Data behind the figures.** The figures' original data file is not archived; the package uses the panel behind the published models.
- **I6. In-text numbers.** "In the 1920s" (about 2.5 points) is the marginal effect at 1925 (2.32); "about" is checked within 10%. "Indistinguishable from zero" is p > 0.05 at 2015 (p = 0.053). "About 30% / 25%" are the 2015 shares of women among candidacies and elected members (29.9%, 26.1%).
- **I7. Cosmetic differences.** Table layout and fonts differ from the original.
- **I8. Gender coding of candidate IDs.** In the candidate file, 34 candidate IDs carry both genders. In 19 the same person (same name) is coded M in some elections and F in others; in the other 15 the ID is mostly shared by two different people. The models use the gender on each row, so at most 19 rows may carry the wrong gender. The count of "more than 21,000 unique candidates" (21,308 IDs) holds.
