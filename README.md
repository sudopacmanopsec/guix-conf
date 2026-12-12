# Guix System: linux-lts, NVIDIA (open modules), MangoWM

| File | Purpose |
|---|---|
| `channels.scm` | guix, nonguix, mangowm (guix-science optional) |
| `config.scm` | per-machine: host, user, bootloader, disks |
| `modules/my/base.scm` | shared: kernel, NVIDIA, substitutes, packages |
| `keys/*.pub` | public signing keys for the extra substitute servers |
| `substitute-urls.txt` | server list for the first pull and reconfigure |
| `scripts/bootstrap.sh` | authorize keys, install channels, `guix pull` |

NVIDIA modules: Guix has no DKMS. The modules are built against the
configured kernel on each reconfigure, so kernel and driver stay in step.

## Put it in git

    cd ~/guix-conf
    git init -b main && git add . && git commit -m "Guix config"
    git remote add origin https://github.com/sudopacmanopsec/guix-conf.git
    git push -u origin main

On a machine without git: `guix shell git nss-certs -- git clone https://github.com/sudopacmanopsec/guix-conf.git`

## Swap linux-libre for linux-lts

1. Back up, and read your current config (you will copy values from it):

       sudo cp /etc/config.scm /etc/config.scm.libre.bak
       cat /etc/config.scm
       lspci | grep -i -E 'vga|3d'      # or: guix shell pciutils -- lspci

2. Clone this repo and edit `config.scm`. Copy `bootloader`,
   `file-systems`, `mapped-devices`, `swap-devices`, host and user names.
   Anything else you added to `/etc/config.scm` (services, packages,
   groups) goes into `modules/my/base.scm`, or it will be removed.

3. Authorize keys and pull:

       ./scripts/bootstrap.sh
       hash guix
       guix describe          # should list guix, nonguix, mangowm

4. Set the server list, then build without switching:

       URLS=$(tr '\n' ' ' < substitute-urls.txt)
       guix system build -L modules config.scm --substitute-urls="$URLS"

   If it starts compiling the kernel (hours), press Ctrl-C, wait a day for
   the substitute server to catch up, then `guix pull` and retry.

5. Switch and reboot:

       sudo guix system reconfigure -L modules config.scm --substitute-urls="$URLS"
       sudo reboot

6. Log in on the TTY and start Mango:

       dbus-run-session mango

7. Verify:

       uname -r                        # 6.x without "-gnu"
       cat /proc/driver/nvidia/version # should mention "Open Kernel Module"
       nvidia-smi

## If it breaks

In GRUB choose "GNU system, old configurations" and boot the previous one.
Then run `sudo guix system roll-back` to make it the default.

## Another machine

It needs Guix System already installed. Clone, copy `config.scm` to
`config-<name>.scm`, edit that, and follow steps 3 to 7 using that file.

To get the exact same package versions on both machines:

    guix describe -f channels > channels-lock.scm   # on the good machine; commit it
    guix pull -C channels-lock.scm                  # on the other one

## Updating

    guix pull && hash guix
    sudo guix system reconfigure -L modules config.scm

## Notes

- Authorizing a key lets that server supply binaries to your system. Remove
  the URL and key of any server you don't want (`base.scm`, `keys/`,
  `bootstrap.sh`).
- guix.moe now uses the nonguix signing key (checked 2026-12-12):
  https://ultrarare.space/en/posts/guix-build-farm/
- guix.bordeaux.inria.fr and substitutes.guix.gofranz.com mainly serve the
  guix-science and pantherx channels.
- To change servers, edit `substitute-urls.txt` and `modules/my/base.scm`.
  If lookups are slow, remove mirrors first.
- Guix itself also packages `mangowm`. If the upstream channel breaks,
  remove it, delete `(mangowm)` from `base.scm`, and replace `mangowm-git`
  with `(specification->package "mangowm")`.
