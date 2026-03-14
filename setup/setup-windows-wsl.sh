#!/usr/bin/env bash
# setup-windows-wsl.sh — configure WSL2 + R on Windows
#
# PURPOSE: Run this inside a WSL2 Ubuntu terminal to set up a full
# Linux development environment on Windows.
#
# PREREQUISITES (do these manually in Windows first):
#   1. Enable WSL2:
#      Open PowerShell as Administrator and run:
#        wsl --install
#      Then restart your computer.
#   2. Install Ubuntu from the Microsoft Store (Ubuntu 22.04 LTS recommended).
#   3. Open "Ubuntu" from the Start menu to complete first-run setup.
#   4. Then run this script inside that Ubuntu terminal.

set -e
echo "=== Research-Basecamp: Windows WSL2 Setup ==="
echo "Running inside: $(uname -a)"
echo ""

# -------------------------------------------------------
# 1. Update system packages
# -------------------------------------------------------
echo "--- Updating apt packages ---"
sudo apt-get update -qq && sudo apt-get upgrade -y -qq

# -------------------------------------------------------
# 2. Install build essentials and tools
# -------------------------------------------------------
echo "--- Installing build tools ---"
sudo apt-get install -y -qq \
  build-essential \
  git \
  make \
  curl \
  wget \
  unzip \
  software-properties-common

# -------------------------------------------------------
# 3. Install R (from CRAN apt repository)
# -------------------------------------------------------
echo "--- Installing R ---"

# Add CRAN signing key and repo
wget -qO- https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc \
  | sudo gpg --dearmor -o /usr/share/keyrings/r-project.gpg

echo "deb [signed-by=/usr/share/keyrings/r-project.gpg] \
  https://cloud.r-project.org/bin/linux/ubuntu $(lsb_release -cs)-cran40/" \
  | sudo tee /etc/apt/sources.list.d/r-project.list > /dev/null

sudo apt-get update -qq
sudo apt-get install -y -qq r-base r-base-dev

echo "R version: $(R --version | head -1)"

# -------------------------------------------------------
# 4. Install system libraries needed by R packages
# -------------------------------------------------------
echo "--- Installing R system dependencies ---"
sudo apt-get install -y -qq \
  libcurl4-openssl-dev \
  libssl-dev \
  libxml2-dev \
  libfontconfig1-dev \
  libharfbuzz-dev \
  libfribidi-dev \
  libfreetype6-dev \
  libpng-dev \
  libtiff5-dev \
  libjpeg-dev \
  libgdal-dev \
  libgeos-dev \
  libproj-dev \
  libudunits2-dev \
  pandoc

# -------------------------------------------------------
# 5. Install Quarto
# -------------------------------------------------------
echo "--- Installing Quarto ---"
QUARTO_VERSION="1.6.39"
wget -q "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-amd64.deb" -O /tmp/quarto.deb
sudo dpkg -i /tmp/quarto.deb
rm /tmp/quarto.deb
echo "Quarto version: $(quarto --version)"

# -------------------------------------------------------
# 6. VS Code WSL integration note
# -------------------------------------------------------
echo ""
echo "--- VS Code WSL integration ---"
echo "  In Windows, install the 'WSL' extension in VS Code."
echo "  Then open a WSL terminal and run: code ."
echo "  This opens VS Code connected to the WSL environment."

# -------------------------------------------------------
# 7. Git line endings (Windows compatibility)
# -------------------------------------------------------
git config --global core.autocrlf input
echo "Git line endings set to 'input' (LF on commit)."

# -------------------------------------------------------
# 8. Apply shell additions
# -------------------------------------------------------
BASHRC_ADDITIONS="$(dirname "$0")/dotfiles/.bashrc_additions"
if ! grep -q "Research-Basecamp" ~/.bashrc 2>/dev/null; then
  echo "" >> ~/.bashrc
  echo "# Research-Basecamp additions" >> ~/.bashrc
  cat "$BASHRC_ADDITIONS" >> ~/.bashrc
  echo "Shell aliases added to ~/.bashrc"
fi

echo ""
echo "=== WSL setup complete ==="
echo "Run: source ~/.bashrc"
echo "Then: Rscript setup/setup-r-packages.R"
