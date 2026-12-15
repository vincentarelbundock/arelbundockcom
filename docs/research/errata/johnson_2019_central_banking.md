# Errata: Johnson, Arel-Bundock & Portniaguine (2019), "Adding Rooms onto a House We Love"

## Verdict

**9 of 19 published numbers match** (rounded to the published precision; full comparison in `check/report.md`). The figures and every number produced by the original code match.

**Core arguments.** After the global financial crisis, central bankers kept the core of their pre-crisis paradigm (price stability, inflation targeting, independence, transparency) and layered new concerns, such as financial stability and macroprudential policy, on top of it. The evidence is the speech-frequency figures and a qualitative reading of the speeches.

**Verdict.** None of the issues below is material to the core arguments of the article. The figures reproduce, and the layering evidence is slightly stronger than published (54 speeches, not 40). Two issues change the quantitative support without weakening the argument. Text counts made with MaxQDA do not reproduce; the largest gap is inflation targeting in 51% of crisis-lesson speeches (24.2% here), the evidence that a "serious debate ensued" (N4-N7). The 51% probably counts any word starting with "target" (53.5%), and the paper reads that debate as a defense of inflation targeting, so a smaller debate fits its argument. And the Figure 2 pattern for "macroprudential" misses the unhyphenated spelling, so that curve is about half its true level; corrected, the claim of rising post-crisis macroprudential interest gets stronger (E4).

## Issues that affect the main argument

None. The figures reproduce from the authors' data and code, and the core paradigm's survival does not rest on the counts that fail.

## Other substantive issues

### N4-N7. Counts from the speech content analysis do not reproduce

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N4 | p. 15 (2 numbers) | 40 post-crisis speeches with three terms in one sentence (7 before) | 54 (10 before) | "price stability", "sufficient" and "financial stability" in one sentence. Counted with MaxQDA's lexical search, which cannot be re-run. |
| N5 | p. 16 | "inflation target(ing)" in 51% of the 997 crisis-lesson speeches | 24.2% | Counted with MaxQDA's lexical search, which cannot be re-run. Probable explanation: any word starting with "target" gives 53.5%; "inflation" and "target" anywhere in the same speech, 41.0%. Adding "targeting inflation" to the phrase gives 24.5%. |
| N6 | p. 18 | 44 speeches mention Blanchard | 45 | Counted with MaxQDA's lexical search, which cannot be re-run. |
| N7 | p. 20 | "independence" in 42% | 44.1% | Words starting with "independ"; the literal word gives 23.2%. |

The counts move in both directions. The phrases as quoted are in 24.2% of crisis-lesson speeches, so the "serious debate" over inflation targeting looks about half as widespread as published; the published 51% is close to the share of speeches with any word starting with "target" (53.5%), which suggests the search was broader than the quoted phrases. Because the paper reads most of this debate as a defense of inflation targeting, a smaller debate does not weaken its conclusion that the core paradigm survived. The coding of the crisis-lesson speeches is not released (I5), so these counts are unverifiable rather than shown wrong.

### E4. The "Macroprudential" pattern misses the usual spelling

The pattern `\bmacro.pruden` requires a character between "macro" and "pruden", so it matches "macro-prudential" but not "macroprudential".
**Effect:** Figure 2, Layers: share of speeches 6.6% → 13.8% (eurozone 10.9% → 18.5%, elsewhere 5.0% → 12.1%); peak of the curve 12.4% (2011) → 24.1% (2012); end of 2017 3.2% → 16.3%. The published decline after 2011 mostly reflects the spread of the unhyphenated spelling. The claim that central bankers took up macroprudential policy after the crisis, with more interest in the eurozone, gets stronger. **Corrected by `make fixed`:** yes.

## Minor discrepancies

