# =============================================================================
# 11d_hindcast_ks_partial_czip.R
#
# KS-conditioned Partial CZIPEF.
#
# Instead of a fixed climate-sensitive subset, replace a parameter only when
# its distribution differs substantially between the source (calibration) class
# and the destination (validation-window) class. The test statistic is the
# two-sample Kolmogorov-Smirnov D.
#
#   replace parameter p if KS D(source pool, destination pool) >= threshold
#
# The replacement values are copied from a random donor set in the destination
# pool, so the joint structure among the replaced parameters is preserved.
# Parameters below the threshold keep the target catchment's own values.
#
# Main threshold: 0.30. Sensitivity: 0.20 and 0.40.
#
# Run after 11_hindcast_validation.R.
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
N_KEEP <- 20L
THRESHOLDS <- c(0.20, 0.30, 0.40)
MAIN_THR <- 0.30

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

# KS table for every window x parameter
ks_rows <- list()
for (i in seq_len(nrow(cc))) {
  w <- cc[i, ]
  src <- ps[ps$cal_class == w$cal_class & ps$gauge_id != w$gauge_id, ,
            drop = FALSE]
  dst <- ps[ps$cal_class == w$class_win & ps$gauge_id != w$gauge_id, ,
            drop = FALSE]
  if (nrow(src) < 20L || nrow(dst) < 20L) next
  if (length(unique(src$gauge_id)) < 5L ||
      length(unique(dst$gauge_id)) < 5L) next
  for (p in PAR_NAMES) {
    kt <- suppressWarnings(stats::ks.test(src[[p]], dst[[p]]))
    ks_rows[[length(ks_rows) + 1L]] <- data.frame(
      gauge_id = w$gauge_id, window = w$window,
      cal_class = w$cal_class, class_win = w$class_win,
      parameter = p,
      D = unname(kt$statistic),
      p_value = kt$p.value,
      n_src = nrow(src), n_dst = nrow(dst),
      stringsAsFactors = FALSE
    )
  }
}
ks <- do.call(rbind, ks_rows)
utils::write.csv(ks, file.path(DIR_HIND, "hindcast_ks_stats.csv"),
                 row.names = FALSE)

# Simulate for each threshold
out_rows <- list()
for (thr in THRESHOLDS) {
  for (i in seq_len(nrow(cc))) {
    w <- cc[i, ]
    src <- ps[ps$cal_class == w$cal_class & ps$gauge_id != w$gauge_id, ,
              drop = FALSE]
    dst <- ps[ps$cal_class == w$class_win & ps$gauge_id != w$gauge_id, ,
              drop = FALSE]
    if (nrow(src) < 20L || nrow(dst) < 20L) next
    if (length(unique(src$gauge_id)) < 5L ||
        length(unique(dst$gauge_id)) < 5L) next

    own <- ps[ps$gauge_id == w$gauge_id, , drop = FALSE]
    own <- utils::head(own[order(-own$KGE), , drop = FALSE], N_KEEP)
    if (!nrow(own)) next

    D <- vapply(PAR_NAMES, function(p) {
      unname(suppressWarnings(stats::ks.test(src[[p]], dst[[p]])$statistic))
    }, numeric(1))
    replace_cols <- PAR_NAMES[D >= thr]

    fw <- tryCatch(read_forcing(w$gauge_id,
                                period = c(start = w$window_start,
                                           end = w$window_end),
                                latitude = meta$gauge_lat[match(w$gauge_id, meta$gauge_id)]),
                   error = function(e) NULL)
    if (is.null(fw)) next

    pset <- own
    if (length(replace_cols)) {
      set.seed(hash_seed(paste(w$gauge_id, w$window, thr)))
      idx <- sample.int(nrow(dst), nrow(own), replace = TRUE)
      pset[, replace_cols] <- dst[idx, replace_cols]
    }
    m <- evaluate_pars(fw, pset)

    out_rows[[length(out_rows) + 1L]] <- data.frame(
      gauge_id = w$gauge_id,
      window = w$window,
      cal_class = w$cal_class,
      class_win = w$class_win,
      threshold = thr,
      n_replaced = length(replace_cols),
      replaced = paste(replace_cols, collapse = ","),
      pool_catch = w$pool_catch,
      KGE_spf = w$KGE_spf,
      PBIAS_spf = w$PBIAS_spf,
      KGE_partial = median(m$KGE, na.rm = TRUE),
      NSE_partial = median(m$NSE, na.rm = TRUE),
      PBIAS_partial = median(m$PBIAS, na.rm = TRUE),
      stringsAsFactors = FALSE
    )
  }
  msg("threshold ", thr, " done")
}

