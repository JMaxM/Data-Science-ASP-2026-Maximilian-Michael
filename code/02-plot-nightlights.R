###
# 03-plot-nightlights.R
# Produces three nighttime light figures for Sudan:
#
#   output/figures/260312_map_pct_change.png/.pdf   <- choropleth by state
#   output/figures/260312_khartoum_zoom.png/.pdf    <- pre/post/diff triptych
#   output/figures/260312_bar_state_change.png/.pdf <- ranked bar chart
#
# Input: input/nightlights/ntl_YYYYMMDD.tif  (6 monthly rasters)
#        input/boundaries/  (auto-downloaded from GADM if missing)
#
# If you received the data via Dropbox rather than running script 01,
# place the .tif files into input/nightlights/ and run this script directly.
###

if (!require("pacman")) install.packages("pacman"); library(pacman)
p_load(terra, sf, geodata, ggplot2, data.table, stringr, scales, patchwork)

# Settings ----

dir.create("output/figures",   recursive = TRUE, showWarnings = FALSE)
dir.create("input/boundaries", recursive = TRUE, showWarnings = FALSE)

TODAY <- "260312"

DATES_PRE  <- c("2023-01-01", "2023-02-01", "2023-03-01")
DATES_POST <- c("2023-06-01", "2023-07-01", "2023-08-01")

# Check input files ----

ntl_files <- list.files("input/nightlights", pattern = "\\.tif$", full.names = TRUE)
expected   <- length(DATES_PRE) + length(DATES_POST)   # 6

if (length(ntl_files) < expected) {
  stop(paste(
    paste0("Found ", length(ntl_files), " NTL rasters in input/nightlights/",
           " (need ", expected, ")."),
    "Either:",
    "  1. Run code/01-download-nightlights.R to download from NASA, OR",
    "  2. Copy the .tif files from the shared Dropbox folder to input/nightlights/",
    sep = "\n"
  ))
}

cat("NTL rasters found:", length(ntl_files), "\n")

# Load Sudan boundaries ----

cat("Loading Sudan boundaries from GADM...\n")
sudan_adm0    <- geodata::gadm("SDN", level = 0, path = "input/boundaries/")
sudan_adm1    <- geodata::gadm("SDN", level = 1, path = "input/boundaries/")
sudan_adm0_sf <- sf::st_as_sf(sudan_adm0)
sudan_adm1_sf <- sf::st_as_sf(sudan_adm1)
cat("  States:", nrow(sudan_adm1_sf), "\n")

# Load NTL rasters ----

load_ntl <- function(date_str, cache_dir = "input/nightlights/") {
  fname <- file.path(cache_dir, paste0("ntl_", str_remove_all(date_str, "-"), ".tif"))
  if (!file.exists(fname)) stop("Missing raster: ", fname)
  rast(fname)
}

cat("\nLoading pre-war rasters (Jan-Mar 2023)...\n")
rasters_pre  <- lapply(DATES_PRE,  load_ntl)
cat("Loading post-war rasters (Jun-Aug 2023)...\n")
rasters_post <- lapply(DATES_POST, load_ntl)

# Build composites ----

cat("\nBuilding median composites...\n")
ntl_pre  <- median(rast(rasters_pre),  na.rm = TRUE)
ntl_post <- median(rast(rasters_post), na.rm = TRUE)
rm(rasters_pre, rasters_post); gc()

# Align CRS, crop and mask ----

sudan_adm0_rp <- st_transform(sudan_adm0_sf, crs(ntl_pre))
sudan_adm1_rp <- st_transform(sudan_adm1_sf, crs(ntl_pre))

ntl_pre_m  <- mask(crop(ntl_pre,  sudan_adm0_rp), sudan_adm0_rp)
ntl_post_m <- mask(crop(ntl_post, sudan_adm0_rp), sudan_adm0_rp)
rm(ntl_pre, ntl_post); gc()

# Zonal extraction by state ----

cat("Extracting state-level means...\n")

extract_period <- function(r, states_rp, period_name) {
  stats <- terra::extract(r, vect(states_rp), fun = mean, na.rm = TRUE)
  dt    <- as.data.table(stats)
  setnames(dt, c("id", "ntl_mean"))
  dt[, period := period_name]
  dt[, state  := states_rp$NAME_1]
  dt
}

dt_wide <- dcast(
  rbind(
    extract_period(ntl_pre_m,  sudan_adm1_rp, "pre"),
    extract_period(ntl_post_m, sudan_adm1_rp, "post")
  ),
  state ~ period, value.var = "ntl_mean"
)
dt_wide[, pct_change  := (post - pre) / pre * 100]
dt_wide[, is_khartoum := (state == "Khartoum")]
setorder(dt_wide, pct_change)

cat("\n--- NTL change by state (ranked) ---\n")
print(dt_wide[, .(state, pre = round(pre, 3), post = round(post, 3),
                  pct_change = round(pct_change, 1))])

sudan_adm1_plot <- merge(
  sudan_adm1_sf,
  dt_wide[, .(state, pct_change, is_khartoum)],
  by.x = "NAME_1", by.y = "state", all.x = TRUE
)

