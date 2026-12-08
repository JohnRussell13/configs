#!/usr/bin/env bash
# Phone access to ~/phone over wifi (SFTP). User "phone" sees only /srv/phone.
# On the phone: Material Files -> Add storage -> SFTP server
#   host: this PC's IP, port: 22, user: phone, path: /files
set -euo pipefail

if ! id phone &>/dev/null; then
    sudo useradd -M -d / -s /bin/bash phone
    echo "Choose a password for the phone:"
    until sudo passwd phone; do :; done
fi

# /srv/phone must be owned by root or sshd refuses the login
sudo install -d -m 755 /srv/phone
sudo install -d -o "$USER" -g "$(id -gn)" /srv/phone/files
sudo setfacl -m "u:phone:rwx,d:u:phone:rwx,d:u:$USER:rwx,o::-" /srv/phone/files
ln -sfn /srv/phone/files ~/phone

# AllowUsers also blocks SSH login as any other user
sudo tee /etc/ssh/sshd_config.d/20-phone.conf >/dev/null <<'EOF'
AllowUsers phone
Match User phone
    ChrootDirectory /srv/phone
    ForceCommand internal-sftp
    DisableForwarding yes
EOF
sudo systemctl enable sshd
sudo systemctl restart sshd
