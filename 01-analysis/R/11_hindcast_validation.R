# =============================================================================
# 11_hindcast_validation.R
#
# Historical hindcast validation of CZIPEF.
#
# Design:
#   1. Calibrate every analysed catchment on 1981-1995 and keep the behavioural
#      parameter sets (the calibration period is not used for validation).
#   2. Build climate-zone pools from those calibration-period sets only.
#   3. For each 5-year window in 1996-2010, compute the precipitation and
#      temperature anomaly relative to 1981-2010, reclassify the window with the
#      Beck et al. (2023) scheme, and apply:
#         SPF   = the catchment's own 1981-1995 parameter sets;
#         CZIPEF = destination-class pool if the window class changed, otherwise
#                  the same sets as SPF (control).
#   4. Simulate HBV over the window and compare with observed streamflow.
#
# This is deliberately separate from the moving-window parameter-shift test:
# that test asks whether parameters move; this test asks whether the resulting
# streamflow prediction improves.
#
# Outputs (02-outputs/revision/validation/hindcast/):
#   psets/<gauge_id>.csv          calibration-period behavioural sets
#   hindcast_calibration.csv      calibration summary and calibration class
#   hindcast_windows_input.csv    window classes and climate anomalies
#   hindcast_windows.csv          SPF/CZIPEF metrics per catchment x window
#   hindcast_summary.csv          aggregate result
#   hindcast_case_studies.csv     catchments with the largest improvements
#   hindcast_results.png
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

# ---- Data paths -------------------------------------------------------------
# The CAMELS/Caravan copy used for this validation.
CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"

require_pkgs(c("future", "future.apply", "lhs", "dplyr", "tidyr",
               "ggplot2", "lme4", "patchwork"))
set_parallel(N_CORES)

DIR_HIND <- file.path(DIR_VALID, "hindcast")
DIR_HIND_PS <- file.path(DIR_HIND, "psets")
dir.create(DIR_HIND, recursive = TRUE, showWarnings = FALSE)
dir.create(DIR_HIND_PS, recursive = TRUE, showWarnings = FALSE)

N_HIND_LHS  <- env_int("TSFT_HINDCAST_NLHS", N_LHS_VALID)
N_HIND_KEEP <- env_int("TSFT_HINDCAST_KEEP", 20L)
MIN_POOL_CATCH <- 5L

meta <- read_catchment_meta()
cal_ids <- sub("_behav\\.csv$", "",
               list.files(file.path(DIR_CAL, "psets"),
                          pattern = "_behav\\.csv$"))
ids <- intersect(meta$gauge_id, cal_ids)
if (nzchar(Sys.getenv("TSFT_HINDCAST_CATCHMENTS"))) {
  ids <- trimws(strsplit(Sys.getenv("TSFT_HINDCAST_CATCHMENTS"), ",")[[1]])
}
msg("hindcast: ", length(ids), " catchments, ", N_HIND_LHS, " LHS per calibration")

# ---- 1. Calibrate on 1981-1995 ---------------------------------------------
for (id in ids) {
  out_f <- file.path(DIR_HIND_PS, paste0(id, ".csv"))
  if (file.exists(out_f)) next
  lat <- meta$gauge_lat[match(id, meta$gauge_id)]
  cal <- tryCatch(
    calibrate_catchment(id, period = PERIOD_CAL, latitude = lat,
                        n_lhs = N_HIND_LHS),
    error = function(e) { msg(id, " calibration failed: ", conditionMessage(e)); NULL })
  if (is.null(cal)) next

  b <- select_behavioural(cal, n_keep = 200L)
  if (nrow(b) < 5L) {
    b <- utils::head(cal[order(-cal$KGE), , drop = FALSE], N_HIND_KEEP)
  }
  b <- utils::head(b, 200L)
  b$cal_period <- "1981-1995"
  keep_cols <- c("gauge_id", PAR_NAMES, "KGE", "NSE", "PBIAS",
                 "behavioural", "cal_period")
  utils::write.csv(b[, keep_cols, drop = FALSE], out_f, row.names = FALSE)
  msg(id, " calibrated: ", nrow(b), " sets")
}
future::plan(future::sequential)

