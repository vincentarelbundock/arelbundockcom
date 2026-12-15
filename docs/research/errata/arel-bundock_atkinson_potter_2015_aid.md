# Errata: Arel-Bundock, Atkinson and Potter (2015), "The Limits of Foreign Aid Diplomacy"

## Verdict

**1,193 of 1,214 published numbers match** (rounded to the published precision; full comparison in `check/report.md`).

**Core arguments.** The institutional design of US aid agencies shapes where aid goes. In a panel of 15 US agencies, 1999-2010, with each determinant of aid interacted with an index of agency independence (Table 3): (1) agencies that depend on the president give more aid to US allies, and independence weakens this link; (2) the same holds for US trading partners; (3) independent agencies respond more to recipient need (infant mortality).

**Verdict.** Two issues affect core arguments. The trade result (claim 2) holds throughout. The need result (claim 3) is no longer statistically significant once the Peace Corps gets its own independence score (E2: 0.248, p = 0.004 → 0.146, p = 0.16). Both the alliance and the need results (claims 1 and 3) disappear when the Inter-American Foundation, an agency listed in Table A1 but left out of the analysis, is included (P8: alliance -0.574 → -0.078, p = 0.66; need 0.248 → 0.028, p = 0.71).

| Claim | Result |
|---|---|
| 1. Independence weakens the link between aid and alliances. | **Depends on the agency set.** Holds and gets stronger with the Peace Corps score (-0.574 → -0.857, E2); not significant with the Inter-American Foundation included (-0.078, p = 0.66; P8), or without ADF or DOD. |
| 2. Independence weakens the link between aid and trade. | **Holds** in every variant: E2 (-0.247), P8 (-0.174), dropping any one agency, and without pre-reporting zeros (E3); always significant at 1%. |
| 3. Independent agencies respond more to need. | **No longer statistically significant.** 0.146 (p = 0.16) with the Peace Corps score (E2); 0.028 (p = 0.71) with the Inter-American Foundation (P8). The estimate stays positive in most variants but is not distinguishable from zero. |

## Issues that affect the main argument

### E2. The Peace Corps gets the score of the US Institute of Peace

The AidData code `PEACE` is matched to the US Institute of Peace (independence 1.00, the top of the scale). In AidData, `PEACE` is the Peace Corps (independence 0.569 in the regression index). Its recipient profile is the Peace Corps's: $123-208 million a year to 63-72 countries, every year to Peace Corps posts such as Tonga, Samoa, Vanuatu, Paraguay and Togo, and nothing to Iraq, Afghanistan, Pakistan or Sudan.
**Effect:** Table 3, Infant Mortality x Independence 0.248 (p = 0.004) → 0.146 (p = 0.16); Alliance x Independence -0.574 → -0.857; Trade x Independence -0.241 → -0.247. Rescaling the index over the corrected set of agencies: 0.119 (p = 0.16), -0.697, -0.201. Dropping `PEACE`: 0.034 (p = 0.75), -1.059, -0.224.
**Does the claim survive?** The need result (claim 3) is no longer statistically significant; the data do not show the opposite either. The alliance and trade results hold and are significant at 1% in every E2 variant.
**Corrected by `make fixed`:** no.

### P8. Including the Inter-American Foundation removes the alliance and need results

The Inter-American Foundation (code `IADF`) gives aid in AidData in 2005-2010 and appears in Table A1 (0.80), but is not among the 15 agencies analysed, and the article does not say why. It is highly independent (0.877 in the rebuilt index, second after `PEACE`), and all 100 of its aid-giving country-years go to US allies. Adding it as a 16th agency, built like the others, leaves the other agencies' independence scores unchanged; the change comes from its rows alone.
**Effect:** Table 3, Alliance x Independence -0.574 → -0.078 (p = 0.66); Infant Mortality x Independence 0.248 → 0.028 (p = 0.71); Trade x Independence -0.241 → -0.174 (p < 0.001). Dropping its pre-2005 rows, zeros from years before it appears in the aid data (E3), does not restore the results (-0.023, p = 0.90; 0.100, p = 0.21). With E2 also corrected: -0.100, -0.112 and -0.134 (trade still significant). Dropping one of the original 15 agencies at a time gives the same picture: the trade interaction is significant in every case, the alliance interaction is not significant without ADF (p = 0.11) or DOD (p = 0.16), and the need interaction is not significant without `PEACE` (p = 0.75) or AID (p = 0.12).
**Does the claim survive?** The trade result holds. The alliance and need results each rest on one or two agencies. The Inter-American Foundation works only in Latin America, and every recipient is a US ally, so it cannot vary on alliance; this may be why it was left out. The article does not give that reason, and it does not apply to the need result.

## Other substantive issues

### E3. Zeros for agency-years before an agency appears in the aid data

