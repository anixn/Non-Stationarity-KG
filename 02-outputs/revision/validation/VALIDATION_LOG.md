# CZIPEF validation log

This log documents the validation experiments run after the manuscript analysis.
No manuscript files were changed by these experiments.

**File organisation:** run logs are in `logs/`; large intermediate cell tables
and the superseded raw variant summary are in `intermediate/`. The two variant
experiments are distinguished by suffix: `variant_threshold_*` is the
high-exposure subset, and `variant_under_*` is the under-reporting subset.

## 1. Moving-window parameter-shift test

- Input: `validation/parameter_windows.csv`, `kg/kg_decadal.csv`, calibration psets.
- 1,110 windows, 222 catchments; 94 class-change windows, 46 catchments.
- Main set excludes single-catchment pools (ET, BSk, Dsa, Dsc): 72 windows, 36 catchments.
- Result: mean shift toward the destination class +0.165 standardized units,
  median +0.224, 59.7% of windows closer, mean 14.3% of the source→destination
  distance; t p = 0.0017, Wilcoxon p = 0.0033, permutation p = 0.0005.
- Within-catchment before/after: 20 catchments, mean +0.016, median +0.088,
  60% toward destination, t p = 0.75.
- Interpretation: small cross-sectional signal, no significant within-catchment
  movement. Weak/suggestive evidence, not a strong validation.

Outputs:
`validation/parameter_shift_test_results.csv`,
`validation/parameter_shift_test.png`.

## 2. Historical streamflow hindcast

- Calibrated all 222 catchments on 1981–1995; pools built only from those sets.
- Validated on 1996–2000, 2001–2005, 2006–2010.
- 55 usable class-change windows, 31 catchments.

| Variant | Mean KGE | ΔKGE vs SPF | Windows better |
|---|---:|---:|---:|
| SPF | 0.472 | — | — |
| Full CZIPEF | 0.179 | −0.294 | 5/55 (9.1%) |
| Oracle | 0.631 | +0.158 | — |

- PBIAS also worse: mean Δ|PBIAS| +15.7 pp; 27.3% better.
- 11/55 CZIPEF windows had KGE < 0 vs 2/55 for SPF.
- Only 2 catchments improved in both KGE and bias.

Outputs: `validation/hindcast/hindcast_*.csv`.

## 3. Fixed Partial CZIPEF

- Kept local parameters; replaced FC, beta, SFCF, TT, CFMAX from the destination pool.
- Same 55 windows.

| Variant | Mean KGE | ΔKGE vs SPF | Windows better | Mean Δ|PBIAS| |
|---|---:|---:|---:|---:|
| SPF | 0.472 | — | — | — |
| Partial | 0.263 | −0.209 | 12/55 (21.8%) | +8.9 pp |
| Full | 0.179 | −0.294 | 5/55 (9.1%) | +15.7 pp |
| Oracle | 0.631 | +0.158 | — | — |

- Adding LP made it worse (0.241, −0.231).
- 10/31 catchments improved; credible successes in `camels_05585000`,
  `camels_03213700`, `camels_11473900`, `camels_06470800`.
- Interpretation: better than full CZIPEF, still worse than SPF.

Outputs: `validation/hindcast/hindcast_partial_*`.

## 4. KS-conditioned Partial CZIPEF

- Replace a parameter only when KS D(source pool, destination pool) exceeds a threshold.
- 45 windows, 27 catchments (source pool ≥5 catchments).

| KS threshold | Mean replaced | Mean KGE | ΔKGE vs SPF | KGE better | Δ|PBIAS| | PBIAS better |
|---|---:|---:|---:|---:|---:|---:|
| 0.20 | 1.18 | 0.439 | −0.006 | 42.2% | −3.60 pp | 57.8% |
| 0.30 | 0.31 | 0.445 | −0.0001 | 44.4% | −2.52 pp | 48.9% |
| 0.40 | 0.04 | 0.444 | −0.001 | 53.3% | −0.26 pp | 51.1% |

- Only FC, CFMAX and LP cross D ≥ 0.3, and only in a few transitions
  (Csb→Csa, Dfc→Dfb, Dfa→Cfb, Cfa→Csa, Dfa→Cfa).
- Interpretation: safe conditional adjustment; preserves SPF-level KGE and
  slightly improves bias, but does not produce a strong improvement.

Outputs: `validation/hindcast/hindcast_ks_*`.

## 5. Observed vulnerability-threshold validation

- Observed annual MAR/LFI/MAMF from 1981–2010; annual P/T anomalies.
- Fit `rel_indicator ~ P_mult * T_anom`; solve for the P threshold at T=0.
- 99 plausible observed MAR thresholds; 95 matched to SPF/CZIPEF.

| Quantity | MAR |
|---|---:|
| SPF mean bias vs observed | +0.076 |
| CZIPEF mean bias vs observed | +0.046 |
| SPF under-reports vulnerability | 71/95 (75%) |
| CZIPEF closer than SPF | 30.5% |
| Mean absolute bias SPF | 0.093 |
| Mean absolute bias CZIPEF | 0.104 |
| Correlation(needed, moved) | 0.024 |

- Non-extrapolated observed thresholds (n=50): SPF bias +0.026, CZIPEF −0.033;
  MAE 0.057 vs 0.073.
- Extrapolated observed thresholds (n=45): SPF +0.130, CZIPEF +0.134;
  MAE 0.133 vs 0.139.
- Interpretation: SPF systematically under-reports vulnerability on average, but
  CZIPEF does not reliably correct the catchment-specific threshold. The mean
  under-report is driven partly by extrapolated observed thresholds.

Outputs: `validation/observed_thresholds/*`.

## 6. Threshold shrinkage

