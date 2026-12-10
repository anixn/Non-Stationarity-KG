# RUN SUMMARY

> **Purpose:** a newest-first log of every run, written in plain language, so
> the project's progress can be understood without reading code or logs.
>
> **Companion files:** `00_project-info/standards/working_file.md` §6 (the
> method), `PROJECT_STATUS.md` (project state), `FIGURES.md` (figure register).

**Project:** `202505_Non_Stationarity_KG` — Revision 1 of HYDROL72949
**Last updated:** 2026-12-10 12:00

---

## 2026-12-10 12:00 — Audit warnings closed; glossary; maps and builds rebuilt

**Command run:** `TSFT_STAGES=10 Rscript 01-analysis/R/run_all.R` (PowerShell:
`$env:TSFT_STAGES="10"`), then `pdflatex`/`bibtex`/`pdflatex`/`pdflatex` for
`manuscript.tex` and `manuscript_trackchanges.tex`.
**Result:** Completed.
**Inputs / configuration:** production outputs in `02-outputs/revision/`;
`SEED 20251119` unchanged; the scenario, threshold and sensitivity outputs were
read, not recomputed.

### What ran

Stage 10 only, to re-export every data figure after two changes to
`10_figures.R`: the zebra scale bar now labels its ends (`0` and the total in
km), and Fig. 11 encodes direction by marker shape as well as colour. Both
manuscript wrappers were then rebuilt.

### What changed

| File | Change |
|---|---|
| `03-writeup/Revision-1/latex-v2/manuscript_body.tex` | 24 corrections: fallback arithmetic (19 over threshold, 17 paired, 200 remain), singleton arithmetic (47 paired, 170 remain), set range 51–198, physiography list completed in four places, full ΔR² account, candidate-selection wording (332 candidates in 268 cells), aridity correlations labelled SPF, Table 6 caption, Fig. 9 panel labels, map CRS in six captions, Fig. 11 encoding text, naming and diction, four long sentences split, one typo |
| `01-analysis/R/10_figures.R` | `map_scale_bar()` labels the ends; Fig. 11 shape encoding |
| `01-analysis/R/00_config.R` | project root found from the working directory, not a stale absolute path |
| `02-outputs/revision/figures/*` | all 19 data figures re-exported; the six maps and Fig. 11 changed |
| `03-writeup/Revision-1/GLOSSARY.md`, `GLOSSARY.csv` | new: 124 terms in eight sections, CSV for spreadsheet use |
| `FIGURES.md` | statuses updated; scale-bar note; exception E4 |
| `manuscript.pdf`, `manuscript_trackchanges.pdf` | rebuilt, 55 pp and 61 pp |

### Checks

- `pdflatex`: 0 errors, 0 undefined references or citations, 0 overfull boxes,
  0 em dashes in the clean PDF.
- Text extraction of the clean PDF confirmed every new statement is present and
  the superseded statements are gone (`0.52 to 0.99`, `leaves 199`,
  `descibed`, `Figure 2`, `Figure 6`, `51 catchments that enter`).
- Arithmetic re-derived from `scenarios/cells_all.csv`, `thresholds/comparison.csv`
  and `tables/T6_climate_vs_physiography.csv`: 19 over-fallback (17 paired,
  151 of 200 change), 47 paired catchments entering a singleton class (all
  change, 17/30), 170 remaining (110 change, 66/44/60, slope 0.68, R² 0.60),
  10 of 12 parameters physiography-dominated, ΔR² values as tabulated.
- Figures inspected at 300 dpi: Fig. 1, 9 and 11 checked for label collision,
  legend merge and marker legibility; the bar reads `0` to `1000 km` with four
  zebra segments.
- Run command verified from the repository root after the config change.

### Exclusions / flags

None. No scenario, threshold or sensitivity output was recomputed, and no
catchment was added or removed.

### Key results

No scientific number changed. The manuscript now matches its tables on the
fallback and singleton arithmetic, no longer claims an unreproducible
one-catchment-per-cell selection, and records the map projection in every map
caption.

### Warnings / incomplete work

- 13 of the 16 audit warnings are closed. AM-18 (sentence length, mean now 30.1
  words) and AM-23 (87 bibliography entries without a DOI) remain judgement
  calls; the Step01 selection script is still absent (AM-20).
- R prints the known ggplot2 warnings for F1 (non-finite rows), F3 (missing
  ribbon rows) and the `geom_smooth` formula notice; none alters the data.

### Next action

