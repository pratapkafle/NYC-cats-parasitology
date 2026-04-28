################################################################################
# FIGURE 1 — Sampling map of NYC free-roaming cat trap locations
# Manuscript: PONE-D-26-00846
#
# Renders Figure 1 from public-domain spatial data only.
# - NYC borough boundaries: NYC Department of City Planning Open Data (PD)
# - State boundaries:       U.S. Census TIGER/Line 2022 (PD)
# - Sample points:          this study (CC-BY)
#
# Output: output/figures/Fig1_SamplingLocations.tif (300 dpi)
################################################################################

required <- c("sf", "ggplot2", "ggspatial", "dplyr")
for (p in required) {
  if (!require(p, character.only = TRUE)) {
    install.packages(p, repos = "https://cloud.r-project.org")
    library(p, character.only = TRUE)
  }
}

# Adjust paths if running standalone
this_dir <- tryCatch(dirname(rstudioapi::getActiveDocumentContext()$path),
                     error = function(e) getwd())
gis_dir   <- file.path(this_dir, "..", "..", "gis", "QGIS_new")
out_dir   <- file.path(this_dir, "..", "figures")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

# 1. Load layers ---------------------------------------------------------------
states <- st_read(file.path(gis_dir, "tl_2022_us_state"), quiet = TRUE) %>%
  filter(STUSPS %in% c("NY", "NJ", "CT")) %>% st_transform(4326)

# NYC boroughs — download from NYC Open Data if not already present
nyc_path <- file.path(gis_dir, "Shapefiles")  # users should drop the public-domain
                                              # NYC borough boundaries shapefile here

# Sampling points
pts <- st_read(file.path(gis_dir, "samplingsites.shp"), quiet = TRUE) %>%
  st_transform(4326)

# 2. Render --------------------------------------------------------------------
fig <- ggplot() +
  geom_sf(data = states, fill = "grey95", colour = "grey70", linewidth = 0.3) +
  geom_sf(data = pts, colour = "#cc0000", size = 1.6, alpha = 0.85) +
  coord_sf(xlim = c(-74.30, -73.65), ylim = c(40.50, 40.92)) +
  annotation_scale(location = "bl", width_hint = 0.25) +
  annotation_north_arrow(location = "tr", which_north = "true",
                         style = north_arrow_fancy_orienteering()) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.major = element_line(colour = "grey90", linewidth = 0.2),
        panel.background = element_rect(fill = "white", colour = NA),
        plot.background  = element_rect(fill = "white", colour = NA)) +
  labs(x = "Longitude", y = "Latitude")

ggsave(file.path(out_dir, "Fig1_SamplingLocations.tif"),
       fig, width = 6.5, height = 5.5, dpi = 300, device = "tiff",
       compression = "lzw")

message("Figure 1 saved to: ", file.path(out_dir, "Fig1_SamplingLocations.tif"))
