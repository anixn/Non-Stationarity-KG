suppressPackageStartupMessages({
  library(ggplot2)
  library(tidyr)
  library(dplyr)
  library(patchwork)
})

DIR_OBS <- "D:/Research/202505_Non_Stationarity_KG/02-outputs/revision/validation/observed_thresholds"
val <- read.csv(file.path(DIR_OBS, "variant_threshold_validation.csv"),
                stringsAsFactors = FALSE)
print(val)

summ <- function(x, label) {
  ok <- is.finite(x)
  c(variant = label, n = sum(ok), mean_bias = mean(x[ok]),
    MAE = mean(abs(x[ok])),
    pct_closer = NA_real_)
}

# Complete-case comparison across SPF, full, partial, KS
cc <- val[is.finite(val$bias_spf) & is.finite(val$bias_czip) &
          is.finite(val$bias_partial) & is.finite(val$bias_ks), ]
cat("\nComplete cases:", nrow(cc), "\n")

sm <- data.frame(
  variant = c("SPF", "full CZIPEF", "partial", "KS"),
  n = c(sum(is.finite(val$bias_spf)), sum(is.finite(val$bias_czip)),
        sum(is.finite(val$bias_partial)), sum(is.finite(val$bias_ks))),
  mean_bias = c(mean(val$bias_spf, na.rm = TRUE),
                mean(val$bias_czip, na.rm = TRUE),
                mean(val$bias_partial, na.rm = TRUE),
                mean(val$bias_ks, na.rm = TRUE)),
  MAE = c(mean(abs(val$bias_spf), na.rm = TRUE),
          mean(abs(val$bias_czip), na.rm = TRUE),
          mean(abs(val$bias_partial), na.rm = TRUE),
          mean(abs(val$bias_ks), na.rm = TRUE)),
  pct_closer = c(0,
                 mean(abs(val$bias_czip) < abs(val$bias_spf), na.rm = TRUE) * 100,
                 mean(abs(val$bias_partial) < abs(val$bias_spf), na.rm = TRUE) * 100,
                 mean(abs(val$bias_ks) < abs(val$bias_spf), na.rm = TRUE) * 100)
)
write.csv(sm, file.path(DIR_OBS, "variant_threshold_summary_fixed.csv"),
          row.names = FALSE)
cat("\nAll available cases:\n"); print(sm)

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
write.csv(sm_cc, file.path(DIR_OBS, "variant_threshold_summary_complete.csv"),
          row.names = FALSE)
cat("\nComplete-case comparison:\n"); print(sm_cc)

# Figure
p1 <- val |>
  dplyr::select(gauge_id, p_obs, p_thr_iso_spf, partial, ks) |>
  tidyr::pivot_longer(-c(gauge_id, p_obs), names_to = "variant",
                      values_to = "p_thr") |>
  ggplot(aes(p_obs, p_thr, colour = variant)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(size = 2) +
  labs(x = "Observed threshold", y = "Variant threshold",
       title = "Variant thresholds vs observed") +
  theme_classic(base_size = 10)

p2 <- val |>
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

ggsave(file.path(DIR_OBS, "variant_threshold.png"),
       p1 + p2 + plot_layout(ncol = 2),
       width = 220 / 25.4, height = 90 / 25.4, dpi = 300)
cat("\nSaved fixed summaries and figure.\n")
