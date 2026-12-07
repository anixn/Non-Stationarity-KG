# =============================================================================
# 14_variant_thresholds.R
#
# Recompute vulnerability thresholds for the Partial and KS-conditioned CZIPEF
# variants, then compare them with the observed thresholds and with SPF/CZIPEF.
#
# To keep the run tractable, use a pre-specified subset of the catchments whose
# observed MAR threshold is plausible and NOT extrapolated. The subset is chosen
# by TSFT_VARIANT_SUBSET (MODE):
#   under    : top 10 by positive SPF bias (p_thr_iso_spf - p_obs) - the version
#              reported in the manuscript (Fig. 16, Table 12)
#   exposure : top 10 by frac_changed (highest exposure to KG class change)
#
# Full-period behavioural sets are used (as in the main scenario experiment), but
# the destination pools are rebuilt leave-one-catchment-out.
#
# Variants:
#   SPF      : baseline sets
#   Partial  : baseline sets with FC, beta, SFCF, TT, CFMAX replaced from the
#              destination pool
#   KS       : replace only parameters with KS D(source, destination) >= 0.3
#
# Outputs (02-outputs/revision/validation/observed_thresholds/):
#   variant_<mode>_catchments.csv, _cells.csv, _thresholds.csv, _validation.csv,
#   _summary.csv, and variant_<mode>.png.
# 14c_variant_under_summary.R summarises the under mode.
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"

require_pkgs(c("future", "future.apply", "dplyr", "tidyr", "ggplot2", "patchwork"))
set_parallel(N_CORES)

DIR_OBS <- file.path(DIR_VALID, "observed_thresholds")
dir.create(DIR_OBS, recursive = TRUE, showWarnings = FALSE)
N_ENSEMBLE_V <- 20L
CLIM_PARS <- c("FC", "beta", "SFCF", "TT", "CFMAX")
KS_THR <- 0.30
MODE <- Sys.getenv("TSFT_VARIANT_SUBSET", "exposure")
PREFIX <- paste0("variant_", MODE)

# ---- Pre-specified subset ---------------------------------------------------
obs <- read.csv(file.path(DIR_OBS, "observed_thresholds.csv"),
                stringsAsFactors = FALSE)
obs <- obs[obs$indicator == "mar" & obs$plausible & !obs$extrapolated, ]
tr <- read.csv(file.path(DIR_KG, "kg_transition_summary.csv"),
               stringsAsFactors = FALSE)
thr_ref <- read.csv(file.path(DIR_THR, "comparison.csv"),
                    stringsAsFactors = FALSE)
thr_ref <- thr_ref[thr_ref$indicator == "mar", ]

if (MODE == "under") {
  sel <- merge(obs[, c("gauge_id", "p_obs", "p_obs_lo", "p_obs_hi")],
               thr_ref[, c("gauge_id", "p_thr_iso_spf")], by = "gauge_id")
  sel$bias_spf <- sel$p_thr_iso_spf - sel$p_obs
  sel <- sel[is.finite(sel$bias_spf) & sel$bias_spf > 0, ]
  sel <- sel[order(-sel$bias_spf), ]
  sel <- utils::head(sel, 10)
} else {
  sel <- merge(obs[, c("gauge_id", "p_obs", "p_obs_lo", "p_obs_hi")],
               tr[, c("gauge_id", "frac_changed")], by = "gauge_id")
  sel <- sel[order(-sel$frac_changed), ]
  sel <- utils::head(sel, 10)
}
write.csv(sel, file.path(DIR_OBS, paste0(PREFIX, "_catchments.csv")),
          row.names = FALSE)
cat("Subset mode:", MODE, "\nSelected catchments:\n"); print(sel)

# ---- Load full-period parameter sets and classes ---------------------------
meta <- read_catchment_meta()
pset_dir <- file.path(DIR_CAL, "psets")
pset_files <- list.files(pset_dir, pattern = "_behav\\.csv$", full.names = TRUE)
ps_all <- do.call(rbind, lapply(pset_files, read.csv))
kg_base <- read.csv(file.path(DIR_KG, "kg_baseline.csv"), stringsAsFactors = FALSE)
ps_all <- merge(ps_all, kg_base[, c("gauge_id", "class")], by = "gauge_id")

kg_scen <- read.csv(file.path(DIR_KG, "kg_scenario_long.csv"),
                    stringsAsFactors = FALSE)

pool_for <- function(cls, target) {
  p <- ps_all[ps_all$class == cls & ps_all$gauge_id != target, , drop = FALSE]
  if (nrow(p) < 20L) return(NULL)
  p
}