# ---- 2. Calibration class and window anomalies ------------------------------
windows <- data.frame(
  window = c("1996-2000", "2001-2005", "2006-2010"),
  start  = c("1996-01-01", "2001-01-01", "2006-01-01"),
  end    = c("2000-12-31", "2005-12-31", "2010-12-31"),
  stringsAsFactors = FALSE
)

annual_stats <- function(f) {
  yr <- format(f$date, "%Y")
  c(P = mean(tapply(f$P, yr, sum, na.rm = TRUE), na.rm = TRUE),
    T = mean(tapply(f$Temp, yr, mean, na.rm = TRUE), na.rm = TRUE))
}

win_rows <- list()
for (id in ids) {
  lat <- meta$gauge_lat[match(id, meta$gauge_id)]

  fb <- tryCatch(read_forcing(id, PERIOD_FULL, latitude = lat),
                 error = function(e) NULL)
  fc <- tryCatch(read_forcing(id, PERIOD_CAL, latitude = lat),
                 error = function(e) NULL)
  if (is.null(fb) || is.null(fc)) next

  base_class <- tryCatch(kg_class(fb$date, fb$P, fb$Tmin, fb$Tmax, fb$Temp),
                         error = function(e) NA_character_)
  cal_class <- tryCatch(kg_class(fc$date, fc$P, fc$Tmin, fc$Tmax, fc$Temp),
                        error = function(e) NA_character_)
  bs <- annual_stats(fb)

  for (k in seq_len(nrow(windows))) {
    fw <- tryCatch(read_forcing(id,
                                period = c(start = windows$start[k],
                                           end = windows$end[k]),
                                latitude = lat),
                   error = function(e) NULL)
    if (is.null(fw)) next
    cl <- tryCatch(kg_class(fw$date, fw$P, fw$Tmin, fw$Tmax, fw$Temp),
                   error = function(e) NA_character_)
    ws <- annual_stats(fw)
    dp_mult <- if (is.finite(bs["P"]) && bs["P"] > 0) ws["P"] / bs["P"] else NA_real_
    dt_anom <- ws["T"] - bs["T"]
    dp_near <- if (is.finite(dp_mult)) DP[which.min(abs(DP - dp_mult))] else NA_real_
    dt_near <- if (is.finite(dt_anom)) DT[which.min(abs(DT - dt_anom))] else NA_real_

    win_rows[[length(win_rows) + 1L]] <- data.frame(
      gauge_id = id,
      window = windows$window[k],
      window_start = windows$start[k],
      window_end = windows$end[k],
      lat = lat,
      base_class = base_class,
      cal_class = cal_class,
      class_win = cl,
      P_base = unname(bs["P"]), T_base = unname(bs["T"]),
      P_win = unname(ws["P"]), T_win = unname(ws["T"]),
      dp_mult = unname(dp_mult), dT = unname(dt_anom),
      dp_near = dp_near, dt_near = dt_near,
      changed = !is.na(cl) & !is.na(cal_class) & cl != cal_class,
      stringsAsFactors = FALSE
    )
  }
  msg(id, " windows classified")
}
win <- do.call(rbind, win_rows)
utils::write.csv(win, file.path(DIR_HIND, "hindcast_windows_input.csv"),
                 row.names = FALSE)

# ---- 3. Build calibration-period pools -------------------------------------
ps_files <- list.files(DIR_HIND_PS, pattern = "\\.csv$", full.names = TRUE)
ps <- do.call(rbind, lapply(ps_files, read.csv))
cal_class <- unique(win[, c("gauge_id", "cal_class")])
ps <- merge(ps, cal_class, by = "gauge_id", all.x = TRUE)
ps <- ps[!is.na(ps$cal_class), , drop = FALSE]

pool_meta <- ps |>
  dplyr::group_by(cal_class) |>
  dplyr::summarise(n_catch = dplyr::n_distinct(gauge_id),
                   n_sets = dplyr::n(), .groups = "drop")

# Calibration summary
cal_sm <- ps |>
  dplyr::group_by(gauge_id, cal_class) |>
  dplyr::summarise(n_sets = dplyr::n(),
                   KGE_best = max(KGE, na.rm = TRUE),
                   KGE_med = median(KGE, na.rm = TRUE),
                   PBIAS_med = median(PBIAS, na.rm = TRUE),
                   .groups = "drop")
utils::write.csv(cal_sm, file.path(DIR_HIND, "hindcast_calibration.csv"),
                 row.names = FALSE)

