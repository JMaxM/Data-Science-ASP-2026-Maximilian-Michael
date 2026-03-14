# Lights Out in Khartoum: Satellite Evidence of the Economic Impact of Sudan's 2023 Civil War

**Maximilian Michael — Data Science for Economists (ASP 2026)**

This repository contains the full replication package for a satellite-based analysis of the economic shock from Sudan's April 2023 civil war, using NASA Black Marble nighttime light (NTL) data.

---

## Research Question

How large was the economic shock from the outbreak of Sudan's civil war (April 15, 2023)? Which regions were hit hardest, and which parts of Khartoum went dark?

**Approach:** Compare pre-war (January–March 2023) to post-war (June–August 2023) monthly NTL composites across Sudan's 18 states, then zoom into Khartoum at pixel level.

---

## Repository Structure

```
code/
  01-download-nightlights.R   # Download NTL rasters from NASA + GADM boundaries
  02-plot-nightlights.R       # Produce all three figures
input/
  nightlights/                # VIIRS VNP46A3 monthly GeoTIFFs (tracked in git, ~19 MB)
  boundaries/gadm/            # GADM Sudan level-0 and level-1 boundaries
output/
  figures/                    # Generated figures (PNG + PDF, gitignored)
  tables/                     # Generated tables (gitignored)
paper/
  main.tex                    # LaTeX paper (Overleaf-compatible)
  references.bib              # BibTeX references
  figures/                    # Figures synced for Overleaf
setup/
  setup-r-packages.R          # Install all required R packages
Makefile                      # Build automation
```

---

## How to Run

### 1. Install R packages (once)

```r
Rscript setup/setup-r-packages.R
```

Required packages: `data.table`, `ggplot2`, `patchwork`, `scales`, `sf`, `terra`, `geodata`, `blackmarbler`, `stringr`, `httr2`, `jsonlite`

### 2. Get the input data

You have two options:

#### Option A — Use the data already in this repository (recommended)

The `input/` directory is committed to this repository and contains all 10 NTL GeoTIFFs and the GADM boundary files. You do not need a NASA account.

Simply clone the repo and skip to step 3.

#### Option B — Download fresh data from NASA yourself

If you want to update the data or download additional months:

1. Register for a free NASA Earthdata account at [urs.earthdata.nasa.gov](https://urs.earthdata.nasa.gov)
2. Generate a bearer token (Earthdata Login → "Generate Token")
3. Add the token to your `.Renviron` file (run `usethis::edit_r_environ()` to open it):
   ```
   NASA_BEARER_TOKEN=your_token_here
   ```
4. Run the download script:
   ```bash
   make download-ntl
   # or directly:
   Rscript code/01-download-nightlights.R
   ```

The script downloads `VNP46A3` monthly composites for Sudan (January–December 2023) via the `blackmarbler` package and saves them as GeoTIFFs to `input/nightlights/`. It also downloads GADM level-1 boundaries for Sudan.

### 3. Produce figures

```bash
make
# or directly:
Rscript code/02-plot-nightlights.R
```

This generates three figures in `output/figures/`:

| File | Description |
|------|-------------|
| `260312_map_pct_change.pdf/png` | Choropleth: % NTL change by state (pre vs post-war) |
| `260312_bar_state_change.pdf/png` | Bar chart: absolute NTL change by state, ranked |
| `260312_khartoum_zoom.pdf/png` | Triptych: pre / post / difference at pixel level for Khartoum |

### 4. Sync figures to paper and push to Overleaf

```bash
make sync-paper      # copies PDFs from output/figures/ to paper/figures/
make push-overleaf   # pushes paper/ to Overleaf via git
```

---

## Data Sources

| Data | Source | Access |
|------|--------|--------|
| Nighttime lights | NASA Black Marble VNP46A3 (VIIRS/NPP, 500m monthly) | Free via NASA Earthdata |
| Administrative boundaries | GADM v4.1 | Free via `geodata::gadm()` |

---

## Paper

The paper is written in LaTeX and hosted on Overleaf. The `paper/` directory is a git subtree linked to the Overleaf project. To pull edits made directly in Overleaf:

```bash
git fetch overleaf master
git show overleaf/master:main.tex > paper/main.tex
```

---

## Key Findings

- Sudan's NTL footprint is overwhelmingly concentrated in Khartoum: in absolute radiance terms, the capital's loss dwarfs every other state combined.
- North Darfur shows the second-largest decline, consistent with persistent fighting around El Fasher.
- Within Khartoum, the darkening is deepest in the central government/commercial district, the international airport, and the industrial north (Bahri), exactly the areas where direct combat, looting, and infrastructure damage were most severe.
