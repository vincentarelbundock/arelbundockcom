# Errata: Fraccaroli, Arel-Bundock & Blyth (2025), "What do central bankers talk about when they talk about inflation?"

## Verdict

**9 of 15 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). 9 of the 15 are verbal claims about Figures 2 and 3, which print no numbers.

**Core arguments.** Labour market and supply side narratives dominate fiscal and profits narratives at all three central banks, and all four narratives rise after 2021. The banks differ: the ECB and the BoE discuss fiscal stimulus and corporate profits more than the Fed, and the Fed and the BoE discuss the labour market more than the ECB.

**Verdict.** None of the issues below is material to the core arguments of the article. All of these comparisons reproduce, and the ECB still has the lowest labour market share since 2021 (6.5%, against 9.1% for the BoE and 10.5% for the Fed). The most notable issue: the claim that the ECB stressed profit-driven inflation the most depends on two Bank of England months that the code drops without mention in the article (N6, I2); with all data, the BoE discusses corporate profits more than the ECB since 2021. The Fed also did not speak more often about profits in early 2021 (N5).

## Issues that affect the main argument

None. The narrative comparisons above reproduce from the authors' stored tags and code.

## Other substantive issues

### N6. The ECB does not stress profit-driven inflation the most (with I2)

pp. 11-12 say the profits narrative "was most prominently deployed by the ECB and, to a lesser extent, by the Bank of England", and the second point of the Conclusions that the ECB "focused the least on the labour market narrative stressing profit-driven inflation the most". Since 2021, 1.16% of the BoE's inflation sentences are tagged Corporate Profits (42 of 3,609), against 0.88% for the ECB (38 of 4,311) and 0.24% for the Fed (6 of 2,535). The original code drops BoE Corporate Profits for March 2023 and August 2018 from Figure 3 as outliers (I2). 12 of the 13 profits sentences of March 2023 come from one speech (Dhingra, 8 March 2023), which the article cites. Without that month, the BoE share falls to 0.84%, just below the ECB's 0.88%. Even in the published Figure 3, the BoE curve is above the ECB's from mid-2022 to January 2023; keeping March 2023 raises it further (October 2022: 1.33% → 1.97%, ECB 0.84%).
**Does the claim survive?** No: it fails on all data and is a near tie after the undisclosed drop. The Conclusions' link between the ECB's narratives and its late, short tightening therefore rests on its low labour market focus; the "profits the most" half of that contrast with the BoE is not supported. The profits shares rest on few sentences (42, 38 and 6 since 2021), so a single speech can reverse a ranking, as the article itself warns for small counts. The package uses the authors' stored gpt-4o tags, which cannot be regenerated exactly (I1); the checks take the tags as given and do not test the tagging itself.

### N5. The Fed did not speak about profits first

p. 8 says the Fed "was nonetheless the central bank that initially spoke more often about this source of inflation [profits] at the beginning of 2021". The Fed has no Corporate Profits sentence in January-June 2021 (above neither bank: 0 of 2). The centred moving average pulls two later Fed sentences (July and September 2021) forward. Losing this removes only a nuance.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p6, Figure 1 | UK CPI peak 10.90% (October 2022) | 9.6% (October 2022) | Unknown: the authors archived no CPI data or code. The OECD UK series used here puts the UK peak below the euro area's (10.6%), not above; a different UK price index may explain the gap. |
| N2 | p6, Figure 1 | US CPI peak 8.99% (June 2022) | 9.06% (June 2022) | Unknown series; here BLS CPI-U, all items, not seasonally adjusted. |
| N3 | p7 | "the ECB consistently having the highest number [of speeches]" | Figure 2 counts: ECB highest in 17 of 18 years, 2006-2023 (0.944) | Figure 2 counts only speeches whose text is in the corpus. In 2023 this gives Fed 95, ECB 76, BoE 73, because 28 of the 104 listed ECB speeches have no text (I7). Counting all listed speeches, the ECB is highest every year (2023: ECB 104, Fed 95, BoE 74): the claim holds, the figure does not show it. |
| N4 | p7 | "...followed by the BoE and the Fed" | BoE above Fed in 12 of 18 years, 2006-2023 (0.667) | The Fed gave more speeches in 2006-2010 and 2023. The Fed corpus ends in December 2023, so 2024 is not compared. |
| E1 | Figure 3, "12-month" moving average | — | — | Months without an inflation sentence have no row, so 12 rows can span more than 12 calendar months (17 such months for the BoE, 25 for the Fed, 5 for the ECB). Curves move by up to 5 percentage points at some dates; the patterns discussed in the article do not change. |
| P1 | Data description | ECB speeches dataset "updated as of June 1, 2024" | April 2024 release | A typo: the dataset used is dated 2024-04-26, last speech 2024-03-27. |
| P2 | Figure 1 | UK and US peaks | — | See N1 and N2. |
| P3 | p11 | "(Figure 2)" | — | The narrative shares on profits-driven inflation are in Figure 3. |
| P4 | p9 | Fiscal stimulus "significantly less present in the speeches of the Fed compared to the BoE and ECB" | Since 2021: BoE 1.19% (43 of 3,609), Fed 1.03% (26 of 2,535), ECB 3.43% | The BoE and Fed shares are close. The check counts only the direction, so it passes. |

The other verbal claims hold (definitions in `code/04_figure3_narratives.R`).

## Implementation notes

- **`make fixed`** corrects E1 (by default the package reproduces the published results, errors included).
- **I1. Archived tags.** The gpt-4o tags cannot be regenerated exactly (the model alias has changed; no seed). `make` uses the authors' cached answers; `make rerun` re-tags with the API (not run for this package).
- **I2. Outlier months dropped.** The original code drops BoE Corporate Profits for August 2018 (22.4%, 67 sentences, one speech) and March 2023 (7.7%, 13 of 169 sentences) from Figure 3. The article does not mention it. Both builds keep the drop in Figure 3; the verbal checks use all sentences. The ranking of the ECB above the BoE on profits depends on this drop (N6).
- **I3. Figure 1 data.** Public CPI series (OECD for the UK and euro area, BLS for the US), stored in `data-raw/`.
- **I4. Figure 3 x axis** runs to 2025, as in the original code.
- **I5. Sentences.** The package starts from the authors' stored sentences (spaCy 3.7.4); scraping and the original HTML/PDF files are not included.
- **I6. Non-English ECB speeches.** The ECB corpus includes 95 speeches not in English (59 German, 18 Spanish, 13 French, 5 Italian; 6.8% of ECB sentences), all from 2018 or earlier. 456 of their sentences contain "inflation" (also inside words such as "Inflationserwartungen") and were tagged; none is tagged Corporate Profits. Non-ASCII characters are missing from the stored text. Both builds keep these speeches. Dropping them changes nothing from 2018 on, including the shares since 2021 (ECB Corporate Profits 0.88%) and the comparison in N6. Before 2018 it removes the 456 tagged sentences, none of them tagged Corporate Profits.
- **I7. Speeches without text.** From 2006 on, the speech lists hold 1,118 BoE, 2,132 ECB and 1,055 Fed speeches; 7, 93 and 2 of them have no text in the corpus and are not in Figures 2 and 3. For the ECB this is 17% of the speeches of 2021 and 2022 and 27% of 2023 (28 of 104).
