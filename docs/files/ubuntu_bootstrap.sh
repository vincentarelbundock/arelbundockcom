#!/usr/bin/env bash
# ubuntu_bootstrap.sh
# Bootstrap a fresh Ubuntu install with my usual packages.
# Tested with Ubuntu 24.04 (Noble) but should work on other supported R2u releases (focal/jammy/noble).

set -euo pipefail

if ! command -v lsb_release >/dev/null 2>&1; then
  echo "lsb_release not found; this script is intended for Ubuntu."
  exit 1
fi

DISTRO_ID="$(lsb_release -is)"
CODENAME="$(lsb_release -cs)"

if [[ "$DISTRO_ID" != "Ubuntu" ]]; then
  echo "This script is intended for Ubuntu; detected: $DISTRO_ID"
  exit 1
fi

echo "==> Detected Ubuntu $CODENAME"

echo "==> Updating system..."
sudo apt update
sudo apt upgrade -y

echo "==> Installing base tools for extra repositories..."
sudo apt install -y --no-install-recommends \
  ca-certificates \
  wget \
  gnupg \
  software-properties-common \
  dirmngr

###############################################################################
# R + r2u setup (Dirk Eddelbuettel)
###############################################################################
echo "==> Setting up CRAN and r2u repositories for R..."

# r2u key and repo
wget -qO- https://r2u.stat.illinois.edu/cranapt_key.asc | \
  sudo tee /etc/apt/trusted.gpg.d/cranapt_key.asc >/dev/null

echo "deb [arch=amd64] https://r2u.stat.illinois.edu/ubuntu ${CODENAME} main" | \
  sudo tee /etc/apt/sources.list.d/cranapt.list >/dev/null

# CRAN R repo key and repo (marutter)
wget -qO- https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc | \
  sudo tee /etc/apt/trusted.gpg.d/cran_ubuntu_key.asc >/dev/null

echo "deb [arch=amd64] https://cloud.r-project.org/bin/linux/ubuntu ${CODENAME}-cran40/" | \
  sudo tee /etc/apt/sources.list.d/cran_r.list >/dev/null

# Optional: pin so CRAN + r2u take precedence over distro R packages
sudo tee /etc/apt/preferences.d/99cranapt >/dev/null <<EOF
Package: *
Pin: origin "cloud.r-project.org"
Pin-Priority: 700

Package: *
Pin: release o=CRAN-Apt Project
Pin-Priority: 700
EOF

echo "==> Refreshing APT metadata..."
sudo apt update

###############################################################################
# APT packages
###############################################################################
APT_PKGS=(
  # browsers / desktop basics
  firefox

  # office / viewers / media
  libreoffice
  vlc
  inkscape
  obs-studio

  # terminals / editors / tools
  vifm
  neovim
  stow
  git
  ripgrep
  zsh

  # R from CRAN + R packages from r2u
  r-base-core
  r-base-dev
  r-cran-tidyverse
  r-cran-marginaleffects
  r-cran-modelsummary

  # system / CLI niceties
  zoxide
  fd-find           # binary is `fdfind`
  eza
  btop
  fastfetch

  # gaming
  steam

  # pdf / docs
  zathura
  zathura-pdf-mupdf

  # GitHub CLI
  gh

  # fonts
  fonts-noto-core
  fonts-noto-color-emoji
  fonts-dejavu-core
  fonts-liberation

  # build tools
  build-essential
)

echo "==> Installing APT packages..."
sudo apt install -y --no-install-recommends "${APT_PKGS[@]}" || {
  echo "Some APT packages failed to install. You can rerun or adjust the list above."
}

###############################################################################
# Snap packages (GUI apps, uv, etc.)
###############################################################################
echo "==> Ensuring snapd is installed..."
sudo apt install -y snapd

echo "==> Installing desktop apps via snap..."
SNAP_APPS=(
  whatsapp-linux-app       # WhatsApp desktop client
  chatgpt-desktop-client   # ChatGPT desktop client
  spotify                  # Spotify
  slack                    # Slack
  localsend                # LocalSend file transfer
  astral-uv                # uv (Python manager)
  pinta                    # image editor (exists as APT too; snap is fine)
)

for app in "${SNAP_APPS[@]}"; do
  if snap list | awk 'NR>1 {print $1}' | grep -qx "$app"; then
    echo "snap '$app' already installed."
  else
    echo "Installing snap '$app'..."
    # Try with --classic first, fall back without if that fails
    if ! sudo snap install "$app" --classic 2>/dev/null; then
      sudo snap install "$app" || echo "Could not install snap '$app'; skipping."
    fi
  fi
done

###############################################################################
# Default shell: zsh
###############################################################################
echo "==> Setting zsh as the default shell..."
if command -v zsh >/dev/null 2>&1; then
  ZSH_PATH="$(command -v zsh)"
  if [ "${SHELL:-}" != "$ZSH_PATH" ]; then
    if chsh -s "$ZSH_PATH"; then
      echo "Default shell changed to zsh ($ZSH_PATH). Log out and back in to apply."
    else
      echo "Could not change default shell automatically. Run: chsh -s \"$ZSH_PATH\""
    fi
  else
    echo "zsh is already the default shell."
  fi
else
  echo "zsh binary not found; cannot change default shell."
fi

echo "==> Done."
