# guix-conf

Guix System with linux-lts, NVIDIA open modules and MangoWM, on btrfs.
No display manager: you log in on a TTY.

## Install

The target disk needs: partition 1 EFI (vfat), 2 swap, 3 btrfs.
Nothing is formatted. Guix goes into new `@guix` and `@guix-home` subvolumes.

From the Guix USB: connect to the network in the installer, press
Ctrl+Alt+F3, then (from Guix on another disk, the commands are the same):

    guix shell git nss-certs -- git clone https://github.com/sudopacmanopsec/guix-conf.git
    cd guix-conf
    lsblk -f                  # find the disk with the btrfs partition
    ./install.sh /dev/sda     # use that disk

If it fails, fix the problem and run the same command again.

## First boot

1. Log in as `root` (no password yet):

       passwd
       passwd haadi

2. `reboot`, log in as haadi, then run once:

       /etc/guix-conf/user.sh

3. Start the desktop:

       dbus-run-session mango

## Day to day

    nvim /etc/guix-conf/config.scm
    rebuild

Update: `guix pull && rebuild`

## Old NixOS files

    sudo mkdir -p /mnt/nixos
    sudo mount -o ro,subvolid=5 LABEL=guix /mnt/nixos

## If it breaks

Pick an older system in GRUB, or boot NixOS from the firmware boot menu.
