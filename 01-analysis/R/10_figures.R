# =============================================================================
# 10_figures.R
# Publication figures for the revision.
#
# Style follows the project figure standard v2 (scientific_figure_standard.md,
# 2026-11-28): the element size table, not "10 pt everywhere".
#   - Roboto throughout (Arial fallback if Roboto is absent).
#   - Axis titles 10 pt; tick labels, legends, strip labels and colorbar
#     9 pt; panel labels "a.)", "b.)" 11 pt bold; in-plot annotations 9 pt;
#     inset text 8 pt. Three main sizes only (11 / 10 / 9), never below 7 pt.
#   - Panel labels are drawn for figures whose panels carry distinct content.
#     Homogeneous facet grids (all panels are the same plot type identified by
#     the strip text) keep strip labels only, so labels do not duplicate.
#   - Colourblind-safe palettes with fixed variable-to-colour mappings:
#     Okabe-Ito/Tol for categories, viridis for continuous variables, the
#     official Beck et al. (2023) palette for the KG maps, and a colourblind-
#     safe red-blue diverging pair for signed differences.
#   - Units in parentheses on every axis; "-" marks dimensionless quantities.
#   - Designed at final printed size: the manuscript is A4 with 2.5 cm
#     margins, so the text width is 160 mm and every figure is designed at
#     exactly 160 mm wide (heights vary with content). The LaTeX build scales
#     to \linewidth without shrinking, so the sizes above are the printed sizes.
#   - Export: vector PDF (cairo_pdf) + 300 dpi PNG, white background.
#
# Outputs (02-outputs/revision/figures/): PDF + PNG per figure.
# =============================================================================

if (!exists("PROJ") || !exists("require_pkgs", mode = "function")) {
  .a <- commandArgs(FALSE); .f <- sub("^--file=", "", .a[grep("^--file=", .a)])
  .d <- if (length(.f)) dirname(normalizePath(.f)) else file.path(getwd(), "01-analysis/R")
  source(file.path(.d, "00_config.R")); source(file.path(.d, "01_functions.R"))
}
require_pkgs(c("ggplot2", "dplyr", "tidyr", "patchwork", "scales", "maps",
               "showtext", "sysfonts", "mgcv", "rpart", "partykit",
               "rsvg", "png"))

# ---- Figure standard: font ---------------------------------------------------
# Register Roboto through sysfonts/showtext so every device (PNG and PDF)
# renders the same font; fall back to Arial if Roboto is not installed.
FIG_FONT <- "Roboto"
ensure_fig_font <- function() {
  find_font <- function(family, weight) {
    p <- tryCatch(
      systemfonts::match_fonts(family, weight = weight)$path[1],
      error = function(e) NA_character_)
    if (is.na(p) || !nzchar(p)) {
      p <- tryCatch(
        systemfonts::match_fonts(family, weight = "normal")$path[1],
        error = function(e) NA_character_)
    }
    if (!is.na(p) && file.exists(p)) p else NA_character_
  }
  reg <- find_font(FIG_FONT, "regular")
  if (is.na(reg)) {                       # Roboto absent: Arial fallback
    FIG_FONT <<- "Arial"
    reg  <- find_font(FIG_FONT, "regular")
    bold <- find_font(FIG_FONT, "bold")
  } else {
    bold <- find_font(FIG_FONT, "bold")
  }
  if (is.na(bold)) bold <- reg            # degrades gracefully, never fails
  if (!is.na(reg)) {
    sysfonts::font_add(FIG_FONT, regular = reg, bold = bold)
    showtext::showtext_opts(dpi = FIG_DPI)
    showtext::showtext_auto()
  }
}
ensure_fig_font()

# ---- Figure standard: theme --------------------------------------------------
# Centralised publication theme implementing the v2 element size table:
# axis titles 10 pt, ticks/legends/strips/colorbar 9 pt, panel tags 11 pt bold,
# in-plot annotations 9 pt. White background, subtle horizontal major gridlines
# only, classic axis line.
theme_publication <- function(base_size = 10) {
  ggplot2::theme_classic(base_size = base_size, base_family = FIG_FONT) +
    ggplot2::theme(
      text              = ggplot2::element_text(family = FIG_FONT,
                                                size = 9, colour = "black"),
      plot.title        = ggplot2::element_text(size = 10, hjust = 0,
                                                margin = ggplot2::margin(b = 3)),
      plot.subtitle     = ggplot2::element_text(size = 9, hjust = 0,
                                                colour = "grey30",
                                                margin = ggplot2::margin(b = 2)),
      axis.title        = ggplot2::element_text(size = 10, colour = "black"),
      axis.text         = ggplot2::element_text(size = 9, colour = "black"),
      axis.ticks        = ggplot2::element_line(linewidth = 0.45,
                                                colour = "black"),
      axis.ticks.length = ggplot2::unit(1.6, "mm"),
      panel.grid.major.y = ggplot2::element_line(linewidth = 0.3,
                                                 colour = "grey88"),
      panel.grid.major.x = ggplot2::element_blank(),
      legend.title      = ggplot2::element_text(size = 9),
      legend.text       = ggplot2::element_text(size = 9),
      legend.key.size   = ggplot2::unit(3.5, "mm"),
      legend.background = ggplot2::element_blank(),
      strip.background  = ggplot2::element_blank(),
      strip.text        = ggplot2::element_text(size = 9),
      plot.tag          = ggplot2::element_text(size = 11, face = "bold"),
      plot.margin       = ggplot2::margin(4, 6, 4, 4)
    )
}

# ---- Figure standard: export -------------------------------------------------
# Design width = 160 mm = the manuscript text width (A4, 2.5 cm margins), so
# the LaTeX \linewidth include renders text at exactly 10 pt.
FIG_W_MM <- 160
save_fig <- function(p, name, h_mm = 100) {
  w <- FIG_W_MM / 25.4
  h <- h_mm / 25.4
  ggplot2::ggsave(file.path(DIR_FIG, paste0(name, ".pdf")), p,
                  width = w, height = h, device = grDevices::cairo_pdf,
                  bg = "white")
  ggplot2::ggsave(file.path(DIR_FIG, paste0(name, ".png")), p,
                  width = w, height = h, dpi = FIG_DPI, bg = "white")
  msg("fig ", name)
}

# ---- Export a faceted map with one shared north arrow ------------------------
# F9 allows the panels of one map to share a single arrow and scale bar when
# orientation and scale are identical and the caption states the sharing. The
# bar is drawn inside one panel by map_scale_bar(facets = ...); the arrow is a
# grob, which facet data cannot restrict, so it is inserted into one panel cell
# of the gtable once instead of being repeated in every panel.
save_fig_shared_arrow <- function(g, name, h_mm, panel = "panel-1-1",
                                  lon = -80.0, lat = 47.8, width_deg = 2.4) {
  w <- FIG_W_MM / 25.4
  h <- h_mm / 25.4
  pp <- ggplot2::ggplot_build(g)$layout$panel_params[[1]]
  xr <- pp$x.range
  yr <- pp$y.range
  midlat <- mean(range(ggplot2::map_data("state")$lat))
  hdeg <- width_deg * NA_ASPECT / (1 / cos(midlat * pi / 180))
  arrow <- grid::rasterGrob(
    north_arrow_raster(),
    x = (lon - xr[1]) / diff(xr),
    y = (lat - yr[1]) / diff(yr),
    width = width_deg / diff(xr),
    height = hdeg / diff(yr),
    just = "centre", interpolate = TRUE)
  gt <- ggplot2::ggplotGrob(g)
  i <- which(gt$layout$name == panel)
  if (length(i) != 1L) {
    stop("panel '", panel, "' not found in the gtable of ", name)
  }
  gt <- gtable::gtable_add_grob(
    gt, arrow, t = gt$layout$t[i], l = gt$layout$l[i],
    b = gt$layout$b[i], r = gt$layout$r[i], clip = "on",
    name = "shared-north-arrow")
  ggplot2::ggsave(file.path(DIR_FIG, paste0(name, ".pdf")), gt,
                  width = w, height = h, device = grDevices::cairo_pdf,
                  bg = "white")
  ggplot2::ggsave(file.path(DIR_FIG, paste0(name, ".png")), gt,
                  width = w, height = h, dpi = FIG_DPI, bg = "white")
  msg("fig ", name)
}

