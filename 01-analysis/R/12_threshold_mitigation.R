# =============================================================================
# 12_threshold_mitigation.R
#
# Step 1: threshold shrinkage / blending
# Step 2: regime-specific application
#
# Uses the observed-threshold validation from 11e.
# No new HBV runs.
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(patchwork)
})

PROJ <- "D:/Research/202505_Non_Stationarity_KG"
DIR_OBS <- file.path(PROJ, "02-outputs/revision/validation/observed_thresholds")
DIR_KG <- file.path(PROJ, "02-outputs/revision/kg")
DIR_HIND <- file.path(PROJ, "02-outputs/revision/validation/hindcast")

val <- read.csv(file.path(DIR_OBS, "threshold_validation.csv"),
                stringsAsFactors = FALSE)
d <- val[val$indicator == "mar" &
         is.finite(val$p_obs) &
         is.finite(val$p_thr_iso_spf) &
         is.finite(val$p_thr_iso_czip), ]
d$d_p <- d$p_thr_iso_czip - d$p_thr_iso_spf
d$needed <- d$p_obs - d$p_thr_iso_spf
d$bias_spf <- d$p_thr_iso_spf - d$p_obs
d$bias_czip <- d$p_thr_iso_czip - d$p_obs

# ---- Step 1: shrinkage ------------------------------------------------------
ww <- seq(0, 1, by = 0.05)
shrink <- do.call(rbind, lapply(ww, function(w) {
  p_adj <- d$p_thr_iso_spf + w * d$d_p
  err <- p_adj - d$p_obs
  data.frame(
    w = w,
    mean_bias = mean(err),
    median_bias = median(err),
    MAE = mean(abs(err)),
    RMSE = sqrt(mean(err^2)),
    pct_closer_than_spf = 100 * mean(abs(err) < abs(d$bias_spf)),
    pct_under = 100 * mean(err > 0)
  )
}))
write.csv(shrink, file.path(DIR_OBS, "threshold_shrinkage_summary.csv"),
          row.names = FALSE)
w_opt <- shrink$w[which.min(shrink$MAE)]
cat("Optimal shrinkage w (MAE):", w_opt, "\n")
print(shrink[shrink$w %in% c(0, 0.25, 0.5, 0.75, 1, w_opt), ])

# ---- Step 2: regimes --------------------------------------------------------
tr <- read.csv(file.path(DIR_KG, "kg_transition_summary.csv"),
               stringsAsFactors = FALSE)
ks <- read.csv(file.path(DIR_HIND, "hindcast_ks_partial.csv"),
               stringsAsFactors = FALSE)
ks <- ks[ks$threshold == 0.3, ]
ks_agg <- ks |>
  group_by(gauge_id) |>
  summarise(max_replaced = max(n_replaced, na.rm = TRUE),
            mean_replaced = mean(n_replaced, na.rm = TRUE),
            .groups = "drop")

d <- merge(d, tr[, c("gauge_id", "frac_changed")], by = "gauge_id", all.x = TRUE)
d <- merge(d, ks_agg, by = "gauge_id", all.x = TRUE)
d$high_change <- d$frac_changed >= median(d$frac_changed, na.rm = TRUE)
d$any_replaced <- d$max_replaced > 0
d$multi_replaced <- d$max_replaced >= 2

regime_summary <- function(dd, label) {
  dd <- dd[is.finite(dd$p_obs) & is.finite(dd$p_thr_iso_spf) &
             is.finite(dd$p_thr_iso_czip), ]
  if (!nrow(dd)) return(NULL)
  dd$needed <- dd$p_obs - dd$p_thr_iso_spf
  dd$moved <- dd$p_thr_iso_czip - dd$p_thr_iso_spf
  data.frame(
    regime = label,
    n = nrow(dd),
    catchments = length(unique(dd$gauge_id)),
    mean_bias_spf = mean(dd$bias_spf),
    mean_bias_czip = mean(dd$bias_czip),
    MAE_spf = mean(abs(dd$bias_spf)),
    MAE_czip = mean(abs(dd$bias_czip)),
    pct_czip_closer = 100 * mean(abs(dd$bias_czip) < abs(dd$bias_spf)),
    pct_spf_under = 100 * mean(dd$bias_spf > 0),
    same_direction = 100 * mean(sign(dd$needed) == sign(dd$moved) &
                                  dd$needed != 0 & dd$moved != 0),
    cor_needed_moved = if (sd(dd$needed) > 0 & sd(dd$moved) > 0)
      cor(dd$needed, dd$moved) else NA_real_,
    .groups = "drop"
  )
}

reg <- rbind(
  regime_summary(d, "all"),
  regime_summary(d[d$high_change, ], "high class-change exposure"),
  regime_summary(d[!d$high_change, ], "low class-change exposure"),
  regime_summary(d[d$any_replaced, ], "KS: any parameter replaced"),
  regime_summary(d[!d$any_replaced, ], "KS: no parameter replaced"),
  regime_summary(d[d$multi_replaced, ], "KS: >=2 parameters replaced")
)
write.csv(reg, file.path(DIR_OBS, "threshold_regimes.csv"), row.names = FALSE)
print(reg)

# Save the per-catchment regime table
write.csv(d[, c("gauge_id", "p_obs", "p_thr_iso_spf", "p_thr_iso_czip",
                "bias_spf", "bias_czip", "frac_changed", "high_change",
                "max_replaced", "mean_replaced", "any_replaced",
                "multi_replaced")],
          file.path(DIR_OBS, "threshold_regime_catchments.csv"),
          row.names = FALSE)

# ---- Figure ----------------------------------------------------------------
p1 <- ggplot(shrink, aes(w, MAE)) +
  geom_line(colour = "#0072B2", linewidth = 0.8) +
  geom_point(colour = "#0072B2", size = 1.4) +
  geom_vline(xintercept = w_opt, linetype = "dashed", colour = "grey50") +
  labs(x = "Shrinkage weight w", y = "MAE of MAR threshold",
       title = "Threshold shrinkage") +
  theme_classic(base_size = 10)

p2 <- ggplot(shrink, aes(w, mean_bias)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_line(colour = "#D55E00", linewidth = 0.8) +
  geom_point(colour = "#D55E00", size = 1.4) +
  labs(x = "Shrinkage weight w", y = "Mean bias",
       title = "Mean bias") +
  theme_classic(base_size = 10)

p3 <- reg |>
  filter(regime != "all") |>
  ggplot(aes(regime, MAE_czip, fill = regime)) +
  geom_col(width = 0.65) +
  geom_hline(yintercept = mean(abs(d$bias_spf)), linetype = "dashed",
             colour = "#0072B2") +
  scale_fill_manual(values = rep(c("#009E73", "#D55E00"), length.out = 5),
                    guide = "none") +
  labs(x = NULL, y = "MAE with CZIPEF",
       title = "Regime-specific MAE") +
  theme_classic(base_size = 9) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

ggsave(file.path(DIR_OBS, "threshold_mitigation.png"),
       p1 + p2 + p3 + plot_layout(ncol = 3),
       width = 300 / 25.4, height = 90 / 25.4, dpi = 300)
cat("\nSaved threshold_shrinkage_summary.csv, threshold_regimes.csv and figure.\n")
