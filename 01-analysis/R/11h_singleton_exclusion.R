# =============================================================================
# 11h_singleton_exclusion.R
# Reproduce the singleton-class exclusion quoted in the Results (Section 4.4)
# and the abstract.
#
# Definition used in the text: a catchment "enters" a singleton-support class
# (BSk, Dsa, Dsc, ET) when at least one of its 121 scenario cells is classified
# into that class and the baseline class is not already one of them. Catchments
# that are already in a singleton class at baseline do not "transition" and are
# kept in the comparison.
#
# Output: 02-outputs/revision/thresholds/singleton_exclusion.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

single <- c("BSk", "Dsa", "Dsc", "ET")

cmp <- read_out(file.path(DIR_THR, "comparison.csv"))
ks  <- read_out(file.path(DIR_KG, "kg_transition_summary.csv"))
kb  <- read_out(file.path(DIR_KG, "kg_baseline.csv"))

ever <- vapply(strsplit(ks$classes, ","),
               function(x) any(trimws(x) %in% single), logical(1))
baseline_single <- kb$class[match(ks$gauge_id, kb$gauge_id)] %in% single
enters <- ever & !baseline_single
ids_enters <- ks$gauge_id[enters]

d <- cmp[tolower(cmp$indicator) == "mar" & is.finite(cmp$d_p), , drop = FALSE]

stats <- function(x, label) {
  ch <- abs(x$d_p) > 1e-6
  fit <- stats::lm(p_thr_iso_czip ~ p_thr_iso_spf, data = x)
  data.frame(
    subset = label,
    n = nrow(x),
    n_changed = sum(ch),
    pct_changed = round(100 * mean(ch), 1),
    n_higher = sum(x$d_p > 1e-6),
    n_lower = sum(x$d_p < -1e-6),
    n_equal = sum(abs(x$d_p) <= 1e-6),
    slope = round(unname(stats::coef(fit)[2]), 3),
    r2 = round(summary(fit)$r.squared, 3),
    stringsAsFactors = FALSE
  )
}

in_enters <- d$gauge_id %in% ids_enters
out <- rbind(
  stats(d, "all paired"),
  stats(d[in_enters, , drop = FALSE], "enters a singleton class"),
  stats(d[!in_enters, , drop = FALSE], "excludes singleton entrants")
)
write_out(out, file.path(DIR_THR, "singleton_exclusion.csv"))
print(out)
