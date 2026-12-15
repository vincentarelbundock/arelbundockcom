# Errata: Sevi et al. (2020), "Logarithmic vs. Linear Visualizations of COVID-19 Cases"

## Verdict

**150 of 151 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Showing a linear graph, a logarithmic graph or no graph of COVID-19 cases makes no difference to support for confinement or to pessimism about returning to work.

**Verdict.** None of the issues below is material to the core arguments of the article. The comparison of the three groups reproduces from the authors' data, as do the descriptive numbers in the text (54% fully support confinement; 10% expect most people back at work in April or May). The one mismatch is the last data label of the Figure 1 stimulus, because Johns Hopkins revised its Canadian counts after April 2020 (N1). One coding issue cannot be checked: "Don't know" on education may be counted as high education (E2); it concerns the education categories, not the comparison of the three groups.

## Issues that affect the main argument

None. The treatment comparisons reproduce from the authors' data.

## Other substantive issues

None.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Figure 1, cumulative cases in Canada on 2 April 2020 | 11,271 | 13,729 | JHU CSSE revised its Canadian counts after April 2020; the earlier file cannot be recovered. The figure's shape is the same. |
| E1 | Caption of appendix Figures B1 and B2 | "April 3-7 2020. N = 2500." | N = 2,499 | The caption's dates are right (P4). No number changes. |
| E2 | Cleaning code | Education `Q79 > 8` coded "High" | — | This includes code 12, "Don't know"; a missing answer would fall in "Middle". Cannot be checked without the raw survey export. |
| P1 | Text and abstract | "2,500 respondents" | 2,499 | The data and appendix tables have 2,499. 2,500 is the quota target. |
| P2 | Footnote 4 | Tenth answer to the duration question "Sometime in 2021" | — | The questionnaire says "In 2021". |
| P3 | Captions of appendix Tables C1 and C2 | Regressors: experimental condition, age group, region and gender | — | The models also include education. |
| P4 | Text | Respondents interviewed between 3 and 5 April 2020 | 3-7 April | The survey ran from 3 to 7 April, as the appendix caption and the archived stimulus graphs show. |

## Implementation notes

- **`make fixed`** corrects E1 (N = 2,499 in the caption); not E2 (no raw export). By default the package reproduces the published results, errors included.
- **I1. Starting point.** The package starts from the authors' cleaned file; the raw export survives only encrypted, so the recodes in `code/01_clean.R` cannot be re-run.
- **I2. Treatment coding.** 0 = no graph, 1 = linear, 2 = logarithmic; the published appendix tables match these labels.
- **I3. Missing values.** The cleaning code would assign a missing age to "30-64" and a missing education to "Middle"; the cleaned file has no missing values.
- **I4. JHU series.** Figure 1 uses a copy of the JHU CSSE file downloaded on 2026-12-05; `make` never downloads.
- **I5. Page 5 numbers** (53.5% → published "54%", 10.2% → "10%") are computed in `code/02_experiment.R`; no archived script computes them.
- **I6. Appendix values** are checked against the supplement in the authors' archive (11 April 2020), not the published online appendix.
- **I7. Port.** `code/02_experiment.R` ports the authors' tidyverse code to data.table. Figures 2 and 3 were compared visually.
- **I8. Figure 1 axes.** The axis breaks (0-10,000 by 2,500; 10 to 10,000 on the log scale) follow the published figure and the 3 April stimulus. The archived `stimuli.R` is set for a later day and uses other breaks (0-16,000 by 2,000; 16 to 16,000).
