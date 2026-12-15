# Errata: Hearson, Heitmuller and Arel-Bundock (2023), "Tax Treaty Norms Among Lower-Income Countries"

## Verdict

**1,933 of 1,947 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). Pages are PDF pages (printed page + 1).

**Core arguments.** A subset of UN model provisions (article 14, supervisory activities in 5(3)(a), and 5(3)(b)) is already the norm in lower-income countries' treaties; most UN provisions are becoming more common; and partners have few red lines, so many treaties could be renegotiated toward the UN model.

**Verdict.** None of the issues below is material to the core arguments of the article. The core findings reproduce, and with the cut-off the text describes, even more treaties could be renegotiated. Four specific claims weaken or fail: the renegotiation analysis does not use the rules the text describes (E5/P5, P6), the list of provisions curtailed for most investment is incomplete (P7), the red line attributed to 5(7) belongs to 5(5)(b) (P8), and UN 12A wording is in a third, not "around half", of new technical-service-fee articles since 2017; the share is about half from 2019, so the year is probably a typo (N1, P12).

## Issues that affect the main argument

None. The diffusion of UN provisions and the scarcity of partners' red lines reproduce from the authors' data and code.

## Other substantive issues

### E5 and P5. The renegotiation cut-off of 0.67 leaves out partners at exactly two to one
The text (p. 28) defines renegotiation potential as the partner having signed "twice as many treaties with this provision than without it", an index of 2/3. The code uses 0.67, which excludes partners at exactly 2:1 (P5).
**Effect:** the treaty-provision pairs with potential rise from 2,033 to 2,801; 5(3)(b) (239 → 374) overtakes 13(4) (325 → 362) as the provision with the most potential, and 13(5) enters the top seven. Most Annex 1 cells change. With E1-E4 also corrected, as in `make fixed`, the total is 2,777 and 5(3)(b) has 371. **Corrected by `make fixed`:** yes.

**P5.** p. 28: the text defines renegotiation potential as an index of at least 0.67, "meaning that the partner country has signed twice as many treaties with this provision than without it". The code's cut-off of 0.67 excludes partners at exactly 2:1 (index 0.667). This leaves out 768 treaty-provision pairs, most of them for France (197) and Italy (177), which each signed 3 treaties with sample countries since 2010. With 2/3 as the cut-off, the total rises from 2,033 to 2,801. 5(3)(b) (239 → 374) overtakes 13(4) (325 → 362), and 13(5) (48 → 149) replaces 5(6) (100 → 123) in the top seven. The text says the ranking is robust to the threshold. See E5.
**Does the claim survive?** The paper says the ranking of provisions by renegotiation potential is robust to the threshold, but the top two swap places at the threshold the text itself describes. Service PE and 13(4) remain the top two, and the conclusion that the need is strongest for service PE gets stronger. The renegotiation counts move a lot with the cut-off, which the paper calls arbitrary. Also, 423 of the 2,033 pairs rest on a partner with a single treaty signed since 2010, so the index for that partner is 0 or 1.

### P6. The renegotiation index keeps partners that are not of a higher income class

p. 28: the text says the index covers treaties with a partner "of a higher income class". The code also keeps every partner outside the sample, whatever its class. 284 of the 2,033 pairs (14%) have a partner of the same class (250 both upper middle income, 32 both high income) or a lower one (2). With the text's rule, 13(4) has 284 pairs instead of 325, 5(3)(b) 221 instead of 239, and 7(3) 51 instead of 81.

### P7. The list of provisions curtailed for most investment is incomplete

p. 17: the text says the taxing right is curtailed for a majority of inward investment only for 5(4)(a&b), 7(1)(b&c), 8B(2) and 16(2). Figure 3's data show the same for 5(5)(b) (62% of investment), 5(6) (61%), 12A (67%), 25B(5) (82%) and 27 (67%).

### P8. The red lines placed on 5(7) are on 5(5)(b)

p. 26 confuses the dependent agent extension in 5(7) with the stock agent in 5(5)(b). No partner with 10+ agreements has a red line on 5(7). Italy, Germany, France and the UK have one on 5(5)(b). France, like Latvia, also has red lines on 5(4)(a) and 5(4)(b). The UK's red lines are 5(5)(b), 7(1)(b&c), 8B(2) and 16(2), not "5(7), 7(1)(b&c) and 16(2)". This explains part of N4. The remark that such a red line is "surprising" given the 2017 OECD model therefore rests on a mislabelled provision.

### N1 and P12. UN 12A wording since 2017

