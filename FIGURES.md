# Figure register — CZIPEF, Revision 1

| Field | Value |
|---|---|
| Scope | every figure in `03-writeup/Revision-1/latex-v2/manuscript.pdf`: 16 main figures, 11 supplementary |
| Standard | `00_project-info/standards/FIGURES.md` v3.7 (F1–F9) |
| Register date | 2026-12-10 |
| Publication folder | `02-outputs/revision/figures/` (vector PDF + 300 dpi PNG, Roboto, white background) |
| Manuscript | `03-writeup/Revision-1/latex-v2/manuscript_body.tex`; 27 `\includegraphics`, all present |

Native size is the PDF page size; every data figure is designed at the 160 mm text width (printed
at 159.8 mm after the LaTeX rounding) and scaled 1:1 by `\linewidth`. The conceptual figures are
SVG-derived and are scaled down by the manuscript, so their native sizes are larger.

## Main figures

| # | File (`02-outputs/revision/figures/`) | Type | Source | Inputs | Native size (mm) | Status |
|---:|---|---|---|---|---|---|
| 1 | `FA_analysed_catchments` | map | `01-analysis/R/10_figures.R` | `01-analysis/data/US_Cat_30_1Deg.csv`, `02-outputs/revision/calibration/summary.csv` | 159.8 × 104.8 | final, 2026-12-10 — scale-bar ends labelled |
| 2 | `fig3_framework` | conceptual | `figure-spec/fig3_framework.svg` (from `.mmd`) | `figure-spec/fig3_framework.mmd` | 288.2 × 195.1 | final, 2026-11-28 |
| 3 | `fig4_hbv` | conceptual | `figure-spec/fig4_hbv.svg` | `figure-spec/fig4_hbv.mmd` | 412.4 × 293.2 | final, 2026-11-28 |
| 4 | `fig5_calibration` | conceptual | `figure-spec/fig5_calibration.svg` | `figure-spec/fig5_calibration.mmd` | 221.2 × 256.5 | final, 2026-11-28 |
| 5 | `fig6_cart_crosscheck` | conceptual | `figure-spec/fig6_cart_crosscheck.svg` | `figure-spec/fig6_cart_crosscheck.mmd` | 280.5 × 282.2 | final, 2026-12-09 — estimator label corrected, parameter band added |
| 6 | `fig7_kg_parameter` | conceptual | `figure-spec/fig7_kg_parameter.svg` | `figure-spec/fig7_kg_parameter.mmd` | 287.2 × 240.6 | final, 2026-11-28 |
| 7 | `F4b_kg_delta_change_map` | map (12 panels) | `10_figures.R` | `02-outputs/revision/kg/kg_map_levels.csv` | 159.8 × 124.9 | final, 2026-12-07 — **exception, see below** |
| 8 | `F14_prevalence_surface` | mixed (2 maps + 2 CART panels) | `10_figures.R` | `02-outputs/revision/scenarios/cells_all.csv`, `02-outputs/revision/figures/F14_cart_members.csv` | 159.8 × 164.7 | final, 2026-12-09 — CART panel titles state the two predictors |
| 9 | `F8b_threshold_map` | map (2 panels) | `10_figures.R` | `02-outputs/revision/thresholds/comparison.csv`, `02-outputs/revision/kg/kg_baseline.csv` | 159.8 × 87.8 | final, 2026-12-10 — scale-bar ends labelled |
| 10 | `F8_threshold_scatter` | data (3 panels) | `10_figures.R` | `02-outputs/revision/thresholds/comparison.csv` | 159.8 × 67.7 | final, 2026-12-10 — parameter band added |
| 11 | `F9_threshold_difference_map` | map (3 panels) | `10_figures.R` | `02-outputs/revision/thresholds/comparison.csv`, `02-outputs/revision/kg/kg_baseline.csv` | 159.8 × 124.9 | final, 2026-12-10 — direction double-encoded by shape; bar ends labelled |
| 12 | `F13_parameter_cdf` | data (12 panels) | `10_figures.R` | `02-outputs/revision/pools/pools.rds` | 159.8 × 149.9 | final, 2026-12-07 |
| 13 | `F10_sensitivity` | data (6 panels) | `10_figures.R` | `02-outputs/revision/sensitivity/prcc_*.csv`, `sobol_*.csv` | 159.8 × 175.0 | final, 2026-12-07 |
| 14 | `fig_validation_methodology` | conceptual | `figure-spec/fig_validation_methodology.svg` | `figure-spec/fig_validation_methodology.mmd` | 343.3 × 72.3 | final, 2026-11-28 |
| 15 | `fig_validation_thresholds` | data (3 panels) | `01-analysis/R/15_validation_figures.R` | `02-outputs/revision/validation/observed_thresholds/threshold_validation.csv` | 159.8 × 67.7 | final, 2026-12-07 |
| 16 | `fig_validation_conditional` | data (2 panels) | `15_validation_figures.R` | `validation/observed_thresholds/variant_under_*.csv` | 159.8 × 69.8 | final, 2026-12-07 |

## Supplementary figures

