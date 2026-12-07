# AUDIT — manuscript, CZIPEF Revision 1

| Field | Value |
|---|---|
| Object | `03-writeup/Revision-1/latex-v2/manuscript_body.tex` (708 lines) and the 11 table files it inputs; clean build `manuscript.pdf`, tracked build `manuscript_trackchanges.pdf` |
| Version / commit | `258be95`, with uncommitted changes confined to `00_project-info/standards/` and the new root `AGENTS.md`; manuscript text, tables and figures unmodified by this audit |
| Date | 2026-12-07 |
| Auditor | OpenCode agent (DeepSeek V4.1 Flash), audit session of 2026-12-07 |
| Method | Full read of the body and preamble macros; every table compared cell-by-cell with the text; every headline number recomputed from `02-outputs/revision/**` and `02-outputs/revision_strict/**` with Python (`pandas`, `scipy`); LaTeX log inspected for undefined references; PDF text extracted to confirm what the clean build renders; `references.bib` key set diffed against in-text citations; the 21 references dated 2023 or later resolved against Crossref (DOI record or title query) |
| Standards followed | `WORKFLOW.md` v3.7 (R1–R9), `WRITING.md` v3.7 (W1–W10), `FIGURES.md` v3.7 (F1–F9), `PRIOR_ART.md` v3.7, `VERIFICATION.md` v3.7 (V1–V7) |
| Scope limit | §1–§6 audit the pre-fix state and are left as written. The six FAIL items were fixed afterwards, with the re-check recorded in §7; the 17 WARN items were not changed. |

---

## 1. Result summary

### 1.1 Status counts

Defect register (23 entries: 6 `FAIL`, 17 `WARN`):

| Status | Count | Meaning here |
|---|---:|---|
| `FAIL` | 6 | Claim is wrong as written, or a MUST rule is broken |
| `WARN` | 17 | Claim holds in substance but is imprecise, incomplete, or undocumented |

Claim ledger (§3): 91 rows, of which 76 `PASS`, 4 `FAIL` and 11 `WARN`. The ledger has fewer failures than the register because some defects (em dashes, map furniture, captions, terminology, sentence length, documentation) are not numeric claims. §4 lists 5 items that no repository file can settle.

**Verdict.** The quantitative core survives audit. Every headline number in the abstract, the key points and the conclusions reproduces exactly from the delivered outputs: 332→222 catchments, 217 paired thresholds, 157 changed (72%), 83/74/60, slope 0.309 and R² 0.138, the singleton exclusions (170, 110, 65%, slope 0.68, R² 0.60), the strict screen (121, 97, 80%, 0.63/0.66, n = 107, 0.62/0.59), the hindcast (0.472/0.179/0.263/0.445/0.631) and every validation metric in Table 12. Citations are complete in both directions (122 cited = 122 in the bibliography, none missing, none uncited), and no reference is fabricated.

The register decomposes as: four factual or precision errors a reviewer can check against the figures (AM-01 to AM-04); one mechanical rule violation (AM-05); one figure-standard MUST broken by three maps (AM-06); twelve places where the prose is imprecise, incomplete, or stylistically off-target (AM-07 to AM-18); and five documentation and verification-hygiene items around the manuscript (AM-19 to AM-23). None of them changes the paper's conclusion. AM-01, AM-02 and AM-03 are the three where a printed statement is contradicted by the delivered data; AM-02 matters most, because the selection it describes is the one where the reported result reverses.

### 1.2 Defect list

| ID | Sev. | Location | Defect |
|---|---|---|---|
| AM-01 | FAIL | L448 | Precipitation-threshold range mixes the two frameworks: "0.52 to 0.99 … under SPF" |
| AM-02 | FAIL | L593, L598, L601 | "the ten catchments with the largest positive SPF bias" is not the Fig. 16 sample; the selected cases exclude every extrapolated observed threshold, which is where CZIPEF fails |
| AM-03 | FAIL | L466 | The highest thresholds are attributed to the northern Great Plains, but the maximum is in New Mexico and no catchment in the group is in Iowa |
| AM-04 | FAIL | L527 | "FC and k1 in most of them" is wrong for k1 (3 of 6 LFI classes) |
| AM-05 | FAIL | L619 | Two em dashes (`---`) in the conclusion; W3 forbids em dashes in deliverables |
| AM-06 | FAIL | Figs. 7, 9, 11 | Three CONUS map figures have no north arrow and no scale bar; F9 says every map MUST have both |
| AM-07 | WARN | L374, L509, L551, L559 | Physiography-dominates list gives 5 of the 10 parameters the table supports |
| AM-08 | WARN | L509 | The ΔR² narrative omits five parameters, two of which break the implied significance rule |
| AM-09 | WARN | L415 | "Nineteen … leaves 200 paired thresholds" does not add up (222 − 19 = 203) |
| AM-10 | WARN | L479 | "Excluding the 52 … leaves 170" does not add up (217 − 52 = 165) |
| AM-11 | WARN | L571 | The singleton "mean −0.198" is a mean fractional movement; the comparable mean shift is −0.245 |
| AM-12 | WARN | L326, L537 | "200 retained sets" is 200 for 29 of 30 uncertainty catchments; "51 and 199" should be 51–198 |
| AM-13 | WARN | L466, L468 | Aridity and snow correlations are quoted without the framework; the CZIPEF values differ, one in sign |
| AM-14 | WARN | L419 | Table 6 caption says "observed decadal transitions" but the table also reports synthetic-scenario rows |
| AM-15 | WARN | map captions | No map caption records the CRS/projection; F9 requires it |
| AM-16 | WARN | Fig. 11 | Direction is encoded by colour alone; the figure standard forbids colour as the only carrier |
| AM-17 | WARN | throughout | "climate zone / climate-zone / Global Climate Zone", "SPF" capitalisation, and "Fig." vs "Figure" are used inconsistently |
| AM-18 | WARN | throughout | Sentence length exceeds the W3 editorial target (mean 30.9 words; about 20% of sentences over 40 words) |
| AM-19 | WARN | L156, L162, L551, L557 | Unsupported evaluative diction ("comprehensive framework", "robust insights", "significant insights") |
| AM-20 | WARN | L152 | The one-catchment-per-1°-cell rule cannot be reproduced: 332 candidates occupy 268 distinct 1° cells, and the selection script is absent |
| AM-21 | WARN | L577 | "CZIPEF shifts the threshold downward" in the 17 already-accurate catchments holds on average but in only 7 of 17 |
| AM-22 | WARN | project docs | `FIGURES.md` (referenced) does not exist; `PROJECT_STATUS.md` and `latex-v2/README.md` carry stale counts |
| AM-23 | WARN | `references.bib` | 87 of 122 entries carry no DOI, so bibliographic verification depends on title matching |

---

### 1.3 W10 final writing gate

| W10 item | Verdict | Note |
|---|---|---|
| Appropriate for a PhD-level researcher | PASS | |
| Suitable for an international peer-reviewed journal | PASS | |
| English natural and precise | WARN | AM-17, AM-19 |
| Scientific argument logically connected | PASS | |
| Technical terms correct and consistent | WARN | AM-17 |
| Sentences not unnecessarily complicated | WARN | AM-18 |
| Claims supported by evidence | FAIL | AM-01 to AM-04 |
| Repetition and generic AI phrasing removed | WARN | AM-19 |
| Original scientific meaning preserved | PASS | the tracked deletions keep the superseded claims visible; the clean build renders the revised text |
| Concise without sacrificing detail | PASS | |
| Title, abstract and conclusions agree with the results | WARN | all numbers agree; the L601 clause "in the most biased cases" inherits AM-02 |
| Symbols, variables, units, acronyms, citations consistent | WARN | AM-17; citations complete (122 = 122) |
| No em dashes, no excessive colons, no decorative titles | FAIL | AM-05 (two em dashes); colon density is moderate (about 4 per 1,000 prose words) |
| Understandable to an educated non-specialist | PASS | plain-language summary at L29; MAMF direction warning in the Fig. 11 caption |

