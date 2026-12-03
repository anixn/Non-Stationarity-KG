# Revision 1 — response to the mock WRR review

This folder now builds two PDFs from one source:

| Build | Wrapper | Output | Pages |
|---|---|---|---|
| Clean | `manuscript.tex` | `manuscript.pdf` | 53 |
| Tracked changes | `manuscript_trackchanges.tex` | `manuscript_trackchanges.pdf` | 56 |

Edit **`manuscript_body.tex`**; the wrappers only set `\trackchangesfalse` /
`\trackchangestrue` and `\input` the body.

Tracked-change markup:

- `\ins{...}` — blue insertion.
- `\del{...}` — red strikethrough deletion.
- `\rep{new}{old}` — red strikethrough old text followed by blue new text.
- `\delcite{\citep{...}}` — red citation inside a deleted passage (not struck,
  because `ulem` cannot strike natbib citations reliably).

In the clean build, `\del`, `\delcite` and the old half of `\rep` are dropped,
and `\ins` prints in black.

---

## What changed

### Framing (review Major 1)

- Abstract rewritten around the actual finding: a mean-bias correction, not a
  catchment-level improvement. It now reports the validation numbers, the
  ranking degradation, and the SPF–CZIPEF range recommendation.
- Conclusion rewritten to the same framing. Removed the “paradigm shift” and
  “validated framework” language and the vague “environmental contexts” ending.
- §5.1 heading changed from “Paradigm Shift…” to “From Stationarity to
  Climate-Informed Non-Stationarity”; “substantial methodological improvement”
  softened to “bounded alternative”; “novel contribution” softened.
- The introduction’s top-down/bottom-up block is compressed from four
  paragraphs to one (review Minor 10).

### Calibration (review Major 2)

- Added an explicit KGE-decomposition caveat: `r`, `β` and `γ` can compensate,
  so KGE screens overall balance rather than water-balance accuracy.
- Added the screening sensitivity: KGE ≥ 0.6 leaves 144 catchments with ≥50
  sets; KGE ≥ 0.6 with |PBIAS| ≤ 10% leaves 121. The threshold analysis is now
  explicitly conditional on the looser screen.
- NSE is justified as a diagnostic (high-flow emphasis) rather than a screen.
- Corrected “200 sets per catchment” to “up to 200” (42 of 222 retain fewer,
  minimum 51).

### Space-for-time substitution (review Major 3)

- Added an explicit paragraph in §3.2 naming the space-for-time assumption and
  its limits, including the Table 10 variance-partitioning evidence that
  physiography dominates for beta, k0, PERC, UZL and MAXBAS.
- The moving-window result is now reported honestly:
  - 94 class-change windows from 46 catchments;
  - 22 draw on a singleton destination pool;
  - excluding them: 43/72 (59.7%) closer, mean shift 0.165, p = 0.002;
  - all 94: 54.3%, p = 0.14;
  - the 22 singleton windows move away (mean −0.198);
  - within-catchment component null (p = 0.75).
  The text now says the test supports a class-level contrast, not a
  within-catchment mechanism.

### Observed-threshold comparison (review Major 4)

- New §3.3 documents the observed-threshold regression, identifiability rule,
  bootstrap, and sample sizes (95 MAR, 28 LFI, 11 MAMF).
- Added the structural-mismatch caveat: delta-change mean shift vs interannual
  anomaly sensitivity; the comparison is a directional-bias test, not a
  like-for-like validation.
- Added a new **Table 12** with the hindcast and observed-threshold validation
  metrics.

### Pools and ensemble (review Majors 5–6)

- Added the ensemble definition: 50 sets per cell, random subsample of up to
  200, 121 × 50 = 6,050 members, same 50 sets reused across cells.
- Added pool-support numbers: Cfa 80 catchments/14,844 sets, Dfb 70/12,765,
  Dsb 2/400, and BSk/Dsa/Dsc/ET one catchment/200 sets each. The text now says
  the pools are set-weighted, not catchment-weighted.
