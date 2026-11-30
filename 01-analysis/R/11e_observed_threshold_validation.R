# =============================================================================
# 11e_observed_threshold_validation.R
#
# Validate the SPF/CZIPEF vulnerability thresholds against observed
# interannual variability.
#
# For each catchment and indicator:
#   1. Compute annual observed MAR, LFI and MAMF from daily streamflow.
#   2. Compute annual precipitation totals and mean temperature.
#   3. Express each year as a precipitation multiplier and temperature anomaly
#      relative to the 1981-2010 baseline.
#   4. Fit the observed indicator response:
#          rel_indicator ~ P_mult * T_anom
#   5. Solve for the precipitation multiplier at T_anom = 0 where the indicator
#      crosses the C3 boundary (-50% for MAR/LFI, +50% for MAMF).
#   6. Compare that observed threshold with the SPF and CZIPEF thresholds from
#      thresholds/comparison.csv.
#
# The key diagnostic is the bias:
#   bias_SPF   = p_thr_SPF   - p_thr_observed
#   bias_CZIPEF = p_thr_CZIPEF - p_thr_observed
# For MAR/LFI, a positive bias means the framework requires more drying than
# observed, i.e. it under-reports vulnerability.
#
# Outputs (02-outputs/revision/validation/observed_thresholds/):
#   observed_thresholds.csv
#   threshold_validation.csv
#   threshold_validation_summary.csv
#   threshold_validation_cases.csv
#   threshold_validation.png
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"

require_pkgs(c("dplyr", "tidyr", "ggplot2", "lme4", "patchwork"))
future::plan(future::sequential)

DIR_OBS <- file.path(DIR_VALID, "observed_thresholds")
dir.create(DIR_OBS, recursive = TRUE, showWarnings = FALSE)

meta <- read_catchment_meta()
thr <- read.csv(file.path(DIR_THR, "comparison.csv"), stringsAsFactors = FALSE)
ids <- sort(unique(thr$gauge_id))

annual_stats <- function(f) {
  yr <- format(f$date, "%Y")
  do.call(rbind, lapply(split(seq_along(yr), yr), function(idx) {
    q <- f$Q[idx]; p <- f$P[idx]; t <- f$Temp[idx]
    data.frame(
      year = yr[idx[1]],
      MAR = sum(q, na.rm = TRUE),
      LFI = min(q, na.rm = TRUE) / mean(q, na.rm = TRUE),
      MAMF = max(q, na.rm = TRUE) / stats::median(q, na.rm = TRUE),
      P = sum(p, na.rm = TRUE),
      T = mean(t, na.rm = TRUE),
      stringsAsFactors = FALSE
    )
  }))
}

fit_threshold <- function(d, target, B = 200) {
  fit <- stats::lm(rel ~ P * T, data = d)
  b <- stats::coef(fit)
  if (length(b) < 4 || any(!is.finite(b))) return(NULL)
  p_obs <- (target - b[1]) / b[2]
  # T at P = 1: rel = b0 + b1 + (b3 + b4) * T
  t_obs <- (target - b[1] - b[2]) / (b[3] + b[4])

  # bootstrap the observed precipitation threshold
  bp <- rep(NA_real_, B)
  for (i in seq_len(B)) {
    ii <- sample.int(nrow(d), nrow(d), replace = TRUE)
    fb <- tryCatch(stats::lm(rel ~ P * T, data = d[ii, ]),
                   error = function(e) NULL)
    if (is.null(fb)) next
    bb <- stats::coef(fb)
    if (length(bb) == 4 && is.finite(bb[2]) && bb[2] != 0) {
      bp[i] <- (target - bb[1]) / bb[2]
    }
  }
  bp <- bp[is.finite(bp) & bp > 0.2 & bp < 2.0]
  list(
    fit = fit,
    p_obs = p_obs,
    t_obs = t_obs,
    p_lo = if (length(bp) >= 20) unname(stats::quantile(bp, 0.05)) else NA_real_,
    p_hi = if (length(bp) >= 20) unname(stats::quantile(bp, 0.95)) else NA_real_
  )
}

obs_rows <- list()
for (id in ids) {
  lat <- meta$gauge_lat[match(id, meta$gauge_id)]
  f <- tryCatch(read_forcing(id, PERIOD_FULL, latitude = lat),
                error = function(e) NULL)
  if (is.null(f)) next
  ann <- annual_stats(f)
  base <- c(MAR = mean(ann$MAR, na.rm = TRUE),
            LFI = mean(ann$LFI, na.rm = TRUE),
            MAMF = stats::median(ann$MAMF, na.rm = TRUE),
            P = mean(ann$P, na.rm = TRUE),
            T = mean(ann$T, na.rm = TRUE))
  ann$P_mult <- ann$P / base["P"]
  ann$T_anom <- ann$T - base["T"]

  for (ind in c("MAR", "LFI", "MAMF")) {
    rel <- 100 * (ann[[ind]] / base[ind] - 1)
    d <- data.frame(rel = rel, P = ann$P_mult, T = ann$T_anom)
    d <- d[is.finite(d$rel) & is.finite(d$P) & is.finite(d$T), ]
    if (nrow(d) < 20 || stats::sd(d$P) < 0.03 || stats::sd(d$T) < 0.1) next
    target <- if (ind == "MAMF") 50 else -50
    ft <- tryCatch(fit_threshold(d, target), error = function(e) NULL)
    if (is.null(ft)) next
    b <- stats::coef(ft$fit)
    plausible <- is.finite(ft$p_obs) && ft$p_obs >= 0.3 && ft$p_obs <= 1.7 &&
      is.finite(ft$t_obs) && ft$t_obs >= -5 && ft$t_obs <= 10
    obs_rows[[length(obs_rows) + 1L]] <- data.frame(
      gauge_id = id,
      indicator = tolower(ind),
      p_obs = ft$p_obs,
      p_obs_lo = ft$p_lo,
      p_obs_hi = ft$p_hi,
      t_obs = ft$t_obs,
      n_years = nrow(d),
      slope_P = b[2],
      slope_T = b[3],
      plausible = plausible,
      extrapolated = is.finite(ft$p_obs) &&
        (ft$p_obs < min(d$P) || ft$p_obs > max(d$P)),
      stringsAsFactors = FALSE
    )
  }
  msg(id, " observed thresholds done")
}
obs <- do.call(rbind, obs_rows)
utils::write.csv(obs, file.path(DIR_OBS, "observed_thresholds.csv"),
                 row.names = FALSE)