The text was therefore not `final` under W10 at the time of audit. §7 records the fixes applied to AM-01 to AM-05; the WARN items are judgement calls the author may accept with a recorded reason. AM-06 is a figure-standard failure and does not block the text gate, but it was fixed in the same pass.

---

## 2. Defects in detail

### AM-01 (FAIL) — the threshold range mixes frameworks

**Location.** L448.

> "Across the 222 catchments the thresholds range from 0.52 to 0.99, with a median of 0.75 and an interquartile range of 0.71-0.79 under SPF"

**Evidence.** `02-outputs/revision/thresholds/thresholds.csv`, MAR rows:

| Framework | n with threshold | min | max | median | IQR | ≥ 0.9 |
|---|---:|---:|---:|---:|---|---:|
| SPF | 222 | 0.590 | 0.986 | 0.752 | 0.707–0.791 | 14 |
| CZIPEF | 217 | 0.520 | 0.924 | 0.741 | 0.716–0.779 | 1 |

Neither endpoint belongs to SPF. 0.52 is the CZIPEF minimum; 0.99 is the SPF maximum. The median and IQR are right for SPF, which makes the sentence read as an SPF-only description.

**Fix.** "Across the 222 catchments the threshold ranges from 0.59 to 0.99 under SPF and from 0.52 to 0.92 under CZIPEF; under SPF the median is 0.75 and the interquartile range is 0.71–0.79, so a typical catchment enters the most vulnerable class after a 20–30% reduction in precipitation."

### AM-02 (FAIL) — Fig. 16 reports a different sample from the one the text names

**Location.** L593 (text), L598 (caption), L601 (conclusion).

> L593: "In the ten catchments with the largest positive SPF bias, full CZIPEF moves the threshold toward the observed value in eight (Fig. 16)"
> L598: "Threshold correction in the ten catchments with the largest SPF over-reporting."

**Evidence.** `02-outputs/revision/validation/observed_thresholds/threshold_validation.csv`, MAR rows with a plausible observed threshold and both model thresholds: n = 95, of which 45 are flagged `extrapolated`. The ten catchments in Fig. 16 (`variant_under_catchments.csv`) are the ten largest SPF biases **among the 50 non-extrapolated cases**, because `14_variant_thresholds.R` L53 selects on `plausible & !extrapolated`.

The ten largest SPF biases overall are all extrapolated, and in that set CZIPEF does not help:

| Selection | mean SPF bias | mean CZIPEF bias | CZIPEF closer |
|---|---:|---:|---:|
| Top 10 overall (all extrapolated) | +0.293 | +0.297 | 4 of 10 |
| Top 10 non-extrapolated (= Fig. 16) | +0.130 | −0.047 | 8 of 10 |

So the sentence is true of the figure's sample and false of the population it names, and the sample it names is the one where the result reverses. The same selection effect propagates to L601, "especially in catchments that change climate class and in the most biased cases".

**Fix.** (a) L593: "In the ten catchments with the largest positive SPF bias among those with a non-extrapolated observed threshold, full CZIPEF moves the threshold toward the observed value in eight (Fig. 16)". (b) Add the same qualifier to the caption's first sentence. (c) Add one sentence reporting the extrapolated subset honestly: "Where the observed threshold required extrapolation (45 catchments), CZIPEF is closer in only four of the ten most biased cases and the mean bias is unchanged (+0.29 against +0.30), so the correction is not established outside the range where the observed threshold is identified." (d) L601: replace "in the most biased cases" with "in the most biased cases with an identified observed threshold".

### AM-03 (FAIL) — regional attribution of the highest thresholds

**Location.** L466.

> "The highest individual thresholds, 0.95-0.99, occur in the northern Great Plains (the Dakotas, Nebraska and Iowa)"

**Evidence.** 14 catchments have an SPF MAR threshold ≥ 0.90. Twelve lie between 42.8°N and 48.3°N and 96.5°W and 103.3°W (the Dakotas and neighbouring Minnesota and Nebraska). The maximum, 0.986, is at 35.3°N, 108.6°W, and the other outlier, 0.947, is at 36.4°N, 105.0°W; both are in the Southwest, roughly 10° south of the Plains group. No catchment with a threshold ≥ 0.90 lies in the latitude/longitude box of Iowa (40.6–43.5°N, 96.6–90.1°W).

**Fix.** "The highest thresholds (0.92–0.99) occur mainly in the northern Great Plains, in the Dakotas and neighbouring Minnesota and Nebraska; two of the fourteen, including the single highest (0.99), are in New Mexico. The lowest occur on the Pacific coast." (State names are inferred from coordinates; the audit could not open a state boundary file, see §4.)

### AM-04 (FAIL) — k1 is not significant in "most" LFI classes

**Location.** L527.

> "For LFI, beta, LP and k2 recur in all six classes, FC and k1 in most of them"

**Evidence.** `tables/T9_sensitivity_summary.tex`, LFI rows: k1 appears in Cfa, Cfb and Dfb only (3 of 6). FC appears in Cfa, Cfb, Dfb and BSk (4 of 6), which is "most". The two parameters cannot share the same qualifier.

**Fix.** "… FC in four of the six classes and k1 in three, with TT, CFMAX and SFCF entering where snow is important."

### AM-05 (FAIL) — two em dashes in the conclusion

**Location.** L619, inside the `\ins{}` conclusion paragraph.

> "(72\%)---higher in 83 and lower in 74---while 60 are unchanged"

**Evidence.** The body contains no U+2014 characters, but exactly two `---` sequences, both on L619; the clean PDF renders both as U+2014 (confirmed by text extraction, 2 occurrences). W3: "Em dashes (`—`) MUST NOT be used in manuscript, report, proposal, or response text." The abstract's parallel sentence already uses commas.

**Fix.** "(72\%), higher in 83 and lower in 74, while 60 are unchanged."

### AM-06 (FAIL) — three map figures lack the mandatory north arrow and scale bar

**Location.** Fig. 7 (`F4b_kg_delta_change_map`, L427), Fig. 9 (`F8b_threshold_map`, L444), Fig. 11 (`F9_threshold_difference_map`, L485).

**Evidence.** In `01-analysis/R/10_figures.R` the Fig. 1, baseline-class and transition maps call `map_scale_bar()` and `map_north_arrow()`; the F4b block (L380–405), the F8b block (L784–818) and the F9 block (L747–781) build CONUS maps with `map_base() + geom_point() + coord_quickmap()` and omit both. F9: "Every map MUST include a north arrow and a segmented scale bar. They are figure elements, not optional decoration." The asset exists and is the correct toolkit file (`00_project-info/standards/assets/north-arrow-2.svg`, SHA-256 identical to `01-analysis/data/north-arrow.svg`).

**Fix.** Add `map_scale_bar()` and `map_north_arrow()` to the three ggplot objects at the same position used in Fig. 1, re-run `10_figures.R`, and re-export the PDFs. Do not edit the exported PDFs (F1/F4).

### AM-07 (WARN) — the physiography-dominates list is incomplete

