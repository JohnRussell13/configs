# Rebuild my Arch machine

Don't run `setup.sh` on a working machine: it overwrites your configs with the ones here.

## 1. Install Arch (from the USB stick)

Connect to the internet (wifi: `iwctl`). Find your disk with `lsblk`, then use `cfdisk /dev/DISK`
to make two partitions: **EFI** (1 GB, type "EFI System") and **root** (the rest).

**This erases both partitions:**

```sh
mkfs.fat -F 32 /dev/EFI
mkfs.ext4 /dev/ROOT
mount /dev/ROOT /mnt
pacstrap -K /mnt base linux linux-firmware amd-ucode
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```

## 2. Run post_install.sh (still in the chroot)

```sh
curl -O https://raw.githubusercontent.com/JohnRussell13/configs/master/post_install.sh
bash post_install.sh
exit
reboot
```

## 3. Run setup.sh (log in as alex)

Wifi: `nmtui`

```sh
sudo pacman -S git
git clone https://github.com/JohnRussell13/configs ~/backup
~/backup/setup.sh
```

Asks for passwords and a few package choices (for the 32-bit Vulkan driver, pick `lib32-vulkan-radeon`).
If it fails, fix the problem and run it again.

## 4. Use it

Log out, log in, run `sway`.

- **Screen sharing:** share the entire screen, then click the monitor.
- **Phone files:** see the top of `phone_server.sh`.