part <- do.call(rbind, out_rows)
part$dKGE <- part$KGE_partial - part$KGE_spf
part$dabsPBIAS <- abs(part$PBIAS_partial) - abs(part$PBIAS_spf)

oracle_f <- file.path(DIR_HIND, "hindcast_oracle.csv")
if (file.exists(oracle_f)) {
  oracle <- read.csv(oracle_f, stringsAsFactors = FALSE)
  part <- merge(part, oracle[, c("gauge_id", "window", "KGE_oracle")],
                by = c("gauge_id", "window"), all.x = TRUE)
} else part$KGE_oracle <- NA_real_

full_f <- file.path(DIR_HIND, "hindcast_windows.csv")
full <- read.csv(full_f, stringsAsFactors = FALSE)
part <- merge(part, full[, c("gauge_id", "window", "KGE_czip")],
              by = c("gauge_id", "window"), all.x = TRUE)
names(part)[names(part) == "KGE_czip"] <- "KGE_full"

utils::write.csv(part, file.path(DIR_HIND, "hindcast_ks_partial.csv"),
                 row.names = FALSE)

sm <- do.call(rbind, lapply(split(part, part$threshold), function(d) {
  data.frame(
    threshold = d$threshold[1],
    n = nrow(d),
    catchments = length(unique(d$gauge_id)),
    mean_replaced = mean(d$n_replaced),
    mean_KGE_spf = mean(d$KGE_spf),
    mean_KGE_partial = mean(d$KGE_partial),
    mean_KGE_full = mean(d$KGE_full),
    mean_KGE_oracle = mean(d$KGE_oracle, na.rm = TRUE),
    mean_dKGE = mean(d$dKGE),
    median_dKGE = median(d$dKGE),
    pct_better = 100 * mean(d$dKGE > 0),
    mean_dabsPBIAS = mean(d$dabsPBIAS),
    pct_PBIAS_better = 100 * mean(d$dabsPBIAS < 0),
    stringsAsFactors = FALSE
  )
}))
utils::write.csv(sm, file.path(DIR_HIND, "hindcast_ks_partial_summary.csv"),
                 row.names = FALSE)
print(sm)

d <- part[part$threshold == MAIN_THR, ]
cat("\nMain threshold", MAIN_THR, "paired tests:\n")
print(t.test(d$dKGE))
print(wilcox.test(d$dKGE, exact = FALSE))
print(summary(lme4::lmer(dKGE ~ 1 + (1 | gauge_id), data = d, REML = FALSE))$coefficients)

case <- d |>
  dplyr::arrange(dplyr::desc(dKGE)) |>
  dplyr::select(gauge_id, window, cal_class, class_win, n_replaced, replaced,
                pool_catch, KGE_spf, KGE_partial, KGE_full, KGE_oracle,
                dKGE, PBIAS_partial, dabsPBIAS) |>
  utils::head(15)
utils::write.csv(case, file.path(DIR_HIND, "hindcast_ks_partial_case_studies.csv"),
                 row.names = FALSE)

# Figure: performance vs threshold and KGE distributions
p1 <- sm |>
  ggplot2::ggplot(ggplot2::aes(factor(threshold), mean_KGE_partial)) +
  ggplot2::geom_col(fill = "#009E73", width = 0.6) +
  ggplot2::geom_hline(yintercept = mean(part$KGE_spf), linetype = "dashed",
                      colour = "#0072B2") +
  ggplot2::geom_hline(yintercept = mean(part$KGE_full), linetype = "dotted",
                      colour = "#D55E00") +
  ggplot2::labs(x = "KS threshold", y = "Mean KGE",
                title = "KS-conditioned Partial CZIPEF") +
  ggplot2::theme_classic(base_size = 10)

p2 <- d |>
  dplyr::select(KGE_spf, KGE_partial, KGE_full, KGE_oracle) |>
  tidyr::pivot_longer(everything(), names_to = "set", values_to = "KGE") |>
  ggplot2::ggplot(ggplot2::aes(set, KGE, fill = set)) +
  ggplot2::geom_boxplot(width = 0.6, alpha = 0.8, outlier.size = 0.8) +
  ggplot2::scale_fill_manual(values = c(KGE_spf = "#0072B2",
                                        KGE_partial = "#009E73",
                                        KGE_full = "#D55E00",
                                        KGE_oracle = "grey55"),
                             guide = "none") +
  ggplot2::labs(x = NULL, y = "KGE", title = "Distributions, threshold 0.30") +
  ggplot2::theme_classic(base_size = 10) +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1))

ggplot2::ggsave(file.path(DIR_HIND, "hindcast_ks_partial.png"),
                p1 + p2 + patchwork::plot_layout(ncol = 2),
                width = 220 / 25.4, height = 85 / 25.4, dpi = 300)
msg("KS-conditioned partial CZIPEF complete")