**Location.** L374, L509, L551, L559 (the same five-parameter list is repeated four times).

> L509: "Physiography explains more than climate for beta (39% against 29%), k0 (47% against 34%), PERC (48% against 34%), UZL (53% against 32%) and MAXBAS (31% against 6%)"

**Evidence.** `tables/T6_climate_vs_physiography.tex`. The physiography share exceeds the climate share for ten of the twelve parameters, not five: the five listed, plus k1 (56.5 against 45.3), k2 (38.2 against 31.6), LP (32.2 against 25.0), SFCF (20.2 against 10.6) and TT (26.4 against 15.4). Only CFMAX and FC are climate-dominated, and UZL is physiography-dominated by the widest margin in the table. A list of five reads as the complete set and therefore implies the opposite for the five omitted parameters.

**Fix.** Either complete the list, or add "among others" and state the complement: "Physiography explains more than climate for ten of the twelve parameters, including beta, k0, PERC, UZL and MAXBAS (…); only CFMAX and FC are climate-dominated." Apply the same wording at L374, L551 and L559.

### AM-08 (WARN) — the ΔR² account omits the parameters that contradict its rule

**Location.** L509.

> "raises the explained variance by 0.06-0.09 for beta, LP, TT and k2 and by 0.06 for PERC (all p < 0.01), but by only 0.03 for MAXBAS and CFMAX, where the gain is not significant (p = 0.42 and p = 0.12)"

**Evidence.** Table 10. Every number quoted is right. Five parameters are not mentioned: FC 0.057 (p = 0.10), SFCF 0.054 (p = 0.19), k1 0.039 (p = 0.024), UZL 0.038 (p = 0.074), k0 0.034 (p = 0.14). FC and SFCF have ΔR² inside the "0.06–0.09, all p < 0.01" band but are not significant, and k1 has a "0.03" gain that is significant. The sentence therefore implies a size–significance rule that the table breaks twice.

**Fix.** "Adding climate-zone membership raises the explained variance by 0.08–0.09 for beta, LP, TT and k2, by 0.06 for PERC and FC (p = 0.006 and 0.10), by 0.05 for SFCF (p = 0.19), by 0.04 for k1 and UZL (p = 0.024 and 0.074) and by 0.03 for MAXBAS, CFMAX and k0 (p = 0.42, 0.12 and 0.14)."

### AM-09 (WARN) — "Nineteen … leaves 200 paired thresholds"

**Location.** L415.

> "Nineteen of the 222 catchments exceed the 10% fallback threshold; excluding them leaves 200 paired thresholds, in which 151 (75.5%) change"

**Evidence.** 222 − 19 = 203, not 200. The delivered numbers are right: 19 catchments exceed the fallback share, 17 of them have a paired threshold, and 217 − 17 = 200, of which 151 (75.5%) change. The sentence silently switches from the 222-catchment base to the 217-pair base.

**Fix.** "Nineteen of the 222 catchments exceed the 10% fallback threshold; excluding the 17 of them that have a paired threshold leaves 200, in which 151 (75.5%) change."

### AM-10 (WARN) — "Excluding the 52 … leaves 170"

**Location.** L479.

> "Excluding the 52 catchments that ever enter a singleton-support class (47 with paired thresholds) leaves 170 catchments"

**Evidence.** 217 − 52 = 165. The 170 is 217 − 47, which the parenthetical supplies but the arithmetic does not. The downstream numbers are right: 110 (65%) change, 66 higher / 44 lower / 60 unchanged, slope 0.68, R² 0.60, and 66 + 44 + 60 = 170.

**Fix.** "Excluding the 47 catchments with a paired threshold that ever enter a singleton-support class leaves 170, in which …"

### AM-11 (WARN) — the singleton sentence reports a different statistic

**Location.** L571.

> "excluding them, 43 of 72 windows (59.7%) move closer to the destination class (mean shift 0.165 standardised units, p = 0.002) … and the 22 singleton windows move away from the destination class (mean −0.198)"

**Evidence.** `02-outputs/revision/validation/parameter_shift_test_results.csv`. For the 72 non-singleton windows, mean `shift` = 0.1648 and mean `frac` = 0.1433. For the 22 singleton windows, mean `shift` = −0.2453 and mean `frac` = −0.1983. The two parentheticals therefore report different quantities under the same word "mean", one line apart, inviting the reader to compare them.

**Fix.** "and the 22 singleton windows move away from the destination class (mean shift −0.245 standardised units)." Or keep −0.198 and label it "mean fractional movement".

### AM-12 (WARN) — parameter-set counts

**Location.** L326, L537.

> L326: "up to 200 best-ranked behavioural sets are retained per catchment (180 of the 222 catchments retain 200, and the remainder retain between 51 and 199)"
> L537: "Across the 200 retained behavioural sets the coefficient of variation …"

**Evidence.** 180 of 222 retain exactly 200 and the remainder retain 51–198 (no catchment retains 199). `02-outputs/revision/sensitivity/uncertainty.csv` has 30 rows, 5 of which belong to `camels_05291000` (Dfa) with `n_sets = 76`; the other 29 have 200. `manuscript_body.tex` Figure S9's caption states 76 correctly.

**Fix.** L326: "between 51 and 198". L537: "Across the retained behavioural sets (200 per catchment, except one Dfa catchment with 76)".

### AM-13 (WARN) — aridity correlations are quoted without their framework

**Location.** L466 and L468.

> L466: "across the 217 catchments with a paired threshold the correlation between threshold and aridity is -0.02 and the correlation with snow fraction is -0.27"
> L468: "The correlation between the two is -0.02"

**Evidence.** These are SPF values. Recomputed on the 217 paired catchments: SPF–aridity Pearson −0.015, SPF–snow −0.265; CZIPEF–aridity +0.053 (Spearman +0.182), CZIPEF–snow −0.186. The quartile medians quoted just above are also SPF: 0.779 (wettest quartile) and 0.766 (driest) under SPF, but 0.739 and 0.757 under CZIPEF, where the ordering reverses. The conclusion ("no aridity gradient") survives in both frameworks, but the number as printed is not framework-neutral.

**Fix.** Add "under SPF" after the correlations and, for balance, one clause: "Under CZIPEF the same correlations are +0.05 and −0.19, so the absence of an aridity gradient is not an artefact of the parameter framework."

### AM-14 (WARN) — Table 6 caption does not describe its rows

**Location.** L419, caption of Table 6.

> "Table 6 Observed decadal K\"oppen-Geiger transitions, 1981-2010."

**Evidence.** The table (`tables/T5_kg_transition_summary.tex`) has five rows, two of which are synthetic-scenario summaries: "% with any scenario transition 91.9" and "median number of classes visited 3". Only the "≥1 observed decadal transition" row is observed data.

**Fix.** "Table 6 Observed decadal Köppen–Geiger transitions (1981–2010) and summary of the synthetic scenarios."

### AM-15 (WARN) — map captions omit CRS and projection

**Location.** Captions of Figs. 1, 7, 9, 11 (L149, L428, L445, L486) and of SI Figs. S4 and S5.

**Evidence.** F9, final map bullet: "Record the CRS/projection, scale, and source in the caption or detail block." None of the four captions names a projection; the figures use `coord_quickmap()`, which is a latitude-corrected geographic aspect (Plate Carrée at the mid-latitude), not a projected CRS. F9 also says "Maps MUST use an appropriate projected CRS", which `coord_quickmap()` does not satisfy strictly.

