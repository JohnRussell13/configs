#!/usr/bin/env bash
# Lets the phone reach ~/phone on this PC over wifi (SFTP).
# User "phone" can only see /srv/phone: no sudo, no shell, no home.
# Run as your normal user, after packages.sh. Safe to run again.
#
# On the phone (Material Files -> Add storage -> SFTP server):
#   host: this PC's IP (ip -4 addr), port 22, user: phone, path: /files
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run as your normal user, not root."
    exit 1
fi

sudo pacman -S --needed openssh acl

echo "==> Creating user: phone"
if ! id phone &>/dev/null; then
    sudo useradd -M -d / -s /bin/bash phone
fi
# Ask for a password if none is set yet
if [[ $(sudo passwd -S phone | awk '{print $2}') != P ]]; then
    sudo passwd phone
fi

echo "==> Creating shared folder"
# /srv/phone must be owned by root or sshd refuses the login
sudo install -d -o root -g root -m 755 /srv/phone
if [[ ! -d /srv/phone/files ]]; then
    sudo install -d -o "$USER" -g "$(id -gn)" -m 700 /srv/phone/files
fi
sudo setfacl -m "u:phone:rwx,d:u:phone:rwx,d:u:$USER:rwx" /srv/phone/files
[[ -e ~/phone || -L ~/phone ]] || ln -s /srv/phone/files ~/phone

echo "==> Configuring sshd"
# AllowUsers also blocks SSH login as any other user
sudo tee /etc/ssh/sshd_config.d/20-phone.conf >/dev/null <<'EOF'
AllowUsers phone
Match User phone
    ChrootDirectory /srv/phone
    ForceCommand internal-sftp
    DisableForwarding yes
EOF
sudo ssh-keygen -A
sudo sshd -t
sudo systemctl enable sshd
sudo systemctl restart sshd

echo "==> Done"
