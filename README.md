# Guix System: linux-lts, NVIDIA (open modules), MangoWM

Setup steps for a new machine that already runs Guix System.

## 1. Clone

    guix shell git nss-certs -- git clone https://github.com/sudopacmanopsec/guix-conf.git ~/guix-conf
    cd ~/guix-conf

## 2. Edit for this machine

    sudo cp /etc/config.scm /etc/config.scm.libre.bak
    cat /etc/config.scm
    nano config.scm       # or vi

- Copy host name, user name, `bootloader`, `file-systems`, `mapped-devices`
  and `swap-devices` from the old config into the CHANGE lines.
- Move any other services or packages you added into `modules/my/base.scm`,
  or they will be removed.
- No NVIDIA card: set `#:nvidia? #f`.
- NVIDIA older than GTX 16 / RTX 20: set
  `#:open-source-kernel-module? #f` in `modules/my/base.scm`.

## 3. Add keys and channels, then pull

    ./scripts/bootstrap.sh
    hash guix
    guix describe         # should list guix, nonguix, mangowm

## 4. Test build

    URLS=$(tr '\n' ' ' < substitute-urls.txt)
    guix system build -L modules config.scm --substitute-urls="$URLS"

If it starts compiling the kernel, press Ctrl-C, wait a day, `guix pull`
and try again.

## 5. Switch from linux-libre to linux-lts

    sudo guix system reconfigure -L modules config.scm --substitute-urls="$URLS"
    sudo reboot

## 6. Start MangoWM

Log in on the text console:

    dbus-run-session mango

## 7. Check

    uname -r                          # no "-gnu" at the end
    cat /proc/driver/nvidia/version   # "Open Kernel Module"
    nvidia-smi

## If it breaks

In GRUB choose "GNU system, old configurations" and boot the previous one.
Then run `sudo guix system roll-back`.

## Updating later

    cd ~/guix-conf && git pull
    cp channels.scm ~/.config/guix/channels.scm
    guix pull && hash guix
    sudo guix system reconfigure -L modules config.scm

## Files

| File | Purpose |
|---|---|
| `channels.scm` | guix, nonguix, mangowm |
| `config.scm` | per-machine: host, user, bootloader, disks |
| `modules/my/base.scm` | kernel, NVIDIA, substitutes, packages |
| `keys/*.pub` | signing keys for extra substitute servers |
| `substitute-urls.txt` | server list for bootstrap and reconfigure |
| `scripts/bootstrap.sh` | add keys, install channels, `guix pull` |

## Notes

- Each authorized key lets that server supply binaries. To change servers,
  edit `substitute-urls.txt`, `modules/my/base.scm` and `keys/`.
- guix.moe uses the nonguix signing key.
- If the mangowm channel breaks, remove it from `channels.scm`, delete
  `(mangowm)` from `base.scm`, and replace `mangowm-git` with
  `(specification->package "mangowm")`.
