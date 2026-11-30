# =============================================================================
# 13_hindcast_physio_matched.R
#
# Physiographically matched pools for the historical hindcast.
#
# Instead of pooling every catchment in the destination KG class, pool only the
# K nearest neighbours in standardized HydroATLAS physiographic space that are
# in the destination class. Test three variants on the same windows:
#
#   matched full      : replace all 12 parameters from the matched pool
#   matched partial   : replace FC, beta, SFCF, TT, CFMAX
#   matched KS        : replace parameters with KS D(source, destination) >= 0.3
#
# Run after 11_hindcast_validation.R.
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(patchwork)
})

PROJ <- "D:/Research/202505_Non_Stationarity_KG"
DIR_HIND <- file.path(PROJ, "02-outputs/revision/validation/hindcast")

source(file.path(PROJ, "01-analysis/R/00_config.R"))
source(file.path(PROJ, "01-analysis/R/01_functions.R"))
CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"
require_pkgs(c("dplyr", "tidyr", "ggplot2", "patchwork"))
future::plan(future::sequential)
meta <- read_catchment_meta()

K_MATCH <- 10L
KS_THR <- 0.30
CLIM_PARS <- c("FC", "beta", "SFCF", "TT", "CFMAX")

res <- read.csv(file.path(DIR_HIND, "hindcast_windows.csv"), stringsAsFactors = FALSE)
cc <- res[res$usable & is.finite(res$KGE_spf), , drop = FALSE]
win_input <- read.csv(file.path(DIR_HIND, "hindcast_windows_input.csv"),
                      stringsAsFactors = FALSE)
cc <- merge(cc, win_input[, c("gauge_id", "window", "window_start", "window_end")],
            by = c("gauge_id", "window"), all.x = TRUE)
if (!nrow(cc)) stop("No usable windows.")

ps_files <- list.files(file.path(DIR_HIND, "psets"), pattern = "\\.csv$",
                       full.names = TRUE)
ps <- do.call(rbind, lapply(ps_files, read.csv))
cal <- read.csv(file.path(DIR_HIND, "hindcast_calibration.csv"),
                stringsAsFactors = FALSE)
ps <- merge(ps, cal[, c("gauge_id", "cal_class")], by = "gauge_id")

# ---- Physiographic distance ------------------------------------------------
phys <- read_physiography()
vars <- c("ele_mt_smx", "slp_dg_sav", "for_pc_sse", "crp_pc_sse",
          "urb_pc_sse", "swc_pc_syr", "soc_th_sav", "slt_pc_sav",
          "snd_pc_sav", "kar_pc_sse", "gwt_cm_sav", "sgr_dk_sav",
          "ppd_pk_sav", "snw_pc_syr")
phys <- phys[phys$gauge_id %in% unique(ps$gauge_id), c("gauge_id", vars)]
for (v in vars) phys[[v]] <- log1p(pmax(phys[[v]], 0))
Z <- scale(as.matrix(phys[, vars]))
rownames(Z) <- phys$gauge_id
Dphys <- as.matrix(dist(Z))
cat("Physiographic matrix:", nrow(Dphys), "catchments\n")

nearest_donors <- function(target, cls, k = K_MATCH) {
  donors <- intersect(ps$gauge_id[ps$cal_class == cls], rownames(Dphys))
  donors <- setdiff(donors, target)
  if (!length(donors)) return(character())
  utils::head(donors[order(Dphys[target, donors])], k)
}

evaluate_pars <- function(f, pars) {
  eval_idx <- seq.int(min(WARMUP_DAYS + 1L, length(f$Q)), length(f$Q))
  m <- t(vapply(seq_len(nrow(pars)), function(i) {
    q <- hbv(unlist(pars[i, PAR_NAMES], use.names = FALSE),
             f$P, f$Temp, f$PET)
    perf_metrics(f$Q[eval_idx], q[eval_idx])
  }, numeric(3)))
  as.data.frame(m)
}

