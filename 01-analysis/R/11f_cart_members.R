# =============================================================================
# 11f_cart_members.R
# Recompute the per-member MAR vulnerability classes for the catchment shown in
# Fig. 8 (06614800). The production scenario run stores only the cell-level
# probability of class C3, so the CART cross-check in 10_figures.R cannot label
# its leaves with the actual class (C0-C3). This script replays the same
# seeded ensembles and writes the member-level classes to a cache that
# 10_figures.R reads when drawing Fig. 8.
#
# Output: 02-outputs/revision/figures/F14_cart_members.csv
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}

# The shared config points at a OneDrive mirror that is not present on this
# machine; the analysis data live on D:/Datasets.
if (dir.exists("D:/Datasets/CARAVAN/timeseries/camels")) {
  CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
  CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
  CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"
}

require_pkgs(c("future", "future.apply", "data.table"))
set_parallel(N_CORES)

CART_ID <- "camels_06614800"
out_file <- file.path(DIR_FIG, "F14_cart_members.csv")

meta <- read_catchment_meta()
lat <- meta$gauge_lat[match(CART_ID, meta$gauge_id)]
f <- read_forcing(CART_ID, PERIOD_FULL, latitude = lat)

pools <- readRDS(file.path(DIR_POOL, "pools.rds"))
kg_base <- read_out(file.path(DIR_KG, "kg_baseline.csv"))
kg_scen <- read_out(file.path(DIR_KG, "kg_scenario_long.csv"))

base_all <- read_out(file.path(DIR_CAL, "psets", paste0(CART_ID, "_behav.csv")))
# 07_scenarios.R samples inside a future worker, so the RNG kind there is
# L'Ecuyer-CMRG rather than the session default. Reproduce that here or the
# 50-set ensemble (and therefore the per-member classes) will not match the
# stored cell summaries.
RNGkind("L'Ecuyer-CMRG", "Inversion", "Rejection")
set.seed(hash_seed(paste0(CART_ID, "ensemble")))
base <- base_all[sample.int(nrow(base_all), min(N_ENSEMBLE, nrow(base_all))), ,
                 drop = FALSE]
base_ps <- as.matrix(base[, PAR_NAMES])

base_class <- kg_base$class[match(CART_ID, kg_base$gauge_id)]
scen <- kg_scen[kg_scen$gauge_id == CART_ID, , drop = FALSE]
eval_idx <- seq.int(min(WARMUP_DAYS + 1L, length(f$Q)), length(f$Q))

# Only MAR is needed; skip the performance metrics to keep the replay light.
run_mar <- function(ps, P, Temp, PET) {
  t(vapply(seq_len(nrow(ps)), function(j) {
    q <- hbv(unlist(ps[j, , drop = FALSE], use.names = FALSE), P, Temp, PET,
             routing = USE_ROUTING)
    flow_indices(f$date[eval_idx], q[eval_idx])
  }, numeric(4)))
}

# Reference median from the FULL behavioural pool, exactly as in 07_scenarios.R.
ind_all <- run_mar(as.matrix(base_all[, PAR_NAMES]), f$P, f$Temp, f$PET)
base_med <- stats::median(ind_all[, "MAR"], na.rm = TRUE)
ind0 <- run_mar(base_ps, f$P, f$Temp, f$PET)

resample_cache <- list()
for (cl in unique(scen$class)) {
  if (is.na(cl) || is.na(base_class) || cl == base_class || is.null(pools[[cl]])) next
  resample_cache[[cl]] <- as.matrix(
    resample_params(pools[[cl]], N_ENSEMBLE, seed = hash_seed(paste0(CART_ID, cl)))
  )
}

one_scenario <- function(i) {
  dp <- scen$dp[i]; dt <- scen$dt[i]; target <- scen$class[i]
  P <- f$P * dp
  Temp <- f$Temp + dt
  Tmin <- f$Tmin + dt; Tmax <- f$Tmax + dt
  PET <- hargreaves_pet(Tmin, Tmax, lat, f$date)

  ind_spf <- if (dp == 1 && dt == 0) ind0 else run_mar(base_ps, P, Temp, PET)
  ind_cz <- ind_spf
  if (!is.na(target) && !is.na(base_class) && target != base_class &&
      !is.null(resample_cache[[target]])) {
    ind_cz <- run_mar(resample_cache[[target]], P, Temp, PET)
  }

  out <- rbind(
    data.frame(framework = "SPF", dp = dp, dt = dt, member = seq_len(nrow(ind_spf)),
               rel_mar = ind_spf[, "MAR"] / base_med - 1),
    data.frame(framework = "CZIPEF", dp = dp, dt = dt, member = seq_len(nrow(ind_cz)),
               rel_mar = ind_cz[, "MAR"] / base_med - 1)
  )
  out$cls <- vuln_class(100 * out$rel_mar, "decrease")
  out
}

res <- future.apply::future_lapply(seq_len(nrow(scen)), one_scenario,
                                   future.seed = TRUE)
future::plan(future::sequential)
members <- data.table::rbindlist(res)
data.table::fwrite(members, out_file)
msg("wrote ", out_file, " (", nrow(members), " member classes)")

# Reproduce the stored cell-level p3 to confirm the replay is faithful.
stored <- data.table::fread(file.path(DIR_SCEN, "cells", paste0(CART_ID, ".csv")))
chk <- members[, .(p3 = mean(cls == 3)), by = .(framework, dp, dt)]
chk <- merge(chk, stored[, .(framework, dp, dt, p3_stored = p3_mar)],
             by = c("framework", "dp", "dt"))
chk[, diff := abs(p3 - p3_stored)]
msg("max |p3 replay - p3 stored| = ", signif(max(chk$diff), 3))