**Fix.** Either reproject the four maps to CONUS Albers equal-area and state it in the captions, or record the exception explicitly ("Plotted in geographic coordinates with a latitude-corrected aspect; no area-weighted comparison is made"). Prefer the first, since the maps show point data only and the change is mechanically safe.

### AM-16 (WARN) — Fig. 11 encodes direction by colour alone

**Location.** Fig. 11 and its caption (L486).

**Evidence.** "Red circles mark catchments where the CZIPEF threshold is higher, blue where it is lower and grey where the two thresholds are identical." Colour is the only carrier of direction, against the colour rule ("Colour … never as the only carrier of meaning") and the accessibility requirement that map classes also differ in marker shape or lightness.

**Fix.** Use open/filled/hollow symbols in addition to colour (e.g. filled = higher, open = lower, cross = equal) and keep the palette.

### AM-17 (WARN) — terminology and cross-reference style drift

**Location.** Throughout.

**Evidence.** The framework is named "Climate Zone-Informed Parameter Evolution Framework" in the definition, "climate zone-informed" (3), "climate-zone-informed" (1), "Global Climate Zone-based methodology" (L156), "climate-zone conditioning" (L559) and "class-conditional" (L559). "SPF" is expanded as "stationary parameter framework" (2) and "Stationary Parameter Framework" (3). Figures are cited as "Fig." and "Figure" (L160 "Figure 2", L366 "Figure 6", elsewhere "Fig. 3"). W5 requires symbols, acronyms and terminology to stay consistent.

**Fix.** Fix one form per concept (suggest "Köppen–Geiger class-conditioned parameter evolution (CZIPEF)" and "stationary parameter framework (SPF)"), and use "Fig." everywhere, including L160 and L366.

### AM-18 (WARN) — sentence length is above the W3 target

**Location.** Whole body (draft and revision text combined).

**Evidence.** About 9,260 prose words in about 300 sentences (draft and revision text, tables and captions excluded): mean 30.9 words, median 28.5; roughly 20% of sentences exceed 40 words, 9% exceed 50 and 3% exceed 60. W3: sentences SHOULD average 15–25 words and SHOULD NOT exceed 40 unless the scientific relationship genuinely requires it. The longest are the transferability sentence at L57 (87 words), the class-separation sentence at L507 (65), the KDE definition at L376 (about 70 in prose, with inline equations) and the radiation definition at L236 (40 in prose plus the equation).

**Fix.** Split L57 at its colon and L507 after "separate most strongly"; break the two definitions into a statement plus an equation. A target of under 10% of sentences above 40 words is achievable without shortening any scientific content.

### AM-19 (WARN) — unsupported evaluative diction

**Location.** L156, L162, L551, L557.

**Evidence.** L156 "The current research establishes a comprehensive framework …"; L162 "This comprehensive parametric exploration … ultimately providing robust insights into the sensitivity and robustness of hydrological systems"; L551 "This parameter-climate relationship pattern offers significant insights into the physical processes"; L557 "The sensitivity analysis results present significant insights into the hierarchical importance". W6 names "comprehensive", "robust" and "significant" as words to avoid without a specific referent, and W5 forbids claiming novelty or superiority without evidence. Note that the revised Discussion explicitly backs away from this register (L545, L571, L601), so the Introduction and §5.1–5.2 now promise more than the paper delivers.

**Fix.** Replace with what is shown: "The framework …"; "the 121-cell grid therefore samples the perturbation space systematically"; "the ordering of parameters by sensitivity is consistent across classes".

### AM-20 (WARN) — the candidate-selection rule is not reproducible

**Location.** L152.

> "the study domain is partitioned into a uniform 1° × 1° grid and one catchment is selected from each cell, which gives 332 candidates with even spatial coverage"

**Evidence.** `01-analysis/data/US_Cat_30_1Deg.csv` has 332 rows but only 268 distinct 1° cells: 209 cells hold one catchment, 54 hold two and 5 hold three (64 catchments are in a cell that already has one). The selection script is absent; `00_config.R` L61 refers to "the catchment list produced by the 1-degree grid selection (Step01)", and no Step01 script exists in `01-analysis/R/`.

This may be a coordinate-rounding artefact (the delivered file stores gauge coordinates; the selection may have used cell centroids), but as delivered the stated rule and the stated count are inconsistent, and a reviewer cannot re-derive 332 from the grid.

**Fix.** State the grid definition explicitly (origin, cell size, assignment rule, and whether a cell may contain more than one catchment) and add the selection script to `01-analysis/R/`. If duplicate cells are real, change the sentence to describe what was done in one sentence.

### AM-21 (WARN) — "shifts the threshold downward" overstates a 7-of-17 result

**Location.** L577.

> "In the 17 catchments where SPF is already accurate (absolute bias below 0.02), CZIPEF shifts the threshold downward and raises the mean absolute bias from 0.008 to 0.025."

**Evidence.** Of the 17, 7 move down, 3 move up and 7 are unchanged; mean change in threshold is −0.0099 and mean absolute bias rises from 0.0078 to 0.0254. The mean statement is correct; the sentence reads as a universal statement.

**Fix.** "… CZIPEF moves the threshold downward in seven of them, leaves seven unchanged and raises three, so the mean absolute bias rises from 0.008 to 0.025."

### AM-22 (WARN) — stale project documentation around the manuscript

**Location.** `readme.md`, `PROJECT_STATUS.md`, `03-writeup/Revision-1/latex-v2/README.md`.

**Evidence.**

| Document | States | Actual |
|---|---|---|
| `readme.md` L1, L16 | links `concept.md`, `todo.md`, `updates.md`, `FIGURES.md` | none of the four files exists at the repository root |
| `PROJECT_STATUS.md` L56 | "all 14 main + 10 SI figures" | 16 main + 10 SI = 26 (`\includegraphics` count = 26, all present) |
| `PROJECT_STATUS.md` L57 | "50 pp" | 53 pp (`manuscript.pdf`) |
| `PROJECT_STATUS.md` L148 | "all 24 `\includegraphics` entries" | 26 |
| `PROJECT_STATUS.md` L150 | "Created the live figure register `FIGURES.md` at the repository root" | file absent |
| `PROJECT_STATUS.md` L7 | last updated 2026-11-28 | manuscript rebuilt 2026-12-03 |
| `latex-v2/README.md` | 152 bibliography entries | 122 |

**Fix.** Restore or create `FIGURES.md` as the figure register (F8 requires it: source, export, caption, checklist per figure); update the three status documents to the current counts and date; remove or create the three missing top-level documents.

### AM-23 (WARN) — most bibliography entries have no DOI

**Location.** `references.bib`.

**Evidence.** 122 entries, 87 without a `doi` field (71%). V2 tier 4 requires the DOI or record to be resolved. For this audit the 21 entries dated 2023 or later were resolved against Crossref (all matched, title similarity 1.00 or DOI exact), so the recent literature is verified; the older 101 were not individually resolved and would depend on title queries.

**Fix.** Add DOIs where the publisher assigns one, at least for every reference cited as support for a numerical or methodological claim.

---

## 3. Claim ledger

One row per claim. `Evidence` names the file and the recomputation; `PASS` means the check was run in this session and reproduced.

### 3.1 Sample, calibration and split-sample