- Adjust `p = p_SPF + w (p_CZIPEF − p_SPF)` for w = 0…1.
- Optimal w = 0.35.

| w | Mean bias | MAE | Closer than SPF |
|---:|---:|---:|---:|
| 0.00 (SPF) | 0.0756 | 0.0931 | — |
| 0.25 | 0.0682 | 0.0896 | 35.8% |
| 0.35 | 0.0653 | 0.0890 | 35.8% |
| 1.00 (full) | 0.0461 | 0.1039 | 30.5% |

- Shrinkage gives a small MAE improvement but does not remove the mean bias.

Outputs: `validation/observed_thresholds/threshold_shrinkage_summary.csv`.

## 7. Regime-specific application

- Regime variable: `frac_changed` from `kg/kg_transition_summary.csv`
  (fraction of 121 scenarios that leave the baseline class).

| Regime | n | SPF bias | CZIPEF bias | MAE SPF | MAE CZIPEF | CZIPEF closer |
|---|---:|---:|---:|---:|---:|---:|
| All | 95 | 0.0756 | 0.0461 | 0.0931 | 0.1039 | 30.5% |
| High exposure | 53 | 0.1173 | 0.0764 | 0.1253 | 0.1339 | 37.7% |
| Low exposure | 42 | 0.0231 | 0.0079 | 0.0525 | 0.0661 | 21.4% |

- CZIPEF reduces the mean bias more in high-exposure catchments, but MAE is worse
  in both regimes. Regime-specific application does not fix the absolute error.

Outputs: `validation/observed_thresholds/threshold_regimes.csv`.

## 8. Physiographically matched pools

- Destination pool = K = 10 nearest neighbours in standardized HydroATLAS space
  within the same KG class.
- Same 55 windows.

| Variant | Mean KGE | ΔKGE vs SPF | Windows better |
|---|---:|---:|---:|
| Matched full | 0.235 | −0.237 | 16.4% |
| Matched partial | 0.280 | −0.192 | 20.0% |
| Matched KS | 0.451 | −0.022 | 36.4% |

- Matching improves full/partial CZIPEF relative to unmatched full/partial, but
  they remain well below SPF. The matched KS variant is close to SPF but not
  better.

Outputs: `validation/hindcast/hindcast_physio_matched*`.

## 9. Variant threshold recomputation

### 9a. High class-change exposure subset

- Pre-specified subset: top 10 catchments by `frac_changed` with a plausible,
  non-extrapolated observed MAR threshold.
- Variants: Partial (FC, beta, SFCF, TT, CFMAX) and KS (D ≥ 0.3).

All available cases:

| Variant | n | Mean bias | MAE | Closer than SPF |
|---|---:|---:|---:|---:|
| SPF | 10 | −0.019 | 0.0588 | — |
| Full CZIPEF | 8 | −0.050 | 0.0544 | 12.5% |
| Partial | 9 | −0.055 | 0.0796 | 33.3% |
| KS | 10 | −0.068 | 0.1104 | 30.0% |

Complete-case comparison (n = 8 catchments where all four are available):

| Variant | Mean bias | MAE |
|---|---:|---:|
| SPF | −0.004 | 0.0329 |
| Full CZIPEF | −0.050 | 0.0544 |
| Partial | −0.039 | 0.0665 |
| KS | −0.036 | 0.0635 |

- On complete cases, SPF is the most accurate.
- Partial and KS lower the threshold too far: their mean bias is more negative
  and their MAE is larger than SPF.
- This subset is not where SPF under-reports: its mean SPF bias is −0.019,
  essentially zero. Selecting by class-change exposure therefore missed the
  under-reporting catchments.

### 9b. Under-reporting subset

- Selection: top 10 catchments by positive SPF bias (`p_thr_SPF − p_obs`),
  with plausible, non-extrapolated observed MAR thresholds.
- Same Partial and KS variants.

| Variant | n | Mean bias | MAE | Closer than SPF |
|---|---:|---:|---:|---:|
| SPF | 10 | +0.130 | 0.130 | — |
| Full CZIPEF | 10 | −0.047 | 0.109 | 80% |
| Partial | 10 | −0.032 | 0.113 | 60% |
| KS | 10 | −0.011 | 0.152 | 40% |

- In the catchments where SPF under-reports, **full CZIPEF is closer in 8/10**
  and reduces the mean bias from +0.130 to −0.047.
- Partial CZIPEF is closer in 6/10; KS in 4/10.
- Full CZIPEF slightly over-corrects on average; KS is too conservative and has
  a larger MAE than SPF.
- Caveat: the subset is selected on the SPF–observed bias, so this is a
  conditional analysis, not an unconditional validation. It shows that CZIPEF
  moves the threshold in the right direction **where SPF is biased**, but it
  does not show that CZIPEF is universally better.

Outputs: `variant_under_*`.

## 10. Methodology figure and manuscript integration

- Source: `03-writeup/Revision-1/latex-v2/figure-spec/fig_validation_methodology.mmd`
  and `.svg`.
- Publication outputs: `02-outputs/revision/figures/fig_validation_methodology.pdf`
  and `.png`.
- The figure presents the validation as a four-stage workflow: inputs,
  out-of-sample hindcast, observed-threshold comparison, and conditional
  synthesis/reporting.
- It is deliberately framed as a **conditional sensitivity bound**, not as a
  claim that CZIPEF is universally better than SPF.
- Manuscript integration: new subsection **5.4 Validation of the
  non-stationary mechanism**, with Figures **14–16**:
  - Fig. 14: validation workflow.
  - Fig. 15: observed thresholds vs SPF/CZIPEF and bias distributions.
  - Fig. 16: conditional correction in the under-reporting subset.
- Data figures are generated by `01-analysis/R/15_validation_figures.R` and
  saved at the 160 mm manuscript width.


