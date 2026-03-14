# Setup Scripts

Run the appropriate script(s) when setting up a new machine. Always start with `setup-common.sh`.

## Which script to run?

| Situation | Script |
|-----------|--------|
| Any machine (always run first) | `bash setup/setup-common.sh` |
| Windows, want a Linux shell environment | `bash setup/setup-windows-wsl.sh` |
| Nuvolos cloud workspace | `bash setup/setup-nuvolos.sh` |
| Install R packages | `Rscript setup/setup-r-packages.R` |

## Dotfiles

The `dotfiles/` folder contains configuration file templates you can symlink or copy to your home directory:

| File | Copy to | Purpose |
|------|---------|---------|
| `dotfiles/.gitconfig` | `~/.gitconfig` | Git identity and aliases |
| `dotfiles/.gitignore_global` | `~/.gitignore_global` | Global gitignore |
| `dotfiles/.Rprofile` | `~/.Rprofile` | R startup for all projects |
| `dotfiles/.bashrc_additions` | append to `~/.bashrc` | Shell aliases and PATH |

### Applying dotfiles

```bash
# Copy (replace with your info first)
cp setup/dotfiles/.gitconfig ~/.gitconfig

# Or symlink (changes to this repo auto-apply)
ln -sf "$(pwd)/setup/dotfiles/.gitconfig" ~/.gitconfig
```