The text says UN 12A wording has been "rapidly embraced" and is the basis of "around half" of new technical-service-fee articles since 2017. The data give 33% (28 of 86 treaties signed 2017-2022 with a technical service fee article); the share is 40% from 2018 and 51% from 2019 (20 of 39). p. 21 dates the spread of UN 12A wording to treaties signed "since 2017", where it is in a third of new technical-service-fee articles (N1). The "around half" holds for treaties signed from 2019 (20 of 39, 51%), so "2017" is probably a typo for 2019.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N2 | p. 22 | Article 14 in "89 per cent" of treaties in force | 86% | Typo: Table 2 prints 86% (P1). |
| N3 | p. 22 | Article 7(4) wording in "around a third" of treaties in force | 71% | The same paragraph and Table 2 say 71% (P2). |
| N4 | p. 26 (5 checks) | 16 partners with 20+ agreements since 2000, 8 with no red lines, and their red lines | 19 partners, 10 with no red lines | Lists compiled by hand. The data add Luxembourg, Ireland and Belarus and differ for the UK (P8). |
| N5 | p. 26 | Provisions every partner with 10+ agreements accepts include 12A and "13" | not 12A; 14 | Compiled by hand. France never accepts 12A; "13" is probably 14. |
| N6 | p. 27 (2 checks) | 9 and 10 ATAF 2019 reservations on 7(1)(b&c) and 8B(2) | 8 and 9 | The reservations data give one fewer of each. |
| N7 | p. 28 | Portugal: 8 of 11 treaties, "72 per cent" | 72.7% | Rounding (P3). |
| N8 | p. 31 (Table 3) | 5(5)(b): 0 red lines | 1 | One partner never includes the clause. The other 12 counts match. |
| N9 | p. 31 (Table 4) | Article 27 in 347 treaties | 385 | 347 counts bilateral treaties in force only. The package, like every other count in Tables 3-4, also counts multilateral treaties (P4). |
| E1 | Table 2, Figures 5 and 9, Annex 2 | — | — | A join duplicates 43 treaty rows in the text-marker data. With E2-E3, Table 3/4 counts change by at most 5 treaties (5(3)(a): 1,293 → 1,298), renegotiation counts for 7(3) (81 → 77) and 27 (190 → 180), Table 2's 13(4) share (14.3% → 14.5%), Annex 2's offshore count (173 → 172) and 26 Annex 1 cells (by 1). |
| E2 | Table 4, article 29 reservations | 1 | 0 | Mauritius's ATAF rows contain the text "NA", which the code counts as a reservation. |
| E3 | Treaty counts | — | — | The merge with income groups drops the 8 instruments whose first party is Guernsey or Jersey; part of the combined E1-E3 change. |
| E4 | Table 3, 5(3)(b) | 920 | 934 | In 16 rows the service PE threshold is "0" months, a service PE with no minimum duration, which the code treats as no service PE (the ICTD PE index scores these as a service PE). Renegotiation count 239 → 236; 3 Annex 1 cells change. One row reads "NO" with a trailing non-breaking space and becomes missing (a terminated 1959 treaty, outside the in-force counts). |
| P1 | p. 22 | — | — | "89 per cent" for article 14; Table 2 says 86% (N2). |
| P2 | p. 22 | — | — | "around a third" for article 7(4) wording; the same paragraph and Table 2 say 71% (N3). |
| P3 | p. 28 | — | — | 8 of 11 rounds to 73%, not 72% (N7). |
| P4 | Tables 3-4 | 347 | 385 | Tables 3-4 mix two definitions of the treaty count. Article 27's 347 counts bilateral treaties in force only. Every other count also includes the 112 in-force pairs of multilateral treaties (article 14: 1,710 printed, 1,626 bilateral; 13(4): 1,166 printed, 1,109 bilateral). Counted like the other rows, article 27 is in 385 treaties, the value Figure 8 shows (N9). |
| P9 | p. 11 | 2,615 treaties, 331 amending instruments | 2,629, 327 | the text says the dataset has 2,615 bilateral tax treaties and 331 bilateral amending instruments. The treaty file behind the results has 2,629 treaties (original and pre-independence) and 327 amending protocols. |
| P10 | p. 17 | — | — | the text says each investment position is the mean of the last five observations. The code first drops negative positions (4.7% of non-missing inward positions), so the mean is over the last five non-negative values. |
| P11 | Treaty file | — | — | The treaty file has minor data issues that enter the counts. It includes 3 Curaçao instruments in which neither party is a sample country; one of them (Curaçao-Netherlands) is in force and enters the Tables 3-4 counts. It also has two in-force rows for the 2012 Kazakhstan-North Macedonia treaty, which differ only on 13(5). Each moves a count by at most 1. |

## Implementation notes

- **`make fixed`** corrects E1-E5. By default the package reproduces the published results, errors included. No correction changes a conclusion; E5 changes most renegotiation counts (see above).
- **I1. Treaty data.** The package uses the authors' 2023-08-10 version of the ICTD treaty file, which reproduces the published counts.
- **I2. Text markers.** Table 2, Figures 5 and 9 and Annex 2 rest on licensed IBFD searches. The package ships derived YES/NO markers; `make rerun` rebuilds them approximately for licensed users.
- **I3. Figures and tables.** Fonts and layout differ. The "Recent evolution" column of Tables 3-4 is not checked.
- **I4. Smoother.** Figures 1-2 say LOESS, but large panels use a GAM, as in the original code.
- **I5. Figure 9.** The insurance panel uses the three search terms in its caption.
- **I6. Recoding.** 5(4)(a) and 5(4)(b) are coded 1 = UN type, as in the original code.
- **I7. Reservations file.** A free-text comment column (5 notes) is not distributed.
- **I8. Sample.** `sample_countries.csv` flags 117 countries. The paper's list of 118 also includes Tonga, which has no treaty in the data, so no result changes.
