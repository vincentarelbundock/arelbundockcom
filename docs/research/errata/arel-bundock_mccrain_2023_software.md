# Errata: Arel-Bundock and McCrain (2023), "Software Citations in Political Science"

## Verdict

**12 of 13 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). Seven of the 13 are Google Scholar counts that cannot be recomputed (I1), so the real check covers 6 numbers, of which 5 match.

**Core arguments.** Political scientists rarely give formal credit to the software they use, so authors and journals should cite software formally. The evidence is a hand-coded census of software references in 804 APSR articles. The article also describes how credit falls short: many authors name software in the text but leave it out of the bibliography, and many never mention it.

**Verdict.** None of the issues below is material to the core arguments of the article: the main message, that software is rarely cited, holds and is reinforced, and the prescription is unaffected. The published numbers are wrong, however: every share counts coded sentences, not articles (E1), so the headline numbers are off by a factor of 2 to 4 (formal citation 23% → 11% of articles; 14% with every bibliography checked). The secondary claim that many authors mention software without citing it does not survive: most quantitative articles that mention software do cite it, and the main failure is that two thirds never mention it.

## Issues that affect the main argument

None. Counted by article, formal software citation is rarer than published (E1), so the main message is reinforced.

## Other substantive issues

### E1. The shares count sentences, not articles

The script groups the data by a column that holds the file name *plus the sentence number*, so each coded sentence forms its own group, and an article citing four R packages counts four times. Every published share is a count of sentences divided by 804 articles. This is also why the three published shares add up to about 100%.

**Effect:**

| | Published (sentence counts) | Article counts (`make fixed`) |
|---|---|---|
| Formal citation in the bibliography | 184 (22.9%) | 92 (11.4%) |
| Mentioned in the text only | 287 (35.7%) | 74 (9.2%) |
| No mention | 333 (41.4%) | 638 (79.4%) |

Counted by article, 11% of APSR articles cite software formally (published: 23%), 9% mention it only in the text (published: 35%), and 79% never mention it (published: "more than 40%"). The drop in formal citation strengthens the conclusion that software is rarely cited. A check of all 804 bibliographies finds formal software citations in 14% of articles (113, or 114 counting A220, whose file is a correction notice; I6), not 23%. The article-level shares count all 804 articles, including theory, normative and historical work with no software to cite. Among the 553 quantitative-empirical articles, the ones that actually ran statistical, computational or experimental analyses, 20% cite software formally, 11% mention it only in the text, and 68% never mention it. So the published numbers suggest that many authors name their software but leave it out of the bibliography, but by article most quantitative articles that mention software do cite it (about two thirds); the main failure is silence.

Under `make fixed`, 11 of 13 numbers still pass, but three of them only because the article prints bounds: 79.4% passes "more than 40%" (twice) and 11.4% passes "less than 25%". The two exact shares fail (23% → 11.4%, 35% → 9.2%).

**Caveat.** The bibliography and quantitative-article checks were each done by a single coder. They show that the original coding missed clear formal citations in 16 articles, mostly from 2010–2015 (z-Tree, JAGS, Stan, CLARIFY), plus 3 articles that cite only a book about software and 3 borderline cases. Shares based on the original coding therefore slightly understate citation; the true formal-citation rate among quantitative articles is probably 20–22% (19% if the 6 less clear cases are dropped). A second check, of the 343 articles that a keyword search flags but the authors never coded, found real software references in only 19. Twenty of the 804 files are correction notices, not articles (I6); dropping them barely moves the shares (formal citation 11.4% → 11.6% by the authors' coding, 14.1% → 14.4% by the bibliography check).

**Corrected by `make fixed`:** yes.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | p2: share of articles that mention software in the text but not in the bibliography | 35% | 35.7% (287 of 804) | The published value appears to be truncated rather than rounded. Like every share, it counts sentences (E1); by article it is 9.2%. The other published shares (more than 40%, 23%, less than 25%) match the authors' script exactly. |
| P1 | Introduction | 23% include a formal citation | — | The accepted manuscript and the proofs say "Only 35% ... include a formal citation"; the published article says 23%, which matches the script. The package uses the published version. |
| P2 | p2, search expressions | Coded sentences come from a search for 10 expressions | 10 of 471 coded sentences contain none | The expressions are CRAN, github, library, package, SAS, software, SPSS, Stata, R Core Team and R Foundation. Most of the 10 sentences mention Python, so the coded data include references that the described search cannot find. |

## Implementation notes

- **`make fixed`** corrects E1.
- **I1. Google Scholar counts.** Looked up by hand and not archived, so they are shipped as transcribed from the article (for "more than" counts, the printed bound). Their comparison is a transcription check, not a replication.
- **I2. Search code.** The authors' text extraction and keyword search code is not archived. `make rerun` runs a new implementation of the search described on p. 2; it splits and matches text differently, so it is compared with the coded data by article, not by sentence. It finds candidate sentences; the human coding that followed cannot be automated.
- **I3. Matched sentences.** The 471 coded sentences are released. Four rows split by an unquoted comma in the original CSV are rejoined.
- **I4. DOIs.** Read from the authors' PDFs (see `CODEBOOK.md`); they are not in the authors' archive. For the 20 correction notices (I6), the DOI is the notice's.
- **I5. Bar chart.** The article has no table or figure. The package redraws the authors' bar chart, identical to the one in their archive (184, 287 and 333).
- **I6. Correction notices.** Twenty of the 804 files are corrigenda or errata, not research articles, so `apsr_articles.csv` gives the notice's DOI for them. Two of these are coded articles: A068 (Battaglini et al. 2012) and A220 (Dinesen et al. 2021). Their coded sentences come from the main articles (doi:10.1017/S0003055412000160 and doi:10.1017/S0003055420001070), whose PDFs are not among the 804 files. This is why `make rerun` finds candidate sentences in only 164 of the 166 coded articles. A488 (Larsen et al. 2019) is also represented only by its corrigendum (main article doi:10.1017/S0003055419000029).
