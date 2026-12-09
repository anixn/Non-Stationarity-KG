# =============================================================================
# 11g_validation_regimes.R
# Regime split of the observed-threshold validation.
#
# Reviewer-facing table: does CZIPEF correct SPF more in catchments whose climate
# class changes in many scenario cells? Exposure is `frac_changed` from
# kg_transition_summary.csv: the fraction of the 121 scenario cells in which the
# catchment's KG class differs from its baseline class. Catchments at or above
# the median are the high-exposure regime; because frac_changed is discrete,
# ties at the median make the split 53/42 rather than 47/48.
#
# Output: 02-outputs/revision/validation/observed_thresholds/threshold_regimes.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

tv_f <- file.path(DIR_VALID, "observed_thresholds", "threshold_validation.csv")
kg_f <- file.path(DIR_KG, "kg_transition_summary.csv")
if (!file.exists(tv_f)) stop("Run the observed-threshold validation first: ", tv_f, " missing")
if (!file.exists(kg_f)) stop("Run 04_kg_transitions.R first: ", kg_f, " missing")

tv <- read_out(tv_f)
kg <- read_out(kg_f)[, c("gauge_id", "frac_changed")]
kg <- kg[!duplicated(kg$gauge_id), , drop = FALSE]
d <- merge(tv[tv$indicator == "mar", , drop = FALSE], kg, by = "gauge_id")
d <- d[is.finite(d$bias_spf) & is.finite(d$bias_czip), , drop = FALSE]

med <- stats::median(d$frac_changed, na.rm = TRUE)
d$regime <- ifelse(d$frac_changed >= med, "high exposure", "low exposure")

summarise_regime <- function(x, label) {
  data.frame(
    regime = label,
    n = nrow(x),
    frac_changed_min = round(min(x$frac_changed), 4),
    frac_changed_max = round(max(x$frac_changed), 4),
    bias_spf = round(mean(x$bias_spf), 4),
    bias_czip = round(mean(x$bias_czip), 4),
    delta_bias = round(mean(x$bias_spf - x$bias_czip), 4),
    mae_spf = round(mean(x$abs_bias_spf), 4),
    mae_czip = round(mean(x$abs_bias_czip), 4),
    pct_czip_closer = round(100 * mean(x$czip_closer, na.rm = TRUE), 1)
  )
}

out <- rbind(summarise_regime(d, "all"),
             summarise_regime(d[d$regime == "high exposure", ], "high exposure"),
             summarise_regime(d[d$regime == "low exposure", ], "low exposure"))
out$split_rule <- sprintf("frac_changed >= median (%.4f)", med)
write_out(out, file.path(DIR_VALID, "observed_thresholds", "threshold_regimes.csv"))
print(out)
