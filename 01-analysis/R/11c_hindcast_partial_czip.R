# =============================================================================
# 11c_hindcast_partial_czip.R
#
# Partial CZIPEF hindcast.
#
# Full CZIPEF replaces all 12 parameters with destination-pool draws, which
# destroys local physiographic information. Partial CZIPEF keeps the target
# catchment's own parameters and replaces only the climate-sensitive subset:
#
#   main set: FC, beta, SFCF, TT, CFMAX
#   sensitivity: main set + LP
#
# The replacement values are copied from a randomly chosen donor set in the
# destination-class pool, so the joint structure among the replaced parameters
# is preserved.
#
# Run after 11_hindcast_validation.R.
#
# Output (02-outputs/revision/validation/hindcast/):
#   hindcast_partial_czip.csv
#   hindcast_partial_summary.csv
#   hindcast_partial_case_studies.csv
#   hindcast_partial.png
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

meta <- read_catchment_meta()
N_HIND_KEEP <- 20L

DIR_HIND <- file.path(DIR_VALID, "hindcast")
res_f <- file.path(DIR_HIND, "hindcast_windows.csv")
if (!file.exists(res_f)) stop("Run 11_hindcast_validation.R first.")
res <- read.csv(res_f, stringsAsFactors = FALSE)
cc <- res[res$usable & is.finite(res$KGE_spf), , drop = FALSE]
if (!nrow(cc)) stop("No usable class-change windows.")

win_input <- read.csv(file.path(DIR_HIND, "hindcast_windows_input.csv"),
                      stringsAsFactors = FALSE)
cc <- merge(cc, win_input[, c("gauge_id", "window", "window_start", "window_end")],
            by = c("gauge_id", "window"), all.x = TRUE)

ps_files <- list.files(file.path(DIR_HIND, "psets"),
                       pattern = "\\.csv$", full.names = TRUE)
ps <- do.call(rbind, lapply(ps_files, read.csv))
cal <- read.csv(file.path(DIR_HIND, "hindcast_calibration.csv"),
                stringsAsFactors = FALSE)
ps <- merge(ps, cal[, c("gauge_id", "cal_class")], by = "gauge_id")

evaluate_pars <- function(f, pars) {
  eval_idx <- seq.int(min(WARMUP_DAYS + 1L, length(f$Q)), length(f$Q))
  m <- t(vapply(seq_len(nrow(pars)), function(i) {
    q <- hbv(unlist(pars[i, PAR_NAMES], use.names = FALSE),
             f$P, f$Temp, f$PET)
    perf_metrics(f$Q[eval_idx], q[eval_idx])
  }, numeric(3)))
  as.data.frame(m)
}

# Parameter sets. Main set follows the CDF/sensitivity evidence in the
# manuscript: FC, beta, SFCF, TT and CFMAX separate most strongly by class.
SETS <- list(
  main = c("FC", "beta", "SFCF", "TT", "CFMAX"),
  plus_LP = c("FC", "beta", "LP", "SFCF", "TT", "CFMAX")
)

make_partial <- function(own, pool, cols, seed) {
  set.seed(seed)
  idx <- sample.int(nrow(pool), nrow(own), replace = TRUE)
  out <- own
  out[, cols] <- pool[idx, cols]
  out
}

out_rows <- list()
for (i in seq_len(nrow(cc))) {
  w <- cc[i, ]
  own <- ps[ps$gauge_id == w$gauge_id, , drop = FALSE]
  own <- utils::head(own[order(-own$KGE), , drop = FALSE], N_HIND_KEEP <- 20L)
  pool <- ps[ps$cal_class == w$class_win & ps$gauge_id != w$gauge_id, ,
             drop = FALSE]
  if (!nrow(own) || nrow(pool) < 20L) next

  fw <- tryCatch(read_forcing(w$gauge_id,
                              period = c(start = w$window_start,
                                         end = w$window_end),
                              latitude = meta$gauge_lat[match(w$gauge_id, meta$gauge_id)]),
                 error = function(e) NULL)
  if (is.null(fw)) next

  for (nm in names(SETS)) {
    cols <- SETS[[nm]]
    pset <- make_partial(own, pool, cols,
                         seed = hash_seed(paste(w$gauge_id, w$window, nm)))
    m <- evaluate_pars(fw, pset)
    out_rows[[length(out_rows) + 1L]] <- data.frame(
      gauge_id = w$gauge_id,
      window = w$window,
      cal_class = w$cal_class,
      class_win = w$class_win,
      set = nm,
      replaced = paste(cols, collapse = ","),
      pool_catch = w$pool_catch,
      KGE_spf = w$KGE_spf,
      PBIAS_spf = w$PBIAS_spf,
      KGE_czip_full = w$KGE_czip,
      KGE_partial = median(m$KGE, na.rm = TRUE),
      NSE_partial = median(m$NSE, na.rm = TRUE),
      PBIAS_partial = median(m$PBIAS, na.rm = TRUE),
      stringsAsFactors = FALSE
    )
  }
  msg(w$gauge_id, " ", w$window, " partial done")
}