# ── Plot 1: choropleth map of pct change ─────────────────────────────────────

label_states <- c("Khartoum", "North Darfur", "Red Sea")
labels_sf    <- sudan_adm1_plot[sudan_adm1_plot$NAME_1 %in% label_states, ]
labels_sf    <- sf::st_centroid(labels_sf)

p1 <- ggplot(sudan_adm1_plot) +
  geom_sf(aes(fill = pct_change), color = "white", linewidth = 0.3) +
  geom_sf_label(
    data = labels_sf, aes(label = NAME_1),
    size = 2.5, fill = "white", alpha = 0.85,
    label.padding = unit(0.12, "lines")
  ) +
  scale_fill_gradient2(
    low = "#d73027", mid = "#ffffbf", high = "#4575b4", midpoint = 0,
    name   = "Change\n(%)",
    labels = function(x) paste0(ifelse(x >= 0, "+", ""), round(x, 0), "%")
  ) +
  labs(
    title    = "Nighttime Lights in Sudan: Change After Civil War Outbreak",
    subtitle = "Pre-war: Jan\u2013Mar 2023  |  Post-war: Jun\u2013Aug 2023\nRed = lights dimmed (economic damage), Blue = stable or increased",
    caption  = "Source: NASA Black Marble VNP46A3 (VIIRS, 500m). Boundaries: GADM."
  ) +
  theme_void(base_size = 11) +
  theme(
    plot.title      = element_text(face = "bold", size = 13, margin = margin(b = 4)),
    plot.subtitle   = element_text(color = "grey40", size = 9, margin = margin(b = 8)),
    plot.caption    = element_text(color = "grey60", size = 7, margin = margin(t = 8)),
    legend.position = "right",
    plot.margin     = margin(10, 10, 10, 10)
  )

ggsave(paste0("output/figures/", TODAY, "_map_pct_change.png"), p1, width = 8, height = 7, dpi = 300)
ggsave(paste0("output/figures/", TODAY, "_map_pct_change.pdf"), p1, width = 8, height = 7)
cat("\nPlot 1 saved: choropleth map of pct change\n")
rm(p1, labels_sf)

# ── Plot 2: Khartoum triptych ─────────────────────────────────────────────────

make_state_triptych <- function(state_name, adm1_sf, r_pre, r_post,
                                plot_title, plot_subtitle, out_stem) {
  state_sf  <- adm1_sf[adm1_sf$NAME_1 == state_name, ]
  if (nrow(state_sf) == 0)
    state_sf <- adm1_sf[grepl(state_name, adm1_sf$NAME_1, ignore.case = TRUE), ]
  if (nrow(state_sf) == 0) stop("State not found: ", state_name)

  r_pre_st  <- mask(crop(r_pre,  state_sf), state_sf)
  r_post_st <- mask(crop(r_post, state_sf), state_sf)
  r_diff_st <- r_post_st - r_pre_st

  pre_df  <- as.data.frame(r_pre_st,  xy = TRUE, na.rm = TRUE) |> setDT(); setnames(pre_df,  3, "ntl")
  post_df <- as.data.frame(r_post_st, xy = TRUE, na.rm = TRUE) |> setDT(); setnames(post_df, 3, "ntl")
  diff_df <- as.data.frame(r_diff_st, xy = TRUE, na.rm = TRUE) |> setDT(); setnames(diff_df, 3, "diff")

  ntl_max <- log1p(quantile(c(pre_df$ntl, post_df$ntl), 0.999, na.rm = TRUE))
  dlim    <- quantile(abs(diff_df$diff), 0.99, na.rm = TRUE)
  diff_df[diff < -dlim, diff := -dlim]; diff_df[diff > dlim, diff := dlim]

  th <- theme_void(base_size = 10) + theme(
    plot.title       = element_text(color = "white", face = "bold", hjust = 0.5,
                                    size = 10, margin = margin(b = 3)),
    plot.background  = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.text      = element_text(color = "grey80", size = 7),
    legend.title     = element_text(color = "grey80", size = 8),
    legend.position  = "bottom",
    legend.key.width = unit(1.2, "cm"), legend.key.height = unit(0.3, "cm")
  )
  cols <- c("black", "#110500", "#3d1200", "#a33c00", "#ffaa00", "#ffffcc")

  pa <- ggplot() +
    geom_raster(data = pre_df,  aes(x, y, fill = log1p(ntl))) +
    geom_sf(data = state_sf, fill = NA, color = "grey50", linewidth = 0.4, inherit.aes = FALSE) +
    scale_fill_gradientn(colours = cols, limits = c(0, ntl_max), name = "log(NTL+1)", na.value = "black") +
    coord_sf(expand = FALSE) + labs(title = "Pre-war\nJan\u2013Mar 2023") + th

  pb <- ggplot() +
    geom_raster(data = post_df, aes(x, y, fill = log1p(ntl))) +
    geom_sf(data = state_sf, fill = NA, color = "grey50", linewidth = 0.4, inherit.aes = FALSE) +
    scale_fill_gradientn(colours = cols, limits = c(0, ntl_max), name = "log(NTL+1)", na.value = "black") +
    coord_sf(expand = FALSE) + labs(title = "Post-war\nJun\u2013Aug 2023") + th

  pc <- ggplot() +
    geom_raster(data = diff_df, aes(x, y, fill = diff)) +
    geom_sf(data = state_sf, fill = NA, color = "grey50", linewidth = 0.4, inherit.aes = FALSE) +
    scale_fill_gradient2(low = "#d73027", mid = "#111111", high = "#4575b4",
                         midpoint = 0, name = "\u0394 Radiance", na.value = "black") +
    coord_sf(expand = FALSE) + labs(title = "Change (Post \u2212 Pre)\nRed = lights dimmed") + th

  p <- pa + pb + pc + plot_annotation(
    title = plot_title, subtitle = plot_subtitle,
    caption = "Source: NASA Black Marble VNP46A3 (VIIRS, 500m). Boundaries: GADM.",
    theme = theme(
      plot.title      = element_text(color = "white", face = "bold", size = 12, hjust = 0.5),
      plot.subtitle   = element_text(color = "grey70", size = 8, hjust = 0.5),
      plot.caption    = element_text(color = "grey50", size = 7, hjust = 0.5),
      plot.background = element_rect(fill = "black", color = NA)
    )
  )

  ggsave(paste0("output/figures/", out_stem, ".png"), p, width = 13, height = 6, dpi = 300, bg = "black")
  ggsave(paste0("output/figures/", out_stem, ".pdf"), p, width = 13, height = 6, bg = "black")
  cat("  Saved:", out_stem, "\n")
  rm(r_pre_st, r_post_st, r_diff_st, pre_df, post_df, diff_df, pa, pb, pc, p); gc()
}