Choose the target journal and switch `\bibliographystyle{apalike}` to its
style, then mirror the rebuilt figures and captions into the R1 docx if the
docx is still the submission vehicle.

---

## 2026-12-10 02:27 — Member run completed; parameter band and difference band

**Command run:** `Rscript 01-analysis/R/07_scenarios.R` (resumed to 222 of 222),
then `08_thresholds.R`, `08b_difference_band.R`, `08c_band_summary.R`,
`10_figures.R`, and two `pdflatex` passes.
**Result:** Completed.

### What ran

Stage 07 finished the 160 catchments outstanding after the two restarts and
recombined `cells_all.csv`. Stage 08 added the parameter band to every
threshold; 08b produced the band on the SPF–CZIPEF difference; 08c summarised
both; stage 10 rebuilt every data figure and created the supplementary
parameter-dependence figure.

### What changed

| File | Change |
|---|---|
| `scenarios/members/*.rds` | 222 files, 1.7 MB total, committed so a machine loss does not lose compute |
| `thresholds/thresholds.csv`, `comparison.csv` | four band columns added; every pre-existing value unchanged (`max |diff| = 0`) |
| `thresholds/difference_band.csv` | 222 catchments, 217 with a band, 131 resolved |
| `thresholds/band_summary.csv` | manuscript summary numbers |
| `01-analysis/R/08c_band_summary.R` | new summary script |
| `figures/F8_threshold_scatter.*` | parameter band added as grey bars |
| `figures/F15_parameter_dependence.*` | new supplementary figure (S11) |
| `manuscript_body.tex` | Results paragraph on the band and resolved share; Fig. 10 caption; Fig. S11 block |
| `FIGURES.md` | S11 row; Fig. 10 status |
| `manuscript.pdf` | rebuilt: 56 pp, 0 errors, 0 overfull, 0 undefined |

### Checks

- All 222 member files read back with 12,100 rows, both frameworks, classes 0–3.
- `08` reproduced all eight pre-existing threshold columns exactly on the
  production inputs (`max |diff| = 0`); the band columns are the only addition.
- `08b` resolved flag uses the joint resampling band and excludes zero.
- `pdflatex`: 0 errors, 0 undefined references, 0 overfull boxes.

### Key results

| Quantity | MAR SPF | MAR CZIPEF |
|---|---|---|
| Parameter band, median (IQR) | 0.021 (0.017–0.026) | 0.022 (0.018–0.029) |
| Cells where sets disagree, median | 17 % | 23 % |

LFI bands 0.28/0.24 and MAMF 0.20/0.19, with the sets disagreeing in almost
every cell. The SPF–CZIPEF difference has a median band of 0.019 against a
median absolute difference of 0.024; the band excludes zero in 131 of the 157
catchments whose threshold differs (83 %).

### Warnings / incomplete work

- The Conceptual figure Fig. 5 (`fig6_cart_crosscheck`) SVG was regenerated by
  patching the SVG text because pele is not installed; recorded as exception E3.
- The band summary counts bands for LFI/MAMF where the point threshold itself is
  not identifiable; the text quotes the band only as a width, not as an interval
  around a reported threshold.

### Next action

Read the manuscript once for the new band paragraph and Fig. S11 caption, then
prepare the response-to-reviewers note on the parameter-marginal estimand.

---

## 2026-12-09 12:35 — Validation audit; Figs. 5 and 8 corrected

**Command run:**
`Rscript 01-analysis/R/11g_validation_regimes.R`, `Rscript 01-analysis/R/10_figures.R`,
`rsvg::rsvg_pdf/png` on `fig6_cart_crosscheck.svg`, and two `pdflatex` passes on
`manuscript.tex` (run from the project root with `-output-directory`).
**Result:** Completed.

### What ran

Every validation number in Section 5.3, Table 12 and the abstract was
recomputed from the stored CSVs. Fig. 5 was relabelled (the estimator is not an
isotonic regression) and now reports the parameter band; Fig. 8's CART panels
state their two predictors. The manuscript was rebuilt.

### What changed