run_ind <- function(ps, f, P, Temp, PET, eval_idx) {
  t(vapply(seq_len(nrow(ps)), function(j) {
    q <- hbv(unlist(ps[j, PAR_NAMES], use.names = FALSE),
             P, Temp, PET, routing = USE_ROUTING)
    c(perf_metrics(f$Q[eval_idx], q[eval_idx]),
      flow_indices(f$date[eval_idx], q[eval_idx]))
  }, numeric(7)))
}

variant_sets <- function(base, pool_src, pool_dst, variant, seed) {
  if (is.null(pool_dst)) return(base)
  set.seed(seed)
  idx <- sample.int(nrow(pool_dst), nrow(base), replace = TRUE)
  if (variant == "partial") {
    out <- base
    out[, CLIM_PARS] <- pool_dst[idx, CLIM_PARS]
    return(out)
  }
  if (variant == "ks") {
    if (is.null(pool_src)) return(base)
    D <- vapply(PAR_NAMES, function(p) {
      unname(suppressWarnings(ks.test(pool_src[[p]], pool_dst[[p]])$statistic))
    }, numeric(1))
    cols <- PAR_NAMES[D >= KS_THR]
    if (!length(cols)) return(base)
    out <- base
    out[, cols] <- pool_dst[idx, cols]
    return(out)
  }
  base
}

# ---- Per-catchment threshold ------------------------------------------------
cell_rows <- list()
thr_rows <- list()
for (id in sel$gauge_id) {
  lat <- meta$gauge_lat[match(id, meta$gauge_id)]
  f <- tryCatch(read_forcing(id, PERIOD_FULL, latitude = lat),
                error = function(e) NULL)
  if (is.null(f)) next
  base_all <- ps_all[ps_all$gauge_id == id, , drop = FALSE]
  if (nrow(base_all) < 20L) next
  set.seed(hash_seed(paste0(id, "var_ensemble")))
  base <- base_all[sample.int(nrow(base_all), N_ENSEMBLE_V), , drop = FALSE]
  base_class <- kg_base$class[match(id, kg_base$gauge_id)]
  scen <- kg_scen[kg_scen$gauge_id == id, , drop = FALSE]
  if (!nrow(scen)) next

  eval_idx <- seq.int(min(WARMUP_DAYS + 1L, length(f$Q)), length(f$Q))
  # baseline median from a larger sample of the retained pool
  set.seed(hash_seed(paste0(id, "var_base")))
  base_ref <- base_all[sample.int(nrow(base_all),
                                   min(50L, nrow(base_all))), , drop = FALSE]
  ind0 <- run_ind(base_ref, f, f$P, f$Temp, f$PET, eval_idx)
  base_med <- apply(ind0[, INDICATORS, drop = FALSE], 2, median, na.rm = TRUE)
  if (!is.finite(base_med[["MAR"]]) || base_med[["MAR"]] <= 0) next

  pool_src <- pool_for(base_class, id)
  classes <- unique(ps_all$class)
  pools_local <- stats::setNames(lapply(classes, function(cl) pool_for(cl, id)),
                                 classes)

  cell_one <- function(k) {
    dp <- scen$dp[k]; dt <- scen$dt[k]; target <- scen$class[k]
    P <- f$P * dp
    Temp <- f$Temp + dt
    Tmin <- f$Tmin + dt; Tmax <- f$Tmax + dt
    PET <- hargreaves_pet(Tmin, Tmax, lat, f$date)
    pool_dst <- if (!is.na(target)) pools_local[[target]] else NULL
    rows <- list()
    for (variant in c("partial", "ks")) {
      ps <- if (!is.na(target) && target != base_class && !is.null(pool_dst)) {
        variant_sets(base, pool_src, pool_dst, variant,
                     seed = hash_seed(paste(id, dp, dt, variant)))
      } else base
      ind <- run_ind(ps, f, P, Temp, PET, eval_idx)
      rel <- sweep(ind[, INDICATORS, drop = FALSE], 2, base_med, "/") - 1
      cls <- vuln_class_matrix(100 * rel, INDICATORS)
      rows[[variant]] <- data.frame(
        gauge_id = id, variant = variant, dp = dp, dt = dt,
        class_from = base_class, class_to = target,
        n = nrow(ind), p3_mar = mean(cls[, "MAR"] == 3, na.rm = TRUE),
        stringsAsFactors = FALSE
      )
    }
    do.call(rbind, rows)
  }

  cells <- future.apply::future_lapply(seq_len(nrow(scen)), cell_one,
                                       future.seed = TRUE)
  cells <- do.call(rbind, cells)
  cell_rows[[length(cell_rows) + 1L]] <- cells

  for (variant in c("partial", "ks")) {
    pv <- cells[cells$variant == variant, ]
    if (!nrow(pv)) next
    pv$p3 <- pv$p3_mar
    iso <- threshold_isotonic(pv)
    thr_rows[[length(thr_rows) + 1L]] <- data.frame(
      gauge_id = id, variant = variant,
      p_thr = unname(iso["p_thr"]), dt_thr = unname(iso["dt_thr"]),
      n_cells = nrow(pv),
      stringsAsFactors = FALSE
    )
  }
  msg(id, " variant thresholds done")
}
future::plan(future::sequential)

