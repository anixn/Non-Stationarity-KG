# =============================================================================
# 15_validation_figures.R
#
# Manuscript validation figures, designed at the 160 mm text width.
#
#   fig_validation_thresholds  observed thresholds vs SPF/CZIPEF + bias
#   fig_validation_conditional conditional correction in the under-reporting subset
#
# Inputs:
#   validation/observed_thresholds/threshold_validation.csv
#   validation/observed_thresholds/variant_under_validation.csv
# =============================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(tidyr)
  library(patchwork)
})

PROJ <- Sys.getenv("TSFT_PROJ", unset = {
  p <- normalizePath(getwd(), winslash = "/", mustWork = FALSE)
  while (!dir.exists(file.path(p, "01-analysis")) && dirname(p) != p) p <- dirname(p)
  p
})
DIR_OBS <- file.path(PROJ, "02-outputs/revision/validation/observed_thresholds")
DIR_FIG <- file.path(PROJ, "02-outputs/revision/figures")

FIG_FONT <- "Arial"
theme_validation <- function(base_size = 10) {
  theme_classic(base_size = base_size, base_family = FIG_FONT) +
    theme(
      text = element_text(size = 9, colour = "black", family = FIG_FONT),
      axis.title = element_text(size = 10, colour = "black"),
      axis.text = element_text(size = 9, colour = "black"),
      plot.title = element_text(size = 10, hjust = 0,
                                margin = margin(b = 3)),
      plot.tag = element_text(size = 11, face = "bold"),
      legend.title = element_text(size = 9),
      legend.text = element_text(size = 9),
      legend.key.size = unit(3.5, "mm"),
      panel.grid.major.y = element_line(linewidth = 0.3, colour = "grey88"),
      panel.grid.major.x = element_blank(),
      plot.margin = margin(4, 6, 4, 4)
    )
}

save_validation <- function(p, name, h_mm = 65) {
  ggsave(file.path(DIR_FIG, paste0(name, ".pdf")), p,
         width = 160 / 25.4, height = h_mm / 25.4,
         device = grDevices::cairo_pdf, bg = "white")
  ggsave(file.path(DIR_FIG, paste0(name, ".png")), p,
         width = 160 / 25.4, height = h_mm / 25.4, dpi = 300, bg = "white")
  message("wrote ", name)
}

# ---- Observed-threshold validation -----------------------------------------
d <- read.csv(file.path(DIR_OBS, "threshold_validation.csv"),
              stringsAsFactors = FALSE)
d <- d[d$indicator == "mar" &
       is.finite(d$p_obs) & is.finite(d$p_thr_iso_spf) &
       is.finite(d$p_thr_iso_czip), ]
lims <- c(0.45, 1.35)

p1 <- ggplot(d, aes(p_thr_iso_spf, p_obs)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              colour = "grey45") +
  geom_errorbar(aes(ymin = p_obs_lo, ymax = p_obs_hi),
                width = 0, colour = "grey70", alpha = 0.7) +
  geom_point(colour = "#0072B2", size = 1.5, alpha = 0.75) +
  coord_cartesian(xlim = lims, ylim = lims) +
  labs(x = "SPF threshold (-)", y = "Observed threshold (-)",
       title = "SPF") +
  theme_validation()

p2 <- ggplot(d, aes(p_thr_iso_czip, p_obs)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              colour = "grey45") +
  geom_errorbar(aes(ymin = p_obs_lo, ymax = p_obs_hi),
                width = 0, colour = "grey70", alpha = 0.7) +
  geom_point(colour = "#D55E00", size = 1.5, alpha = 0.75) +
  coord_cartesian(xlim = lims, ylim = lims) +
  labs(x = "CZIPEF threshold (-)", y = "Observed threshold (-)",
       title = "CZIPEF") +
  theme_validation()

p3 <- d |>
  dplyr::select(bias_spf, bias_czip) |>
  tidyr::pivot_longer(everything(), names_to = "framework",
                      values_to = "bias") |>
  dplyr::mutate(framework = factor(framework,
                                   levels = c("bias_spf", "bias_czip"))) |>
  ggplot(aes(framework, bias, fill = framework)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_boxplot(width = 0.55, alpha = 0.85, outlier.size = 0.8) +
  scale_fill_manual(values = c(bias_spf = "#0072B2",
                               bias_czip = "#D55E00"),
                    guide = "none") +
  scale_x_discrete(labels = c(bias_spf = "SPF", bias_czip = "CZIPEF")) +
  labs(x = NULL, y = "Model - observed (-)", title = "Bias") +
  theme_validation()

g1 <- (p1 + p2 + p3) +
  plot_layout(ncol = 3, axes = "collect", axis_titles = "collect") +
  plot_annotation(tag_levels = list(c("a.)", "b.)", "c.)")))
save_validation(g1, "fig_validation_thresholds", 68)

# ---- Conditional correction -------------------------------------------------
v <- read.csv(file.path(DIR_OBS, "variant_under_validation.csv"),
              stringsAsFactors = FALSE)
v <- v[is.finite(v$p_obs) & is.finite(v$p_thr_iso_spf) &
       is.finite(v$p_thr_iso_czip), ]

p4 <- ggplot(v) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              colour = "grey45") +
  geom_segment(aes(x = p_obs, xend = p_obs,
                   y = p_thr_iso_spf, yend = p_thr_iso_czip),
               colour = "grey55", linewidth = 0.45,
               arrow = arrow(length = unit(1.5, "mm"), type = "closed")) +
  geom_point(aes(p_obs, p_thr_iso_spf, colour = "SPF"), size = 2) +
  geom_point(aes(p_obs, p_thr_iso_czip, colour = "Full CZIPEF"), size = 2) +
  scale_colour_manual(values = c(SPF = "#0072B2",
                                 `Full CZIPEF` = "#D55E00"),
                      breaks = c("SPF", "Full CZIPEF"),
                      name = NULL) +
  coord_cartesian(xlim = c(0.45, 0.95), ylim = c(0.45, 0.95)) +
  labs(x = "Observed threshold (-)", y = "Model threshold (-)",
       title = "Most over-reporting catchments") +
  theme_validation()

p5 <- v |>
  dplyr::select(bias_spf, bias_czip, bias_partial, bias_ks) |>
  tidyr::pivot_longer(everything(), names_to = "variant",
                      values_to = "bias") |>
  dplyr::mutate(variant = factor(variant,
                                 levels = c("bias_spf", "bias_czip",
                                            "bias_partial", "bias_ks"))) |>
  ggplot(aes(variant, bias, fill = variant)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_boxplot(width = 0.55, alpha = 0.85, outlier.size = 0.8) +
  scale_fill_manual(values = c(bias_spf = "#0072B2",
                               bias_czip = "#D55E00",
                               bias_partial = "#009E73",
                               bias_ks = "#CC79A7"),
                    guide = "none") +
  scale_x_discrete(labels = c(bias_spf = "SPF", bias_czip = "Full",
                              bias_partial = "Partial", bias_ks = "KS")) +
  labs(x = NULL, y = "Model - observed (-)", title = "Bias") +
  theme_validation()

g2 <- (p4 + p5) +
  plot_layout(ncol = 2, axes = "collect", axis_titles = "collect") +
  plot_annotation(tag_levels = list(c("a.)", "b.)")))
save_validation(g2, "fig_validation_conditional", 70)
