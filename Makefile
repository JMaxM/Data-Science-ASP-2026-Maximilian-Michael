# Makefile — Research-Basecamp
# Usage: make [target]
# Run `make help` to see available targets.

.PHONY: all clean help setup sync-paper push-overleaf pull-overleaf download-ntl nightlights

## all: Run the plotting script (assumes input data already downloaded)
all: output/figures/260312_map_pct_change.png

## nightlights: Produce nighttime-light figures (map, triptych, bar chart)
output/figures/260312_map_pct_change.png: code/02-plot-nightlights.R
	Rscript code/02-plot-nightlights.R

## download-ntl: Download NASA Black Marble nighttime light rasters (requires NASA_BEARER_TOKEN)
download-ntl:
	Rscript code/01-download-nightlights.R

## setup: Create required output directories
setup:
	mkdir -p output/figures output/tables temp input

## clean: Remove generated outputs (figures, tables, temp files)
clean:
	rm -rf output/figures/* output/tables/* temp/*

## sync-paper: Copy output figures into paper/ for Overleaf
sync-paper:
	@echo "Syncing figures to paper/figures/ ..."
	cp output/figures/260312_map_pct_change.pdf   paper/figures/
	cp output/figures/260312_khartoum_zoom.pdf    paper/figures/
	cp output/figures/260312_bar_state_change.pdf paper/figures/
	@echo "Done. Commit paper/ and push to GitHub, then pull in Overleaf."

## push-overleaf: Push paper/ to Overleaf via git subtree
push-overleaf:
	git subtree push --prefix paper overleaf master

## pull-overleaf: Pull Overleaf edits back into paper/
pull-overleaf:
	git subtree pull --prefix paper overleaf master --squash

## help: Show available make targets
help:
	@grep -E '^## ' Makefile | sed 's/## //'