# ---- Figure standard: panel labels ------------------------------------------
# Bold "a.)", "b.)", ... at the upper-left corner of each panel. `facet` must
# be the single faceting variable; labels follow the factor level order (or
# first-appearance order) used by facet_wrap.
panel_labels <- function(p, data, facet, labels = NULL) {
  f <- data[[facet]]
  if (is.factor(f)) f <- droplevels(f)
  lv <- if (is.factor(f)) levels(f) else unique(f)
  n <- length(lv)
  if (is.null(labels)) labels <- sprintf("%s.)", letters[seq_len(n)])
  lab <- stats::setNames(data.frame(lv, labels, stringsAsFactors = FALSE),
                         c(facet, "label"))
  # Keep the facet column as a factor with the plot's own level order; a
  # character column here would silently re-sort the facet layout.
  if (is.factor(data[[facet]])) {
    lab[[facet]] <- factor(lab[[facet]], levels = levels(data[[facet]]))
  }
  lab$.x <- -Inf; lab$.y <- Inf
  # hjust < 0 starts the label just inside the panel so it never crosses the
  # vertical axis; vjust > 1 drops it just below the top edge of the panel.
  p + ggplot2::geom_text(data = lab,
                         ggplot2::aes(x = .x, y = .y, label = label),
                         inherit.aes = FALSE, hjust = -0.12, vjust = 1.15,
                         size = 11 / ggplot2::.pt, fontface = "bold",
                         family = FIG_FONT)
}

# ---- Figure standard: fixed palettes ----------------------------------------
# One variable keeps one colour in every figure of the project.
PAL_METRIC    <- c(KGE = "#0072B2", NSE = "#E69F00")                 # Okabe-Ito
PAL_DIRECTION <- c(forward = "#0072B2", reverse = "#D55E00")         # Okabe-Ito
PAL_FRAMEWORK <- c(SPF = "#0072B2", CZIPEF = "#D55E00")             # Okabe-Ito
PAL_INDICATOR <- c(MAR = "#0072B2", LFI = "#E69F00", MAMF = "#009E73")
PAL_METHOD    <- c(PRCC = "#0072B2", "Sobol (first)" = "#E69F00",
                   "Sobol (total)" = "#009E73")
PAL_PART      <- c("Climate (unique)" = "#0072B2",
                   "Physiography (unique)" = "#E69F00",
                   "Shared" = "#009E73", "Unexplained" = "grey70")
# Signed threshold differences: colourblind-safe diverging red-blue.
PAL_DIFF      <- c("CZIPEF higher" = "#D7191C", "CZIPEF lower" = "#2C7BB6",
                   "No change" = "grey65")
# Selection maps (manuscript Figs. 1-2; colours are named in the captions).
PAL_STATUS    <- c("Analysed" = "#009E73", "Candidate only" = "grey65")
PAL_SELECT    <- c("Analysed" = "#b2182b", "Candidate only" = "#2166ac")
# Categorical palette for KG classes outside the maps (Figs. S3/S10/S11/S13):
# Okabe-Ito + Tol bright, assigned deterministically in sorted class order.
KG_CLASS_COLOURS <- c("#0072B2", "#E69F00", "#009E73", "#D55E00", "#56B4E9",
                      "#CC79A7", "#66C2A5", "#FC8D62", "#8DA0CB", "#A6D854",
                      "#FFD92F", "#B3B3B3")
kg_class_pal <- function(classes) {
  classes <- sort(unique(classes))
  stats::setNames(rep_len(KG_CLASS_COLOURS, length(classes)), classes)
}

map_base <- function() {
  st <- ggplot2::map_data("state")
  ggplot2::geom_polygon(data = st, ggplot2::aes(long, lat, group = group),
                        fill = "grey97", colour = "grey80", linewidth = 0.2,
                        inherit.aes = FALSE)
}

# ---- Map symbols: north arrow -----------------------------------------------
# freesvg.org "north arrow" clipart (public domain), rasterised with rsvg and
# wrapped in a grid grob so it can be positioned in map coordinates. The SVG
# canvas is exactly the ink, so no trimming is needed.
north_arrow_raster <- function(path = file.path(DIR_DATA, "north-arrow.svg"),
                               width = 900) {
  tmp <- tempfile(fileext = ".png")
  on.exit(unlink(tmp), add = TRUE)
  rsvg::rsvg_png(path, tmp, width = width)
  png::readPNG(tmp)
}
north_arrow_grob <- function(path = file.path(DIR_DATA, "north-arrow.svg")) {
  grid::rasterGrob(north_arrow_raster(path), interpolate = TRUE)
}
NA_ASPECT <- 929.51 / 642.41   # height / width of the SVG viewBox

# North arrow placed in map coordinates. coord_quickmap fixes the y/x unit
# ratio at 1/cos(mid-latitude); divide it out so the arrow keeps the aspect
# ratio of the source SVG. Default sits in the blank area north of the Great
# Lakes, inside the map frame.
map_north_arrow <- function(lon = -80.0, lat = 47.8, width_deg = 2.4) {
  midlat <- mean(range(ggplot2::map_data("state")$lat))
  height_deg <- width_deg * NA_ASPECT / (1 / cos(midlat * pi / 180))
  ggplot2::annotation_custom(
    north_arrow_grob(),
    xmin = lon - width_deg / 2, xmax = lon + width_deg / 2,
    ymin = lat - height_deg / 2, ymax = lat + height_deg / 2)
}

# Zebra scale bar: `total_km` split into alternating black/white segments,
# drawn at `lat` so the degree-to-km conversion is correct there. Returns the
# layers so any CONUS map can add it with `+ map_scale_bar()`.
#
# `facets` restricts the bar to one panel of a faceted map: pass a named list of
# the facet values for that panel, e.g. list(framework = lv[1]). The panels may
# then share one bar when orientation and scale are identical, as allowed by
# Figure Standard F9, provided the caption states the sharing.
map_scale_bar <- function(lon = -125.0, lat = 26.0, total_km = 1000,
                          n_seg = 4, facets = NULL) {
  km_per_deg_lon <- 111.32 * cos(lat * pi / 180)
  seg_deg <- (total_km / n_seg) / km_per_deg_lon
  sb <- data.frame(
    xmin = lon + (0:(n_seg - 1)) * seg_deg,
    xmax = lon + (1:n_seg) * seg_deg,
    ymin = lat, ymax = lat + 0.55,
    fill = rep(c("black", "white"), length.out = n_seg)
  )
  div <- seq(0, total_km, by = total_km / n_seg)
  # Label the ends only (0 and the total). Labelling every division collides at
  # half-width panel sizes, because a 250 km step is only ~3.5 mm of print.
  keep <- c(1, length(div))
  lb <- data.frame(
    x = lon + div[keep] / km_per_deg_lon,
    y = lat + 0.55 + 1.00,
    label = c(as.character(div[keep][-length(keep)]),
              paste0(div[keep][length(keep)], " km"))
  )
  if (!is.null(facets)) {
    for (nm in names(facets)) {
      sb[[nm]] <- facets[[nm]]
      lb[[nm]] <- facets[[nm]]
    }
  }
  list(
    ggplot2::geom_rect(data = sb,
                       ggplot2::aes(xmin = xmin, xmax = xmax,
                                    ymin = ymin, ymax = ymax, fill = fill),
                       inherit.aes = FALSE, colour = "black",
                       linewidth = 0.25, show.legend = FALSE),
    ggplot2::scale_fill_identity(),
    ggplot2::geom_text(data = lb,
                       ggplot2::aes(x = x, y = y, label = label),
                       inherit.aes = FALSE, size = 8 / ggplot2::.pt,
                       vjust = 0)
  )
}