- Added a **singleton-support robustness result** (new analysis):
  - 47 catchments with paired thresholds transition into a singleton class;
    all 47 change threshold (17 higher, 30 lower), slope 0.09, R² = 0.01;
  - excluding the 52 catchments that ever enter a singleton class leaves 170:
    110 (65%) change (66 higher, 44 lower, 60 unchanged), slope 0.68,
    R² = 0.60.
  This is now in the abstract, §4 and the conclusion. It shows the weak pooled
  agreement is concentrated in poorly supported classes.

### Temperature and supplementary indicators (review Majors 7–8)

- Scoped the “<7%” temperature-threshold claim to MAR.
- Added that LFI and MAMF temperature thresholds are identifiable in 32–46%,
  so ΔT is a conditioning variable for the supplementary indicators.
- Kept LFI/MAMF as supporting evidence; no new claims.

### Minor items

- §2 now states the 1° × 1° selection bias.
- PET method interaction acknowledged in §3.1.
- Bootstrap intervals described and their median width reported (0.008 SPF,
  0.010 CZIPEF), with the non-independence caveat.
- CART ±1-cell agreement rule flagged as a pragmatic choice and a future
  sensitivity.
- Fig. 1 caption shortened; “candidate” defined in the text.
- Fig. 2 caption clarifies that CART, not RF, is the threshold classifier; RF
  is used only for attribute importance (Fig. S7).
- Keywords add CAMELS.
- Table numbering is now sequential 1–12 (previously 5b before 5, 7/7b before
  6). Raw CSV headers were replaced with readable headers in Tables 4, 5, 7,
  8, 9, 10 and 11. Table 5 uses °C and ×.
- Table 10 caption explains why the variance shares can sum above 100%.
- Duplicate Song et al. (2025a/b) reference merged; “Koppen” corrected to
  “Köppen”; title case protected.
- “Section 4.1” corrected to “Section 4”; the dangling bootstrap reference in
  §3.2 now points to §3.3.
- “222 pass the calibration and climate-zone requirements” corrected to
  “222 meet the calibration requirements” (the 222 is exactly the calibration
  filter; the fallback rule is applied post hoc).
- Added the fallback count: 19 of 222 catchments exceed 10%; excluding them
  gives 200 paired thresholds and 151 (75.5%) changes.
- “Median catchment visits three classes” now says “counting fallback cells”.

---

## What still needs work (not done here)

These require new simulations, figures, or a separate response letter:

1. **A full re-run with tighter screening** (KGE ≥ 0.6, |PBIAS| ≤ 10%) to show
   whether the thresholds themselves move, not just the sample size.
2. **A perturbation / weather-generator experiment** on the historical record
   to isolate the observed-vs-model threshold mismatch (review Major 4).
3. **A ±1-cell CART sensitivity** (currently flagged as future work).
4. **A transition-direction analysis** with a physically ordered class metric.
   A crude first-letter ordering gives only weak correlations (r ≈ −0.16 for
   warmer, +0.10 for drier), so this needs a better metric before it is
   reported.
5. **Regenerating Fig. 2** without “RF” in the classifier box. The caption now
   clarifies the text, but the figure itself still lists RF.
6. **A response-to-reviewer letter** quoting the new text and the new
   singleton-support numbers.

---

## Key numbers added in this revision

| Quantity | Value | Source |
|---|---:|---|
| Class-change windows with parameter data | 94 (46 catchments) | `parameter_shift_test_results.csv` |
| Singleton-pool windows | 22 | same |
| Non-singleton windows closer | 43/72 = 59.7% | same |
| All-window closer | 54.3% (p = 0.14) | same |
| Singleton-window mean shift | −0.198 | same |
| Catchments entering singleton classes | 52 (47 paired) | `cells_all.csv` + `comparison.csv` |
| Excluding singleton: change share | 110/170 = 65% | same |
| Excluding singleton: slope / R² | 0.68 / 0.60 | same |
| Catchments >10% fallback | 19 of 222 (17 of 217 paired) | `cells_all.csv` |
| Fallback-excluded change share | 151/200 = 75.5% | `T8_threshold_decomposition.tex` |
| Median bootstrap CI width, MAR | 0.008 (SPF), 0.010 (CZIPEF) | `thresholds.csv` |
| Stricter screen (KGE ≥ 0.6) | 144 catchments with ≥50 sets | `calibration/psets` |
| Stricter screen (KGE ≥ 0.6, |PBIAS| ≤ 10%) | 121 catchments | same |