| ID | Where | Published | Replicated | Note |
|---|---|---|---|---|
| N1 | pp. 2, 8 | 13,586 speeches | 13,900 | Speeches of at least 1,000 characters dated before 2018, as in the figure code. |
| N2 | p. 12 | "nearly 40%" (peak) | 35.8% | Peak of the Figure 2 "Crisis Lessons" curve; the peak year (2010) matches. |
| N3 | p. 13 (2 numbers) | Core terms in "20-40% of all speeches" | 15.3% to 40.1% | Range of the six Core curves in Figure 2; holds loosely for the terms together. |
| N8 | p. 23 | Transparency and communication above 20% every year | Transparency: 15.0% (1997), 16.1% (2016) | Communication holds (minimum 21.7%). |
| E1 | Figures 1-2, country codes | `IRE`, `PRC`, `MLY` | `IRL`, `CHN`, `MLT` | Speakers coded `IRE` (Ireland) and `PRC` (China) get no region and drop out of Figure 1; the Irish speaker is also not counted as eurozone (Figure 2). `MLY` (Central Bank of Malta, Josef Bonnici) has no effect, because his country of origin is coded `MLT`. Figure 1: 13,549 → 13,579 speeches; Euro curves move by at most 1.9 points; text numbers unchanged. Figure 1 still omits 43 speeches by speakers coded `ANT` (Netherlands Antilles, 28) and `ECC` (Eastern Caribbean Central Bank, 15), which have no World Bank region. |
| E2 | "Unconventional" search pattern | `\\normali` | `\\bnormali` | Typo; no figure uses the pattern. |
| E3 | Figure 2, Shock panel | "Confidence" listed | Never searched | The figure code has no pattern for it; the authors' keyword file defines it as `\bconfidence`. It appears in 45.8% of speeches, more than any term shown in that panel; its curve falls from 63.1% (1996) to 37.5% at the end of 2017. |
| E5 | Figure 2, Shock panel | "Subprime" pattern | Misses "sub-prime" | Share of speeches 5.3% → 7.9%; 2008 share 21.4% → 33.1%; peak of the curve 12.8% → 19.4% (2008). No conclusion changes. |
| E6 | Figures 1-2 | Speakers without a country code | Counted as "Non-Euro" | 75 speakers (185 speeches) have neither a country of origin nor a job coded. They drop out of Figure 1 and fall into the Non-Euro panels of Figure 2; about 40 of these speeches are by officials of eurozone central banks (e.g. Joachim Wuermeling and Wendelin Hartmann, Bundesbank; Ed Sibley, Central Bank of Ireland). |
| P1 | Figure 1, y-axis | "Number of of speeches per year" | — | Typo. |
| P2 | Figure 1 | Regions of central banks (text) | Region of the speaker's country of origin | The figure and the text describe different regions. |
| P3 | Footnote 4 | 20 topic models, K between 10 and 500 | 25 values of K, 3 failed | The authors' model-search output (May 2017) failed for lack of memory at 3 values; it may not be the search the footnote describes. |

## Implementation notes

- **`make fixed`** corrects E1 (`IRE` → `IRL`, `PRC` → `CHN`, `MLY` → `MLT`), E2, E3, E4 and E5; not E6.
- **I1. Archived topic model.** `make` reads the authors' hand-labelled model; `make rerun` refits it.
- **I2. Figure samples (as published).** Figure 3 includes January-May 2018, Figure 4 starts in 1998, Figure 1 includes 1996.
- **I3. Updated quanteda code.** The rebuilt word-count matrix differs slightly from the archived one; no published result uses it.
- **I4. World Bank regions** are frozen as of April 2018, because current regions differ.
- **I5. Crisis-lesson speeches.** Only the ids of the 997 speeches are released, not their MaxQDA coding.
- **I6. Ports and fonts.** The code is translated to data.table and stringi. Figures use the built-in Times font, so glyphs differ slightly.
- **I7. What the shares measure.** Figure 2 and the text shares count speeches that use a term at least once, not word counts. The corpus includes 96 documents without a speaker, mostly Bank of Japan monthly reports from 1997-2003; they count only in the All panels and raise the annual Communication share by up to 5 points (1998). A speaker is "Euro" if the country of origin or any of three jobs is a eurozone member or the ECB, whatever the date of the speech.
