# Glossary of terms, symbols and abbreviations

**Project:** Climate zone-informed parameter evolution framework (CZIPEF), Revision 1
**Companion to:** `03-writeup/Revision-1/latex-v2/manuscript_body.tex` (clean build `manuscript.pdf`)
**Scope:** every abbreviation, specialised concept, statistic and HBV parameter used in the manuscript. Common hydrological words (rainfall, streamflow, catchment) are not defined.
**Last updated:** 2026-12-10

Definitions describe the term **as used in this paper**. Units are given in the form used in the text and figures; `(–)` marks a dimensionless quantity.

---

## 1. Frameworks and study design

| Term | Definition | Unit / symbol |
|---|---|---|
| SPF | Stationary parameter framework. The baseline design: behavioural parameter sets are calibrated once on 1981–2010 and held fixed across all climate scenarios, so the parameters are assumed temporally invariant. | (–) |
| CZIPEF | Climate zone-informed parameter evolution framework. The tested design: whenever a scenario moves a catchment into a different Köppen–Geiger class, its parameter sets are redrawn from the pool of catchments currently in that destination class. | (–) |
| Stationarity | The assumption that a catchment's climate and its calibrated model parameters fluctuate within a fixed historical envelope, so a calibration remains valid in the future. | (–) |
| Non-stationarity | A systematic change in the statistical properties that control catchment response, here expressed as a change in the parameter values that a changed climate would support. | (–) |
| Parameter non-stationarity | The specific case in which the parameter values that reproduce observed behaviour under one climate regime no longer do so under another. | (–) |
| Bottom-up (exploratory) framework | An assessment that starts from a defined vulnerability criterion and stress-tests the system across plausible climate states, rather than downscaling a projected future. | (–) |
| Top-down framework | An assessment that downscales global climate projections through sectoral models and traces a chain from emissions to local impacts. | (–) |
| Delta-change method | A scenario method that perturbs the observed climate series by a fixed multiplier or offset, leaving the sequence of wet and dry days unchanged. | (–) |
| Scenario grid | The set of climate perturbations simulated for every catchment: precipitation multipliers 0.5 to 1.5 in steps of 0.1 crossed with temperature changes of −2 to +8 °C in steps of 1 °C. | 11 × 11 = 121 cells |
| Perturbation (ΔP, ΔT) | One step of the scenario grid: ΔP is the precipitation multiplier and ΔT the temperature offset. | ΔP (–), ΔT (°C) |
| Space-for-time substitution | The assumption behind CZIPEF: the parameters of catchments now in the destination class are a prior for the parameters a catchment will have when it enters that class. | (–) |
| Vulnerability | The condition in which a climatic change is large enough to push a chosen flow indicator past a defined boundary. | (–) |
| Vulnerability class | Four ordered classes of indicator change relative to the historical baseline: C0 = no change or change in the non-vulnerable direction; C1 = up to 25% change; C2 = 25 to 50%; C3 = more than 50%. C3 is the most vulnerable class. | C0–C3 (–) |
| Threshold | The climatic change at which the most vulnerable class (C3) becomes the most likely outcome for an indicator. Reported as a precipitation multiplier or a temperature offset. | ΔP (–), ΔT (°C) |
| Identifiability | Whether a threshold can be estimated at all from the 121-cell surface. Non-identifiable catchments have no finite crossing of the 0.5 probability level. | % of catchments |
| Fallback | A scenario cell that reclassifies into a climate class with no parameter pool (Af, Am, Aw, BSh, BWh, BWk). Such cells keep the baseline parameter sets and are excluded when thresholds are estimated. | (–) |
| Singleton-support class | A class whose pool is built from a single catchment, here BSk, Dsa, Dsc and ET. These pools enter the resampling but do not support class-level claims. | (–) |
| Class pool | The pooled behavioural parameter sets of all analysed catchments in one Köppen–Geiger class. | parameter sets |
| Extrapolated observed threshold | An observed threshold whose fitted crossing lies outside the range of annual precipitation multipliers in the record, so it is inferred beyond the data. | (–) |
| Hindcast | A validation in which the model is calibrated on an earlier period and tested on later windows treated as pseudo-scenarios. | (–) |
| Pseudo-scenario | A 5-year validation window (1996–2010) used as if it were a future climate. | (–) |
| Oracle | A benchmark model recalibrated directly on each validation window, which bounds the skill attainable with the same model structure. | (–) |
| Partial CZIPEF | A constrained variant that replaces only the climate-sensitive parameters FC, beta, SFCF, TT and CFMAX. | (–) |
| KS-conditioned CZIPEF | A constrained variant that replaces a parameter only when the source and destination class distributions differ (Kolmogorov–Smirnov D ≥ 0.3). | (–) |

