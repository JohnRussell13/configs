#!/usr/bin/env bash
set -euo pipefail

PKG_FILE=backup_packages

echo "==> Enabling multilib (needed by Steam)"
sudo sed -i '/^#\[multilib\]$/,/^#Include/ s/^#//' /etc/pacman.conf

echo "==> Setting up Rust (needed to build paru)"
sudo pacman -Syu --needed --noconfirm base-devel git rustup
rustup default stable

# Ensure paru exists
if ! command -v paru >/dev/null; then
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/paru.git "$tmp/paru"
    (cd "$tmp/paru" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    # Building paru also installs paru-debug, which isn't needed
    sudo pacman -Rns --noconfirm paru-debug || true
fi

# Read file into two arrays split by empty line
mapfile -t lines <"$PKG_FILE"

explicit=()
deps=()
declare -n target=explicit

for pkg in "${lines[@]}"; do
    [[ -z "$pkg" ]] && { declare -n target=deps; continue; }
    target+=("$pkg")
done

# Install
if ((${#deps[@]})); then
    paru -S --needed --asdeps "${deps[@]}"
fi
paru -S --needed "${explicit[@]}"

echo "All packages installed."