# ---- Compare with SPF/CZIPEF ------------------------------------------------
val <- merge(obs[obs$plausible, ], thr,
             by = c("gauge_id", "indicator"), all = FALSE)
val <- val[is.finite(val$p_thr_iso_spf) & is.finite(val$p_thr_iso_czip), ]
val$bias_spf <- val$p_thr_iso_spf - val$p_obs
val$bias_czip <- val$p_thr_iso_czip - val$p_obs
val$abs_bias_spf <- abs(val$bias_spf)
val$abs_bias_czip <- abs(val$bias_czip)
val$czip_closer <- val$abs_bias_czip < val$abs_bias_spf
val$spf_under <- val$bias_spf > 0
val$czip_reduces_under <- val$spf_under & val$bias_czip < val$bias_spf
utils::write.csv(val, file.path(DIR_OBS, "threshold_validation.csv"),
                 row.names = FALSE)

sm <- do.call(rbind, lapply(split(val, val$indicator), function(d) {
  data.frame(
    indicator = d$indicator[1],
    n = nrow(d),
    catchments = length(unique(d$gauge_id)),
    mean_bias_spf = mean(d$bias_spf),
    median_bias_spf = median(d$bias_spf),
    mean_bias_czip = mean(d$bias_czip),
    median_bias_czip = median(d$bias_czip),
    mean_abs_bias_spf = mean(d$abs_bias_spf),
    mean_abs_bias_czip = mean(d$abs_bias_czip),
    pct_czip_closer = 100 * mean(d$czip_closer),
    pct_spf_under = 100 * mean(d$spf_under),
    pct_czip_reduces_under = 100 * mean(d$czip_reduces_under),
    stringsAsFactors = FALSE
  )
}))
utils::write.csv(sm, file.path(DIR_OBS, "threshold_validation_summary.csv"),
                 row.names = FALSE)
print(sm)

cat("\nMAR paired tests (absolute bias):\n")
d <- val[val$indicator == "mar", ]
if (nrow(d) > 2) {
  print(t.test(d$abs_bias_czip, d$abs_bias_spf, paired = TRUE))
  print(wilcox.test(d$abs_bias_czip, d$abs_bias_spf, paired = TRUE, exact = FALSE))
  print(table(spf_under = d$spf_under, czip_closer = d$czip_closer))
}

case <- d |>
  dplyr::arrange(dplyr::desc(abs_bias_spf - abs_bias_czip)) |>
  dplyr::select(gauge_id, p_obs, p_obs_lo, p_obs_hi,
                p_thr_iso_spf, p_thr_iso_czip,
                bias_spf, bias_czip, abs_bias_spf, abs_bias_czip,
                spf_under, czip_closer) |>
  utils::head(20)
utils::write.csv(case, file.path(DIR_OBS, "threshold_validation_cases.csv"),
                 row.names = FALSE)

# ---- Figure ----------------------------------------------------------------
p1 <- ggplot2::ggplot(d, ggplot2::aes(p_thr_iso_spf, p_obs)) +
  ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                       colour = "grey50") +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = p_obs_lo, ymax = p_obs_hi),
                         width = 0, colour = "grey70") +
  ggplot2::geom_point(colour = "#0072B2", size = 1.8, alpha = 0.75) +
  ggplot2::labs(x = "SPF precipitation threshold",
                y = "Observed precipitation threshold",
                title = "SPF vs observed") +
  ggplot2::theme_classic(base_size = 10)

p2 <- ggplot2::ggplot(d, ggplot2::aes(p_thr_iso_czip, p_obs)) +
  ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                       colour = "grey50") +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = p_obs_lo, ymax = p_obs_hi),
                         width = 0, colour = "grey70") +
  ggplot2::geom_point(colour = "#D55E00", size = 1.8, alpha = 0.75) +
  ggplot2::labs(x = "CZIPEF precipitation threshold",
                y = "Observed precipitation threshold",
                title = "CZIPEF vs observed") +
  ggplot2::theme_classic(base_size = 10)

p3 <- d |>
  dplyr::select(bias_spf, bias_czip) |>
  tidyr::pivot_longer(everything(), names_to = "framework", values_to = "bias") |>
  ggplot2::ggplot(ggplot2::aes(framework, bias, fill = framework)) +
  ggplot2::geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  ggplot2::geom_boxplot(width = 0.55, alpha = 0.8, outlier.size = 0.8) +
  ggplot2::scale_fill_manual(values = c(bias_spf = "#0072B2",
                                        bias_czip = "#D55E00"),
                             guide = "none") +
  ggplot2::labs(x = NULL, y = "Threshold bias (model - observed)",
                title = "Bias") +
  ggplot2::theme_classic(base_size = 10)

ggplot2::ggsave(file.path(DIR_OBS, "threshold_validation.png"),
                p1 + p2 + p3 + patchwork::plot_layout(ncol = 3),
                width = 300 / 25.4, height = 90 / 25.4, dpi = 300)
msg("observed threshold validation complete")