## 2. Data, samples and climate classification

| Term | Definition | Unit / symbol |
|---|---|---|
| CAMELS | Catchment Attributes and Meteorology for Large-sample Studies: a benchmark dataset of minimally disturbed US catchments with daily forcing, streamflow and attributes. | (–) |
| Caravan | A global streamflow and forcing dataset; this study uses its CAMELS-US-format collection. | (–) |
| HydroATLAS | A global compendium of hydro-environmental attributes (terrain, soil, land cover, geology, climate) linked to river reaches and their catchments. | (–) |
| USGS | United States Geological Survey, provider of the gauged streamflow records. | (–) |
| HCDN | Hydro-Climatic Data Network: USGS gauges selected to minimise anthropogenic influence. | (–) |
| Candidate catchment | One of the 332 catchments retained on the 1° × 1° grid before calibration screening. | catchments |
| Analysed sample | The 222 candidate catchments that produced at least 50 behavioural parameter sets. | catchments |
| Köppen–Geiger classification | A climate classification built from monthly temperature and precipitation that assigns a letter code (for example Cfa, Dfb, BSk) to a climate. | class code |
| Climate zone (class) | One Köppen–Geiger category, used here as the unit of parameter pooling. | (–) |
| Reclassification | Recomputing a catchment's Köppen–Geiger class from the perturbed monthly climate of a scenario cell. | (–) |
| Baseline class | The Köppen–Geiger class computed from the observed 1981–2010 climate. | class code |
| Destination class | The class a catchment takes in a given scenario cell, which selects the parameter pool under CZIPEF. | class code |
| Class transition | A scenario or decade in which a catchment's class differs from its baseline class. | (–) |
| Physiography | Terrain, soil, land-cover and geological catchment attributes, as distinct from climate attributes. | (–) |
| Aridity | Ratio of mean potential evapotranspiration to mean precipitation; higher values are drier. | (–) |
| Snow fraction | Share of annual precipitation that falls as snow. | (–) |

## 3. Hydrological model and calibration

| Term | Definition | Unit / symbol |
|---|---|---|
| HBV | Hydrologiska Byråns Vattenbalansavdelning: a conceptual bucket-type rainfall–runoff model with snow, soil, groundwater and routing routines. | (–) |
| FC | Maximum soil moisture storage (field capacity) in the soil routine. | mm |
| beta | Shape coefficient that controls how water input is partitioned between runoff and soil storage. | (–) |
| LP | Soil-moisture threshold below which evapotranspiration is reduced. | (–) |
| SFCF | Snowfall correction factor. | (–) |
| TT | Threshold temperature that separates snowfall from rainfall and drives melt. | °C |
| CFMAX | Degree-day factor of snowmelt. | mm °C⁻¹ d⁻¹ |
| k0 | Recession constant of the near-surface upper storage. | d⁻¹ |
| k1 | Recession constant of the upper storage. | d⁻¹ |
| k2 | Recession constant of the lower (groundwater) storage. | d⁻¹ |
| UZL | Threshold storage above which the upper reservoir contributes to runoff. | mm |
| PERC | Maximum percolation from the upper to the lower storage. | mm d⁻¹ |
| MAXBAS | Base length of the triangular routing function that delays and smooths the hydrograph. | d |
| CFR | Fixed refreeze coefficient of the snow routine (an implementation constant, not calibrated). | (–) |
| CWH | Fixed water-holding capacity of the snowpack (an implementation constant, not calibrated). | (–) |
| SP | Snowpack state variable in the snow routine (an implementation constant, not calibrated). | mm |
| Calibration | Fitting model parameters by comparing simulated with observed streamflow over 1981–2010. | (–) |
| Warm-up | A two-year spin-up before the calibration window that initialises the model states. | years |
| Behavioural parameter set | One parameter vector that meets the calibration acceptance criteria; up to 200 are retained per catchment. | parameter set |
| Acceptance criteria | KGE ≥ 0.5 and \|PBIAS\| ≤ 25%, with at least 50 retained behavioural sets. | (–) |
| Parameter ensemble | The retained behavioural sets of a catchment, or the 50 sets drawn from them for each scenario cell. | parameter sets |
| LHS | Latin hypercube sampling: a stratified Monte-Carlo design that divides each parameter range into equiprobable strata. | (–) |
| Split-sample test | A temporal validation that calibrates on 1981–1995 and validates on 1996–2010, and the reverse. | (–) |
| Moving-window recalibration | Recalibrating in overlapping or consecutive 10-year windows to track parameter drift through time. | (–) |
| Gaussian copula | A multivariate distribution that preserves each parameter's marginal distribution and the rank correlation between parameters while keeping every draw inside the parameter bounds. | (–) |
| Rank correlation | Correlation computed on ranks rather than values, used to describe dependence that need not be linear. | (–) |
| KDE | Kernel density estimate: a smoothed estimate of a probability density. Considered here but not used, because it ignores parameter correlation. | (–) |
| Resampling | Drawing new parameter sets from a pool, either directly or through the fitted copula. | (–) |

