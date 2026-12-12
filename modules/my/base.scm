;; Shared system definition. Machine-specific values come from config.scm.
(define-module (my base)
  #:use-module (gnu)
  #:use-module (gnu packages)
  #:use-module (gnu system nss)
  #:use-module (gnu services base)
  #:use-module (gnu services desktop)
  #:use-module (gnu services xorg)
  #:use-module (guix gexp)
  #:use-module (nongnu packages linux)
  #:use-module (nongnu packages nvidia)
  #:use-module (nongnu system linux-initrd)
  #:use-module (nonguix transformations)
  #:use-module (mangowm)
  #:export (my-os))

;; Extra servers. ci.guix.gnu.org and bordeaux.guix.gnu.org are already
;; in %default-substitute-urls, with their keys authorized.
(define %extra-substitute-urls
  (list ;; nonguix (also the key for guix.moe)
        "https://substitutes.nonguix.org"
        ;; guix.moe and its mirrors
        "https://cache-cdn.guix.moe"
        "https://cache-fi.guix.moe"
        "https://cache-us-lax.guix.moe"
        "https://cache-sg.guix.moe"
        ;; Guix science / HPC
        "https://guix.bordeaux.inria.fr"
        ;; PantherX
        "https://substitutes.guix.gofranz.com"
        ;; mirrors of bordeaux.guix.gnu.org (official key)
        "https://hydra-guix-129.guix.gnu.org"
        "https://bordeaux-us-east-mirror.cbaines.net"
        "https://bordeaux-guix.jing.rocks"
        ;; mirrors of ci.guix.gnu.org (official key)
        "https://berlin-guix.jing.rocks"
        "https://mirrors.sjtug.sjtu.edu.cn/guix"))

(define %extra-keys
  (list (local-file "../../keys/nonguix.pub")
        (local-file "../../keys/pantherx.pub")
        (local-file "../../keys/guix-science.pub")))

(define %my-packages
  (cons* mangowm-git
         (append
          (map specification->package
               '("git" "vim" "curl"
                 "foot" "rofi" "wmenu" "waybar" "swaybg" "mako"
                 "wl-clipboard" "grim" "slurp"
                 "xorg-server-xwayland"
                 "xdg-desktop-portal" "xdg-desktop-portal-wlr" "xdg-utils"
                 "font-dejavu"))
          %base-packages)))

(define %my-services
  ;; GDM is removed because it misbehaves with the NVIDIA driver.
  ;; Log in on a TTY and run: dbus-run-session mango
  (modify-services %desktop-services
    (delete gdm-service-type)
    (guix-service-type config =>
      (guix-configuration
       (inherit config)
       (substitute-urls
        (append %default-substitute-urls %extra-substitute-urls))
       (authorized-keys
        (append %extra-keys %default-authorized-guix-keys))))))

(define* (my-os #:key
                host-name user-name bootloader file-systems
                (mapped-devices '())
                (swap-devices '())
                (timezone "Europe/London")
                (locale "en_GB.utf8")
                (layout "gb")
                (nvidia? #t))
  (define os
    (operating-system
      (host-name host-name)
      (timezone timezone)
      (locale locale)
      (keyboard-layout (keyboard-layout layout))

      ;; linux-lts instead of linux-libre, with firmware and microcode.
      (kernel linux-lts)
      (initrd microcode-initrd)
      (firmware (list linux-firmware))

      (bootloader bootloader)
      (mapped-devices mapped-devices)
      (file-systems (append file-systems %base-file-systems))
      (swap-devices swap-devices)

      (users (cons (user-account
                    (name user-name)
                    (group "users")
                    (supplementary-groups '("wheel" "netdev" "audio" "video")))
                   %base-user-accounts))

      (packages %my-packages)
      (services %my-services)
      (name-service-switch %mdns-host-lookup-nss)))

  (if nvidia?
      ;; Proprietary userland + NVIDIA's open kernel modules.
      ;; Open modules need a Turing GPU (GTX 16 / RTX 20) or newer.
      ((nonguix-transformation-nvidia
        #:driver nvda-580
        #:open-source-kernel-module? #t
        #:kernel-mode-setting? #t)
       os)
      os))