cat("\nPlot 2: Khartoum triptych...\n")
make_state_triptych(
  state_name    = "Khartoum",
  adm1_sf       = sudan_adm1_rp,
  r_pre         = ntl_pre_m,
  r_post        = ntl_post_m,
  plot_title    = "Khartoum State: Nighttime Lights Before and After the War",
  plot_subtitle = "Metropolitan area of ~8 million. Fighting began April 15, 2023. | Median of 3 monthly VIIRS composites",
  out_stem      = paste0(TODAY, "_khartoum_zoom")
)

# ── Plot 3: bar chart of absolute change by state ─────────────────────────────

dt_bar <- copy(dt_wide)
dt_bar[, abs_change := post - pre]
setorder(dt_bar, abs_change)
dt_bar[, state := factor(state, levels = dt_bar$state)]

p3 <- ggplot(dt_bar, aes(x = abs_change, y = state, fill = is_khartoum)) +
  geom_col(width = 0.65, alpha = 0.9) +
  geom_vline(xintercept = 0, linewidth = 0.4, color = "grey50") +
  geom_text(
    aes(label = sprintf("%.2f", abs_change),
        hjust = ifelse(abs_change < 0, 1.15, -0.15)),
    size = 2.8, color = "grey30", family = "sans"
  ) +
  scale_fill_manual(values = c("FALSE" = "#d73027", "TRUE" = "#4575b4"), guide = "none") +
  scale_x_continuous(
    labels = label_number(accuracy = 0.25),
    expand = expansion(mult = c(0.15, 0.05))
  ) +
  labs(
    title    = "Nighttime Light Change by Sudanese State",
    subtitle = "Absolute change in mean radiance (nW/cm\u00b2/sr), pre-war \u2192 post-war  |  Blue = Khartoum",
    x        = "Change in mean nighttime radiance (nW/cm\u00b2/sr)",
    y        = NULL,
    caption  = "Source: NASA Black Marble VNP46A3 (VIIRS). Boundaries: GADM."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title         = element_text(face = "bold", size = 13, margin = margin(b = 4)),
    plot.subtitle      = element_text(color = "grey40", size = 9, margin = margin(b = 8)),
    plot.caption       = element_text(color = "grey60", size = 7, margin = margin(t = 8)),
    plot.margin        = margin(12, 16, 12, 12),
    axis.text.y        = element_text(size = 9, color = "grey20"),
    axis.text.x        = element_text(size = 8, color = "grey40"),
    axis.title.x       = element_text(size = 9, color = "grey30", margin = margin(t = 6)),
    panel.grid.major.y = element_blank(),
    panel.grid.minor   = element_blank(),
    panel.grid.major.x = element_line(color = "grey90", linewidth = 0.4)
  )

ggsave(paste0("output/figures/", TODAY, "_bar_state_change.png"), p3, width = 8, height = 7, dpi = 300)
ggsave(paste0("output/figures/", TODAY, "_bar_state_change.pdf"), p3, width = 8, height = 7)
cat("Plot 3 saved: bar chart\n")
rm(p3, dt_bar)

# Cleanup ----

rm(ntl_pre_m, ntl_post_m, dt_wide, sudan_adm1_plot)
rm(sudan_adm0, sudan_adm1, sudan_adm0_sf, sudan_adm1_sf, sudan_adm0_rp, sudan_adm1_rp)
gc()

cat("\n=== Plots complete ===\n")
cat("Figures: output/figures/\n")