# ---- Selection map (manuscript Fig. 1) --------------------------------------
# Former Figs. 1 and 2 are merged into one map. All 332 candidates are shown:
# circle size encodes catchment area and the symbol/fill encodes whether the
# catchment passed calibration. A north arrow and a zebra scale bar complete
# the map (the scale bar is in km; area remains in km^2 in the size legend).
sel_f <- CATCHMENT_LIST
sum_f <- file.path(DIR_CAL, "summary.csv")
if (file.exists(sel_f)) {
  sel <- read_out(sel_f)
  analysed <- if (file.exists(sum_f)) read_out(sum_f)$gauge_id else character()
  sel$status <- factor(ifelse(sel$gauge_id %in% analysed, "Analysed", "Candidate only"),
                       levels = c("Analysed", "Candidate only"))

  g <- ggplot2::ggplot(sel, ggplot2::aes(gauge_lon, gauge_lat)) +
    map_base() +
    ggplot2::geom_point(ggplot2::aes(size = area, colour = status, shape = status),
                        alpha = 0.85, stroke = 0.55) +
    ggplot2::scale_size_continuous(range = c(0.45, 3.1),
                                   breaks = c(5000, 10000, 15000, 20000),
                                   name = "Area (km\u00b2)") +
    ggplot2::scale_colour_manual(values = PAL_STATUS, name = "Sample") +
    ggplot2::scale_shape_manual(values = c("Analysed" = 16,
                                           "Candidate only" = 1),
                                name = "Sample") +
    map_scale_bar() +
    map_north_arrow() +
    ggplot2::coord_quickmap() +
    ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)",
                  title = sprintf("Analysed catchments: %d of %d candidates retained",
                                  length(analysed), nrow(sel))) +
    ggplot2::guides(size = ggplot2::guide_legend(
      override.aes = list(shape = 16, colour = "grey35"))) +
    theme_publication()
  save_fig(g, "FA_analysed_catchments", 105)
}

# ---- F1 Calibration performance (supplementary, two panels) ------------------
pf <- file.path(DIR_CAL, "performance.csv")
if (file.exists(pf)) {
  p <- read_out(pf)
  d <- tidyr::pivot_longer(p[, c("KGE_med_behav", "NSE_med_behav")],
                           everything(), names_to = "metric", values_to = "value")
  d$metric <- sub("_med_behav", "", d$metric)
  d$metric <- factor(d$metric, levels = c("KGE", "NSE"))
  g <- ggplot2::ggplot(d, ggplot2::aes(value, fill = metric)) +
    ggplot2::geom_histogram(bins = 30, position = "identity", alpha = 1,
                            colour = "white", linewidth = 0.2) +
    ggplot2::geom_vline(xintercept = 0.5, linetype = "dashed",
                        linewidth = 0.5, colour = "grey30") +
    ggplot2::facet_wrap(~metric, ncol = 2, scales = "free_y") +
    ggplot2::scale_fill_manual(values = PAL_METRIC) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.12))) +
    ggplot2::labs(x = "Median of the retained behavioural sets (dimensionless)",
                  y = "Number of catchments") +
    theme_publication() +
    ggplot2::theme(legend.position = "none")
  g <- panel_labels(g, d, "metric")
  save_fig(g, "F1_calibration_performance", 70)
}

# ---- F2 Split-sample validation (supplementary, two panels) ------------------
sf <- file.path(DIR_VALID, "split_sample.csv")
if (file.exists(sf)) {
  d <- read_out(sf)
  d$direction <- factor(d$direction, levels = c("forward", "reverse"))
  g <- ggplot2::ggplot(d, ggplot2::aes(KGE_cal, KGE_val, colour = direction)) +
    ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                         linewidth = 0.5, colour = "grey40") +
    ggplot2::geom_hline(yintercept = 0.5, linetype = "dotted",
                        linewidth = 0.4, colour = "grey60") +
    ggplot2::geom_point(alpha = 0.6, size = 1.4) +
    ggplot2::facet_wrap(~direction) +
    ggplot2::scale_colour_manual(values = PAL_DIRECTION, name = "Direction") +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.05, 0.12))) +
    ggplot2::labs(x = "Median KGE in the calibration period (dimensionless)",
                  y = "Median KGE in the\nvalidation period (dimensionless)") +
    theme_publication() +
    ggplot2::theme(legend.position = "bottom")
  g <- panel_labels(g, d, "direction")
  save_fig(g, "F2_split_sample", 70)
}

# ---- F3 Moving-window parameter drift (supplementary, five panels) -----------
wf <- file.path(DIR_VALID, "parameter_windows.csv")
kgf <- file.path(DIR_KG, "kg_baseline.csv")
if (file.exists(wf) && file.exists(kgf)) {
  w <- read_out(wf); kg <- read_out(kgf)
  w <- merge(w, kg[, c("gauge_id", "class")], by = "gauge_id")
  pars <- c("FC", "beta", "CFMAX", "SFCF", "k1")
  d <- w |>
    dplyr::select(gauge_id, window_mid, class, dplyr::all_of(pars)) |>
    tidyr::pivot_longer(dplyr::all_of(pars), names_to = "parameter", values_to = "value") |>
    dplyr::group_by(class, parameter, window_mid) |>
    dplyr::summarise(mean = mean(value, na.rm = TRUE),
                     se = sd(value, na.rm = TRUE) / sqrt(dplyr::n()), .groups = "drop")
  d$class <- factor(d$class, levels = sort(unique(d$class)))
  g <- ggplot2::ggplot(d, ggplot2::aes(window_mid, mean, colour = class, fill = class)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = mean - se, ymax = mean + se),
                         alpha = 0.15, colour = NA) +
    ggplot2::geom_line(linewidth = 0.6) +
    ggplot2::geom_point(size = 1.2) +
    ggplot2::facet_wrap(~parameter, scales = "free_y", ncol = 3) +
    ggplot2::scale_colour_manual(values = kg_class_pal(d$class), name = "KG class",
                                 drop = FALSE) +
    ggplot2::scale_fill_manual(values = kg_class_pal(d$class), name = "KG class",
                               drop = FALSE, guide = "none") +
    ggplot2::scale_x_continuous(breaks = c(1985, 1995, 2005)) +
    ggplot2::labs(x = "Window midpoint (year)",
                  y = "Parameter value (mean \u00b1 SE, model units)") +
    theme_publication() +
    ggplot2::theme(legend.position = "right",
                   legend.key.size = ggplot2::unit(3.0, "mm"),
                   legend.spacing.y = ggplot2::unit(0.3, "mm"))
  # The 5 panels leave cell [2,3] of the facet grid empty. Put the legend in
  # that cell and drop the right-hand legend column, so the plots expand to the
  # full text width instead of losing ~45 mm to the guide.
  gt <- ggplot2::ggplotGrob(g)
  leg <- gt$grobs[[which(gt$layout$name == "guide-box-right")]]
  gt_noleg <- ggplot2::ggplotGrob(g + ggplot2::theme(legend.position = "none"))
  idx <- which(gt_noleg$layout$name == "panel-3-2")
  gt_noleg$grobs[[idx]] <- leg
  gt_noleg$layout$clip[idx] <- "off"
  save_fig(gt_noleg, "F3_parameter_drift", 120)
}