---

## Second pass (journal-readiness housekeeping)

- **Figure 2 regenerated** from `figure-spec/fig3_framework.svg` with the classifier box changed from ?(CART, RF, ?)? to ?(CART)?. The PDF and PNG in `02-outputs/revision/figures/` were re-rendered with `rsvg`.
- **Introduction trimmed** from ~2,200 to ~1,550 words. The long non-stationarity example paragraph and the K?ppen tutorial were condensed; the generic ?challenges? paragraph and the repeated objective/novelty paragraphs were removed.
- **Abstract trimmed** to 225 words (WRR/AGU target ?250).
- **Key Points** (3 bullets) and **Plain Language Summary** added after the keywords.
- **Data and code availability, author contributions, acknowledgments, and conflict of interest** added before References.
- **Duplicate References heading** removed by suppressing `\refname`.
- **Strict-screening sensitivity run** started in a separate output tree, `02-outputs/revision_strict`, using KGE ? 0.6 and |PBIAS| ? 10%. The Caravan paths are overridden in `01-analysis/R/run_strict_screen.R` because `00_config.R` still points to the author's OneDrive layout.
- **Table S1** will report the strict-screen threshold comparison once the run finishes.


---

## Strict-screening result (final)

- **121 catchments** retained at KGE >= 0.6 and |PBIAS| <= 10%; **121 paired MAR thresholds**.
- **97 change (80.2%)**: 50 higher, 47 lower, 24 unchanged; median Delta P = 0.
- **Slope 0.632; R^2 0.659**; mean SPF threshold 0.742, mean CZIPEF 0.737.
- **Fallback <= 10% subset**: n = 107, 88 change (82.2%), slope 0.615, R^2 0.593.
- The strict screen removes the four singleton-support classes (BSk, Dsa, Dsc, ET); the
  agreement improves from R^2 = 0.14 to 0.66, reinforcing the singleton-support result.
- **Table S1** and the main-text paragraph in Section 4 were added.
- Runtime ~11 h; one catchment (`camels_02111180`) was missing from the first combine pass
  and was rerun. The compact summary files are in `02-outputs/revision_strict/`.

## Still open for a WRR submission

1. Perturbation / weather-generator check for the observed-threshold comparison
   (review Major 4). The structural-mismatch caveat is in the text, but the experiment
   is not.
2. +/-1-cell CART agreement sensitivity (currently a stated limitation).
3. Transition-direction analysis with a physically ordered class metric (currently future work).
4. KGE decomposition (r, beta, gamma) computed from the simulations, rather than discussed
   only.
5. AGU/WRR template and reference style; the current build is a generic `article`.
6. Separate SI PDF (supplementary tables and figures are still embedded in the main PDF).
7. Confirm author contributions, funding/acknowledgments, ORCIDs, cover letter, and
   suggested reviewers.


## Figure 8 CART labels (final)

- The CART panels in Fig. 8 were fitted to the binary C3-versus-other
  contrast, so every non-vulnerable leaf read "Other". That hid the actual
  class of most of the grid.
- Added `01-analysis/R/11f_cart_members.R`, which replays the seeded 121 x 50
  ensembles for catchment 06614800 and caches the member-level classes in
  `02-outputs/revision/figures/F14_cart_members.csv`. The replay reproduces the
  stored cell-level P(C3) exactly (max abs difference 0).
- `10_figures.R` now labels every CART box with the dominant real class
  (C0-C3) among its members and that class's share; the fill still encodes
  P(C3), so the tree and the surface above it remain comparable.
- The caption and Section 4 sentence were updated accordingly. The binary tree
  topology and split thresholds are unchanged.
