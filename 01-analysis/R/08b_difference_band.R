# =============================================================================
# 08b_difference_band.R
# Parameter band on the SPF-CZIPEF threshold difference.
#
# 08_thresholds.R gives each framework's threshold its own band. That is not the
# band a reader needs in order to judge "did the framework change the
# threshold": the two arms share the climate and, under SPF, the same parameter
# sets, so the difference can be better resolved than either threshold. This
# script resamples the member index jointly in both arms (the same draw applied
# to SPF and CZIPEF), recomputes both thresholds and takes the 5-95% range of
# their difference.
#
# `resolved` is TRUE when that range excludes zero, i.e. the framework effect is
# larger than the parameter-set resampling noise.
#
# Output: 02-outputs/revision/thresholds/difference_band.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

mem_dir <- file.path(DIR_SCEN, "members")
cells <- read_out(file.path(DIR_SCEN, "cells_all.csv"))
ind <- tolower(PRIMARY_INDICATOR)
ids <- sub("\\.rds$", "", list.files(mem_dir, pattern = "\\.rds$"))
msg("difference band for ", length(ids), " catchments with member data")

B <- 300
out <- vector("list", length(ids))
for (i in seq_along(ids)) {
  id <- ids[i]
  cz <- cells[cells$gauge_id == id & cells$framework == "CZIPEF", , drop = FALSE]
  keep <- paste(cz$dp, cz$dt)[!cz$fallback]
  mem <- readRDS(file.path(mem_dir, paste0(id, ".rds")))
  arms <- list()
  for (fw in c("SPF", "CZIPEF")) {
    d <- cells[cells$gauge_id == id & cells$framework == fw, , drop = FALSE]
    d <- d[paste(d$dp, d$dt) %in% keep, , drop = FALSE]
    pv <- data.frame(dp = d$dp, dt = d$dt, p3 = d[[paste0("p3_", ind)]], n = d$n)
    arms[[fw]] <- list(pv = pv,
                       mat = align_members(pv, member_matrix(mem, fw, PRIMARY_INDICATOR)))
  }
  if (is.null(arms$SPF$mat) || is.null(arms$CZIPEF$mat) ||
      nrow(arms$SPF$mat) != nrow(arms$CZIPEF$mat)) {
    out[[i]] <- data.frame(gauge_id = id, d_p = NA_real_,
                           d_lo_par = NA_real_, d_hi_par = NA_real_,
                           resolved = NA, n_members = NA_integer_)
    next
  }
  thr <- function(pv, mat) unname(threshold_isotonic(
    data.frame(dp = pv$dp, dt = pv$dt, p3 = rowMeans(mat == 3, na.rm = TRUE),
               n = ncol(mat)))["p_thr"])
  d0 <- thr(arms$SPF$pv, arms$SPF$mat) - thr(arms$CZIPEF$pv, arms$CZIPEF$mat)

  set.seed(hash_seed(paste0(id, "difference")))
  M <- ncol(arms$SPF$mat)
  ds <- rep(NA_real_, B)
  for (b in seq_len(B)) {
    pick <- sample.int(M, M, replace = TRUE)
    ps <- rowMeans(arms$SPF$mat[, pick, drop = FALSE] == 3, na.rm = TRUE)
    pc <- rowMeans(arms$CZIPEF$mat[, pick, drop = FALSE] == 3, na.rm = TRUE)
    ds[b] <- unname(threshold_isotonic(data.frame(dp = arms$SPF$pv$dp,
                                                  dt = arms$SPF$pv$dt,
                                                  p3 = ps, n = M))["p_thr"]) -
      unname(threshold_isotonic(data.frame(dp = arms$CZIPEF$pv$dp,
                                           dt = arms$CZIPEF$pv$dt,
                                           p3 = pc, n = M))["p_thr"])
  }
  q <- stats::quantile(ds, c(0.05, 0.95), na.rm = TRUE, names = FALSE)
  out[[i]] <- data.frame(gauge_id = id, d_p = d0,
                         d_lo_par = q[1], d_hi_par = q[2],
                         resolved = is.finite(q[1]) && is.finite(q[2]) &&
                           (q[1] > 0 || q[2] < 0),
                         n_members = M)
  if (i %% 20 == 0) msg(" ", i, " / ", length(ids))
}
res <- do.call(rbind, out)
res$band_width <- res$d_hi_par - res$d_lo_par
write_out(res, file.path(DIR_THR, "difference_band.csv"))

ok <- is.finite(res$d_p) & is.finite(res$d_lo_par)
msg("catchments: ", nrow(res), "  with a band: ", sum(ok),
    "  |d| > 0: ", sum(abs(res$d_p[ok]) > 1e-6),
    "  resolved: ", sum(res$resolved[ok], na.rm = TRUE),
    " (", round(100 * mean(res$resolved[ok], na.rm = TRUE), 1), "% of finite)")
msg("median |d| among changed: ",
    round(stats::median(abs(res$d_p[ok][abs(res$d_p[ok]) > 1e-6])), 3))
msg("median band width on d: ", round(stats::median(res$band_width[ok]), 3))
