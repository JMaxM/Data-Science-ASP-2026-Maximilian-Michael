#!/usr/bin/env bash
# setup-common.sh — shared setup for any machine
# Run this first, regardless of environment.

set -e
echo "=== Research-Basecamp: Common Setup ==="

# -------------------------------------------------------
# 1. Git identity
# -------------------------------------------------------
echo ""
echo "--- Git identity ---"

read -rp "Enter your full name for git: " GIT_NAME
read -rp "Enter your email for git:      " GIT_EMAIL

git config --global user.name  "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

echo "Git identity set: $GIT_NAME <$GIT_EMAIL>"

# -------------------------------------------------------
# 2. Git global settings
# -------------------------------------------------------
echo ""
echo "--- Git global settings ---"

# Point to global gitignore
GITIGNORE_GLOBAL="$HOME/.gitignore_global"
if [ ! -f "$GITIGNORE_GLOBAL" ]; then
  cp "$(dirname "$0")/dotfiles/.gitignore_global" "$GITIGNORE_GLOBAL"
  echo "Copied .gitignore_global to $GITIGNORE_GLOBAL"
fi
git config --global core.excludesfile "$GITIGNORE_GLOBAL"

# Sensible defaults
git config --global init.defaultBranch main
git config --global core.autocrlf input   # convert CRLF to LF on commit
git config --global pull.rebase false

# Useful aliases
git config --global alias.st  "status -s"
git config --global alias.lg  "log --oneline --graph --decorate --all"
git config --global alias.undo "reset HEAD~1 --mixed"

echo "Git global settings applied."

# -------------------------------------------------------
# 3. Check for required tools
# -------------------------------------------------------
echo ""
echo "--- Checking tools ---"

check_tool() {
  if command -v "$1" &>/dev/null; then
    echo "  [OK]  $1 ($(command -v "$1"))"
  else
    echo "  [!!]  $1 NOT FOUND — please install it"
  fi
}

check_tool git
check_tool R
check_tool make
check_tool quarto

echo ""
echo "=== Common setup complete ==="
echo "Next: run setup-r-packages.R inside R to install packages."