# ---- F4 KG baseline map (supplementary) --------------------------------------
# Colours follow the Beck et al. (2023) palette in KG Classes.csv.
if (file.exists(kgf)) {
  kg <- read_out(kgf)
  pal <- kg_palette(unique(kg$class))
  g <- ggplot2::ggplot(kg, ggplot2::aes(lon, lat, colour = class)) +
    map_base() +
    ggplot2::geom_point(size = 1.8, alpha = 0.9) +
    ggplot2::scale_colour_manual(values = pal, name = "KG class") +
    map_scale_bar() +
    map_north_arrow() +
    ggplot2::coord_quickmap() +
    ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)",
                  title = "Baseline K\u00f6ppen\u2013Geiger classes (1981\u20132010)") +
    theme_publication()
  save_fig(g, "F4_kg_baseline_map", 100)
}

# ---- F4b Delta-change KG map (manuscript Fig. 7, 12 panels) ------------------
# Delta-change grid: four warming levels (rows) crossed with precipitation
# multipliers 0.5/1.0/1.5 (columns), reclassified with the Beck et al. (2023)
# scheme. The legend is placed below the grid so the 4 x 3 panels keep the full
# text width.
mapf <- file.path(DIR_KG, "kg_map_levels.csv")
if (file.exists(mapf)) {
  m <- read_out(mapf)
  m$dp_lab <- factor(m$dp, levels = c(0.5, 1.0, 1.5),
                     labels = c("\u0394P = \u221250%", "\u0394P = 0",
                                "\u0394P = +50%"))
  m$dt_lab <- factor(m$dt, levels = c(1.5, 2.0, 3.0, 4.0),
                     labels = paste0("\u0394W = +", c(1.5, 2.0, 3.0, 4.0), " \u00b0C"))
  pal <- kg_palette(unique(c(m$class_future, m$class_baseline)))
  g <- ggplot2::ggplot(m, ggplot2::aes(lon, lat, colour = class_future)) +
    map_base() +
    ggplot2::geom_point(size = 1.15, alpha = 0.9) +
    ggplot2::scale_colour_manual(values = pal, name = "KG class") +
    ggplot2::facet_grid(dt_lab ~ dp_lab) +
    ggplot2::scale_x_continuous(breaks = c(-120, -100, -80)) +
    ggplot2::scale_y_continuous(breaks = c(30, 40, 50)) +
    ggplot2::coord_quickmap() +
    ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)",
                  title = "Delta-change K\u00f6ppen\u2013Geiger classes (baseline 1981\u20132010)") +
    ggplot2::guides(colour = ggplot2::guide_legend(
      nrow = 2, byrow = TRUE, title.position = "top")) +
    theme_publication() +
    ggplot2::theme(legend.position = "bottom",
                   legend.direction = "horizontal",
                   legend.box = "horizontal",
                   strip.text.y = ggplot2::element_text(angle = 0))
  save_fig_shared_arrow(g, "F4b_kg_delta_change_map", 125, panel = "panel-1-1")
}

# ---- F5 KG scenario transition map (supplementary) ---------------------------
trf <- file.path(DIR_KG, "kg_transition_summary.csv")
if (file.exists(trf) && file.exists(kgf)) {
  tr <- read_out(trf); kg <- read_out(kgf)
  d <- merge(tr, kg[, c("gauge_id", "lat", "lon")], by = "gauge_id")
  g <- ggplot2::ggplot(d, ggplot2::aes(lon, lat, colour = frac_changed)) +
    map_base() +
    ggplot2::geom_point(size = 1.8, alpha = 0.9) +
    ggplot2::scale_colour_viridis_c(labels = scales::percent,
                                    name = "Fraction of\n121 scenarios",
                                    option = "viridis") +
    map_scale_bar() +
    map_north_arrow() +
    ggplot2::coord_quickmap() +
    ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)",
                  title = "Scenarios that leave the baseline KG class") +
    theme_publication()
  save_fig(g, "F5_kg_transition_map", 100)
}

# ---- F14 Prevalence surface + CART cross-check (manuscript Fig. 8) ------------
# How the 121-cell scenario grid becomes a threshold: p3_mar is the fitted
# probability that MAR sits in the most vulnerable class (C3) in each cell.
# The 0.5 contour is computed from a binomial GAM fitted to the 121 cell
# proportions (50 ensemble members per cell), so the line is smooth and stays on
# the probability scale instead of following the jagged cell boundaries.
# The lower row shows the independent CART cross-check: one classification tree
# per framework, fitted to the same 121 x 50 cell-level class labels
# (C3 versus all other classes), with the precipitation multiplier and
# temperature change as predictors. The tree is binary, but each box is
# labelled with the dominant real class (C0-C3) among its members, using the
# member-level classes cached by 11f_cart_members.R. Without that cache the
# boxes fall back to the binary C3/Other labels.
smooth_surface <- function(d, n = 241) {
  fit <- mgcv::gam(p3_mar ~ s(dp, dt, k = 8, bs = "ts"),
                   data = d, family = binomial,
                   weights = if ("n" %in% names(d)) d$n else rep(50, nrow(d)),
                   method = "REML")
  fdp <- seq(min(d$dp), max(d$dp), length.out = n)
  fdt <- seq(min(d$dt), max(d$dt), length.out = n)
  out <- expand.grid(dp = fdp, dt = fdt)
  out$p3_mar <- stats::predict(fit, newdata = out, type = "response")
  out
}

# Expand every scenario cell into its ensemble-member class labels. CART then
# sees the per-run classes (C3 versus other) rather than a pre-thresholded cell
# mean, so the tree is a genuine classification cross-check of the prevalence
# surface above it.
expand_cell_classes <- function(z) {
  hit  <- round(z$p3_mar * z$n)
  miss <- z$n - hit
  out <- lapply(seq_len(nrow(z)), function(i) {
    data.frame(dp = z$dp[i], dt = z$dt[i],
               cls = factor(c(rep("C3", hit[i]), rep("Other", miss[i])),
                            levels = c("C3", "Other")))
  })
  do.call(rbind, out)
}