| File | Change |
|---|---|
| `01-analysis/R/11g_validation_regimes.R` | new: regenerates `observed_thresholds/threshold_regimes.csv` (regime split at the median of `frac_changed`) |
| `01-analysis/R/11h_singleton_exclusion.R` | new: writes `thresholds/singleton_exclusion.csv` (47 entrants, 170 remaining, 110 changed, slope 0.68, R² 0.60) |
| `01-analysis/R/03_temporal_validation.R` | Table 4 now writes `pct_drop_gt_0.05` as well as `pct_any_KGE_drop` |
| `01-analysis/R/10_figures.R` | F14 panel titles "CART (ΔP, ΔT)"; F8 band layers only drawn when the columns exist |
| `02-outputs/revision/tables/T4_split_sample_summary.csv` | `% with KGE drop` 100 → 64.4/71.6; new drop>0.05 column 38.3/46.4 |
| `03-writeup/.../tables/T4_split_sample_summary.tex`, `T10_validation_summary.tex` | Table 4 caption/columns; KS row 45/27 and ΔKGE 0.000 with a note |
| `03-writeup/.../manuscript_body.tex` | Table 4 and Fig. S2 captions ("differential" → "forward and reverse"); KS sentence; singleton mean −0.245; all-window p 0.16; within-catchment p 0.95 re-grounded; singleton count 52 → 51; Fig. 8 caption qualification |
| `02-outputs/revision/validation/observed_thresholds/threshold_regimes.csv` | regenerated (was missing) |
| `02-outputs/revision/validation/VALIDATION_LOG.md` | §11 audit record: verified values and six corrections |
| `FIGURES.md` | Fig. 5 and Fig. 8 status; exception E3 (SVG patched because pele is absent) |
| `help.md` | keypoint 2 no longer claims a 0.05 split-sample criterion |
| `02-outputs/revision/figures/fig6_cart_crosscheck.{pdf,png}`, `F14_prevalence_surface.{pdf,png}` | re-rendered |
| `03-writeup/.../manuscript.pdf` | rebuilt: 55 pp, 0 errors, 0 overfull boxes |

### Checks

- Recomputation: n = 95, SPF +0.0756/+0.0572, CZIPEF +0.0461/+0.0297, 29/95
  closer, MAE 0.0931/0.1039, RMSE 0.1282/0.1453, Spearman 0.569/0.135,
  50→40 over-reports, paired p = 0.003. Regime split reproduces 53/42 and
  0.041/0.015.
- Hindcast recomputed from `hindcast_windows.csv`: 55 windows/31 catchments,
  SPF 0.4725, full 0.1787; KS 0.4449 on 45 windows/27 catchments.
- Moving window: 94 windows, 72 main, 59.7 %, mean 0.1648, p = 0.0017;
  all-window p = 0.16.
- Fig. 8 tree audit: partykit preorder matches the rpart frame row for row; root
  split dp = 0.65 under both frameworks; leaf labels and split operators match
  the printed `rpart` tree.
- `pdflatex`: 0 errors, 0 undefined references, 0 overfull hboxes.

### Key results

No validation number that supports the paper's conclusion changed. The
corrections are a mis-stated table cell (100 %), a mislabelled split-sample
design, a table row that mixed window sets, one mean quoted in the wrong units,
one p-value that could not be reproduced, and one count off by one (52 → 51).

Preliminary parameter band (first 9 catchments, MAR): band width median 0.024
(0.012–0.057), `frac_mixed` median 0.20; on the difference itself the median
width is 0.022 and 6 of 8 changed catchments have a difference that excludes
zero.

### Warnings / incomplete work

- The table `.tex` files have no generator in the repository; they were edited
  directly (recorded in the validation log).
- The 221-catchment member run was cancelled twice by server restarts (once
  after 9 catchments, once after 62; all member files verified), so the band is
  complete only for the catchments processed so far. The run resumes from the
  member files; `01-analysis/R/README.md` gives the exact commands for another
  machine.
- `02-outputs/revision/scenarios/members/` is now git-ignored: it is regenerable
  and ~2 MB when full.

### Next action

Finish the member run, then `08_thresholds.R`, `08b_difference_band.R` and
`10_figures.R`; add the band numbers and the F15 caption.

---

## 2026-12-09 12:15 — Stage 07 pilot: member-level classes and the parameter band

**Command run:**
`$env:TSFT_PROJ=…; $env:TSFT_CARAVAN_TS=…; $env:TSFT_CATCHMENTS="camels_06614800"; Rscript 01-analysis/R/07_scenarios.R`,
then `Rscript 01-analysis/R/08_thresholds.R` against a copy of the production
`scenarios/cells_all.csv`.
**Result:** Completed (pilot). The full 221-catchment member run was started at
12:27 and is in progress.

### What ran

`07_scenarios.R` now also writes `scenarios/members/<id>.rds`, one row per
framework × scenario cell × parameter set with the class of each indicator, and
skips a catchment only when the member file exists. `08_thresholds.R` resamples
the member index with replacement (B = 300) to produce a parameter band for every
threshold, alongside the existing binomial interval.