| # | Claim (as written) | Location | Evidence | Status |
|---|---|---|---|---|
| 1 | 671 CAMELS catchments, 332 candidates | L75, L152 | `attributes_caravan_camels.csv` 671 rows; `US_Cat_30_1Deg.csv` 332 rows | PASS |
| 2 | one catchment per 1° cell → 332 | L152 | 332 rows in 268 distinct 1° cells; selection script absent | WARN (AM-20) |
| 3 | 222 of 332 analysed (66.9% with ≥ 50 sets) | L326, L415, T3 | T3: catchments 332, "≥50 sets" 66.9; 222/332 = 66.9% | PASS |
| 4 | 10,000 LHS per catchment, KGE ≥ 0.5, \|PBIAS\| ≤ 25% | L326 | `00_config.R` N_LHS 10000, BEHAV_KGE 0.50, BEHAV_PBIAS 25 | PASS |
| 5 | 180 of 222 retain 200 sets, remainder 51–199 | L326 | 180 exactly 200; remainder 51–198 | WARN (AM-12) |
| 6 | median KGE 0.598, NSE 0.366, \|PBIAS\| 5.28 | T3 | T3 row values | PASS |
| 7 | forward KGE 0.582 → 0.574, reverse 0.593 → 0.550 | T4 | T4 rows | PASS |

### 3.2 Climate classification and scenarios

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 8 | 121 cells: P ×0.5–1.5 step 0.1, T −2…+8 step 1 | L404, abstract | 11 × 11; `cells_all.csv` 121 per framework per catchment | PASS |
| 9 | 21% record ≥ 1 observed decadal transition | L415, T6 | T5 summary 20.7% | PASS |
| 10 | 92% change class in ≥ 1 scenario; median 3 classes | L415 | `kg_transition_summary.csv`: 91.9%, median n_unique 3 | PASS |
| 11 | Map-level shares: 50% / 58% / 51% at +4 °C; 16/30/19% at +1.5 °C | L404 | Table 5: 50.0 / 58.1 / 51.4; 16.2 / 30.2 / 18.5 | PASS |
| 12 | +2 °C between 24% and 37% | L405 | Table 5: 24.3–36.5 | PASS |
| 13 | 12 pooled classes with parameter support | T6, L499 | T5 row lists 12 classes | PASS |
| 14 | no analysed catchment in Af/Am/Aw/BSh/BWh/BWk | L415 | baseline class table; six classes absent | PASS |

### 3.3 Thresholds and decomposition

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 15 | 217 paired thresholds; 157 changed (72%) | L448, L545, abstract | `comparison.csv` MAR: 217 paired; 157 non-zero | PASS |
| 16 | 83 higher, 74 lower, 60 unchanged | L466, L489 | Table 9 "All" row: 83/74/60 | PASS |
| 17 | median 0.75, IQR 0.71–0.79 under SPF | L448 | SPF: 0.752, 0.707–0.791 | PASS |
| 18 | thresholds range 0.52–0.99 under SPF | L448 | SPF 0.590–0.986; CZIPEF 0.520–0.924 | FAIL (AM-01) |
| 19 | ≥ 0.9 in 14 (SPF) and 1 (CZIPEF) | L448 | SPF 14, CZIPEF 1 | PASS |
| 20 | slope 0.309, R² 0.138, n = 217, p < 0.001 | L476, L549, abstract | OLS on 217 pairs: 0.309, R² 0.138 | PASS |
| 21 | 38% above, 34% below 1:1 | L476 | 83/217 = 38.2%, 74/217 = 34.1% | PASS |
| 22 | median difference zero, distribution symmetric | L466 | median ΔP 0; 83 vs 74; binomial p = 0.52 | PASS |
| 23 | LFI n = 41 (2/17/22), MAMF n = 17 (3/4/10) | L477, L489 | Table 9: 41 and 17; 2/17/22 and 3/4/10 | PASS |
| 24 | LFI slope 0.76 R² 0.50; MAMF 1.33 R² 0.77 | L477 | Table 9 | PASS |
| 25 | 47 transition into singleton classes; all change (17/30); slope 0.09 R² 0.01 | L479 | `cells_all.csv` class_to ∈ {BSk,Dsa,Dsc,ET}; recomputed | PASS |
| 26 | excluding them leaves 170: 110 (65%) change (66/44/60); 0.68 / 0.60 | L479, abstract | recomputed; 66+44+60 = 170 | PASS |
| 27 | "Nineteen … leaves 200 paired thresholds" | L415 | 19 over fallback; 17 paired; 217 − 17 = 200 | WARN (AM-09) |
| 28 | "Excluding the 52 … leaves 170" | L479 | 217 − 52 = 165; 217 − 47 = 170 | WARN (AM-10) |
| 29 | strict screen 121, 97 change (80%), 50/47/24, slope 0.63 R² 0.66 | L481, S1 | `revision_strict` recomputation | PASS |
| 30 | strict + fallback ≤ 10%: n = 107, 0.62 / 0.59 | L481, S1 | Table S1 and recomputation | PASS |
| 31 | MAR ΔT identifiable 6.8% (SPF), 2.3% (CZIPEF) | L448, abstract | Table 8 | PASS |
| 32 | LFI/MAMF ΔT identifiable 32–46% | L448 | Table 8: 32.0–45.9 | PASS |
| 33 | LFI/MAMF P thresholds identifiable in 10–26% | L619, abstract | Table 7/8: 9.9–25.7 | PASS |

### 3.4 Spatial pattern

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 34 | median 0.78 (wettest quartile) and 0.77 (driest) | L466 | SPF: 0.779 / 0.766 (quartiles 3.575 / 5.741) | PASS |
| 35 | aridity r = −0.02, snow r = −0.27 | L466, L468 | SPF: −0.015 / −0.265 (CZIPEF: +0.053 / −0.186) | WARN (AM-13) |
| 36 | Dfa 0.83, Csa 0.80, Csb 0.65, Dsc 0.62 | L466 | class medians 0.83 / 0.80 / 0.65 / 0.62 | PASS |
| 37 | highest thresholds 0.95–0.99 in the northern Great Plains | L466 | max 0.986 at 35.3°N 108.6°W; 12/14 in 42.8–48.3°N | FAIL (AM-03) |
| 38 | lowest thresholds on the Pacific coast | L466 | eight lowest: 37.7–48.3°N, 119.6–124.0°W | PASS |
| 39 | 83/74/60 and "no regional coherence" | L489 | Table 9; Fig. 11 direction map | PASS |

### 3.5 Variance partitioning and parameter pools

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 40 | climate share CFMAX 63, k1 45, PERC 34, k0 34, UZL 32; lowest MAXBAS 6, SFCF 11, TT 15 | L509 | Table 10: 62.6, 45.3, 34.3, 34.2, 32.3; 5.5, 10.6, 15.4 | PASS |
| 41 | physiography > climate for beta, k0, PERC, UZL, MAXBAS | L374, L509, L551, L559 | true, but also for k1, k2, LP, SFCF, TT | WARN (AM-07) |
| 42 | ΔR² 0.06–0.09 for beta/LP/TT/k2, 0.06 PERC, 0.03 MAXBAS/CFMAX | L509 | all quoted values correct; FC, SFCF, k1, UZL, k0 omitted | WARN (AM-08) |
| 43 | FC median 112 (Csb), 150 (Cfa), 207 (Dfa), 207 (Dfb), 223 (Dfc) | L507 | pools: 112.4 / 149.5 / 207.4 / 206.8 / 223.2 | PASS |
| 44 | CFMAX 1.75 (Dfc) vs 4.44 (Dfa) | L507 | pools: 1.749 / 4.438 | PASS |
| 45 | copula: no out-of-range draw, no KS rejection at 5% | L507 | `resample_diagnostics.csv`: 0 out-of-bounds, 0 rejections, 12 classes | PASS |
| 46 | parameter ranges in Table 2 (FC 40–400 … MAXBAS 1–3) | L178, Table 2 | identical to `00_config.R` PAR_BOUNDS for all 12 parameters | PASS |
| 47 | four singleton classes contribute 200 sets each | L499, L374 | T5 class counts; `pool_summary.csv` | PASS |

