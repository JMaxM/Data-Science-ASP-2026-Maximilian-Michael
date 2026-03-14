# .Rprofile — global R startup file
# Copy to ~/.Rprofile to apply to all R sessions on this machine.
# Note: the project-level .Rprofile (in the repo root) takes precedence
# for project-specific settings.

# Default CRAN mirror
options(repos = c(CRAN = "https://cloud.r-project.org"))

# Suppress scientific notation; control decimal display
options(
  scipen          = 999,
  digits          = 4,
  stringsAsFactors = FALSE,
  warn            = 1    # show warnings immediately
)

# Ensure pacman is always available
if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

# Activate renv if present in the current project directory
# (renv writes its own activation code here when you run renv::init())