# Tidy layout for one CART tree. partykit supplies the authoritative topology
# (which variable splits which node, at what break, and on which side); rpart's
# frame rows follow the same preorder, so the node counts and class counts are
# read straight off frame[k, ]. Leaves are then placed left to right, every
# internal node sits above the midpoint of its children, and the branches are
# drawn as right-angled "step" elbows to match the conceptual diagrams.
cart_layout <- function(fit) {
  pt <- partykit::as.party(fit)
  nodes <- list(); n <- 0L
  walk <- function(node, depth, parent) {
    n <<- n + 1L
    k <- n
    nodes[[k]] <<- list(
      depth  = depth,
      parent = parent,
      leaf   = is.null(node$kids),
      brk    = if (is.null(node$split)) NA_real_ else node$split$breaks[1],
      left_lt = if (is.null(node$split)) NA else {
        idx <- as.integer(node$split$index)
        # A NULL (or missing) index is partykit's default, which maps
        # "< break" to the left child; c(2, 1) is the reversed case.
        length(idx) == 0L ||
          (length(idx) == 2L && idx[1] == 1L && idx[2] == 2L)
      })
    if (!is.null(node$kids)) {
      nodes[[k]]$child <<- c(walk(node$kids[[1]], depth + 1L, k),
                             walk(node$kids[[2]], depth + 1L, k))
    }
    k
  }
  walk(pt$node, 0L, NA_integer_)

  nd <- data.frame(
    pos    = seq_len(n),
    depth  = vapply(nodes, `[[`, numeric(1), "depth"),
    parent = vapply(nodes, `[[`, numeric(1), "parent"),
    leaf   = vapply(nodes, `[[`, logical(1), "leaf"),
    brk    = vapply(nodes, `[[`, numeric(1), "brk"),
    left_lt = vapply(nodes, `[[`, logical(1), "left_lt"))
  nd$var <- as.character(fit$frame$var[nd$pos])
  nd$n   <- fit$frame$n[nd$pos]
  # yval2 packs [predicted class, class counts..., class probabilities...,
  # nodeprob]. The counts give both the probability of the predicted class
  # (shown in the node label) and the probability of C3 (used for the fill).
  lev <- attr(fit, "ylevels")
  if (is.null(lev)) lev <- levels(fit$frame$yval)
  k <- length(lev)
  cnt <- fit$frame$yval2[nd$pos, 2:(k + 1), drop = FALSE]
  prob <- cnt / rowSums(cnt)
  pred <- as.integer(fit$frame$yval[nd$pos])
  nd$p_pred <- prob[cbind(seq_len(nrow(prob)), pred)]
  nd$p3 <- prob[, match("C3", lev)]
  nd$cls <- lev[pred]

  # Leaf order gives the horizontal placement; parents sit at the child mean.
  x <- numeric(n); leftmost <- 0L
  place <- function(k) {
    ch <- nodes[[k]]$child
    if (!length(ch)) { leftmost <<- leftmost + 1L; x[k] <<- leftmost }
    else { for (cc in ch) place(cc); x[k] <<- mean(x[ch]) }
  }
  place(1L)
  nd$x <- x
  nd$y <- -nd$depth

  list(nodes = nd, child = lapply(nodes, `[[`, "child"))
}

# Draw one CART tree with the project theme: rounded node boxes shaded by the
# probability of the vulnerable class, step branches, and the split rule on the
# elbow. Node fill uses the same viridis scale as the probability surfaces
# above, so one colourbar covers all four panels.
cart_panel <- function(fit, tag, y_true = NULL) {
  lay <- cart_layout(fit)
  nd  <- lay$nodes

  # The tree is fitted to the binary C3-versus-other contrast, but the boxes
  # should show the real vulnerability class. Recover, for every node, the
  # dominant class among its training members and that class's share.
  if (!is.null(y_true)) {
    leaf <- fit$where
    desc_leaves <- function(k) {
      ch <- lay$child[[k]]
      if (!length(ch)) return(k)
      unlist(lapply(ch, desc_leaves))
    }
    for (k in seq_len(nrow(nd))) {
      lf  <- desc_leaves(k)
      tab <- table(y_true[leaf %in% lf])
      nd$cls[k]    <- names(tab)[which.max(tab)]
      nd$p_pred[k] <- max(tab) / sum(tab)
    }
  }

  edges <- do.call(rbind, lapply(which(!nd$leaf), function(p) {
    do.call(rbind, lapply(lay$child[[p]], function(k) {
      ym <- (nd$y[p] + nd$y[k]) / 2
      data.frame(x = c(nd$x[p], nd$x[p], nd$x[k], nd$x[k]),
                 y = c(nd$y[p], ym, ym, nd$y[k]),
                 grp = paste0(p, "-", k))
    }))
  }))

  splits <- do.call(rbind, lapply(which(!nd$leaf), function(p) {
    k <- lay$child[[p]][1]
    data.frame(x = nd$x[p], y = (nd$y[p] + nd$y[k]) / 2 + 0.13,
               lab = sprintf("%s %s %s", nd$var[p],
                             if (isTRUE(nd$left_lt[p])) "<" else "\u2265",
                             format(nd$brk[p], trim = TRUE)))
  }))

  nd$lab <- sprintf("%s\n%d%%", nd$cls, round(100 * nd$p_pred))
  nd$ink <- ifelse(nd$p3 > 0.62, "black", "white")
  # A stump (a tree with no split) has no edges or split labels; keep the
  # layers well defined so the panel still draws.
  if (is.null(edges)) edges <- data.frame(x = numeric(), y = numeric(),
                                          grp = character())
  if (is.null(splits)) splits <- data.frame(x = numeric(), y = numeric(),
                                            lab = character())

  ggplot2::ggplot() +
    ggplot2::geom_path(data = edges, ggplot2::aes(x, y, group = grp),
                       colour = "grey45", linewidth = 0.4,
                       lineend = "round") +
    ggplot2::geom_label(data = nd,
                        ggplot2::aes(x, y, label = lab, fill = p3,
                                     colour = ink),
                        size = 2.5, lineheight = 0.92,
                        label.r = ggplot2::unit(1.2, "mm"),
                        label.padding = ggplot2::unit(0.9, "mm"),
                        linewidth = 0.2, family = FIG_FONT) +
    ggplot2::geom_label(data = splits,
                        ggplot2::aes(x, y, label = lab),
                        size = 2.3, fill = "white", colour = "grey25",
                        label.padding = ggplot2::unit(0.5, "mm"),
                        linewidth = 0, family = FIG_FONT) +
    ggplot2::scale_fill_viridis_c(limits = c(0, 1), guide = "none") +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(add = 0.62)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(add = 0.30)) +
    ggplot2::labs(title = tag) +
    ggplot2::theme_void(base_family = FIG_FONT) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(size = 9, face = "bold",
                                         family = FIG_FONT, hjust = 0,
                                         margin = ggplot2::margin(1, 0, 2, 0)),
      plot.margin = ggplot2::margin(4, 5, 2, 5))
}

scf <- file.path(DIR_SCEN, "cells_all.csv")
if (file.exists(scf)) {
  s <- read_out(scf)
  s <- s[s$gauge_id == "camels_06614800", ]
  if (nrow(s)) {
    s$panel <- factor(s$framework, levels = c("SPF", "CZIPEF"),
                      labels = c("a.) SPF", "b.) CZIPEF"))
    sf <- do.call(rbind, lapply(levels(s$panel), function(f) {
      z <- smooth_surface(s[s$panel == f, ])
      z$panel <- f
      z
    }))
    sf$panel <- factor(sf$panel, levels = levels(s$panel))
    g_top <- ggplot2::ggplot(s, ggplot2::aes(dp, dt, fill = p3_mar)) +
      ggplot2::geom_tile() +
      ggplot2::geom_contour(data = sf, ggplot2::aes(z = p3_mar),
                            breaks = 0.5, colour = "white", linewidth = 0.65) +
      ggplot2::facet_wrap(~panel) +
      ggplot2::scale_fill_viridis_c(name = "P(class C3)", limits = c(0, 1),
                                    option = "viridis") +
      ggplot2::scale_x_continuous(expand = c(0, 0), breaks = seq(0.5, 1.5, 0.2)) +
      ggplot2::scale_y_continuous(expand = c(0, 0), breaks = seq(-2, 8, 2)) +
      ggplot2::labs(x = "Precipitation multiplier (\u2212)",
                    y = "Temperature change (\u00b0C)",
                    title = "Probability of the most vulnerable MAR class (catchment 06614800)") +
      theme_publication() +
      ggplot2::theme(legend.position = "bottom",
                     legend.direction = "horizontal",
                     legend.title.position = "left",
                     legend.key.width = ggplot2::unit(14, "mm"),
                     legend.key.height = ggplot2::unit(3, "mm"))

    # Member-level classes from 11f_cart_members.R, so the leaves can show the
    # actual vulnerability class instead of a catch-all "Other".
    member_file <- file.path(DIR_FIG, "F14_cart_members.csv")
    cart_members <- if (file.exists(member_file)) read_out(member_file) else NULL

    trees <- lapply(c("SPF", "CZIPEF"), function(f) {
      z <- s[s$framework == f, ]
      if (!is.null(cart_members)) {
        d <- cart_members[cart_members$framework == f, , drop = FALSE]
        d$cls_true <- factor(sprintf("C%d", d$cls), levels = sprintf("C%d", 0:3))
        d$cls <- factor(ifelse(d$cls == 3L, "C3", "Other"),
                        levels = c("C3", "Other"))
        y_true <- d$cls_true
      } else {
        d <- expand_cell_classes(z)
        y_true <- NULL
      }
      fit <- rpart::rpart(cls ~ dp + dt, data = d,
                          method = "class", minsplit = 30, maxdepth = 30,
                          cp = 0.005, xval = 10)
      cart_panel(fit, paste0(if (f == "SPF") "c.)" else "d.)",
                             " ", f, ": CART (\u0394P, \u0394T)"), y_true)
    })

    g <- g_top / patchwork::wrap_plots(trees, ncol = 2) +
      patchwork::plot_layout(heights = c(1, 0.80))
    save_fig(g, "F14_prevalence_surface", 165)
  }
}

