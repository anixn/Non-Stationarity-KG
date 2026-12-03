# Run the strict-screening sensitivity analysis (KGE >= 0.6, |PBIAS| <= 10%).
# Outputs go to 02-outputs/revision_strict so the production run is untouched.
# The Caravan paths in 00_config.R point to the author's OneDrive layout; this
# wrapper overrides them with the local dataset location.

Sys.setenv(
  TSFT_REV_DIR = "D:/Research/202505_Non_Stationarity_KG/02-outputs/revision_strict",
  TSFT_KGE = "0.6",
  TSFT_PBIAS = "10",
  TSFT_MIN_SETS = "50"
)

source("01-analysis/R/00_config.R")
CARAVAN_TS <- "D:/Datasets/CARAVAN/timeseries/camels"
CARAVAN_ATTR_CLIM <- "D:/Datasets/CARAVAN/attributes/camels/attributes_caravan_camels.csv"
CARAVAN_ATTR_HYDRO <- "D:/Datasets/CARAVAN/attributes/camels/attributes_hydroatlas_camels.xlsx"
source("01-analysis/R/01_functions.R")

source("01-analysis/R/07_scenarios.R")
source("01-analysis/R/08_thresholds.R")