copy_from_pool <- function(own, pool, cols, seed) {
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
  own <- utils::head(own[order(-own$KGE), , drop = FALSE], 20L)
  if (!nrow(own)) next

  donors_src <- nearest_donors(w$gauge_id, w$cal_class)
  donors_dst <- nearest_donors(w$gauge_id, w$class_win)
  if (!length(donors_dst)) next
  src <- ps[ps$gauge_id %in% donors_src, , drop = FALSE]
  dst <- ps[ps$gauge_id %in% donors_dst, , drop = FALSE]
  if (nrow(dst) < 20L) next

  fw <- tryCatch(read_forcing(w$gauge_id,
                              period = c(start = w$window_start,
                                         end = w$window_end),
                              latitude = meta$gauge_lat[match(w$gauge_id, meta$gauge_id)]),
                 error = function(e) NULL)
  if (is.null(fw)) next

  # matched full
  m_full <- evaluate_pars(fw, copy_from_pool(own, dst, PAR_NAMES,
                                             hash_seed(paste(w$gauge_id, w$window, "full"))))
  # matched fixed partial
  m_part <- evaluate_pars(fw, copy_from_pool(own, dst, CLIM_PARS,
                                             hash_seed(paste(w$gauge_id, w$window, "part"))))
  # matched KS
  if (nrow(src) >= 20L) {
    D <- vapply(PAR_NAMES, function(p) {
      unname(suppressWarnings(ks.test(src[[p]], dst[[p]])$statistic))
    }, numeric(1))
    ks_cols <- PAR_NAMES[D >= KS_THR]
  } else ks_cols <- character(0)
  m_ks <- if (length(ks_cols)) {
    evaluate_pars(fw, copy_from_pool(own, dst, ks_cols,
                                     hash_seed(paste(w$gauge_id, w$window, "ks"))))
  } else {
    evaluate_pars(fw, own)
  }

  out_rows[[length(out_rows) + 1L]] <- data.frame(
    gauge_id = w$gauge_id, window = w$window,
    cal_class = w$cal_class, class_win = w$class_win,
    n_src_donors = length(donors_src), n_dst_donors = length(donors_dst),
    KGE_spf = w$KGE_spf, PBIAS_spf = w$PBIAS_spf,
    KGE_full = median(m_full$KGE, na.rm = TRUE),
    KGE_partial = median(m_part$KGE, na.rm = TRUE),
    KGE_ks = median(m_ks$KGE, na.rm = TRUE),
    n_ks_replaced = length(ks_cols),
    PBIAS_full = median(m_full$PBIAS, na.rm = TRUE),
    PBIAS_partial = median(m_part$PBIAS, na.rm = TRUE),
    PBIAS_ks = median(m_ks$PBIAS, na.rm = TRUE),
    stringsAsFactors = FALSE
  )
  msg(w$gauge_id, " ", w$window, " matched done")
}

out <- do.call(rbind, out_rows)
out$d_full <- out$KGE_full - out$KGE_spf
out$d_partial <- out$KGE_partial - out$KGE_spf
out$d_ks <- out$KGE_ks - out$KGE_spf
write.csv(out, file.path(DIR_HIND, "hindcast_physio_matched.csv"),
          row.names = FALSE)

sm <- data.frame(
  variant = c("matched full", "matched partial", "matched KS"),
  n = nrow(out),
  mean_KGE_spf = mean(out$KGE_spf),
  mean_KGE = c(mean(out$KGE_full), mean(out$KGE_partial), mean(out$KGE_ks)),
  mean_dKGE = c(mean(out$d_full), mean(out$d_partial), mean(out$d_ks)),
  median_dKGE = c(median(out$d_full), median(out$d_partial), median(out$d_ks)),
  pct_better = 100 * c(mean(out$d_full > 0), mean(out$d_partial > 0),
                       mean(out$d_ks > 0)),
  stringsAsFactors = FALSE
)
write.csv(sm, file.path(DIR_HIND, "hindcast_physio_matched_summary.csv"),
          row.names = FALSE)
print(sm)

# Figure
p1 <- out |>
  dplyr::select(KGE_spf, KGE_full, KGE_partial, KGE_ks) |>
  tidyr::pivot_longer(everything(), names_to = "set", values_to = "KGE") |>
  ggplot(aes(set, KGE, fill = set)) +
  geom_boxplot(width = 0.6, alpha = 0.8, outlier.size = 0.8) +
  scale_fill_manual(values = c(KGE_spf = "#0072B2",
                               KGE_full = "#D55E00",
                               KGE_partial = "#009E73",
                               KGE_ks = "#CC79A7"),
                    guide = "none") +
  labs(x = NULL, y = "KGE", title = "Physiographically matched pools") +
  theme_classic(base_size = 10) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

p2 <- out |>
  dplyr::select(d_full, d_partial, d_ks) |>
  tidyr::pivot_longer(everything(), names_to = "variant", values_to = "dKGE") |>
  ggplot(aes(variant, dKGE, fill = variant)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_boxplot(width = 0.6, alpha = 0.8, outlier.size = 0.8) +
  scale_fill_manual(values = c(d_full = "#D55E00",
                               d_partial = "#009E73",
                               d_ks = "#CC79A7"),
                    guide = "none") +
  labs(x = NULL, y = "KGE difference vs SPF", title = "Change vs SPF") +
  theme_classic(base_size = 10) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

ggsave(file.path(DIR_HIND, "hindcast_physio_matched.png"),
       p1 + p2 + plot_layout(ncol = 2),
       width = 220 / 25.4, height = 90 / 25.4, dpi = 300)
msg("physiographically matched hindcast complete")
