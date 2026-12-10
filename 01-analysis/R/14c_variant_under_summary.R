suppressPackageStartupMessages({
  library(ggplot2)
  library(tidyr)
  library(dplyr)
  library(patchwork)
})

PROJ <- Sys.getenv("TSFT_PROJ", unset = getwd())
DIR_OBS <- file.path(PROJ, "02-outputs/revision/validation/observed_thresholds")
sel <- read.csv(file.path(DIR_OBS, "variant_under_catchments.csv"),
                stringsAsFactors = FALSE)
thr <- read.csv(file.path(DIR_OBS, "variant_under_thresholds.csv"),
                stringsAsFactors = FALSE)
ref <- read.csv(file.path(PROJ, "02-outputs/revision/thresholds/comparison.csv"),
                stringsAsFactors = FALSE)
ref <- ref[ref$indicator == "mar", c("gauge_id", "p_thr_iso_spf", "p_thr_iso_czip")]

val <- merge(sel[, c("gauge_id", "p_obs", "p_obs_lo", "p_obs_hi", "bias_spf")],
             ref, by = "gauge_id")
val <- merge(val, thr, by = "gauge_id", all.x = TRUE)
val_wide <- val |>
  dplyr::select(gauge_id, p_obs, p_obs_lo, p_obs_hi, p_thr_iso_spf,
                p_thr_iso_czip, variant, p_thr) |>
  tidyr::pivot_wider(names_from = variant, values_from = p_thr)
val_wide$bias_spf <- val_wide$p_thr_iso_spf - val_wide$p_obs
val_wide$bias_czip <- val_wide$p_thr_iso_czip - val_wide$p_obs
val_wide$bias_partial <- val_wide$partial - val_wide$p_obs
val_wide$bias_ks <- val_wide$ks - val_wide$p_obs
write.csv(val_wide, file.path(DIR_OBS, "variant_under_validation.csv"),
          row.names = FALSE)
print(val_wide)

sm <- data.frame(
  variant = c("SPF", "full CZIPEF", "partial", "KS"),
  n = c(sum(is.finite(val_wide$bias_spf)), sum(is.finite(val_wide$bias_czip)),
        sum(is.finite(val_wide$bias_partial)), sum(is.finite(val_wide$bias_ks))),
  mean_bias = c(mean(val_wide$bias_spf, na.rm = TRUE),
                mean(val_wide$bias_czip, na.rm = TRUE),
                mean(val_wide$bias_partial, na.rm = TRUE),
                mean(val_wide$bias_ks, na.rm = TRUE)),
  MAE = c(mean(abs(val_wide$bias_spf), na.rm = TRUE),
          mean(abs(val_wide$bias_czip), na.rm = TRUE),
          mean(abs(val_wide$bias_partial), na.rm = TRUE),
          mean(abs(val_wide$bias_ks), na.rm = TRUE)),
  pct_closer = c(0,
                 mean(abs(val_wide$bias_czip) < abs(val_wide$bias_spf), na.rm = TRUE) * 100,
                 mean(abs(val_wide$bias_partial) < abs(val_wide$bias_spf), na.rm = TRUE) * 100,
                 mean(abs(val_wide$bias_ks) < abs(val_wide$bias_spf), na.rm = TRUE) * 100)
)
write.csv(sm, file.path(DIR_OBS, "variant_under_summary.csv"), row.names = FALSE)
cat("\nAll available:\n"); print(sm)

cc <- val_wide[is.finite(val_wide$bias_spf) & is.finite(val_wide$bias_czip) &
               is.finite(val_wide$bias_partial) & is.finite(val_wide$bias_ks), ]
sm_cc <- data.frame(
  variant = c("SPF", "full CZIPEF", "partial", "KS"),
  n = nrow(cc),
  mean_bias = c(mean(cc$bias_spf), mean(cc$bias_czip),
                mean(cc$bias_partial), mean(cc$bias_ks)),
  MAE = c(mean(abs(cc$bias_spf)), mean(abs(cc$bias_czip)),
          mean(abs(cc$bias_partial)), mean(abs(cc$bias_ks))),
  pct_closer = c(0,
                 mean(abs(cc$bias_czip) < abs(cc$bias_spf)) * 100,
                 mean(abs(cc$bias_partial) < abs(cc$bias_spf)) * 100,
                 mean(abs(cc$bias_ks) < abs(cc$bias_spf)) * 100)
)
write.csv(sm_cc, file.path(DIR_OBS, "variant_under_summary_complete.csv"),
          row.names = FALSE)
cat("\nComplete cases:\n"); print(sm_cc)

p1 <- val_wide |>
  dplyr::select(gauge_id, p_obs, p_thr_iso_spf, partial, ks) |>
  tidyr::pivot_longer(-c(gauge_id, p_obs), names_to = "variant",
                      values_to = "p_thr") |>
  ggplot(aes(p_obs, p_thr, colour = variant)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(size = 2) +
  labs(x = "Observed threshold", y = "Variant threshold",
       title = "Under-reporting subset") +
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

ggsave(file.path(DIR_OBS, "variant_under.png"),
       p1 + p2 + plot_layout(ncol = 2),
       width = 220 / 25.4, height = 90 / 25.4, dpi = 300)
cat("\nSaved under-reporting summaries and figure.\n")