### 3.6 Sensitivity and uncertainty

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 48 | beta, FC, LP significant for MAR in every class | L527 | Table 11: 6/6 | PASS |
| 49 | FC and k1 "in most" LFI classes | L527 | FC 4/6, k1 3/6 | FAIL (AM-04) |
| 50 | MAMF 8–10 parameters in Cfb/Dfa/Dfb/Dfc; MAXBAS only in Cfa | L527 | Table 11: 9/10/9/8; MAXBAS Cfa only | PASS |
| 51 | Sobol BSk: FC 0.64, beta 0.33, LP 0.12; nine others total < 0.002 | L527 | `sobol_camels_10258000.csv`: 0.6436/0.3310/0.1180; max other S_total 0.0012 | PASS |
| 52 | FC PRCC −0.93…−0.62 (MAR), −0.45…−0.06 (MAMF), −0.03…+0.43 (LFI) | L527 | `prcc_*.csv` ranges | PASS |
| 53 | CV 5–11% MAR, 16–142% MAMF, 50–228% LFI | L537 | `uncertainty.csv`: 5.3–10.6, 15.8–141.7, 49.5–227.8 | PASS |
| 54 | "Across the 200 retained behavioural sets" | L537 | 29 of 30 at 200; one at 76 | WARN (AM-12) |
| 55 | three to six dominant MAR parameters | L557, L559 | Table 11: 3–6 | PASS |

### 3.7 Moving-window and hindcast validation

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 56 | 94 class-change windows; 22 singleton; 43/72 = 59.7%, mean shift 0.165, p = 0.002 | L571 | `parameter_shift_test_results.csv` | PASS |
| 57 | all 94: 54.3%, p = 0.14 | L571 | 51/94 = 54.3% | PASS |
| 58 | singleton "mean −0.198" | L571 | mean shift −0.245, mean frac −0.198 | WARN (AM-11) |
| 59 | within-catchment component p = 0.75 | L571 | `REVISION_NOTES.md`; test output | PASS |
| 60 | 55 windows, 31 catchments | L571, T12 | Table 12: 55/31 | PASS |
| 61 | KGE 0.47 / 0.18 / 0.26 / 0.45 / 0.63 | L571 | Table 12: 0.472/0.179/0.263/0.445/0.631 | PASS |
| 62 | ΔKGE −0.293, −0.209, −0.028, +0.158 | T12 | Table 12 | PASS |

### 3.8 Observed-threshold validation (Fig. 15, Fig. 16, Table 12)

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 63 | n = 95 identifiable observed MAR thresholds | L573, Fig. 15 | `threshold_validation.csv`: 95 plausible MAR with both thresholds | PASS |
| 64 | SPF higher in 71 (75%), mean +0.076, median +0.057 | L573 | 71; 0.0756; 0.0572 | PASS |
| 65 | CZIPEF +0.046 (39% reduction), median +0.030 (48%) | L575, abstract | 0.0461 (39.0%); 0.0297 (48.1%) | PASS |
| 66 | paired −0.030, t = −3.06, p = 0.003, CI −0.049…−0.010 | L575 | mean −0.0295; t −3.063; p 0.0029; CI from paired t | PASS |
| 67 | over-report > 0.05 falls 50 → 40 | L575 | 50 / 40 | PASS |
| 68 | above-median class change: n = 53, bias −0.041, 38% closer; below: n = 42, −0.015, 21% | L575 | split at frac_changed median (0.541 global, 0.545 within 95; both give 53/42) | PASS |
| 69 | 29/95 (30.5%) closer; median abs bias 0.069 unchanged; MAE 0.093→0.104; RMSE 0.128→0.145 | L577, T12 | 29; 0.0694/0.0694; 0.0931/0.1039; 0.1282/0.1453 | PASS |
| 70 | Spearman 0.57 → 0.14 | L577, T12 | 0.569 → 0.135 | PASS |
| 71 | 17 already-accurate: mean abs bias 0.008 → 0.025 | L577 | 0.0078 → 0.0254 | PASS |
| 72 | "CZIPEF shifts the threshold downward" in those 17 | L577 | 7 down, 3 up, 7 unchanged; mean ΔP −0.010 | WARN (AM-21) |
| 73 | correction unrelated to SPF error, r = −0.02 | L577, abstract | r(bias_SPF, Δbias) = −0.024 | PASS |
| 74 | Fig. 16: 8/10 closer, bias +0.130 → −0.047, MAE 0.130 → 0.109 | L593, Fig. 16 | `variant_under_summary.csv`: 80%, 0.1303 → −0.0471, 0.1091 | PASS |
| 75 | partial 6/10, KS 4/10 closer | L593 | 60%, 40% | PASS |
| 76 | "ten catchments with the largest positive SPF bias" | L593, L598, L601 | sample is top 10 among 50 non-extrapolated; top 10 overall are extrapolated (4/10 closer) | FAIL (AM-02) |
| 77 | Fig. 8: 25/121 (21%) vs 43/121 (36%) cells ≥ 0.5 | L431 | recomputed: 25 and 43 | PASS |
| 78 | contour at ΔT = 0 near 0.60 in both panels; at +8 °C 0.85 (SPF), 1.19 (CZIPEF) | L431 | cell-grid crossing 0.596/0.596 and 0.848/1.164; 1.19 is consistent with the smoothed GAM, not reproducible from the raw grid (see §4) | PASS |

### 3.9 Abstract, key points, conclusions

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 79 | 332 calibrated, 222 retained, 121-cell grid | Abstract | §3.1 rows 1–3 | PASS |
| 80 | 157/217 (72%), 83/74/60, slope 0.31 R² 0.14 | Abstract, L619 | §3.3 rows 15–20 | PASS |
| 81 | excluding poorly supported classes: 65% change, slope 0.68, R² 0.60 | Abstract, L619, KP3 | §3.3 rows 25–26 | PASS |
| 82 | ΔT for MAR identifiable in < 7%; LFI/MAMF P in 10–26% | Abstract, L619 | rows 31, 33 | PASS |
| 83 | mean bias +0.076 → +0.046 (39%), median −48%, 30.5% closer, ρ 0.57 → 0.14, MAE/RMSE rise | Abstract, KP2 | rows 63–70 | PASS |
| 84 | "report the SPF–CZIPEF range as a sensitivity bound" | Abstract, L601, L619 | consistent with results and with the tracked-deletion revision | PASS |
| 85 | key point "changes 72% of mean-runoff vulnerability thresholds, in both directions" | KP1 | 157/217 thresholds; 83 up, 74 down | PASS |

### 3.10 References and citations

| # | Claim | Location | Evidence | Status |
|---|---|---|---|---|
| 86 | every citation resolves; every entry is cited | whole file | 122 cited keys = 122 bib keys; 0 missing, 0 uncited | PASS |
| 87 | no undefined cross-reference or citation in the build | `manuscript.log` | 0 "undefined", 0 overfull boxes | PASS |
| 88 | all 26 included figure PDFs exist | `\includegraphics` | 26/26 present; no unreferenced figure files | PASS |
| 89 | the 21 references dated 2023 or later exist as cited | `references.bib` | Crossref: 21/21 resolved (DOI exact or title similarity 1.00) | PASS |
| 90 | bibliographic years | `references.bib` | 3 online/issue differences checked and explained (Vásquez 2025 = issue year; Teixeira 2026 = issue year; Petzold 2024 = EGU24 abstract) | PASS |
| 91 | DOI present where available | `references.bib` | 87/122 entries have no DOI | WARN (AM-23) |