# ---- F6 Variance partitioning (supplementary) ---------------------------------
vf <- file.path(DIR_ATTR, "varpart.csv")
if (file.exists(vf)) {
  v <- read_out(vf)
  d <- v |>
    dplyr::select(parameter, climate_unique, physio_unique, shared, unexplained) |>
    tidyr::pivot_longer(-parameter, names_to = "fraction", values_to = "value")
  d$fraction <- factor(d$fraction,
    levels = c("climate_unique", "physio_unique", "shared", "unexplained"),
    labels = c("Climate (unique)", "Physiography (unique)", "Shared", "Unexplained"))
  g <- ggplot2::ggplot(d, ggplot2::aes(parameter, value, fill = fraction)) +
    ggplot2::geom_col(width = 0.75, colour = "white", linewidth = 0.2) +
    ggplot2::coord_flip() +
    ggplot2::scale_y_continuous(labels = scales::percent,
                                expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::scale_fill_manual(values = PAL_PART, name = "Fraction of variance") +
    ggplot2::labs(x = "HBV parameter", y = "Adjusted R\u00b2 (fraction)") +
    theme_publication()
  save_fig(g, "F6_variance_partition", 90)
}

# ---- F7 RF importance (supplementary) -----------------------------------------
rf <- file.path(DIR_ATTR, "rf_importance.csv")
if (file.exists(rf)) {
  d <- read_out(rf)
  d$parameter <- factor(d$parameter, levels = PAR_NAMES)
  g <- ggplot2::ggplot(d, ggplot2::aes(variable, parameter, fill = inc_mse)) +
    ggplot2::geom_tile(colour = "white", linewidth = 0.3) +
    ggplot2::scale_fill_viridis_c(name = "%IncMSE", option = "viridis") +
    ggplot2::labs(x = "Predictor", y = "HBV parameter",
                  title = "Random-forest importance of climate and physiography") +
    theme_publication() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
  save_fig(g, "F7_rf_importance", 100)
}

# ---- F8 Threshold scatter (manuscript Fig. 10, three panels) -----------------
ind_panel <- function(x) {
  x <- toupper(x)
  role <- INDICATOR_META$role[match(x, INDICATOR_META$indicator)]
  factor(sprintf("%s (%s)", x, role),
         levels = sprintf("%s (%s)", INDICATORS,
                          INDICATOR_META$role[match(INDICATORS, INDICATOR_META$indicator)]))
}
cf <- file.path(DIR_THR, "comparison.csv")
if (file.exists(cf)) {
  d <- read_out(cf); d <- d[is.finite(d$d_p), ]
  d$panel <- ind_panel(d$indicator)
  # Panel tags live in the facet strips, outside the plotting area, so they
  # cannot clip the data or the axis labels.
  lv <- levels(d$panel)
  levels(d$panel) <- paste0(letters[seq_along(lv)], ".) ", lv)
  # Parameter band (5-95% range when the behavioural sets are resampled) is
  # drawn only when 08_thresholds.R has produced it; the production comparison.csv
  # predates the band and has no such columns.
  has_band <- all(c("p_lo_par_spf", "p_hi_par_spf",
                    "p_lo_par_czip", "p_hi_par_czip") %in% names(d)) &&
    any(is.finite(d$p_lo_par_spf))
  g <- ggplot2::ggplot(d, ggplot2::aes(p_thr_iso_spf, p_thr_iso_czip)) +
    ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                         linewidth = 0.5, colour = "#D7191C")
  if (has_band) {
    g <- g +
      ggplot2::geom_errorbar(
        ggplot2::aes(xmin = p_lo_par_spf, xmax = p_hi_par_spf),
        orientation = "y", linewidth = 0.25, colour = "grey55", alpha = 0.55) +
      ggplot2::geom_errorbar(
        ggplot2::aes(ymin = p_lo_par_czip, ymax = p_hi_par_czip),
        width = 0, linewidth = 0.25, colour = "grey55", alpha = 0.55)
  }
  g <- g +
    ggplot2::geom_point(size = 1.2, alpha = 0.6, colour = "grey25") +
    ggplot2::geom_smooth(method = "lm", se = FALSE, linewidth = 0.7,
                         colour = "#2C7BB6") +
    ggplot2::facet_wrap(~panel, ncol = 3, scales = "free", drop = FALSE) +
    ggplot2::labs(x = "SPF \u0394P threshold (fraction of historical P)",
                  y = "CZIPEF \u0394P threshold\n(fraction of historical P)",
                  title = "Precipitation vulnerability thresholds by indicator") +
    theme_publication()
  save_fig(g, "F8_threshold_scatter", 68)
}

# ---- F9 Threshold difference map (manuscript Fig. 11, three panels) -----------
# 2 x 2 layout: three wider maps plus the collected legend in the fourth cell.
if (file.exists(cf) && file.exists(kgf)) {
  d <- read_out(cf); d <- d[is.finite(d$d_p), ]
  d <- merge(d, read_out(kgf)[, c("gauge_id", "lat", "lon")], by = "gauge_id")
  d$panel <- ind_panel(d$indicator)
  lv <- levels(d$panel)
  levels(d$panel) <- paste0(letters[seq_along(lv)], ".) ", lv)
  d$direction <- ifelse(d$d_p > 0.005, "CZIPEF higher",
                        ifelse(d$d_p < -0.005, "CZIPEF lower", "No change"))
  d$direction <- factor(d$direction,
                        levels = c("CZIPEF higher", "CZIPEF lower", "No change"))

  diff_map <- function(dd, ttl) {
    ggplot2::ggplot(dd, ggplot2::aes(lon, lat, colour = direction,
                                     shape = direction)) +
      map_base() +
      ggplot2::geom_point(size = 1.6, alpha = 0.9, stroke = 0.5) +
      ggplot2::scale_colour_manual(values = PAL_DIFF, name = NULL) +
      ggplot2::scale_shape_manual(
        values = c("CZIPEF higher" = 16, "CZIPEF lower" = 1,
                   "No change" = 3), name = NULL) +
      ggplot2::coord_quickmap() +
      ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)") +
      ggplot2::ggtitle(ttl) +
      theme_publication() +
      ggplot2::theme(plot.title = ggplot2::element_text(size = 10, hjust = 0.5),
                     legend.position = "right",
                     plot.margin = ggplot2::margin(8, 4, 4, 4))
  }
  p1 <- diff_map(d[d$panel == levels(d$panel)[1], ], levels(d$panel)[1]) +
    map_scale_bar() +
    map_north_arrow()
  p2 <- diff_map(d[d$panel == levels(d$panel)[2], ], levels(d$panel)[2])
  p3 <- diff_map(d[d$panel == levels(d$panel)[3], ], levels(d$panel)[3])
  g <- (p1 + p2 + p3 + patchwork::guide_area()) +
    patchwork::plot_layout(ncol = 2, guides = "collect",
                           axes = "collect", axis_titles = "collect") +
    patchwork::plot_annotation(
      title = "Direction of the SPF\u2013CZIPEF threshold difference",
      theme = ggplot2::theme(plot.title = ggplot2::element_text(size = 10,
                                                                hjust = 0)))
  save_fig(g, "F9_threshold_difference_map", 125)
}