cells <- do.call(rbind, cell_rows)
write.csv(cells, file.path(DIR_OBS, paste0(PREFIX, "_cells.csv")),
          row.names = FALSE)
thr <- do.call(rbind, thr_rows)
write.csv(thr, file.path(DIR_OBS, paste0(PREFIX, "_thresholds.csv")),
          row.names = FALSE)

# ---- Compare with observed and SPF/CZIPEF ----------------------------------
thr_ref <- read.csv(file.path(DIR_THR, "comparison.csv"),
                    stringsAsFactors = FALSE)
thr_ref <- thr_ref[thr_ref$indicator == "mar", ]
val <- merge(sel, thr, by = "gauge_id")
val <- merge(val, thr_ref[, c("gauge_id", "p_thr_iso_spf", "p_thr_iso_czip")],
             by = "gauge_id")
# reshape variants to one row per catchment
val_wide <- val |>
  dplyr::select(gauge_id, p_obs, p_thr_iso_spf, p_thr_iso_czip, variant, p_thr) |>
  tidyr::pivot_wider(names_from = variant, values_from = p_thr)
val_wide$bias_spf <- val_wide$p_thr_iso_spf - val_wide$p_obs
val_wide$bias_czip <- val_wide$p_thr_iso_czip - val_wide$p_obs
val_wide$bias_partial <- val_wide$partial - val_wide$p_obs
val_wide$bias_ks <- val_wide$ks - val_wide$p_obs
write.csv(val_wide, file.path(DIR_OBS, paste0(PREFIX, "_validation.csv")),
          row.names = FALSE)

sm <- data.frame(
  variant = c("SPF", "full CZIPEF", "partial", "KS"),
  mean_bias = c(mean(val_wide$bias_spf), mean(val_wide$bias_czip),
                mean(val_wide$bias_partial), mean(val_wide$bias_ks)),
  MAE = c(mean(abs(val_wide$bias_spf)), mean(abs(val_wide$bias_czip)),
          mean(abs(val_wide$bias_partial)), mean(abs(val_wide$bias_ks))),
  pct_closer = c(0, mean(abs(val_wide$bias_czip) < abs(val_wide$bias_spf)),
                 mean(abs(val_wide$bias_partial) < abs(val_wide$bias_spf)),
                 mean(abs(val_wide$bias_ks) < abs(val_wide$bias_spf))) * 100
)
write.csv(sm, file.path(DIR_OBS, paste0(PREFIX, "_summary.csv")),
          row.names = FALSE)
print(sm)
print(val_wide)

# Figure
p1 <- val_wide |>
  dplyr::select(gauge_id, p_obs, p_thr_iso_spf, partial, ks) |>
  tidyr::pivot_longer(-c(gauge_id, p_obs), names_to = "variant",
                      values_to = "p_thr") |>
  ggplot(aes(p_obs, p_thr, colour = variant)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(size = 2) +
  labs(x = "Observed threshold", y = "Variant threshold",
       title = "Variant thresholds vs observed") +
  theme_classic(base_size = 10)

p2 <- val_wide |>
  dplyr::select(bias_spf, bias_czip, bias_partial, bias_ks) |>
  tidyr::pivot_longer(everything(), names_to = "variant", values_to = "bias") |>
  ggplot(aes(variant, bias, fill = variant)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_boxplot(width = 0.6, alpha = 0.8, outlier.size = 0.8) +
  scale_fill_manual(values = c(bias_spf = "#0072B2", bias_czip = "#D55E00",
                               bias_partial = "#009E73", bias_ks = "#CC79A7"),
                    guide = "none") +
  labs(x = NULL, y = "Bias", title = "Threshold bias") +
  theme_classic(base_size = 10) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

ggsave(file.path(DIR_OBS, paste0(PREFIX, ".png")),
       p1 + p2 + patchwork::plot_layout(ncol = 2),
       width = 220 / 25.4, height = 90 / 25.4, dpi = 300)
msg("variant threshold comparison complete")