| # | File | Type | Source | Inputs | Native size (mm) | Status |
|---:|---|---|---|---|---|---|
| S1 | `F1_calibration_performance` | data | `10_figures.R` | `02-outputs/revision/calibration/performance.csv` | 159.8 × 69.8 | final, 2026-12-07 |
| S2 | `F2_split_sample` | data | `10_figures.R` | `02-outputs/revision/validation/split_sample.csv` | 159.8 × 69.8 | final, 2026-12-07 |
| S3 | `F3_parameter_drift` | data | `10_figures.R` | `02-outputs/revision/validation/parameter_windows.csv`, `02-outputs/revision/kg/kg_baseline.csv` | 159.8 × 119.9 | final, 2026-12-07 |
| S4 | `F4_kg_baseline_map` | map | `10_figures.R` | `02-outputs/revision/kg/kg_baseline.csv` | 159.8 × 99.8 | final, 2026-12-10 — scale-bar ends labelled |
| S5 | `F5_kg_transition_map` | map | `10_figures.R` | `02-outputs/revision/kg/kg_transition_summary.csv`, `kg_baseline.csv` | 159.8 × 99.8 | final, 2026-12-10 — scale-bar ends labelled |
| S6 | `F6_variance_partition` | data | `10_figures.R` | `02-outputs/revision/attribution/varpart.csv` | 159.8 × 90.0 | final, 2026-12-07 |
| S7 | `F7_rf_importance` | data | `10_figures.R` | `02-outputs/revision/attribution/rf_importance.csv` | 159.8 × 99.8 | final, 2026-12-07 |
| S8 | `F10b_sensitivity_LFI_MAMF` | data | `10_figures.R` | `02-outputs/revision/sensitivity/prcc_*.csv`, `sobol_*.csv` | 159.8 × 205.0 | final, 2026-12-07 |
| S9 | `F11_uncertainty` | data | `10_figures.R` | `02-outputs/revision/sensitivity/uncertainty.csv` | 159.8 × 81.8 | final, 2026-12-07 |
| S10 | `F12_threshold_identifiability` | data | `10_figures.R` | `02-outputs/revision/tables/T7_threshold_identifiability.csv` | 159.8 × 69.8 | final, 2026-12-07 |
| S11 | `F15_parameter_dependence` | data (2 panels) | `10_figures.R` | `02-outputs/revision/thresholds/comparison.csv` | 159.8 × 70.0 | final, 2026-12-10 |

## Map furniture

All six maps (Figs. 1, 7, 9, 11 and SI Figs. S4, S5) draw the toolkit north arrow
(`00_project-info/standards/assets/north-arrow-2.svg`) and a zebra scale bar; the arrow is
undistorted and monochrome. Multi-panel maps carry one arrow and one bar, in the first panel,
because all panels share the same orientation and scale; the captions state this (F9 allows a
shared symbol when the sharing is stated).

The zebra bar labels its two ends, `0` and the total in km. The four 250 km segments are not
individually labelled because the labels collide at half-width panel sizes; the total and the
segment count define every division (recorded as exception E4).

**Projection.** The maps are drawn in geographic coordinates with a latitude-corrected aspect
(`coord_quickmap()`), not in a projected CRS, because they show point symbols rather than areas;
no distance or area is measured from them. This is the CRS record F9 requires ("caption or detail
block"). If the paper is ever asked to map an areal quantity, switch to CONUS Albers equal-area
and restate the scale bar at the central latitude.

## Recorded exceptions

| ID | Figure | Exception | Reason | Recorded |
|---:|---|---|---|---|
| E1 | Fig. 7 (`F4b_kg_delta_change_map`) | no scale bar; north arrow only, once in the top-left panel | author's instruction, 2026-12-07; the figure is a categorical class map whose reading does not depend on distance, and a bar at this panel size competes with the panel frame | 2026-12-07 |
| E2 | all maps | no projected CRS (geographic coordinates, latitude-corrected aspect) | point-symbol maps; no areal measurement | 2026-12-07 |
| E3 | Fig. 5 (`fig6_cart_crosscheck`) | the SVG text was patched in place and re-rendered with `rsvg`; `pele` is not installed on the analysis machine | the `.mmd` remains the canonical source and carries the same wording; re-render from pele when available | 2026-12-09 |
| E4 | all maps | the zebra scale bar labels the ends (0 and the total) only; the four 250 km segments are unlabelled | five labels collide at half-width panel sizes (about 3.5 mm per segment); the total and segment count still define every division | 2026-12-10 |

E1 is the exception to F9's "every map MUST include a north arrow and a segmented scale bar".
If a reviewer or the journal requires the bar, `map_scale_bar(facets = ...)` in `10_figures.R`
reinstates it in Fig. 7 in one line; the caption would then need the "and scale bar" wording back.

## Regeneration

```powershell
# data figures (Figs. 1, 7-13, 15-16 and SI S1-S11)
Rscript 01-analysis/R/10_figures.R          # 10_figures.R
Rscript 01-analysis/R/15_validation_figures.R

# conceptual figures: render the .mmd in pele, flatten styles, export the SVG, then
rsvg::rsvg_pdf("fig3_framework.svg", "02-outputs/revision/figures/fig3_framework.pdf")
rsvg::rsvg_png("fig3_framework.svg", "02-outputs/revision/figures/fig3_framework.png", width = 2200)
```

`10_figures.R` re-exports every data figure; the conceptual PDF/PNG pairs are only rebuilt when
their SVG source changes. Record any change to a figure's content in the status column above and
in `PROJECT_STATUS.md` §13.