# ---- F8b Threshold map, SPF vs CZIPEF (manuscript Fig. 9, two panels) ---------
# Panel tags are placed in the facet strips (outside the map) and the colourbar
# runs horizontally below the two panels to give both maps the full width.
if (file.exists(cf) && file.exists(kgf)) {
  d <- read_out(cf)
  d <- d[tolower(d$indicator) == tolower(PRIMARY_INDICATOR), ]
  d <- merge(d, read_out(kgf)[, c("gauge_id", "lat", "lon")], by = "gauge_id")
  long <- rbind(
    data.frame(d[, c("gauge_id", "lat", "lon")], framework = "SPF",
               p_threshold = d$p_thr_iso_spf),
    data.frame(d[, c("gauge_id", "lat", "lon")], framework = "CZIPEF",
               p_threshold = d$p_thr_iso_czip)
  )
  long <- long[is.finite(long$p_threshold), ]
  long$framework <- factor(long$framework, levels = c("SPF", "CZIPEF"),
                           labels = c("a.) SPF", "b.) CZIPEF"))
  if (nrow(long)) {
    g <- ggplot2::ggplot(long, ggplot2::aes(lon, lat, colour = p_threshold)) +
      map_base() +
      ggplot2::geom_point(size = 1.5, alpha = 0.9) +
      map_scale_bar(facets = list(framework = levels(long$framework)[1])) +
      ggplot2::scale_colour_viridis_c(
        name = "Precipitation threshold (\u2212)", limits = c(0.4, 1),
        option = "viridis",
        guide = ggplot2::guide_colourbar(
          direction = "horizontal", title.position = "top",
          barwidth = grid::unit(80, "mm"), barheight = grid::unit(4, "mm"))) +
      ggplot2::facet_wrap(~framework, ncol = 2) +
      ggplot2::coord_quickmap() +
      ggplot2::labs(x = "Longitude (\u00b0)", y = "Latitude (\u00b0)",
                    title = "Precipitation vulnerability thresholds for MAR") +
      theme_publication() +
      ggplot2::theme(legend.position = "bottom",
                     legend.direction = "horizontal",
                     legend.box = "horizontal")
    save_fig_shared_arrow(g, "F8b_threshold_map", 88, panel = "panel-1-1")
  }
}

# ---- F10 Sensitivity (manuscript Fig. 13, six panels) --------------------------
prcc_files <- list.files(DIR_SENS, pattern = "^prcc_.*csv$", full.names = TRUE)
sob_files  <- list.files(DIR_SENS, pattern = "^sobol_.*csv$", full.names = TRUE)
if (length(prcc_files)) {
  pr <- do.call(rbind, lapply(prcc_files, read_out))
  pr$method <- "PRCC"; names(pr)[names(pr) == "estimate"] <- "value"
  pr <- pr[, c("gauge_id", "kg_class", "metric", "parameter", "method", "value")]
  sb <- if (length(sob_files)) do.call(rbind, lapply(sob_files, read_out)) else NULL
  if (!is.null(sb)) {
    s1 <- sb[, c("gauge_id", "kg_class", "metric", "parameter")]
    s1$method <- "Sobol (first)"; s1$value <- sb$S_first
    s2 <- s1; s2$method <- "Sobol (total)"; s2$value <- sb$S_total
    d <- rbind(pr, s1, s2)
  } else d <- pr
  d$metric <- toupper(d$metric)

  # Shared renderer for the sensitivity figures. It follows the classic
  # lollipop layout: a grey stem from zero to the value and a coloured point at
  # the value, both on the parameter's own row (no vertical dodge), so every
  # lollipop aligns exactly with its y-axis label. The stem is grey so the
  # three methods read as points rather than as overlapping coloured lines.
  sens_lollipop <- function(df, ncol = 2, title = "", title_size = 10) {
    df$parameter <- factor(df$parameter, levels = rev(PAR_NAMES))
    df$method <- factor(df$method, levels = names(PAL_METHOD))
    p <- ggplot2::ggplot(df, ggplot2::aes(y = parameter)) +
      ggplot2::geom_vline(xintercept = 0, linewidth = 0.35,
                          colour = "grey60") +
      ggplot2::geom_segment(
        ggplot2::aes(x = 0, xend = value, y = parameter, yend = parameter),
        linewidth = 0.7, colour = "grey70", show.legend = FALSE) +
      ggplot2::facet_wrap(~kg_class, ncol = ncol) +
      ggplot2::scale_colour_manual(values = PAL_METHOD, name = "Method") +
      ggplot2::scale_x_continuous(limits = c(-1, 1),
                                  breaks = c(-0.5, 0, 0.5),
                                  expand = c(0, 0)) +
      ggplot2::labs(x = "Sensitivity index (dimensionless)",
                    y = "HBV parameter", title = title) +
      theme_publication() +
      ggplot2::theme(
        legend.position = "bottom",
        panel.grid.major.y = ggplot2::element_blank(),
        panel.grid.minor = ggplot2::element_blank(),
        plot.title = ggplot2::element_text(size = title_size, face = "bold"))
    p + ggplot2::geom_point(ggplot2::aes(x = value, colour = method),
                            size = 2.5)
  }

  # Main figure: MAR, the primary indicator.
  dm <- d[d$metric == PRIMARY_INDICATOR, , drop = FALSE]
  if (nrow(dm)) {
    dm$kg_class <- factor(dm$kg_class, levels = sort(unique(dm$kg_class)))
    g <- sens_lollipop(dm, title = "Parameter sensitivity of MAR by climate zone")
    save_fig(g, "F10_sensitivity", 175)
  }

  # Supplementary figure: LFI and MAMF as two stacked panels, one indicator
  # per panel. Overlaying LFI and MAMF in the same cells (circles vs triangles)
  # was too cluttered, so the indicators now get a panel each.
  ds <- d[d$metric != PRIMARY_INDICATOR, , drop = FALSE]
  if (nrow(ds)) {
    ds$metric <- factor(ds$metric, levels = setdiff(INDICATORS, PRIMARY_INDICATOR))
    ds$kg_class <- factor(ds$kg_class, levels = sort(unique(ds$kg_class)))
    ind_panel <- function(ind, label) {
      di <- ds[ds$metric == ind, , drop = FALSE]
      sens_lollipop(di, ncol = 3, title = label, title_size = 11)
    }
    p_lfi  <- ind_panel("LFI",  "a.) LFI (low-flow index)") +
      ggplot2::theme(legend.position = "none")
    p_mamf <- ind_panel("MAMF", "b.) MAMF (high-flow ratio)")
    g <- (p_lfi / p_mamf) + patchwork::plot_layout(heights = c(1, 1.06))
    save_fig(g, "F10b_sensitivity_LFI_MAMF", 205)
  }
}

