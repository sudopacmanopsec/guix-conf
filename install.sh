#!/bin/sh
# Installs this config onto sda next to whatever is there. Formats nothing.
# Expects: sda1 = EFI (vfat), sda2 = swap, sda3 = btrfs.
# Run as your normal user from a Guix system on ANOTHER disk.
set -eu
repo=$(cd "$(dirname "$0")" && pwd)

if [ -z "${IN_SHELL:-}" ]; then
    IN_SHELL=1 exec guix shell btrfs-progs dosfstools util-linux -- sh "$repo/install.sh" "$@"
fi

disk=${1:-/dev/sda}
die() { echo "error: $1" >&2; exit 1; }
root() { p=$(command -v "$1"); shift; sudo "$p" "$@"; }

guix describe | grep -q nonguix || die "this guix has no nonguix channel; run guix pull first"
case "$(findmnt -no SOURCE /)" in "$disk"*) die "you are running from $disk";; esac
[ "$(root blkid -o value -s TYPE "${disk}1")" = vfat ]  || die "${disk}1 is not vfat"
[ "$(root blkid -o value -s TYPE "${disk}2")" = swap ]  || die "${disk}2 is not swap"
[ "$(root blkid -o value -s TYPE "${disk}3")" = btrfs ] || die "${disk}3 is not btrfs"

lsblk -f "$disk"
printf 'Install Guix onto %s? Type yes: ' "$disk"
read -r answer
[ "$answer" = yes ] || die "cancelled"

echo "== Labels"
root btrfs filesystem label "${disk}3" guix
root fatlabel "${disk}1" EFI
root swaplabel -L swap "${disk}2"

echo "== Subvolumes"
sudo mkdir -p /mnt
root mount -o subvolid=5 "${disk}3" /mnt
for s in @guix @guix-home; do
    [ -d "/mnt/$s" ] || root btrfs subvolume create "/mnt/$s"
done
root umount /mnt

root mount -o subvol=@guix,compress=zstd "${disk}3" /mnt
sudo mkdir -p /mnt/home /mnt/boot/efi /mnt/etc
root mount -o subvol=@guix-home,compress=zstd "${disk}3" /mnt/home
root mount "${disk}1" /mnt/boot/efi

echo "== Install"
sudo "$(command -v guix)" system init "$repo/config.scm" /mnt

sudo cp -r "$repo" /mnt/etc/guix-conf
sudo chown -R 1000:998 /mnt/etc/guix-conf
sync
root umount -R /mnt
echo "Done. Reboot, pick the new Guix, then follow 'First boot' in README.md"