# ---- 4. Simulate SPF and CZIPEF --------------------------------------------
evaluate_pars <- function(f, pars) {
  eval_idx <- seq.int(min(WARMUP_DAYS + 1L, length(f$Q)), length(f$Q))
  m <- t(vapply(seq_len(nrow(pars)), function(i) {
    q <- hbv(unlist(pars[i, PAR_NAMES], use.names = FALSE),
             f$P, f$Temp, f$PET)
    perf_metrics(f$Q[eval_idx], q[eval_idx])
  }, numeric(3)))
  as.data.frame(m)
}

out_rows <- list()
for (i in seq_len(nrow(win))) {
  w <- win[i, ]
  own <- ps[ps$gauge_id == w$gauge_id, , drop = FALSE]
  own <- utils::head(own[order(-own$KGE), , drop = FALSE], N_HIND_KEEP)
  if (!nrow(own)) next

  pool <- ps[ps$cal_class == w$class_win & ps$gauge_id != w$gauge_id, ,
             drop = FALSE]
  pool_catch <- if (nrow(pool)) length(unique(pool$gauge_id)) else 0L
  usable <- isTRUE(w$changed) && pool_catch >= MIN_POOL_CATCH && nrow(pool) >= 20L

  czip <- own
  if (usable) {
    czip <- tryCatch(
      resample_params(pool, n = nrow(own), method = "copula",
                      seed = hash_seed(paste(w$gauge_id, w$window))),
      error = function(e) NULL)
    if (is.null(czip)) usable <- FALSE
  }
  if (!usable) czip <- own   # no class change or unusable pool: control

  fw <- tryCatch(read_forcing(w$gauge_id,
                              period = c(start = w$window_start,
                                         end = w$window_end),
                              latitude = w$lat),
                 error = function(e) NULL)
  if (is.null(fw)) next

  m_spf <- evaluate_pars(fw, own)
  m_czip <- evaluate_pars(fw, czip)

  out_rows[[length(out_rows) + 1L]] <- data.frame(
    gauge_id = w$gauge_id,
    window = w$window,
    cal_class = w$cal_class,
    class_win = w$class_win,
    changed = w$changed,
    usable = usable,
    dp_mult = w$dp_mult,
    dT = w$dT,
    dp_near = w$dp_near,
    dt_near = w$dt_near,
    pool_catch = pool_catch,
    pool_sets = nrow(pool),
    n_sets = nrow(own),
    KGE_spf = median(m_spf$KGE, na.rm = TRUE),
    NSE_spf = median(m_spf$NSE, na.rm = TRUE),
    PBIAS_spf = median(m_spf$PBIAS, na.rm = TRUE),
    KGE_czip = median(m_czip$KGE, na.rm = TRUE),
    NSE_czip = median(m_czip$NSE, na.rm = TRUE),
    PBIAS_czip = median(m_czip$PBIAS, na.rm = TRUE),
    stringsAsFactors = FALSE
  )
  msg(w$gauge_id, " ", w$window, " done")
}
res <- do.call(rbind, out_rows)
res$dKGE <- res$KGE_czip - res$KGE_spf
res$dNSE <- res$NSE_czip - res$NSE_spf
res$dPBIAS <- res$PBIAS_czip - res$PBIAS_spf
res$dabsPBIAS <- abs(res$PBIAS_czip) - abs(res$PBIAS_spf)
utils::write.csv(res, file.path(DIR_HIND, "hindcast_windows.csv"),
                 row.names = FALSE)

# ---- 5. Summary -------------------------------------------------------------
cc <- res[res$usable & is.finite(res$dKGE), , drop = FALSE]
nochange <- res[!res$changed & is.finite(res$dKGE), , drop = FALSE]

