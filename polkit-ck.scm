(define-module (polkit-ck)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module (guix utils)
  #:use-module (guix build-system gnu)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages autotools)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages gettext)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages polkit)
  #:use-module (gnu packages xorg))

(define-public consolekit2
  (package
    (name "consolekit2")
    (version "1.2.7")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/ConsoleKit2/ConsoleKit2")
              (commit version)))
       (file-name (git-file-name name version))
       (sha256

        (base32 "1fgnwhqvzjy4yg8xg76fiabamb7jnhvznjj9dxpqlzl1lhpsd6vd"))))
    (build-system gnu-build-system)
    (arguments
     (list #:tests? #f
           #:configure-flags
           #~(list

                   "--localstatedir=/var"
                   "--enable-pam-module"
                   (string-append "--with-pam-module-dir="
                                  #$output "/lib/security")
                   "--disable-gtk-doc"
                   "--enable-introspection=no")
           #:phases
           #~(modify-phases %standard-phases

               (add-after 'unpack 'autoreconf
                 (lambda _

                   (substitute* "data/Makefile.am"
                     (("\\$\\(DESTDIR\\)\\$\\(localstatedir\\)/log/ConsoleKit")
                      "$(DESTDIR)$(prefix)/var/log/ConsoleKit"))

                   (invoke "gtkdocize")
                   (invoke "autoreconf" "-vfi"))))))
    (native-inputs

     (list autoconf
           automake
           libtool
           intltool
           gettext-minimal
           gtk-doc
           gobject-introspection
           pkg-config

           (list glib "bin")))
    (inputs
     (list glib
           dbus
           libx11
           zlib
           eudev
           linux-pam

           polkit))
    (home-page "https://consolekit2.github.io/ConsoleKit2")
    (synopsis "ユーザー、ログインセッション、シートを追跡するフレームワーク")
    (description
     "ConsoleKit2 は、ユーザーとログインセッション、シート (seat) を定義し
追跡するためのフレームワーク。デバイスの仲介は行わず、セッションの台帳
だけを担う。そのため seatd と役割が重ならず、seatd 運用のまま polkit の
セッション照合 (session_tracking=ConsoleKit) の台帳係として使える。")
    (license license:gpl2+)))

(define-public polkit/ck
  (package/inherit polkit
    (name "polkit-ck")
    (arguments
     (substitute-keyword-arguments (package-arguments polkit)
       ((#:configure-flags flags #~'())

        #~(map (lambda (flag)
                 (if (or (equal? flag "-Dsession_tracking=libelogind")
                         (equal? flag "-Dsession_tracking=elogind"))
                     "-Dsession_tracking=ConsoleKit"
                     flag))
               #$flags))))
    (inputs
     (modify-inputs (package-inputs polkit)

       (delete "elogind")))))

(define-public polkit-gnome/ck
  (package/inherit polkit-gnome
    (name "polkit-gnome-ck")
    (inputs
     (modify-inputs (package-inputs polkit-gnome)

       (replace "polkit" polkit/ck)))))
