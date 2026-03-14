                                                                                                                                                                                                                  ###
# 01-download-nightlights.R
# Downloads NASA Black Marble VIIRS nighttime light rasters for Sudan.
# Saves monthly GeoTIFFs to input/nightlights/ and re-uses cache on re-runs.
#
# Requires: NASA_BEARER_TOKEN in ~/.Renviron
#   Get a free token at https://urs.earthdata.nasa.gov/user_tokens
#   Add to ~/.Renviron:  NASA_BEARER_TOKEN=eyJ0eXA...
#   Then restart R.
#
# Output: input/nightlights/ntl_YYYYMMDD.tif  (one file per month, 6 total)
###

if (!require("pacman")) install.packages("pacman"); library(pacman)
p_load(terra, sf, geodata, blackmarbler, stringr)

# Settings ----

dir.create("input/nightlights", recursive = TRUE, showWarnings = FALSE)
dir.create("input/boundaries",  recursive = TRUE, showWarnings = FALSE)

# Pre-war:  Jan-Mar 2023 (3 months before April 15 outbreak)
# Post-war: Jun-Aug 2023 (first stable months of conflict)
DATES_PRE  <- c("2023-01-01", "2023-02-01", "2023-03-01")
DATES_POST <- c("2023-06-01", "2023-07-01", "2023-08-01")

bearer <- Sys.getenv("NASA_BEARER_TOKEN")
if (nchar(bearer) == 0) {
  stop(paste(
    "NASA Earthdata bearer token not found.",
    "Get a free token at: https://urs.earthdata.nasa.gov/user_tokens",
    "Add to ~/.Renviron:  NASA_BEARER_TOKEN=eyJ0eXA...",
    "Then restart R and re-run.",
    sep = "\n"
  ))
}

# Load Sudan outline (ADM0) as download region-of-interest ----

cat("Loading Sudan national boundary...\n")
sudan_adm0    <- geodata::gadm("SDN", level = 0, path = "input/boundaries/")
sudan_adm0_sf <- sf::st_as_sf(sudan_adm0)

# Download function (skips if cached) ----

download_ntl <- function(date_str, roi_sf, token,
                         cache_dir = "input/nightlights/") {
  fname <- file.path(cache_dir,
                     paste0("ntl_", str_remove_all(date_str, "-"), ".tif"))
  if (file.exists(fname)) {
    cat("  [cache]", fname, "\n")
    return(invisible(fname))
  }
  cat("  [download] VIIRS for", date_str, "...\n")
  r <- bm_raster(
    roi_sf     = roi_sf,
    product_id = "VNP46A3",
    date       = date_str,
    bearer     = token,
    variable   = "NearNadir_Composite_Snow_Free"
  )
  writeRaster(r, fname, overwrite = TRUE)
  cat("  [saved]", fname, "\n")
  invisible(fname)
}

# Download ----

cat("\nDownloading pre-war composites (Jan-Mar 2023)...\n")
lapply(DATES_PRE,  download_ntl, roi_sf = sudan_adm0_sf, token = bearer)

cat("\nDownloading post-war composites (Jun-Aug 2023)...\n")
lapply(DATES_POST, download_ntl, roi_sf = sudan_adm0_sf, token = bearer)

cat("\n=== Download complete ===\n")
cat("Files saved to: input/nightlights/\n")
cat("Next step: Rscript code/03-plot-nightlights.R\n")