### What changed

| File | Change |
|---|---|
| `01-analysis/R/01_functions.R` | `threshold_band_members()`, `member_matrix()`, `align_members()` added |
| `01-analysis/R/07_scenarios.R` | member-level classes written under `SAVE_SCENARIO_SETS`; skip keyed on the member file; `TSFT_CATCHMENTS`/`TSFT_NCATCH` filters |
| `01-analysis/R/08_thresholds.R` | `p_lo_par`, `p_hi_par`, `band_width`, `frac_mixed` written to `thresholds.csv`/`comparison.csv` |
| `01-analysis/R/10_figures.R` | parameter band drawn on `F8_threshold_scatter`; new supplementary `F15_parameter_dependence` |
| `01-analysis/R/00_config.R` | `SAVE_SCENARIO_SETS = TRUE`; `TSFT_CARAVAN_TS/ATTR_CLIM/ATTR_HYDRO` overrides |
| `01-analysis/R/README.md` | output layout includes `scenarios/members/` |
| `03-writeup/.../manuscript_body.tex` | isotonic claims replaced with the empirical prevalence crossing (5 places); estimand and parameter-band paragraphs added |
| `03-writeup/.../figure-spec/fig6_cart_crosscheck.mmd` | box B now reads "prevalence curve crossing at P = 0.5"; SVG **not yet regenerated** |
| `03-writeup/.../Pipeline-Step-by-Step-Guide.md` | §10 legacy-tree description corrected (13 predictors); §10.2 naming defect recorded; §10.4b band documented |

### Checks

- **Reproduction (pilot):** the rebuilt 07 output for `camels_06614800` is
  identical to the stored cell file in all 24 columns; `max |diff| = 0` for every
  numeric column and every character column matches.
- **Regression (08):** 1,332 rows; all eight pre-existing threshold columns have
  `max |diff| = 0` against the production `thresholds.csv`; only the four new
  columns were added.
- **Forcing identity:** baseline ensemble for `06614800` recomputed from
  `D:/Datasets/Caravan_2025` matches the stored medians to 1e-15 (MAR, KGE).
- **Syntax:** `parse()` clean on `00_config.R`, `01_functions.R`,
  `07_scenarios.R`, `08_thresholds.R`, `10_figures.R`.
- **Not performed:** the full 222-catchment run, `08` on the full grid, figures,
  manuscript rebuild.

### Key results (pilot, MAR, `camels_06614800`)

| Framework | Threshold | Binomial 90 % | Parameter band 5–95 % | Cells where sets disagree |
|---|---|---|---|---|
| SPF | 0.667 | 0.662–0.671 | 0.654–0.679 | 28 / 121 |
| CZIPEF | 0.697 | 0.693–0.706 | 0.691–0.714 | 45 / 121 |

### Warnings / incomplete work

- `fig6_cart_crosscheck.svg` and the exported PDF/PNG still carry the old
  "Isotonic regression" label; the `.mmd` source is correct and the figure must
  be regenerated (pele not available here).
- A genuine `stats::isoreg()` fit (tested on the production grid) leaves the
  median threshold unchanged but moves individual catchments by up to 0.32 in
  ΔP and removes the crossing for 8 MAR cases, so the estimator was **not**
  changed; only the text was corrected.
- The legacy CART threshold extraction (`comp_vul_thershold`) misaligns leaf
  weights; recorded in the pipeline guide, not fixed, because the legacy files
  are only read for the cross-check statistic.

### Next action

Run `07_scenarios.R` for the remaining 221 catchments, then `08_thresholds.R`
and `10_figures.R`.

---

## 2026-11-28 08:34 — Figures rebuilt to standard v2; manuscript figures consolidated

**Command run:**
`$env:TSFT_STAGES="10"; Rscript 01-analysis/R/run_all.R` then
`pdflatex … manuscript.tex` (×3) + `bibtex manuscript`
**Result:** Completed

### What ran

Rebuilt all 19 data figures with the v2 element-size table (axis 10 pt;
ticks, legends, strips, colorbars 9 pt; panel labels 11 pt bold), re-laid out
Fig. 7 as two panels, moved all publication figures into one folder, and
rebuilt the manuscript with vector-PDF includes.

### What changed