## 4. Flow indicators and their statistics

| Term | Definition | Unit / symbol |
|---|---|---|
| MAR | Mean annual runoff: mean annual discharge divided by catchment area. The primary indicator. | mm yr⁻¹ |
| LFI | Low-flow index: mean annual minimum flow divided by the mean annual mean flow. A supplementary indicator. | (–) |
| MAMF | High-flow ratio: median annual maximum flow divided by the median annual median flow. A supplementary indicator. | (–) |
| MA_41 | Indicator code for mean annual runoff in the flow-signature scheme of Olden et al. (2003), cited for the MAR definition. | (–) |
| Vulnerable direction | The direction of indicator change that counts as harm: a decrease for MAR and LFI, an increase for MAMF. | (–) |
| Prevalence | The probability that an indicator falls in a given class at a given climate, estimated across the parameter ensemble. | (–) |
| Prevalence crossing | The precipitation multiplier at which the marginal prevalence of C3 crosses 0.5. One of the two threshold estimators. | ΔP (–) |
| Logistic model | A regression of the C3 indicator on precipitation and temperature perturbations, whose 0.5 contour gives the second threshold estimate. | (–) |
| Bias | Model threshold minus observed threshold. Positive bias means the model threshold is higher than observed, so vulnerability is over-reported for MAR. | ΔP (–) |
| Over-reporting | A positive bias for MAR: the model says the catchment becomes vulnerable with less drying than the observed record supports. | (–) |
| Interannual anomaly | A year-to-year deviation from the 1981–2010 mean, used to estimate observed thresholds. | (–) |
| OLS | Ordinary least squares: the straight-line fit used for the SPF-against-CZIPEF scatter. | (–) |
| Slope | Change in the CZIPEF threshold per unit change in the SPF threshold. A slope of 1 means the two agree exactly. | (–) |
| R² | Coefficient of determination: the share of variance in the CZIPEF threshold explained by the SPF threshold. | (–) |
| Spearman ρ | Rank correlation between the model and observed thresholds, used to test whether the ranking of catchments is preserved. | (–) |
| p-value | Probability of a result at least as extreme as observed if the null hypothesis were true. | (–) |
| CI | Confidence interval; the 95% interval is reported unless stated otherwise. | (–) |
| CDF | Cumulative distribution function: the share of the pooled parameter sets at or below a given value, used to compare class pools. | (–) |
| IQR | Interquartile range: the 25th to 75th percentile, used to describe the spread of thresholds. | (–) |

## 5. Sensitivity, attribution and uncertainty

| Term | Definition | Unit / symbol |
|---|---|---|
| PRCC | Partial rank correlation coefficient: the rank correlation between one parameter and an indicator after removing the linear effect of the other parameters. | (–) |
| Sobol index | A variance-based sensitivity measure. The first-order index is the share of output variance explained by one parameter alone; the total index adds its interactions. | (–) |
| CART | Classification and regression tree: a recursive binary partition of the predictors that maximises impurity reduction at each split. Used here as an independent cross-check of the threshold. | (–) |
| Gini impurity | The classification impurity that CART minimises when choosing a split. | (–) |
| Cross-validation | Splitting the data into folds to estimate out-of-sample error; 10-fold is used for the CART fit. | (–) |
| Terminal node | A leaf of the classification tree that assigns a class to the members it contains. | (–) |
| Variance partitioning | Splitting the explained variance of a parameter into climate-only, physiography-only, shared and unexplained fractions. | % |
| Random forest | An ensemble of decision trees used to rank predictor importance by the increase in mean squared error (%IncMSE). | %IncMSE |
| ΔR² | The increase in explained variance when climate-zone membership is added to a physiography-only model. | (–) |
| Bootstrap | Resampling with replacement to estimate the uncertainty of a statistic. | (–) |
| Binomial bootstrap interval | A 5–95% interval obtained by adding binomial noise to the 121 cell-level prevalence estimates (B = 300). Describes sampling noise at fixed parameters. | ΔP (–) |
| Parameter band | The 5–95% range of a threshold when the 50 member sets are resampled with replacement. Describes dependence on which parameter sets were drawn. | ΔP (–) |
| Difference band | The parameter band applied to the SPF–CZIPEF threshold difference. A difference is `resolved` when the band excludes zero. | ΔP (–) |
| Resolvable | A framework difference that is larger than the parameter band around it. | (–) |
| RMSE | Root mean square error between model and observed thresholds. | ΔP (–) |
| MAE | Mean absolute error between model and observed thresholds. | ΔP (–) |
| KS test | Kolmogorov–Smirnov test: compares two distributions. Used to check that the copula reproduces each pool's marginals. | D statistic (–) |