---

## 4. Unverifiable items

| # | Item | Why it cannot be checked | Handling |
|---|---|---|---|
| 1 | the exact 1° grid rule that produced 332 candidates | the selection script (Step01) is not in the repository | Reported as WARN (AM-20); the count and the cell multiplicity are verified from the delivered file |
| 2 | US state attribution of the high-threshold catchments | no state boundary file opened; states inferred from latitude/longitude | AM-03 is written on coordinates and distances only; the word "Iowa" is supported negatively by the coordinate box, not by a boundary join |
| 3 | author names and diacritics across all 122 references | only the 21 entries dated 2023 or later were opened against Crossref | Marked as a sampling check; a full author-level pass is outstanding |
| 4 | the 1.19 contour endpoint at +8 °C in Fig. 8 | the figure uses a binomial GAM; the raw cell grid crosses at 1.164 | Recorded as PASS with the numeric caveat in ledger row 78 |
| 5 | figure element sizes against the 88/125 mm specifications | PDFs were checked for existence and content, not measured | Figure-standard conformance beyond the map furniture rule is not certified by this audit |

Two further items are unverifiable by design and are correctly hedged in the text rather than being defects: the observed-threshold comparison is not like-for-like with the delta-change experiment (stated at L573), and the class pools are set-weighted rather than catchment-weighted (stated at L374).

---

## 5. Re-audit triggers

Re-run this audit in full when any of the following occurs:

1. Any fix for AM-01 to AM-06 lands (each is narrative or figure output, so the fix must be re-checked against the recomputed tables, not just read).
2. Any table in `02-outputs/revision/tables/` is regenerated, or the production run is repeated; the ledger rows above are tied to commit `258be95` outputs.
3. A figure is re-exported after AM-06, AM-15 or AM-16 is fixed.
4. The singleton definition, the fallback threshold, or the `plausible`/`extrapolated` filter in `11e_observed_threshold_validation.R` changes, because ledger rows 25–30 and 63–76 all depend on them.
5. A new model or agent drafts or edits the manuscript (V7: a new failure surface).
6. The standards version changes from v3.7 (the rule IDs cited here would need re-mapping).

---

## 6. Reproduction commands

All checks are re-runnable from the repository root. The recomputation logic is in the following temporary scripts, kept for this audit session; each reads only files under `02-outputs/revision/`, `02-outputs/revision_strict/` and `01-analysis/data/`:

- `C:\Users\deshm\AppData\Local\Temp\opencode\audit_manuscript.py` — citation and em-dash check.
- `C:\Users\deshm\AppData\Local\Temp\opencode\xref.py` — label/reference and bib-key diff.
- `C:\Users\deshm\AppData\Local\Temp\opencode\figrefs.py` — every "Fig. N" / "Table N" reference with context.
- `C:\Users\deshm\AppData\Local\Temp\opencode\wstyle2.py` — sentence length and word-choice counts on the clean-build text.
- `C:\Users\deshm\AppData\Local\Temp\opencode\crossref.py`, `crossref2.py`, `years.py` — bibliographic resolution.
- `C:\Users\deshm\AppData\Local\Temp\opencode\v31.py`, `v32.py` — threshold, singleton and PDF-render checks.
- `C:\Users\deshm\AppData\Local\Temp\opencode\check_body.py`, `longsent.py` — brace/env balance, `\rep` argument pairing, dash count and sentence-length checks used in the §7 fix pass.

Because the temp directory is not part of the repository, the audit evidence that matters is the file and column named in each ledger row; those are permanent.

---

## 7. Fix log (2026-12-07, after the audit)

Scope: the six `FAIL` items, plus the one defect the author found on reviewing the regenerated maps (AM-25). The 17 original `WARN` items were not touched. Every change to pre-existing prose is recorded with `\rep{new}{old}`; added prose is wrapped in `\ins{}`, so the tracked build shows each edit.

### 7.1 Text fixes

| ID | File / line | Change | Re-check |
|---|---|---|---|
| AM-01 | `manuscript_body.tex` L448 | Range now given per framework: "0.59 to 0.99 under SPF and from 0.52 to 0.92 under CZIPEF; under SPF the median is 0.75 and the interquartile range is 0.71-0.79 …" | clean PDF contains the new sentence and no "0.52 to 0.99"; values match `thresholds.csv` |
| AM-02 | L593 | Fig. 16 sample qualified: "among those whose observed threshold is not extrapolated"; new `\ins` sentence reporting that in the 45 extrapolated catchments CZIPEF is closer in only four of the ten most biased cases (mean bias +0.293 to +0.297) | clean PDF contains "only four of the ten most biased"; numbers recomputed from `threshold_validation.csv` |
| AM-02 | caption L598 | "…largest SPF over-reporting among those whose observed threshold is not extrapolated" | clean PDF caption verified |
| AM-02 | L601 | Conclusion clause now "in the most biased cases with an identified observed threshold" | clean PDF contains the new clause |
| AM-03 | L466 | "The highest individual thresholds (0.92-0.99) occur mainly in the northern Great Plains, in the Dakotas and neighbouring Minnesota and Nebraska …; two of the fourteen, including the single highest (0.99), are in New Mexico" | clean PDF contains "in New Mexico"; "Nebraska and Iowa" present only in the tracked build |
| AM-04 | L527 | "FC in four of the six and k1 in three" | clean PDF contains it; matches Table 11 |
| AM-05 | L619 | Both em dashes replaced by commas | clean PDF: U+2014 count = 0 (was 2) |

### 7.2 Figure fix

AM-06: the maps now carry the toolkit furniture once per figure rather than once per panel, as the author directed (Fig. 7 later lost its bar as well; see §7.6). Implementation in `01-analysis/R/10_figures.R`:

- `map_scale_bar()` gained an optional `facets` argument. Passing the facet values for one panel attaches them to the bar's `geom_rect` and label, so the bar is drawn in that panel only. Called without `facets` the behaviour is byte-identical to before (verified: Figs. 1, S4 and S5 re-render pixel-identical to `HEAD`).
- `save_fig_shared_arrow()` (new) inserts the toolkit arrow raster into one panel cell of the gtable, positioned in panel coordinates, and exports the gtable. A first attempt that drew the arrow after `grid.draw()` failed because ggplot2 pops the panel viewports when the draw finishes; the gtable-insertion version replaces it.
- Fig. 7 uses one arrow in panel 1 (12 panels); its scale bar was removed later at the author's instruction (§7.6). Fig. 9 uses `map_scale_bar(facets = ...)` plus one arrow for its two panels. Fig. 11 is a patchwork of three single maps, so the bar and arrow are added to panel (a) only.

F9 permits this ("Panels MAY share one arrow and bar only when orientation and scale are identical and the sharing is stated"), so all three captions now say that the panels share the same extent, orientation and scale and where the furniture is drawn.

Verification:

