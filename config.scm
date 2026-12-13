;; Guix System: linux-lts, NVIDIA (open modules), MangoWM, btrfs.
;; Disks are found by label; install.sh sets the labels.
(use-modules (gnu)
             (gnu system nss)
             (gnu packages shells)
             (guix gexp)
             (guix channels)
             (nongnu packages linux)
             (nongnu packages nvidia)
             (nongnu system linux-initrd)
             (nonguix transformations)
             (mangowm))
(use-service-modules desktop ssh xorg)

;; Written to /etc/guix/channels.scm. Keep in step with channels.scm.
(define %my-channels
  (cons* (channel
          (name 'nonguix)
          (url "https://gitlab.com/nonguix/nonguix")
          (introduction
           (make-channel-introduction
            "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
            (openpgp-fingerprint
             "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5"))))
         (channel
          (name 'mangowm)
          (url "https://github.com/mangowm/mango.git")
          (branch "main"))
         %default-channels))

(define (btrfs mount subvol)
  (file-system
    (mount-point mount)
    (device (file-system-label "guix"))
    (type "btrfs")
    (options (string-append "subvol=" subvol ",compress=zstd"))))

((nonguix-transformation-nvidia
  #:driver nvda-580
  #:open-source-kernel-module? #t    ; GTX 16 / RTX 20 or newer
  #:kernel-mode-setting? #t)
 (operating-system
   (host-name "guix")
   (timezone "Europe/London")
   (locale "en_US.utf8")
   (keyboard-layout (keyboard-layout "us"))

   (kernel linux-lts)
   (initrd microcode-initrd)
   (firmware (list linux-firmware))

   (bootloader (bootloader-configuration
                 (bootloader grub-efi-bootloader)
                 (targets (list "/boot/efi"))
                 (keyboard-layout (keyboard-layout "us"))))

   (file-systems (cons* (btrfs "/" "@guix")
                        (btrfs "/home" "@guix-home")
                        (file-system
                          (mount-point "/boot/efi")
                          (device (file-system-label "EFI"))
                          (type "vfat"))
                        %base-file-systems))
   (swap-devices (list (swap-space
                         (target (file-system-label "swap")))))

   (users (cons (user-account
                  (name "haadi")
                  (uid 1000)
                  (group "users")
                  (shell (file-append zsh "/bin/zsh"))
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                %base-user-accounts))

   (packages (cons* mangowm-git
                    (append
                     (map specification->package
                          '("wezterm" "foot" "zsh" "git" "vim" "neovim"
                            "curl" "wget" "unzip" "htop" "fzf" "fastfetch"
                            "ncurses" "btrfs-progs"
                            "rofi" "wmenu" "waybar" "swaybg" "mako"
                            "wl-clipboard" "grim" "slurp"
                            "xorg-server-xwayland" "xdg-utils"
                            "xdg-desktop-portal" "xdg-desktop-portal-wlr"
                            "font-dejavu"))
                     %base-packages)))

   (services
    (cons* (service openssh-service-type)
           (modify-services %desktop-services
             (delete gdm-service-type)
             (guix-service-type
              config => (guix-configuration
                         (inherit config)
                         (channels %my-channels)
                         (substitute-urls
                          (append %default-substitute-urls
                                  (list "https://substitutes.nonguix.org"
                                        "https://cache-cdn.guix.moe")))
                         (authorized-keys
                          (cons (local-file "keys/nonguix.pub")
                                %default-authorized-guix-keys)))))))

   (name-service-switch %mdns-host-lookup-nss)))