# ---- F11 Parametric uncertainty (supplementary) --------------------------------
# Stage 09 uses one representative catchment per KG class, so each class x
# indicator cell holds a single ensemble CV. A faceted bar chart shows the
# values directly; the y scale is free per indicator because LFI is roughly an
# order of magnitude more uncertain than MAR, and clipping the tails (the old
# plot capped CV at 2) hid the real spread.
uf <- file.path(DIR_SENS, "uncertainty.csv")
if (file.exists(uf)) {
  d <- read_out(uf)
  d <- d[d$metric %in% c("MAR", "LFI", "MAMF"), ]
  d$metric <- factor(d$metric, levels = c("MAR", "LFI", "MAMF"))
  d$kg_class <- factor(d$kg_class, levels = sort(unique(d$kg_class)))
  d$cv_pct <- 100 * d$cv
  # Integer percent breaks chosen from each facet's own range, so the free
  # scales stay readable (MAR needs 2% steps, LFI 50% steps).
  pct_breaks <- function(lim) {
    span <- diff(lim)
    step <- if (span < 15) 2 else if (span < 60) 10 else if (span < 150) 25 else 50
    seq(0, lim[2], by = step)
  }
  g <- ggplot2::ggplot(d, ggplot2::aes(kg_class, cv_pct, fill = metric)) +
    ggplot2::geom_col(width = 0.68, colour = "white", linewidth = 0.2) +
    ggplot2::geom_text(ggplot2::aes(label = paste0(round(cv_pct), "%")),
                       vjust = -0.45, size = 8 / ggplot2::.pt) +
    ggplot2::facet_wrap(~metric, ncol = 3, scales = "free_y") +
    ggplot2::scale_fill_manual(values = PAL_INDICATOR, guide = "none") +
    ggplot2::scale_y_continuous(breaks = pct_breaks,
                                labels = function(x) paste0(x, "%"),
                                expand = ggplot2::expansion(mult = c(0, 0.18))) +
    ggplot2::labs(x = "KG class",
                  y = "Ensemble coefficient of variation (%)",
                  title = "Parametric uncertainty of the flow indicators",
                  subtitle = paste("Coefficient of variation of the retained",
                                   "behavioural sets (y scale free per indicator)")) +
    theme_publication()
  save_fig(g, "F11_uncertainty", 82)
}

# ---- F13 Behavioural parameter CDFs by climate zone (manuscript Fig. 13) -------
# Replaces the old Fig. 13 (reviewer minor 6): explicit axes, units and legend.
poolf <- file.path(DIR_POOL, "pools.rds")
if (file.exists(poolf)) {
  pools <- readRDS(poolf)
  d <- do.call(rbind, lapply(names(pools), function(cl) {
    x <- as.data.frame(pools[[cl]])
    x$kg_class <- cl
    x
  }))
  dl <- tidyr::pivot_longer(d, dplyr::all_of(PAR_NAMES),
                            names_to = "parameter", values_to = "value")
  dl$parameter <- factor(dl$parameter, levels = PAR_NAMES)
  dl$kg_class <- factor(dl$kg_class, levels = sort(unique(dl$kg_class)))
  g <- ggplot2::ggplot(dl, ggplot2::aes(value, colour = kg_class)) +
    ggplot2::stat_ecdf(linewidth = 0.45) +
    ggplot2::facet_wrap(~parameter, scales = "free_x", ncol = 4) +
    ggplot2::scale_colour_manual(values = kg_class_pal(dl$kg_class),
                                 name = "KG class", drop = FALSE) +
    ggplot2::labs(x = "Parameter value (model units)",
                  y = "Cumulative probability (dimensionless)",
                  title = "Behavioural parameter sets pooled by climate zone") +
    theme_publication()
  save_fig(g, "F13_parameter_cdf", 150)
}

# ---- F12 Threshold identifiability (supplementary, two panels) ------------------
# Supports the decision to report LFI and MAMF alongside MAR: it shows where a
# threshold exists at all, instead of hiding non-identifiable cases.
idf <- file.path(DIR_TAB, "T7_threshold_identifiability.csv")
if (file.exists(idf)) {
  d <- read_out(idf)
  d$indicator <- factor(toupper(d$indicator), levels = INDICATORS)
  dl <- tidyr::pivot_longer(d, c("p_thr_pct", "dt_thr_pct"),
                            names_to = "threshold", values_to = "pct")
  dl$threshold <- ifelse(dl$threshold == "p_thr_pct",
                         "\u0394P threshold", "\u0394T threshold")
  g <- ggplot2::ggplot(dl, ggplot2::aes(indicator, pct, fill = framework)) +
    ggplot2::geom_col(position = "dodge", width = 0.7,
                      colour = "white", linewidth = 0.2) +
    ggplot2::facet_wrap(~threshold) +
    ggplot2::scale_y_continuous(limits = c(0, 100),
                                expand = ggplot2::expansion(mult = c(0, 0.10))) +
    ggplot2::scale_fill_manual(values = PAL_FRAMEWORK, name = "Framework") +
    ggplot2::labs(x = "Indicator",
                  y = "Catchments with an\nidentifiable threshold (%)",
                  title = "Threshold identifiability by indicator") +
    theme_publication() +
    ggplot2::theme(legend.position = "right")
  g <- panel_labels(g, dl, "threshold")
  save_fig(g, "F12_threshold_identifiability", 70)
}

# ---- F15 Parameter dependence (supplementary, two panels) ----------------------
# The thresholds are marginal over the parameter ensemble. This figure shows how
# much that marginalisation matters: (a) the share of scenario cells in which the
# behavioural sets disagree on class 3, so the class depends on which sets were
# drawn; (b) the resulting width of the parameter band. Both come from
# thresholds/comparison.csv, which 08_thresholds.R fills from the member-level
# classes saved by 07_scenarios.R.
if (file.exists(cf)) {
  d <- read_out(cf)
  d <- d[is.finite(d$p_thr_iso_spf), ]
  if (any(is.finite(d$frac_mixed_spf))) {
    wrap <- function(col, fw) {
      data.frame(indicator = toupper(d$indicator), framework = fw,
                 value = d[[col]], stringsAsFactors = FALSE)
    }
    a <- rbind(wrap("frac_mixed_spf", "SPF"),
               wrap("frac_mixed_czip", "CZIPEF"))
    a$indicator <- factor(a$indicator, levels = INDICATORS)
    pa <- ggplot2::ggplot(a, ggplot2::aes(indicator, 100 * value, fill = framework)) +
      ggplot2::geom_boxplot(width = 0.62, outlier.size = 0.4, linewidth = 0.3) +
      ggplot2::scale_fill_manual(values = PAL_FRAMEWORK, name = "Framework") +
      ggplot2::labs(x = NULL,
                    y = "Cells with disagreeing\nparameter sets (%)",
                    title = "a.) Parameter dependence") +
      theme_publication()

    b <- rbind(wrap("band_width_spf", "SPF"),
               wrap("band_width_czip", "CZIPEF"))
    b <- b[is.finite(b$value), ]
    b$indicator <- factor(b$indicator, levels = INDICATORS)
    pb <- ggplot2::ggplot(b, ggplot2::aes(indicator, value, fill = framework)) +
      ggplot2::geom_boxplot(width = 0.62, outlier.size = 0.4, linewidth = 0.3) +
      ggplot2::scale_fill_manual(values = PAL_FRAMEWORK, name = "Framework") +
      ggplot2::labs(x = "Indicator",
                    y = "Band width of the threshold\n(\u0394P, 5-95 %)",
                    title = "b.) Threshold band") +
      theme_publication()
    g <- pa + pb + patchwork::plot_layout(guides = "collect") &
      ggplot2::theme(legend.position = "bottom")
    save_fig(g, "F15_parameter_dependence", 70)
  }
}

msg("all figures done")
