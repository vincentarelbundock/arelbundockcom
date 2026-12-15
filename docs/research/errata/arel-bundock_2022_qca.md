# Errata: Arel-Bundock (2022), "The Double Bind of Qualitative Comparative Analysis"

## Verdict

**26 of 27 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** Measurement errors lead QCA to false causal claims unless samples are small, and small samples lack the diversity QCA needs to recover the full model: a double bind. Hence prudence unless data are error free, and a preference for algorithms more robust to measurement error.

**Verdict.** None of the issues below is material to the core arguments of the article. Every number on how measurement errors produce false causal claims matches, and so do the sample sizes QCA needs to recover the full model (p. 14, read with Figure 5's average completeness; I2). One sentence about RMSE overstates the effect of a single error in small samples (N1), but one error still raises RMSE by at least a third in every design.

## Issues that affect the main argument

None. The simulation results that carry the double bind reproduce from the author's archived output and code.

## Other substantive issues

None.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p. 15 | Outside very large, high-diversity samples, one error raises RMSE "by at least 50 percent" (ratio > 1.5) | Smallest ratio 1.36 | Small samples fall short (n = 20 to 37; ratios 1.36 to 1.49). The text's exception covers only large samples. One error still raises RMSE by at least a third in every design. |
| P1 | p. 4 | 199 articles published "between 2016 and 2019" | — | The coding sheet and Figure 1 say 2016-2018. |
| P2 | Footnotes 4-5 | Fewer than 5% incorrect claims at n = 300 needs at most one mistake or equiprobable configurations | 0.21 and 0.36 | Holds only at the 0.75 consistency threshold, which the footnote does not say. Footnote 4 averages the two thresholds for the neighbouring 30% and 60% figures; averaged the same way, the n = 300 figures are 0.21 (one mistake, unequal weights) and 0.36 (three mistakes, equal weights), both above 5%. Averaging strengthens the paper's point that large samples need exceptional data quality. |

## Implementation notes

- **I1. Archived simulation output.** The original Monte Carlo cannot be reproduced draw for draw, so `make` starts from its archived output. `make rerun` runs a new seeded simulation (many hours). The original code has no errors to correct; `make fixed` only prints a message.
- **I2. Definition of "complete" (p. 14).** The text does not say how recovery of the full model is measured. The check uses Figure 5's average completeness, with "complete" meaning an average of at least 0.99, the threshold the paper uses for full diversity on p. 10. "Over 70" holds (0.99 is first reached at n = 90; 0.97 at n = 67) and so does "over 300" with log-normal weights (0.966 at n = 300). For reference, `data-clean/complete_share.csv` gives the share of data sets whose best solution is fully complete.
- **I3. Weak checks.** Two p. 15 sentences name no design, so they are checked only as "the largest ratio exceeds 2 (3)". The three footnote 5 checks use the 0.75 threshold only; averaged over both thresholds, two of them fail (P2).
- **I4. Text numbers.** The original code does not compute them; `code/02_simulations.R` does. The footnote 5 numbers use the 0.75 threshold; the other text numbers follow the design each sentence names, or average over the two thresholds as footnote 4 does.
- **I5. Figure 1 bins.** The script sets ggplot2 3.2.0's bins so the figure matches.
- **I6. Article sample.** The 42 articles from 2015, which the paper does not use, are not shipped.
- **I7. Original archive.** Its `README.txt` names `montecarlo.R`; the file is `simulation.R`.