summary_row <- function(d, label) {
  if (!nrow(d)) {
    return(data.frame(
      set = label, n = 0, catchments = 0L,
      mean_dKGE = NA_real_, median_dKGE = NA_real_,
      pct_KGE_better = NA_real_, mean_dabsPBIAS = NA_real_,
      pct_PBIAS_better = NA_real_, mean_KGE_spf = NA_real_,
      mean_KGE_czip = NA_real_, stringsAsFactors = FALSE))
  }
  data.frame(
    set = label,
    n = nrow(d),
    catchments = length(unique(d$gauge_id)),
    mean_dKGE = mean(d$dKGE),
    median_dKGE = median(d$dKGE),
    pct_KGE_better = 100 * mean(d$dKGE > 0),
    mean_dabsPBIAS = mean(d$dabsPBIAS),
    pct_PBIAS_better = 100 * mean(d$dabsPBIAS < 0),
    mean_KGE_spf = mean(d$KGE_spf),
    mean_KGE_czip = mean(d$KGE_czip),
    stringsAsFactors = FALSE
  )
}
sm <- rbind(
  summary_row(res, "all windows"),
  summary_row(cc, "class-change, usable pool"),
  summary_row(nochange, "no class change (control)")
)
utils::write.csv(sm, file.path(DIR_HIND, "hindcast_summary.csv"),
                 row.names = FALSE)

if (nrow(cc)) {
  cat("\nClass-change hindcast (usable pools):\n")
  cat("windows:", nrow(cc), " catchments:", length(unique(cc$gauge_id)), "\n")
  cat(sprintf("mean dKGE = %.3f, median = %.3f, %% better = %.1f%%\n",
              mean(cc$dKGE), median(cc$dKGE), 100 * mean(cc$dKGE > 0)))
  cat(sprintf("mean d|PBIAS| = %.2f, %% better = %.1f%%\n",
              mean(cc$dabsPBIAS), 100 * mean(cc$dabsPBIAS < 0)))
  print(t.test(cc$dKGE))
  print(wilcox.test(cc$dKGE, exact = FALSE))
  m <- lme4::lmer(dKGE ~ 1 + (1 | gauge_id), data = cc, REML = FALSE)
  cat("Mixed model intercept:\n"); print(summary(m)$coefficients)

  case <- cc |>
    dplyr::arrange(dplyr::desc(dKGE)) |>
    dplyr::select(gauge_id, window, cal_class, class_win, dp_mult, dT,
                  pool_catch, KGE_spf, KGE_czip, dKGE, PBIAS_spf, PBIAS_czip,
                  dabsPBIAS) |>
    utils::head(15)
  utils::write.csv(case, file.path(DIR_HIND, "hindcast_case_studies.csv"),
                   row.names = FALSE)
}

# ---- 6. Figure --------------------------------------------------------------
if (nrow(cc)) {
  p1 <- ggplot2::ggplot(cc, ggplot2::aes(KGE_spf, KGE_czip)) +
    ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                         colour = "grey50") +
    ggplot2::geom_point(ggplot2::aes(colour = dKGE > 0), size = 1.8,
                        alpha = 0.75) +
    ggplot2::scale_colour_manual(values = c(`TRUE` = "#0072B2",
                                            `FALSE` = "#D55E00"),
                                 labels = c(`TRUE` = "CZIPEF better",
                                            `FALSE` = "SPF better"),
                                 name = NULL) +
    ggplot2::labs(x = "SPF KGE", y = "CZIPEF KGE",
                  title = "Historical hindcast: class-change windows") +
    ggplot2::theme_classic(base_size = 10)

  p2 <- ggplot2::ggplot(cc, ggplot2::aes(dKGE)) +
    ggplot2::geom_histogram(bins = 20, fill = "#0072B2",
                            colour = "white", alpha = 0.9) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed",
                        colour = "grey30") +
    ggplot2::labs(x = "KGE(CZIPEF) - KGE(SPF)", y = "Windows",
                  title = "KGE difference") +
    ggplot2::theme_classic(base_size = 10)

  p3 <- cc |>
    dplyr::arrange(dKGE) |>
    dplyr::mutate(lab = paste0(gauge_id, "\n", cal_class, "->", class_win)) |>
    utils::head(20) |>
    ggplot2::ggplot(ggplot2::aes(dKGE, stats::reorder(lab, dKGE))) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed",
                        colour = "grey60") +
    ggplot2::geom_col(fill = "#0072B2", width = 0.7) +
    ggplot2::labs(x = "KGE difference", y = NULL,
                  title = "Largest changes") +
    ggplot2::theme_classic(base_size = 8)

  ggplot2::ggsave(file.path(DIR_HIND, "hindcast_results.png"),
                  p1 + p2 + p3 + patchwork::plot_layout(ncol = 3),
                  width = 300 / 25.4, height = 90 / 25.4, dpi = 300)
}

msg("hindcast validation complete")
