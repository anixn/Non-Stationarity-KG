# =============================================================================
# 11b_hindcast_oracle.R
#
# Oracle benchmark for the historical hindcast.
#
# For every usable class-change window in hindcast_windows.csv, recalibrate HBV
# directly on that validation window and evaluate the best 20 sets. The oracle
# is the upper bound attainable with the same model structure; it lets us ask
# how much of the gap between SPF and the oracle CZIPEF closes.
#
# Run after 11_hindcast_validation.R.
#
# Output (02-outputs/revision/validation/hindcast/):
#   hindcast_oracle.csv
#   hindcast_oracle_summary.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"

require_pkgs(c("future", "future.apply", "lhs", "dplyr"))
set_parallel(N_CORES)

DIR_HIND <- file.path(DIR_VALID, "hindcast")
res_f <- file.path(DIR_HIND, "hindcast_windows.csv")
if (!file.exists(res_f)) stop("Run 11_hindcast_validation.R first.")
res <- read.csv(res_f, stringsAsFactors = FALSE)
cc <- res[res$usable & is.finite(res$KGE_spf), , drop = FALSE]
if (!nrow(cc)) stop("No usable class-change windows in hindcast_windows.csv.")

meta <- read_catchment_meta()
windows <- data.frame(
  window = c("1996-2000", "2001-2005", "2006-2010"),
  start  = c("1996-01-01", "2001-01-01", "2006-01-01"),
  end    = c("2000-12-31", "2005-12-31", "2010-12-31"),
  stringsAsFactors = FALSE
)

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
for (i in seq_len(nrow(cc))) {
  w <- cc[i, ]
  lat <- meta$gauge_lat[match(w$gauge_id, meta$gauge_id)]
  per <- windows[windows$window == w$window, ]
  if (!nrow(per)) next

  cal <- tryCatch(
    calibrate_catchment(w$gauge_id,
                        period = c(start = per$start, end = per$end),
                        latitude = lat, n_lhs = N_LHS_VALID),
    error = function(e) NULL)
  if (is.null(cal)) next

  b <- select_behavioural(cal, n_keep = 20L)
  if (nrow(b) < 5L) b <- utils::head(cal[order(-cal$KGE), , drop = FALSE], 20L)
  if (!nrow(b)) next

  fw <- read_forcing(w$gauge_id,
                     period = c(start = per$start, end = per$end),
                     latitude = lat)
  m <- evaluate_pars(fw, b)

  out_rows[[length(out_rows) + 1L]] <- data.frame(
    gauge_id = w$gauge_id,
    window = w$window,
    cal_class = w$cal_class,
    class_win = w$class_win,
    dp_mult = w$dp_mult,
    dT = w$dT,
    pool_catch = w$pool_catch,
    KGE_spf = w$KGE_spf,
    KGE_czip = w$KGE_czip,
    KGE_oracle = median(m$KGE, na.rm = TRUE),
    NSE_oracle = median(m$NSE, na.rm = TRUE),
    PBIAS_oracle = median(m$PBIAS, na.rm = TRUE),
    n_oracle_sets = nrow(b),
    stringsAsFactors = FALSE
  )
  msg(w$gauge_id, " ", w$window, " oracle done")
}
future::plan(future::sequential)

oracle <- do.call(rbind, out_rows)
oracle$gap_spf <- oracle$KGE_oracle - oracle$KGE_spf
oracle$gap_czip <- oracle$KGE_oracle - oracle$KGE_czip
oracle$frac_closed <- ifelse(oracle$gap_spf > 0.01,
                             (oracle$KGE_czip - oracle$KGE_spf) / oracle$gap_spf,
                             NA_real_)
utils::write.csv(oracle, file.path(DIR_HIND, "hindcast_oracle.csv"),
                 row.names = FALSE)

sm <- data.frame(
  n = nrow(oracle),
  catchments = length(unique(oracle$gauge_id)),
  mean_KGE_spf = mean(oracle$KGE_spf),
  mean_KGE_czip = mean(oracle$KGE_czip),
  mean_KGE_oracle = mean(oracle$KGE_oracle),
  mean_gap_spf = mean(oracle$gap_spf),
  mean_gap_czip = mean(oracle$gap_czip),
  mean_frac_closed = mean(oracle$frac_closed, na.rm = TRUE),
  stringsAsFactors = FALSE
)
utils::write.csv(sm, file.path(DIR_HIND, "hindcast_oracle_summary.csv"),
                 row.names = FALSE)
cat("\nOracle summary:\n"); print(sm)
msg("oracle benchmark complete")