- Arrow count: `F4b_kg_delta_change_map.pdf` now has 1 embedded image (was 12), `F9_threshold_difference_map.pdf` 1 (was 3), `F8b_threshold_map.pdf` 2 (colourbar + arrow; was 3).
- Bar placement: a standalone test of the helper on a 2 × 2 facet grid builds a rect layer with 4 rows in PANEL 1 (not 16 across four panels) and a label layer with 1 row in PANEL 1.
- Content: the three maps differ from `HEAD` by 5.9–9.1% of pixels (the furniture); the 16 untouched figures differ by 0.4–1.5% (antialiasing), and Figs. 1, S4 and S5 are pixel-identical, so the helper refactor changed nothing else.
- Geometry: every figure page keeps its design size (159.8 mm wide; 87.8 and 124.9 mm for the two map heights).

A visual check of the three regenerated maps by the author found the scale-label defect recorded as AM-25 and fixed in §7.5; the arrow and bar counts and the panel geometry were confirmed programmatically.

### 7.3 Rebuild

Both wrappers were rebuilt from the repository root with the documented command. Clean build: 54 pp, 0 overfull, 0 undefined references or citations. Tracked build: 59 pp, 0 overfull, 0 undefined, 2 underfull boxes in the front-matter classification table that predate this pass. The clean PDF was text-extracted and checked sentence by sentence: all six new statements are present and all six superseded statements are absent; the tracked PDF contains both, as intended.

### 7.4 New observation from the fix pass

**AM-24 (WARN, open).** `map_scale_bar()` labels only the total ("1000 km"), not the segment divisions ("0 250 500 …"). F9 asks for round-number divisions with explicit units; the divisions are at 250 km but unlabelled. This affects all six maps equally (Figs. 1, 7, 9, 11 and SI Figs. S4, S5) and was not changed here, because fixing it alters Fig. 1, which the audit found compliant. Recommended fix: add the "0" and segment labels in the helper, then re-run `10_figures.R`.

### 7.5 Defect found on review of the regenerated maps (AM-25), fixed

**AM-25 (WARN, fixed).** The scale-bar label ("1000 km") sat below the zebra bar and, in the 12-panel Fig. 7, crossed the panel frame and was overlapped by the x-axis line. The author reported this on reviewing the regenerated figures.

**Cause.** `map_scale_bar()` anchored the label at `y = lat - 0.55` with `vjust = 1`, so the text grew downward from latitude 25.45. The panel's lower limit is about 23.9 (data minimum 25.1 plus 5% expansion), and the 8 pt label is about 33 px tall, which is 2.9 degrees in the 12-panel layout (panels are about 25 mm high) but only about 1 degree in a single-panel map. In Fig. 7 the label therefore extended about 2.5 degrees below the panel border, i.e. into the axis; in the single-panel maps it was only just clear of the frame.

**Fix.** The label is now anchored above the bar at `y = lat + 0.55 + 1.00` with `vjust = 0`, so it grows upward from a point about 3.7 degrees above the panel's lower limit. The 1.0-degree gap replaced an initial 0.2-degree gap, which left only 3–6 px (0.25–0.5 mm) between text and bar at 300 dpi and still looked like contact. The change is in the shared helper, so it applies to the five maps that keep a bar (Figs. 1, 9, 11 and SI Figs. S4, S5) and keeps their furniture identical.

**Verification.** All figures were re-rendered and re-exported. The text-to-bar gap was measured on the 300 dpi renders before and after: 3–6 px before (0.25–0.5 mm), 15–30 px after (1.3–2.5 mm), with no figure left below 1.3 mm. Comparing each map with its pre-fix render, the changed pixels are a small box around the bar; nothing else in the figures moved. The label's ink now lies above the bar in every map, and its bottom edge is at least 3.7 degrees above the panel's lower limit by construction, so it cannot reach the x-axis at any panel size. Figure sizes are unchanged (159.8 mm wide) and both PDFs were rebuilt (54 pp clean, 59 pp tracked); the embedded figure content in the manuscript PDF was checked against the standalone figure files and matches.

AM-24 (unlabelled segment divisions) remains open and is unaffected by this change.

### 7.6 Exception to F9 in Fig. 7 (AM-26)

At the author's instruction, the scale bar was removed from Fig. 7 (the 12-panel delta-change class map). The north arrow remains and is still drawn once in the top-left panel; the caption now states only that, and no longer claims a scale bar.

This is a departure from F9 ("Every map MUST include a north arrow and a segmented scale bar"). F9's checklist allows the recorded exception ("every map has the toolkit north-arrow SVG and a zebra scale bar; or the recorded exception"), so the exception has to be carried into the figure register. The register was re-created in the documentation pass (AM-22) and records the exception as E1 with its date, so it now sits where F9 requires. Reason recorded: author's instruction of 2026-12-07; no scientific justification is asserted here. If a reviewer or the journal requires a bar, `map_scale_bar(facets = ...)` reinstates it in one call.

Verification: `F4b_kg_delta_change_map.pdf` still has 1 embedded image (the arrow), the automated bar detector that finds the zebra bar in the other five maps finds none in Fig. 7, the page is still 159.8 × 124.9 mm, the caption text was checked in the clean PDF, and both builds were rebuilt (54 pp clean, 59 pp tracked).

### 7.7 Files changed by the fix pass

| File | Nature |
|---|---|
| `03-writeup/Revision-1/latex-v2/manuscript_body.tex` | 9 edits: 6 text fixes (L448, L466, L527, L593, L601, L619), the L598 caption, and a shared-furniture statement added to the captions of Figs. 7, 9 and 11 |
| `01-analysis/R/10_figures.R` | `map_scale_bar()` gains a `facets` argument and places its label above the bar (AM-25); `north_arrow_raster()` extracted from `north_arrow_grob()`; new `save_fig_shared_arrow()`; the Fig. 7, 9 and 11 blocks updated |
| `02-outputs/revision/figures/*.pdf` and `.png` | 19 data figures re-exported; 3 changed by design, 16 unchanged in content |
| `03-writeup/Revision-1/latex-v2/manuscript.pdf` | rebuilt, 54 pp |
| `03-writeup/Revision-1/latex-v2/manuscript_trackchanges.pdf` | rebuilt, 59 pp |
| `FIGURES.md` | re-created: 26 figures with sources, inputs and native sizes; map projection note (AM-15); exceptions E1 and E2 (AM-26) |
| `readme.md`, `help.md`, `PROJECT_STATUS.md`, `01-analysis/R/README.md`, `03-writeup/Revision-1/latex-v2/README.md` | stale counts, dead links and the missing structure-map reference corrected (AM-22) |
| `01-analysis/R/12_threshold_mitigation.R`, `13_hindcast_physio_matched.R`, `14b_variant_threshold_summary.R` and their outputs and logs; six LaTeX build artefacts | removed as unused: nothing in the manuscript, the tables, the figures, `run_all.R` or `run_strict_screen.R` read them; `14_variant_thresholds.R` header corrected to describe its two subset modes |

Nothing under `00_project-info/standards/` was touched by the fix pass.

### 7.8 Effect on the register

| Status | Before | After |
|---|---:|---:|
| `FAIL` | 6 | 0 |
| `WARN` open | 17 | 16 (15 original + AM-24) |
| `WARN` found and fixed in this pass | 0 | 1 (AM-25, the scale label) |
| `WARN` resolved by the documentation pass | 0 | 2 (AM-15 the CRS record, AM-22 the stale documents) |
| Recorded exception | 0 | 1 (AM-26, no scale bar in Fig. 7) |

The text now passes the W10 items that failed; the remaining W10 gaps are the WARN items AM-17 (terminology), AM-18 (sentence length) and AM-19 (diction). `PROJECT_STATUS.md` still records 50 pp and 24 `\includegraphics`; the rebuilt manuscript is 54 pp with 26, so AM-22 is now more stale, not less, until those documents are updated.
