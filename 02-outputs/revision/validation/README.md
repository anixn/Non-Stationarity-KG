# CZIPEF validation: index and reading guide

> **Status:** validation package draft, 2026-11-29. Not yet included in the
> manuscript.

This folder contains the post-manuscript validation experiments for CZIPEF.
No manuscript files were changed by these experiments.

The validation is designed as a **ladder**, not a single pass/fail test:

1. **Mechanism** — do calibrated parameters move toward the destination
   climate-zone pool when the class changes?
2. **Outcome** — does CZIPEF reproduce observed streamflow under historical
   climate analogs?
3. **Vulnerability** — does CZIPEF move the ΔP threshold toward the observed
   threshold where SPF under-reports?
4. **Conditional use** — can shrinkage, regime filtering or physiographic
   matching make the correction safer?

## The positive, non-biased story

- **SPF is not neutral.** In the observed-threshold comparison, SPF
  under-reports vulnerability in 75% of catchments with an identifiable MAR
  threshold, by about 0.076 in precipitation-multiplier units.
- **CZIPEF carries a real signal.** In the subset where SPF under-reports,
  full CZIPEF moves the threshold toward the observed value in 8 of 10
  catchments, reducing the mean bias from +0.130 to −0.047.
- **The correction is conditional, not universal.** Where SPF is already
  accurate, the full CZIPEF change can overshoot. The KS-conditioned variant
  avoids damage (KGE close to SPF) but is too conservative to correct the bias.
- **The defensible product is a range.** Report the SPF–CZIPEF threshold range
  as a climate-zone sensitivity bound, and apply the full correction only where
  independent evidence supports SPF under-reporting.

This framing keeps the paper's positive contribution (climate-zone information
matters) while stating the limitation honestly (it is not a universal
replacement for local calibration).

## Directory map

| Path | Contents |
|---|---|
| `VALIDATION_LOG.md` | Full experiment log: design, sample sizes, results, caveats |
| `parameter_windows.csv`, `parameter_shift_test_*` | Moving-window parameter-shift test |
| `hindcast/` | Out-of-sample hindcast, Partial/KS variants, oracle, physiographic matching |
| `observed_thresholds/` | Observed ΔP thresholds, threshold validation, shrinkage, regimes, variant thresholds |
| `logs/` | Run logs, moved out of the data folders |
| `intermediate/` | Large intermediate cell tables and superseded raw summary |

## Key results

| Experiment | Main result |
|---|---|
| Moving-window shift | Small cross-sectional shift; no significant within-catchment movement |
| Full CZIPEF hindcast | KGE 0.179 vs SPF 0.472; oracle 0.631 |
| Fixed Partial CZIPEF | KGE 0.263; better than full, still below SPF |
| KS-conditioned Partial | KGE ≈ SPF; slight PBIAS improvement; not a strong correction |
| Physiographically matched | Improves full/partial hindcast, still below SPF |
| Observed thresholds | SPF under-reports in 75%; CZIPEF reduces mean bias but not catchment-level error uniformly |
| Under-reporting subset | Full CZIPEF closer in 8/10; mean bias +0.130 → −0.047 |
| Shrinkage | Optimal \(w=0.35\); small MAE gain, no full bias fix |
| Regime filtering | High-exposure CZIPEF reduces mean bias more, but MAE is worse |

## Scripts

| Script | Purpose |
|---|---|
| `01-analysis/R/11_hindcast_validation.R` | Calibrate 1981–1995, build pools, run SPF/full CZIPEF hindcast |
| `01-analysis/R/11b_hindcast_oracle.R` | Oracle benchmark on the validation windows |
| `01-analysis/R/11c_hindcast_partial_czip.R` | Fixed Partial CZIPEF |
| `01-analysis/R/11d_hindcast_ks_partial_czip.R` | KS-conditioned Partial CZIPEF |
| `01-analysis/R/11e_observed_threshold_validation.R` | Observed ΔP threshold comparison |
| `01-analysis/R/12_threshold_mitigation.R` | Shrinkage and regime analysis |
| `01-analysis/R/13_hindcast_physio_matched.R` | Physiographically matched pools |
| `01-analysis/R/14_variant_thresholds.R` | Partial/KS variant thresholds |
| `01-analysis/R/14b_variant_threshold_summary.R` | High-exposure variant summary |
| `01-analysis/R/14c_variant_under_summary.R` | Under-reporting variant summary |

## Methodology figure

The validation package contributes three manuscript figures:

| Figure | Purpose | Source | Output |
|---|---|---|---|
| Fig. 14 | Validation workflow | `figure-spec/fig_validation_methodology.mmd` + `.svg` | `figures/fig_validation_methodology.pdf` |
| Fig. 15 | Observed thresholds vs SPF/CZIPEF | `01-analysis/R/15_validation_figures.R` | `figures/fig_validation_thresholds.pdf` |
| Fig. 16 | Conditional correction in the under-reporting subset | `01-analysis/R/15_validation_figures.R` | `figures/fig_validation_conditional.pdf` |

Manuscript integration:

- New subsection **5.4 Validation of the non-stationary mechanism**.
- Figures **14–16** inserted with the subsection.
- The text reports the conditional result without claiming universal superiority.

The flowchart is designed at the manuscript text width (160 mm) and rendered
with **pele.run**; the exported SVG is flattened for vector conversion.

Suggested caption:

> Validation workflow for CZIPEF. The framework is tested on two complementary
> tracks: an out-of-sample historical hindcast (A) and an observed-threshold
> comparison (B). The synthesis (C) identifies where SPF under-reports
> vulnerability, tests whether CZIPEF moves the threshold toward the observed
> value, and reports the SPF–CZIPEF range as a conditional sensitivity bound.
> Colours distinguish inputs and observations (cream), model experiments (blue),
> validation tests (green), and synthesis/reporting (amber).