part <- do.call(rbind, out_rows)
part$dKGE <- part$KGE_partial - part$KGE_spf
part$dKGE_full <- part$KGE_czip_full - part$KGE_spf
part$dabsPBIAS <- abs(part$PBIAS_partial) - abs(part$PBIAS_spf)
utils::write.csv(part, file.path(DIR_HIND, "hindcast_partial_czip.csv"),
                 row.names = FALSE)

# Merge oracle if available
oracle_f <- file.path(DIR_HIND, "hindcast_oracle.csv")
if (file.exists(oracle_f)) {
  oracle <- read.csv(oracle_f, stringsAsFactors = FALSE)
  part <- merge(part, oracle[, c("gauge_id", "window", "KGE_oracle")],
                by = c("gauge_id", "window"), all.x = TRUE)
} else {
  part$KGE_oracle <- NA_real_
}

sm <- do.call(rbind, lapply(split(part, part$set), function(d) {
  data.frame(
    set = d$set[1],
    n = nrow(d),
    catchments = length(unique(d$gauge_id)),
    mean_KGE_spf = mean(d$KGE_spf),
    mean_KGE_partial = mean(d$KGE_partial),
    mean_KGE_full = mean(d$KGE_czip_full),
    mean_KGE_oracle = mean(d$KGE_oracle, na.rm = TRUE),
    mean_dKGE = mean(d$dKGE),
    median_dKGE = median(d$dKGE),
    pct_better = 100 * mean(d$dKGE > 0),
    mean_dabsPBIAS = mean(d$dabsPBIAS),
    pct_PBIAS_better = 100 * mean(d$dabsPBIAS < 0),
    stringsAsFactors = FALSE
  )
}))
utils::write.csv(sm, file.path(DIR_HIND, "hindcast_partial_summary.csv"),
                 row.names = FALSE)
print(sm)

cat("\nPaired tests (main set):\n")
d <- part[part$set == "main", ]
print(t.test(d$dKGE))
print(wilcox.test(d$dKGE, exact = FALSE))
m0 <- lme4::lmer(dKGE ~ 1 + (1 | gauge_id), data = d, REML = FALSE)
print(summary(m0)$coefficients)

case <- d |>
  dplyr::arrange(dplyr::desc(dKGE)) |>
  dplyr::select(gauge_id, window, cal_class, class_win, pool_catch,
                KGE_spf, KGE_partial, KGE_czip_full, KGE_oracle,
                dKGE, PBIAS_partial, dabsPBIAS) |>
  utils::head(15)
utils::write.csv(case, file.path(DIR_HIND, "hindcast_partial_case_studies.csv"),
                 row.names = FALSE)

# Figure
p1 <- ggplot2::ggplot(d, ggplot2::aes(KGE_spf, KGE_partial)) +
  ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                       colour = "grey50") +
  ggplot2::geom_point(ggplot2::aes(colour = dKGE > 0), size = 1.8,
                      alpha = 0.8) +
  ggplot2::scale_colour_manual(values = c(`TRUE` = "#0072B2",
                                          `FALSE` = "#D55E00"),
                               labels = c(`TRUE` = "Partial better",
                                          `FALSE` = "SPF better"),
                               name = NULL) +
  ggplot2::labs(x = "SPF KGE", y = "Partial CZIPEF KGE",
                title = "Partial CZIPEF") +
  ggplot2::theme_classic(base_size = 10)

p2 <- d |>
  dplyr::select(KGE_spf, KGE_partial, KGE_czip_full, KGE_oracle) |>
  tidyr::pivot_longer(everything(), names_to = "set", values_to = "KGE") |>
  ggplot2::ggplot(ggplot2::aes(set, KGE, fill = set)) +
  ggplot2::geom_boxplot(width = 0.6, alpha = 0.8, outlier.size = 0.8) +
  ggplot2::scale_fill_manual(values = c(KGE_spf = "#0072B2",
                                        KGE_partial = "#009E73",
                                        KGE_czip_full = "#D55E00",
                                        KGE_oracle = "grey55"),
                             guide = "none") +
  ggplot2::labs(x = NULL, y = "KGE", title = "Distributions") +
  ggplot2::theme_classic(base_size = 10) +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1))

ggplot2::ggsave(file.path(DIR_HIND, "hindcast_partial.png"),
                p1 + p2 + patchwork::plot_layout(ncol = 2),
                width = 200 / 25.4, height = 85 / 25.4, dpi = 300)
msg("partial CZIPEF hindcast complete")
