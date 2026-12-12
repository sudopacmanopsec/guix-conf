;; Channels used by `guix pull`.
;; Copy to ~/.config/guix/channels.scm (scripts/bootstrap.sh does this).
;; %default-channels is the official Guix channel.
(cons* (channel
        (name 'nonguix)
        (url "https://gitlab.com/nonguix/nonguix")
        (introduction
         (make-channel-introduction
          "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
          (openpgp-fingerprint
           "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5"))))

       ;; Upstream MangoWM channel. It has no channel introduction,
       ;; so `guix pull` cannot authenticate it.
       (channel
        (name 'mangowm)
        (url "https://github.com/mangowm/mango.git")
        (branch "main"))

       ;; Optional: uncomment for scientific packages.
       ;; (channel
       ;;  (name 'guix-science)
       ;;  (url "https://codeberg.org/guix-science/guix-science.git")
       ;;  (introduction
       ;;   (make-channel-introduction
       ;;    "b1fe5aaff3ab48e798a4cce02f0212bc91f423dc"
       ;;    (openpgp-fingerprint
       ;;     "CA4F 8CF4 37D7 478F DA05  5FD4 4213 7701 1A37 8446"))))

       ;; Optional: PantherX packages.
       ;; (channel
       ;;  (name 'pantherx)
       ;;  (url "https://codeberg.org/gofranz/panther.git")
       ;;  (introduction
       ;;   (make-channel-introduction
       ;;    "54b4056ac571611892c743b65f4c47dc298c49da"
       ;;    (openpgp-fingerprint
       ;;     "A36A D41E ECC7 A871 1003  5D24 524F EB1A 9D33 C9CB"))))

       %default-channels)
