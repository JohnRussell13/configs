#!/usr/bin/env bash
# Run as your normal user after post_install.sh and a reboot.
# Safe to run again if something fails.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

echo "==> Installing packages"
./packages.sh
xargs -r cargo install --locked < cargo_bins

echo "==> Restoring configs"
rsync -a files/ ~/

echo "==> Creating folders"
mkdir -p ~/{code,documents,downloads,screenshots} ~/mnt/{ssd,phone}

echo "==> Setting imv as image viewer"
xdg-mime default imv.desktop image/{jpeg,png,gif,webp,tiff}

echo "==> Enabling bluetooth, clock sync and VPN"
sudo systemctl enable --now bluetooth.service systemd-timesyncd.service proton.VPN.service

echo "==> Letting mounts be shared with other users (sshfs allow_other)"
sudo sed -i 's/^# *user_allow_other$/user_allow_other/' /etc/fuse.conf

echo "==> Setting up phone file access"
./phone_server.sh

echo "==> All done. Log out, log back in and run: sway"
