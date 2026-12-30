(define-module (shirudo-deps)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages curl)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages hardware)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages tls)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public tpm2-tss-4
  (package/inherit tpm2-tss
    (version "4.2.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://github.com/tpm2-software/tpm2-tss"
                           "/releases/download/" version "/tpm2-tss-"
                           version ".tar.gz"))
       (sha256
        (base32 "0grw27qmkf0kpd8fxbylqaa7afrkhj6jdbhwfzzsib01xs4zqkmx"))))
    (inputs

     (append (package-inputs tpm2-tss)
             (list (list "util-linux" util-linux "lib"))))))

(define-public zlib-static-pic
  (package/inherit zlib
    (name "zlib-static-pic")
    (arguments
     (substitute-keyword-arguments (package-arguments zlib)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-before 'configure 'pic-cflags
              (lambda _
                (setenv "CFLAGS" "-O2 -fPIC")))))))
    (synopsis "zlib with a position-independent static archive")
    (description
     "zlib variant whose static archive is built with -fPIC, so it can
be linked into static PIE binaries (needed by shirudo's target
profile).")))

(define-public elfutils-static-pic
  (package/inherit elfutils
    (name "elfutils-static-pic")
    (arguments
     (substitute-keyword-arguments (package-arguments elfutils)
       ((#:tests? _ #f)

        #f)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-before 'configure 'pic-cflags
              (lambda _
                (setenv "CFLAGS" "-O2 -fPIC")))
            (add-after 'install 'merge-eu-search-into-libelf
              (lambda* (#:key outputs #:allow-other-keys)

                (let ((libelf (string-append
                               (assoc-ref outputs "out")
                               "/lib/libelf.a")))
                  (invoke "gcc" "-O2" "-fPIC" "-DHAVE_CONFIG_H"
                          "-D_GNU_SOURCE"
                          "-I." "-Ilib"
                          "-c" "lib/eu-search.c" "-o" "eu-search.o")
                  (invoke "ar" "r" libelf "eu-search.o")
                  (invoke "ranlib" libelf))))))))
    (synopsis "elfutils with a position-independent static libelf")
    (description
     "elfutils variant whose static libelf archive is built with
-fPIC, so it can be linked into static PIE binaries (needed by
shirudo's target profile).")))

(define-public luajit-static-pic
  (package/inherit luajit
    (name "luajit-static-pic")
    (arguments
     (substitute-keyword-arguments (package-arguments luajit)
       ((#:make-flags flags #~'())
        #~(append #$flags (list "XCFLAGS=-fPIC")))))
    (synopsis "LuaJIT with a position-independent static archive")
    (description
     "LuaJIT variant whose static archive is built with -fPIC
(XCFLAGS), so it can be linked into static PIE binaries (needed by
shirudo's target profile).")))

(define-public curl-static-openssl
  (package/inherit curl
    (name "curl-static-openssl")
    (arguments
     (substitute-keyword-arguments (package-arguments curl)
       ((#:tests? _ #f)

        #f)
       ((#:phases phases)

        #~(modify-phases #$phases
            (delete 'move-man3-pages)))
       ((#:configure-flags _ '())

        #~(list "--with-openssl"
              "--without-gnutls"
              "--enable-static"
              "--disable-shared"

              "--without-libpsl" "--without-brotli" "--without-zstd"
              "--without-nghttp2" "--without-nghttp3" "--without-ngtcp2"
              "--without-libidn2" "--without-librtmp" "--without-libssh2"
              "--without-libssh" "--without-libgsasl" "--without-winidn"
              "--disable-ldap" "--disable-ldaps" "--disable-rtsp"
              "--disable-dict" "--disable-telnet" "--disable-tftp"
              "--disable-pop3" "--disable-imap" "--disable-smtp"
              "--disable-gopher" "--disable-mqtt" "--disable-smb"
              "--disable-ftp" "--disable-file" "--disable-manual"
              "--disable-docs"))))
    (inputs

     (list openssl zlib))))
