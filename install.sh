#!/bin/sh
# Installs this config onto a disk next to whatever is there. Formats nothing.
# Expects: partition 1 = EFI (vfat), 2 = swap, 3 = btrfs.
# Works from the Guix USB (as root) or from Guix on another disk.
# Usage: ./install.sh [/dev/sdX]
set -eu
repo=$(cd "$(dirname "$0")" && pwd)
disk=${1:-/dev/sda}
urls="https://ci.guix.gnu.org https://bordeaux.guix.gnu.org https://substitutes.nonguix.org https://cache-cdn.guix.moe"

die() { echo "error: $1" >&2; exit 1; }

for t in btrfs fatlabel swaplabel blkid lsblk findmnt; do
    if ! command -v "$t" >/dev/null 2>&1; then
        [ -z "${IN_SHELL:-}" ] || die "missing tool: $t"
        IN_SHELL=1 exec guix shell btrfs-progs dosfstools util-linux -- sh "$repo/install.sh" "$@"
    fi
done

if [ "$(id -u)" = 0 ]; then SUDO=; else SUDO=sudo; fi
root() { p=$(command -v "$1"); shift; $SUDO "$p" "$@"; }

live=
if [ -z "$SUDO" ] && herd status cow-store >/dev/null 2>&1; then live=1; fi

case "$(findmnt -no SOURCE /)" in "$disk"*) die "you are running from $disk";; esac
check() {
    t=$(root blkid -o value -s TYPE "$disk$1") || t=none
    [ "$t" = "$2" ] || { lsblk -f; die "$disk$1 is not $2; pass the right disk, e.g. ./install.sh /dev/sdb"; }
}
check 1 vfat
check 2 swap
check 3 btrfs

lsblk -f "$disk"
printf 'Install Guix onto %s? Type yes: ' "$disk"
read -r answer
[ "$answer" = yes ] || die "cancelled"

case "$(findmnt -no SOURCE /mnt || true)" in
    "${disk}3"*)
        echo "== Already mounted from an earlier run, continuing" ;;
    "")
        echo "== Labels"
        root btrfs filesystem label "${disk}3" guix
        root fatlabel "${disk}1" EFI
        root swaplabel -L swap "${disk}2"

        echo "== Subvolumes"
        $SUDO mkdir -p /mnt
        root mount -o subvolid=5 "${disk}3" /mnt
        for s in @guix @guix-home; do
            [ -d "/mnt/$s" ] || root btrfs subvolume create "/mnt/$s"
        done
        root umount /mnt

        root mount -o subvol=@guix,compress=zstd "${disk}3" /mnt
        $SUDO mkdir -p /mnt/home /mnt/boot/efi /mnt/etc
        root mount -o subvol=@guix-home,compress=zstd "${disk}3" /mnt/home
        root mount "${disk}1" /mnt/boot/efi ;;
    *)
        die "/mnt is in use by something else" ;;
esac

if [ -n "$live" ]; then
    echo "== Keeping the store and downloads on the target disk"
    herd start cow-store /mnt
    export XDG_CACHE_HOME=/mnt/var/tmp/install-cache
    mkdir -p "$XDG_CACHE_HOME"
fi

echo "== Install"
guix=$(command -v guix)
if "$guix" describe 2>/dev/null | grep -q nonguix; then
    $SUDO "$guix" system init "$repo/config.scm" /mnt --substitute-urls="$urls"
else
    echo "== Adding the nonguix channel and key (this takes a while)"
    $SUDO "$guix" archive --authorize < "$repo/keys/nonguix.pub"
    $SUDO "$guix" time-machine -C "$repo/channels.scm" --substitute-urls="$urls" -- \
        system init "$repo/config.scm" /mnt --substitute-urls="$urls"
fi

[ -z "$live" ] || rm -rf "$XDG_CACHE_HOME"
$SUDO mkdir -p /mnt/etc/guix-conf
$SUDO cp -r "$repo/." /mnt/etc/guix-conf
$SUDO chown -R 1000:998 /mnt/etc/guix-conf
sync
echo "Done. Reboot, remove any USB, then follow 'First boot' in README.md"
