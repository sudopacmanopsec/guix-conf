;; Per-machine settings. EVERY value marked CHANGE must match this machine.
;; Copy them from your current /etc/config.scm.
(use-modules (gnu)
             (my base))

(my-os
 #:host-name "guix-box"                    ; CHANGE
 #:user-name "me"                          ; CHANGE (your existing username)
 #:timezone "Europe/London"
 #:locale "en_GB.utf8"
 #:layout "gb"
 #:nvidia? #t                              ; #f on machines without NVIDIA

 #:bootloader (bootloader-configuration    ; CHANGE if BIOS/legacy boot
               (bootloader grub-efi-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout (keyboard-layout "gb")))

 #:file-systems (list (file-system         ; CHANGE
                       (mount-point "/")
                       (device (file-system-label "CHANGE-ME-ROOT"))
                       (type "ext4"))
                      (file-system         ; CHANGE
                       (mount-point "/boot/efi")
                       (device (file-system-label "CHANGE-ME-EFI"))
                       (type "vfat")))

 ;; #:mapped-devices (list ...)            ; if you use LUKS
 ;; #:swap-devices (list ...)              ; if you use swap
 )