## 6. Model-performance metrics

| Term | Definition | Unit / symbol |
|---|---|---|
| KGE | Kling–Gupta efficiency, 1 − √[(r − 1)² + (β − 1)² + (γ − 1)²]; 1 is perfect. It jointly scores correlation, bias and variability. | (–) |
| KGE components | r = linear correlation between simulation and observation; β = bias ratio (simulated mean / observed mean); γ = variability ratio (simulated CV / observed CV). | (–) |
| NSE | Nash–Sutcliffe efficiency, 1 − Σ(O − S)² / Σ(O − Ō)²; 1 is perfect, 0 equals the observed mean, negative is worse than the mean. Reported as a diagnostic only. | (–) |
| PBIAS | Percent bias: 100 × Σ(O − S) / ΣO. Positive values indicate underestimation of the observed mean. | % |

## 7. Climate and PET

| Term | Definition | Unit / symbol |
|---|---|---|
| PET | Potential evapotranspiration: the atmospheric demand for water, computed here with the Hargreaves equation for every perturbed scenario. | mm d⁻¹ |
| Hargreaves method | A temperature-based PET estimate, PET = 0.0023 (Tmean + 17.8) (Tmax − Tmin)^0.5 Ra. Used in this study. | mm d⁻¹ |
| Hamon method | An alternative temperature-based PET estimate that performed less well in this setting and is not used. | mm d⁻¹ |
| Ra | Extra-terrestrial radiation expressed in water-equivalent depth; varies with latitude and day of year. | mm d⁻¹ |
| Gs | Solar constant. | 0.0820 MJ m⁻² min⁻¹ |
| dr | Inverse relative Earth–Sun distance. | (–) |
| δ | Solar declination angle. | rad |
| ωs | Sunset hour angle. | rad |
| Julian day | Day of the year, 1 to 365. | d |
| CMIP6 | Coupled Model Intercomparison Project Phase 6, the climate-model ensemble behind published Köppen–Geiger projections. | (–) |
| RCP8.5 | Representative Concentration Pathway 8.5, a high-emission scenario used in cited literature. | (–) |
| MOPEX | Model Parameter Estimation Experiment: a US catchment dataset used in cited Budyko time-varying studies. | (–) |
| PUB | Prediction in ungauged basins: transferring calibrated parameters to catchments without records. | (–) |

## 8. Map and figure elements

| Term | Definition | Unit / symbol |
|---|---|---|
| North arrow | The toolkit vector symbol (`north-arrow-2.svg`) that marks true north on every map. Drawn once per multi-panel map when the panels share orientation. | (–) |
| Zebra scale bar | A segmented bar of alternating filled and open blocks with labelled ends (0 and the total), calculated from the map projection and latitude. | km |
| Latitude-corrected aspect | `coord_quickmap()`: a geographic plot whose degree spacing is corrected by the cosine of the mid-latitude. Not a projected CRS. | (–) |
| Parameter band (figure) | The grey vertical and horizontal bars in the threshold scatter, showing the 5–95% parameter band of each threshold. | ΔP (–) |

---

## Notes on usage

- Acronyms are spelled out at first use in the manuscript and are listed here for reference, not as a substitute for the in-text definitions.
- The four singleton-support classes (BSk, Dsa, Dsc, ET) keep their pools in the resampling but are excluded from class-level interpretation; this is a reporting decision, not a property of the data.
- The observed-threshold comparison is a test of directional bias between two related but not identical quantities, not a like-for-like validation. The glossary definition of `bias` reflects that reading.