| File | Change |
|---|---|
| `01-analysis/R/10_figures.R` | `theme_publication()` moved from "10 pt everywhere" to the v2 size table; panel tags 11 pt bold |
| `02-outputs/revision/figures/*` | 19 data figures regenerated (PDF + PNG), 2026-11-28 |
| `02-outputs/revision/figures/fig3–7_*` | conceptual PDF/PNG moved here from `latex-v2/figures/` |
| `02-outputs/revision/figures/fig7_kg_parameter.*` | re-rendered as a two-panel figure, 160 × 134 mm (was 160 × 420 mm) |
| `03-writeup/Revision-1/latex-v2/manuscript.tex` | 24 includes repointed and switched from PNG to vector PDF; Figs. 3 and 7 re-laid out as two panels |
| `03-writeup/Revision-1/latex-v2/media/`, `si/` | removed — duplicate copies of the same 24 figures |
| `03-writeup/Revision-1/latex-v2/figure-spec/fig7_kg_parameter.{mmd,svg}` | source updated to the two-panel layout |
| `FIGURES.md` | new live register at the project root (14 main + 10 supplementary rows, one card per main figure) |
| `03-writeup/Revision-1/latex-v2/figure-spec/TYPOGRAPHY_SPEC.md` | rewritten to the v2 size table |
| `manuscript.pdf` | rebuilt: 50 pages, 7.1 MB |

### Key numbers

| Item | Value | Where |
|---|---|---|
| Data figures regenerated | 19 (FA, FB, F1–F14 incl. F4b, F8b, F10b) | `02-outputs/revision/figures/` |
| Main-text figures | 14 | `manuscript.tex` |
| Supplementary figures | 10 (S1–S10) | `manuscript.tex` |
| Figure includes now vector PDF | 24 of 24 | `manuscript.tex` |
| Manuscript length | 50 pages | `manuscript.pdf` |
| Float / missing-file warnings | 0 | `manuscript.log` |

### What it means

Every manuscript figure now prints at the sizes the standard specifies, the
smallest in-figure text is ≥ 8 pt, and the PDF embeds vector plots instead of
raster copies. No data, statistics, thresholds or interpretation changed. Figs. 3 and 7
are the only layout changes: both are now two panels that fit one page at a
readable size (Fig. 3: a scenarios/model, b indicators/map; Fig. 7:
a zone pooling, b scenario re-sampling).

### Checks performed

- [x] Script exited without error (stage 10, ~0.4 min)
- [x] All 19 figure files carry the 2026-11-28 timestamp
- [x] All 24 `\includegraphics` targets exist and resolve
- [x] No "Float too large", "not found" or undefined-reference warnings
- [x] Rebuilt pages inspected at 100 %: Figs. 1–14, 3, 7
- [x] Root `FIGURES.md` matches the files actually used by the manuscript

### Problems and warnings

- Stage 10 still emits the known `ggplot2` warnings about non-finite values
  removed from F1 and missing ribbon rows in F3; these predate this run and
  do not change the plotted samples.
- The two tall conceptual diagrams (Figs. 3 and 7) were re-laid out as two
  panels so they fit one page and all labels stay at or above 8 pt.
- The docx submission copy was not updated (only the LaTeX build was).

### Status now

Stage: Figures / Writing
Done: figures rebuilt to v2, single figure folder, vector manuscript build.
Not done: mirror the new figures/captions into the R1 docx if that is the
submission vehicle; journal bibliography style.

### Next action

Decide whether the docx or `latex-v2/manuscript.pdf` is the submission
vehicle; if docx, replace its embedded Figs. 1–14 and S1–S10 with the new
PDF/PNG exports.

---

## 2026-11-27 17:15 — Figures rebuilt to the project standard (v1)

**Command run:** `$env:TSFT_STAGES="10"; Rscript 01-analysis/R/run_all.R`
**Result:** Completed

### What ran

First pass at the project figure standard: central `theme_publication()`,
Roboto 10 pt, bold `a.)` panel labels, fixed colourblind-safe palettes,
160 mm design width, 19 data figures redrawn, LaTeX copies refreshed.

### Key numbers

| Item | Value | Where |
|---|---|---|
| Data figures regenerated | 19 | `02-outputs/revision/figures/` |
| Manuscript length | 50 pages | `manuscript.pdf` |

### What it means

Established one theme and one palette mapping for every figure. The "10 pt
everywhere" scheme used here was superseded on 2026-11-28 by the v2 element
table, so these figures were redrawn again.

### Problems and warnings

Facet-order, clipped-axis-title and tick-crowding issues were fixed during
the run. No statistical results changed.

### Status now

Stage: Figures
Done: consistent figure style.
Not done: element-size hierarchy (fixed 2026-11-28).

### Next action

Adopt the v2 element table when the new standards copy is available.
