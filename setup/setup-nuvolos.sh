#!/usr/bin/env bash
# setup-nuvolos.sh — configure git and R on Nuvolos cloud workspace
#
# PURPOSE: Run this in the Nuvolos terminal (RStudio or JupyterLab terminal)
# to set up git credentials and verify the R environment.
#
# ABOUT NUVOLOS:
#   Nuvolos (Alphacruncher AG) provides cloud-based RStudio and JupyterLab
#   environments. R and core packages are usually pre-installed, but git
#   credentials and SSH keys need to be configured per workspace instance.

set -e
echo "=== Research-Basecamp: Nuvolos Setup ==="

# -------------------------------------------------------
# 1. Git identity
# -------------------------------------------------------
echo ""
echo "--- Git identity ---"
read -rp "Enter your full name for git: " GIT_NAME
read -rp "Enter your email for git:      " GIT_EMAIL

git config --global user.name  "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.autocrlf input

echo "Git identity set."

# -------------------------------------------------------
# 2. SSH key for GitHub (recommended over HTTPS on cloud)
# -------------------------------------------------------
echo ""
echo "--- SSH key setup ---"

SSH_KEY="$HOME/.ssh/id_ed25519"

if [ -f "$SSH_KEY" ]; then
  echo "SSH key already exists at $SSH_KEY"
else
  read -rp "Generate a new SSH key? (y/n): " GENERATE_KEY
  if [ "$GENERATE_KEY" = "y" ]; then
    mkdir -p ~/.ssh && chmod 700 ~/.ssh
    ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY" -N ""
    echo ""
    echo "Your public key (add this to GitHub → Settings → SSH keys):"
    echo "------------------------------------------------------------"
    cat "${SSH_KEY}.pub"
    echo "------------------------------------------------------------"
    echo ""
    echo "GitHub SSH key URL: https://github.com/settings/ssh/new"
    echo "After adding the key, test with: ssh -T git@github.com"
  fi
fi

# -------------------------------------------------------
# 3. Credential helper for HTTPS (alternative to SSH)
# -------------------------------------------------------
# If you prefer HTTPS, configure a credential store:
# git config --global credential.helper store
# Then do one git pull/push and enter your GitHub token.
# The token will be saved in ~/.git-credentials (plain text).
# Prefer SSH on cloud environments.

# -------------------------------------------------------
# 4. Check R environment
# -------------------------------------------------------
echo ""
echo "--- R environment check ---"

if command -v R &>/dev/null; then
  echo "  [OK]  R: $(R --version | head -1)"
else
  echo "  [!!]  R not found — check Nuvolos environment settings"
fi

if command -v Rscript &>/dev/null; then
  # Check pacman
  Rscript -e "if (!requireNamespace('pacman', quietly=TRUE)) install.packages('pacman'); cat('pacman OK\n')"
fi

# -------------------------------------------------------
# 5. Set up R library path (if needed)
# -------------------------------------------------------
# Nuvolos may use a non-standard library path. Check with:
#   .libPaths()
# To add a personal library:
#   dir.create("~/R/library", recursive = TRUE, showWarnings = FALSE)
#   .libPaths(c("~/R/library", .libPaths()))
# Add that to ~/.Rprofile to make it persistent.

# -------------------------------------------------------
# 6. Clone or pull repository
# -------------------------------------------------------
echo ""
echo "--- Repository setup ---"
echo "To clone this repository in Nuvolos:"
echo "  git clone git@github.com:<your-username>/Research-Basecamp.git"
echo ""
echo "To pull latest changes if already cloned:"
echo "  git pull origin main"

echo ""
echo "=== Nuvolos setup complete ==="
echo "Next: open R and run: source('setup/setup-r-packages.R')"
