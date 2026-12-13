# guix-conf

Guix System with linux-lts, NVIDIA open modules, MangoWM and SDDM, on btrfs.

## Install onto sda

Boot the existing Guix (on the other drive), then:

    guix shell git nss-certs -- git clone https://github.com/sudopacmanopsec/guix-conf.git
    cd guix-conf
    ./install.sh            # or: ./install.sh /dev/sdX

It formats nothing. It labels the three partitions, creates the `@guix` and
`@guix-home` subvolumes, and installs next to NixOS.

## First boot

1. At the login screen press Ctrl+Alt+F3, log in as `root` (no password yet):

       passwd
       passwd haadi

2. `reboot`, then log in as haadi and pick **mango**.
3. In a terminal:

       /etc/guix-conf/user.sh

## Day to day

    nvim /etc/guix-conf/config.scm
    rebuild

Update: `guix pull && rebuild`

## Old NixOS files

    sudo mkdir -p /mnt/nixos
    sudo mount -o ro,subvolid=5 LABEL=guix /mnt/nixos

The NixOS files and the new Guix subvolumes are all in there.

## If it breaks

Pick an older system in GRUB, or boot NixOS from the firmware boot menu.
