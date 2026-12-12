;; Per-machine settings.
(use-modules (gnu)
             (my base))

(my-os
 #:host-name "guix"
 #:user-name "haadi"                       ; must be your username on that machine
 #:timezone "Europe/London"
 #:locale "en_US.utf8"
 #:layout "us"
 #:nvidia? #t                              ; #f if no NVIDIA card

 #:bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout (keyboard-layout "us")))

 #:file-systems (list (file-system
                       (mount-point "/")
                       (device "/dev/sdb3")
                       (type "ext4"))
                      (file-system
                       (mount-point "/boot/efi")
                       (device "/dev/sdb1")
                       (type "vfat")))

 #:swap-devices (list (swap-space
                       (target "/dev/sdb2"))))
