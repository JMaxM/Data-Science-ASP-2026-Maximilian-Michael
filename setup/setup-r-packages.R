###
# Install all R packages used in this project
# Run once on a new machine: Rscript setup/setup-r-packages.R
###

if (!require("pacman")) install.packages("pacman")
library(pacman)

cat("Installing R packages...\n")

# Core data manipulation
p_load(
  data.table    # fast data manipulation
)

# Visualization
p_load(
  ggplot2,      # plotting
  patchwork,    # combining plots
  scales        # axis formatting
)

# Spatial and satellite data
p_load(
  sf,           # vector spatial data (shapefiles, GeoJSON)
  terra,        # raster data (satellite imagery)
  geodata,      # GADM boundaries auto-download
  blackmarbler, # NASA Black Marble VIIRS nighttime lights
  stringr       # string manipulation
)

# Utilities
p_load(
  httr2,        # HTTP requests (used by blackmarbler)
  jsonlite      # JSON parsing
)

cat("\nAll packages installed successfully.\n")
cat("Verify with: sessionInfo()\n")
