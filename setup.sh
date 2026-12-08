#!/usr/bin/env bash
# Run as your normal user after post_install.sh and a reboot.
# Safe to run again if something fails.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

echo "==> Enabling multilib (needed by Steam)"
sudo sed -i '/^#\[multilib\]$/,/^#Include/ s/^#//' /etc/pacman.conf

echo "==> Setting up Rust (needed to build paru)"
sudo pacman -Syu --needed --noconfirm base-devel git rustup
rustup default stable

echo "==> Installing packages"
./packages.sh
xargs -r cargo install --locked < cargo_bins

echo "==> Restoring configs"
rsync -a files/ ~/

echo "==> Creating folders"
mkdir -p ~/{code,documents,downloads,screenshots} ~/mnt/{ssd,phone}

echo "==> Setting imv as image viewer"
xdg-mime default imv.desktop image/{jpeg,png,gif,webp,tiff}

echo "==> Enabling bluetooth"
sudo systemctl enable --now bluetooth

echo "==> Setting up phone file access"
./phone_server.sh

echo "==> All done. Log out, log back in and run: sway"
