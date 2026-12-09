# =============================================================================
# 08c_band_summary.R
# Summary numbers for the parameter band, ready for the manuscript.
#
# Reads the outputs of 08_thresholds.R and 08b_difference_band.R and writes one
# row per indicator with the numbers the Results section quotes: median band
# width, its interquartile range, the share of catchments where the band is
# narrower than one scenario cell, the median share of cells where the parameter
# sets disagree, and (for MAR) how often the SPF-CZIPEF difference is resolvable.
#
# Output: 02-outputs/revision/thresholds/band_summary.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

thr <- read_out(file.path(DIR_THR, "thresholds.csv"))
rows <- list()
for (ind in tolower(INDICATORS)) {
  d <- thr[thr$indicator == ind, , drop = FALSE]
  for (fw in c("SPF", "CZIPEF")) {
    x <- d[d$framework == fw, , drop = FALSE]
    b <- x$band_width[is.finite(x$band_width)]
    m <- x$frac_mixed[is.finite(x$frac_mixed)]
    rows[[length(rows) + 1]] <- data.frame(
      indicator = ind, framework = fw,
      n_thresholds = sum(is.finite(x$p_thr_iso)),
      n_bands = length(b),
      band_median = if (length(b)) round(stats::median(b), 4) else NA,
      band_q25 = if (length(b)) round(stats::quantile(b, .25), 4) else NA,
      band_q75 = if (length(b)) round(stats::quantile(b, .75), 4) else NA,
      band_lt_one_cell = if (length(b)) round(100 * mean(b < 0.1), 1) else NA,
      frac_mixed_median = if (length(m)) round(stats::median(m), 3) else NA
    )
  }
}
summ <- do.call(rbind, rows)

# difference band (MAR only)
df_f <- file.path(DIR_THR, "difference_band.csv")
if (file.exists(df_f)) {
  db <- read_out(df_f)
  ok <- is.finite(db$d_p) & is.finite(db$d_lo_par)
  ch <- ok & abs(db$d_p) > 1e-6
  summ <- rbind(summ, data.frame(
    indicator = "mar (SPF-CZIPEF difference)", framework = "paired",
    n_thresholds = sum(ok), n_bands = sum(ok),
    band_median = round(stats::median(db$band_width[ok], na.rm = TRUE), 4),
    band_q25 = round(stats::quantile(db$band_width[ok], .25, na.rm = TRUE), 4),
    band_q75 = round(stats::quantile(db$band_width[ok], .75, na.rm = TRUE), 4),
    band_lt_one_cell = round(100 * mean(db$band_width[ok] < 0.1, na.rm = TRUE), 1),
    frac_mixed_median = NA_real_
  ))
  attr(summ, "difference") <- c(
    paired = sum(ok),
    changed = sum(ch),
    resolved = sum(db$resolved[ch], na.rm = TRUE),
    pct_resolved_of_changed = round(100 * mean(db$resolved[ch], na.rm = TRUE), 1),
    median_abs_d = round(stats::median(abs(db$d_p[ch]), na.rm = TRUE), 4)
  )
}

write_out(summ, file.path(DIR_THR, "band_summary.csv"))
print(summ)
if (!is.null(attr(summ, "difference"))) print(attr(summ, "difference"))
