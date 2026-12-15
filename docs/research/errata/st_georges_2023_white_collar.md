# Errata: St-Georges, Arel-Bundock, Blais and Mendoza Aviña (2023), "Jobs and Punishment"

## Verdict

**89 of 89 checked numbers match** (rounded to the published precision; full comparison in `check/report.md`). Of these, 38 are printed in the published article; the other 51 (Tables A, B and C) come from the online appendix of the accepted manuscript.

**Core arguments.** In the experiment, respondents are much more supportive of a deal when the managers involved face criminal charges; the number of jobs at risk has only a small effect, and whether the crime happened abroad has none.

**Verdict.** None of the issues below is material to the core arguments of the article. The experiment's estimates reproduce and no issue touches them. The age groups behind two descriptive rows of Table 1 differ from the printed ones (E1); support still declines with age. The introduction states the jobs result more strongly than the results section does (P3).

## Issues that affect the main argument

None. The experimental estimates reproduce from the authors' data and code.

## Other substantive issues

### P3. Jobs at risk: "does not appear to be affected"

The introduction (p. 2) says support "does not appear to be affected" by the number of jobs at risk. The abstract and the results (p. 7) report a small effect, and the results give it as 0.25 points, statistically significant (p = 0.032).

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| E1 | Table 1, age groups | 35-54: 6.27 (2.64); 55+: 5.67 (2.58) | With the groups as printed: 6.42 (2.62); 5.81 (2.62) | The code puts respondents aged 55 to 64 in "35-54" and only those aged 65 or more in "55+". Nothing else changes; support still declines with age. |
| E2 | Table A, age labels | 18-27, 28-37, 38-47, 58-100 | 18-34, 35-49, 50-64, 65+ | The shares are unchanged. |
| P1 | Text | 2,000 respondents | 2,001 | 2,000 have Qualtrics status Finished; one stopped at 99% progress after answering the last item, which probably explains the difference. |
| P2 | Text; Figure 1 caption | SD of the outcome "about 2.5" (text), 2.6 (caption) | 2.60 | The text and the caption disagree. |
| P4 | Table 1; p. 7 | "Ten-point scale" | 11 points | The outcome runs from 0 to 10. |

## Implementation notes

- **`make fixed`** corrects E1 and E2 (outputs in `output-fixed/`, report in `check/report-fixed.md`). With the corrections, 85 of 89 numbers match: the four Table 1 cells of E1 differ, by design. By default the package reproduces the published results, errors included.
- **I1. Footnote 11.** The original code has no test for the footnote's p < 0.001 claims. Bivariate OLS with HC3 standard errors gives p = 0.0001 (gender) and p < 0.0001 (age), both below 0.001.
- **I2. Robust standard errors.** They are HC3, as stated under Table B. Its F statistic (18.844) is the HC3 Wald test of the three treatments; the classical F is 19.37.
- **I3. Table C.** The ordered logit's "RMSE" (6.64) is not meaningful.
- **I4. Table A.** The 6 respondents of "Other" gender are left out, as published.
- **I5. Data.** The survey file is a de-identified extract (state replaced by Census region). It shares its random respondent IDs with Survey 1 of Arel-Bundock & Pelc, "Buy-in for Buyouts", so the two packages can be linked. The CPS file is an IPUMS-CPS extract.
- **I6. Cosmetic differences.** Table layout and Figure 1 fonts differ from the original.
- **I7. Appendix values.** The published article does not print Tables A, B and C; they are in its online supplement. The 51 checked values of these tables are taken from the online appendix of the accepted manuscript, not from the journal's supplement.
