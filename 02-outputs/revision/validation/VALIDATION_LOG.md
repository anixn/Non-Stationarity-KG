# CZIPEF validation log

This log documents the validation experiments run after the manuscript analysis.
No manuscript files were changed by these experiments.

**File organisation:** run logs are in `logs/`. The two variant experiments are
distinguished by suffix: `variant_threshold_*` is the high-exposure subset, and
`variant_under_*` is the under-reporting subset.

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
  (fraction of 121 scenarios that leave the baseline class). High exposure is
  `frac_changed` at or above the median (0.5455); because the variable is
  discrete, ties at the median make the split 53/42 rather than 47/48.
  Regenerated by `01-analysis/R/11g_validation_regimes.R` into
  `observed_thresholds/threshold_regimes.csv`.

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

## 11. Audit of the validation numbers (2026-12-09)

Every validation number quoted in Section 5.3, Table 12 and the abstract was
recomputed from the stored CSVs. The recomputation script is
`01-analysis/R/11g_validation_regimes.R` for the regime split; the rest was
checked directly against `observed_thresholds/threshold_validation.csv`,
`hindcast/hindcast_windows.csv`, `parameter_shift_test_results.csv`,
`split_sample.csv` and `sensitivity/uncertainty.csv`.

### Verified (no change)

- Observed-threshold comparison, MAR: n = 95, 45 extrapolated; SPF mean bias
  +0.0756, median +0.0572; CZIPEF +0.0461, median +0.0297 (39 % and 48 %
  reductions); 71/95 (74.7 %) SPF above observed; 29/95 (30.5 %) closer; MAE
  0.0931/0.1039; RMSE 0.1282/0.1453; Spearman 0.569/0.135; r(movement, SPF
  error) = −0.024; over-report > 0.05 falls from 50 to 40; paired difference
  0.0295 (95 % CI 0.010–0.049, p = 0.003); non-extrapolated subset SPF +0.026,
  CZIPEF −0.033.
- Regime split: `frac_changed >= median` (0.5455, ties included) gives 53 high /
  42 low; high-exposure bias 0.1173 → 0.0764 (Δ 0.041), closer 37.7 %; low
  0.0231 → 0.0079 (Δ 0.015), closer 21.4 %. The output
  `observed_thresholds/threshold_regimes.csv` was missing from the repository;
  it is now regenerated by `11g_validation_regimes.R`.
- Hindcast: 55 usable class-change windows, 31 catchments; SPF 0.4725, full
  CZIPEF 0.1787, partial 0.2631, oracle 0.6309; KS(D ≥ 0.3) 0.4449 on its own
  45 windows / 27 catchments, against SPF 0.4450 on the same windows.
- Moving window: 94 class-change windows, 46 catchments, 22 singleton; main set
  72 windows, 59.7 % closer, mean shift 0.1648, t p = 0.0017, permutation
  p = 0.002; all 94 windows 54.3 % closer, mean 0.0688, p = 0.16.
- Sensitivity CV: MAR 0.053–0.106, MAMF 0.158–1.417, LFI 0.495–2.278, i.e. the
  quoted 5–11 %, 16–142 % and 50–228 %.
- Singleton-class exclusion: 47 catchments with paired thresholds enter BSk,
  Dsa, Dsc or ET in at least one scenario and all 47 change (17 higher,
  30 lower), slope 0.085, R² = 0.011. Excluding the 51 entrants (47 paired)
  leaves 170 catchments, of which 110 (64.7 %) change (66 higher, 44 lower,
  60 unchanged), slope 0.679, R² = 0.595. Reproduced by
  `01-analysis/R/11h_singleton_exclusion.R` into
  `thresholds/singleton_exclusion.csv`.
- Decadal and scenario class change: 46/222 (20.7 %) catchments change class
  between the three decades (text: 21 %); 91.9 % change in at least one
  scenario cell (text: 92 %) with a median of three classes visited; 19 of 222
  exceed the 10 % fallback threshold, leaving 200 paired MAR thresholds of
  which 151 (75.5 %) change.

### Corrected

| Item | Was | Now | Reason |
|---|---|---|---|
| Table 4 `% with KGE drop` | 100 / 100 | 64.4 / 71.6 (any drop), plus a new column 38.3 / 46.4 for drop > 0.05 | `mean(dKGE < 0)` on the stored `split_sample.csv` is 64.4 %/71.6 %; 100 % is impossible given 79/63 positive dKGE |
| Table 4 caption, Fig. S2 caption | "Differential split-sample" | "Forward and reverse split-sample" | the experiment splits by period (1981–1995 / 1996–2010), not by wet/dry years, so it is a temporal split-sample, not a differential one |
| Table 12 KS row | 55 windows, 31 catchments, ΔKGE −0.028 | 45 windows, 27 catchments, ΔKGE 0.000 | the KS variant runs only where the source pool has ≥ 5 catchments; the −0.028 subtracted the 55-window SPF mean from the 45-window KS mean |
| Section 5.3 singleton mean | −0.198 | −0.245 | −0.198 is the mean *fraction* of the source–destination distance; the sentence quotes standardised shift, so the comparable value is −0.245 |
| Section 5.3 all-window p | 0.14 | 0.16 | t-test and sign-flip permutation both give 0.16 on the stored 94 windows |
| Section 5.3 within-catchment p | 0.75 | first-versus-last window, n = 31, p = 0.95 | the 0.75 cannot be reproduced from any stored output; three definitions computed from `parameter_shift_test_results.csv` (first–last, half-split, trend) all give p ≈ 0.95–0.99, so the null conclusion stands but the number was re-grounded on a reproducible definition |
| Section 4.4 singleton count | "Excluding the 52 catchments that ever enter" | "Excluding the 51 catchments that enter" | 51 catchments transition into a singleton class (47 of them with paired thresholds); 55 ever enter one including the 4 whose baseline class is already BSk |
| help.md keypoint 2 | "differential split-sample … (KGE drop ≤ 0.05)" | "forward and reverse split-sample (median drop 0.03–0.05; 38–46 % lose more than 0.05)" | the 0.05 claim is not supported by the data |

`03_temporal_validation.R` now also writes `pct_drop_gt_0.05` so a rerun
reproduces Table 4. The table `.tex` files have no generator in the repository;
they were corrected directly and this is recorded here.