The analysis file has a row for every agency, recipient and year, with zero aid when the agency reports nothing. Most agencies first appear in AidData in 1999 (DOD, EXIM, PEACE, STATE, TDA) or 2005 (ADF, ENERGY, HHS, LABOR, MCC); the Office of Science and Technology (DST) reports grants only in 1981, so its 2,132 rows are all zero. These zeros, 6,560 of the 28,700 rows in 1999-2010 (23%), are plausibly reporting artefacts rather than decisions not to give aid.
**Effect:** dropping them, Table 3's Infant Mortality x Independence goes 0.248 (p = 0.004) → 0.199 (p = 0.047); also dropping each agency's first year (whose lagged aid is an artefact zero): 0.129 (p = 0.20); with E2 as well: 0.060 (p = 0.64). The alliance and trade interactions stay significant at 1% (-0.746 and -0.301 after the first step). **Corrected by `make fixed`:** no.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | Table 4, M1, Alliance x Independence | -0.575 | -0.5755 (prints as -0.576) | Newer version of `robust::lmRob`; all other lmRob results match. |
| N2 | Table 5, ODA of 15 donors in 2012 (15 numbers) | 30.69 (US), 13.89 (UK), ... | not computed | The OECD figures are not in the archive. |
| N3 | Table 5, agency counts: Japan, Sweden, Switzerland | 12, 6, 9 | 15, 7, 11 | Counted from AidData 2.1 with a rule that reproduces the other 12 donors. The published counts are consistent with spelling variants (e.g. "SIDA" and "Sida") merged by hand for these three donors. |
| N4 | p. 8, beta_tra + beta_ind x tra | 0.023 | 0.0239 | The text subtracts rounded coefficients. |
| N5 | p. 8, SD of log trade | 2.47 | 2.42 | Computed in the Table 3, model 2 sample; the derived "about 65%" matches (64%). |
| E1 | Independence index: regressions vs Table A1 | — | — | Table 2 says the index logs PA, PAS and Schedule C positions. Table A1 and Figure 1 log PA and Schedule C only; the regressions (Tables 3, 4, S1-S9, S12, S13, S15, Figure 2) log PAS and Schedule C only, close to the Table 2 version. Tables S10 and S11 use other measures; Table S14 rescales the index. Versions differ for some agencies (DOD 0.06 in the regressions, 0.21 in Table A1). With the Table A1 index, Table 3 interactions grow (-0.678, -0.299, 0.277, all significant at 1%; Table 4, OLS 1: -1.669 → -1.934); with all three inputs logged, Table 3 barely moves (-0.580, -0.244, 0.229). |
| E4 | Alliance models, sample | — | — | The alliance data have no row for 26 recipients (e.g. Fiji, Laos, Singapore, Slovenia), so the alliance models drop 15.9% of country-years. Coding them 0: Alliance x Independence -0.574 → -0.594 (N 20,037 → 22,666). Slovenia joined NATO in 2004, so a plain 0 would be wrong there. |
| P1 | Table S8 | — | — | Divided government is collinear with the year effects, so its coefficient (-0.998) is meaningless; the other coefficients equal Table 3's. The divided-government file also codes 2000 as unified, although President Clinton faced a Republican Congress; no effect because of the collinearity. |
| P2 | Table S14, caption | "agency-specific time trends", "robust standard errors" | neither | The code uses neither. |
| P3 | Table 1 / Table S10 | `executive` | 1 = independent | Only the name is misleading. |
| P4 | Tables S5, S12, captions | — | — | The Table S5 caption lists Israel twice; the Table S12 caption is garbled. |
| P5 | Table S12, measures of need | "proportion of the population living on less than $5 per day" | poverty gap at $5 a day | World Bank SI.POV.GAP5. The HIV measure is the number of people living with HIV divided by population. |
| P6 | Sample periods | 1999-2010 for all models | — | Trade data end in 2009 (trade models 1999-2009); conflict data end in 2004 (Table S9 1999-2004); the Table 4 means cover 1998-2009. |
| P7 | Figure 1 | — | — | The y-axis labels are reversed: independent agencies sit at "Executive branch: Yes". The caption says four aid agencies are named; five are (State, DOD, DOL, USAID, MCC). |
| P9 | p. 8, percent statements | "nearly 60%", "about 65%", "about 25%" | 82%, 92%; 0.230 → 0.478 | The first two read semi-log coefficients as percentages (100 x b). "About 25%" is the interaction coefficient (0.248); the marginal effect of infant mortality more than doubles. The package scores these numbers as 100 x b. |

Not checked: the Table 1 note's shares of US ODA in 2010 (USAID 66%, MCC five percent) come from outside sources; AidData gives 64% and 5%.

## Implementation notes

- **`make fixed`** corrects E1 (the Table A1 index is used everywhere); not E2, E3 or E4, whose effects come from separate recomputations, nor P8.
- **I1. Analysis file.** The package rebuilds the authors' analysis file from the source files in R; it matches their archived file (30,996 rows).
- **I2. Standard errors.** OLS tables use HC0 robust standard errors, as the original code did.
- **I3. Country codes.** Territories without a COW code, and Serbia, drop out, as in the original.
- **I4. PCA sign.** The sign of the first component is set so that "Fixed terms" loads positively.
- **I5. Fixed effects.** "Agency and year fixed effects, as well as agency-specific time trends" are a full set of agency-by-year dummies, as in the original.
- **I6. Table S14 (bootstrap).** The original bootstrap set no seed, so `make` reports the archived output. The seeded `make rerun` is within 0.05 of it on slopes and interactions.
- **I7. Layout.** Figure 1's jitter is seeded here. Tables use plain LaTeX; the numbers are the same.
