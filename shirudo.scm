(define-module (shirudo)
  #:use-module (shirudo-deps)
  #:use-module (gnu packages base)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages curl)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages llvm)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages tls)
  #:use-module (guix build-system gnu)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:))

(define %shirudo-commit "1e81ff59107abbd811f05ab16bef5382c45b82d0")

(define %shirudo-ci-kernel-zip
  (origin
    (method url-fetch)
    (uri (string-append
          "https://github.com/shirudo-dev/shirudo/releases/download/"
          "test-kernel-45212180772/kernel-packages-x86-64-ci.zip"))
    (sha256
     (base32 "16sa2fiby6nqg85w3nzikjmci5shlzrxh68w7n6yl30ygg761rpk"))))

(define-public shirudo
  (package
    (name "shirudo")
    (version (git-version "0.0.0-dev" "0" %shirudo-commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/shirudo-dev/shirudo")
             (commit %shirudo-commit)))
       (file-name (git-file-name name version))

       (sha256
        (base32 "0zgb61zjbvp3gkh56cnp7bf802h55hb7vnzvv451gls8wk0lqmf1"))))
    (build-system gnu-build-system)
    (arguments
     (list #:tests? #f
           #:make-flags
           #~(list (string-append "prefix=" #$output)

                   "CC=gcc"

                   "LDFLAGS=-Wl,--copy-dt-needed-entries"

                   (string-append "SHIRUDO_CLANG_PATH="
                                  #$(this-package-native-input "clang")
                                  "/bin/clang")

                   "WERROR=0"

                   "QUOTE_CHECK_OPENSSL="

                   "BPF_VMLINUX_BTF=vmlinux.btf"
                   )
           #:phases
           #~(modify-phases %standard-phases

               (delete 'configure)
               (add-before 'build 'supply-vmlinux-btf
                 (lambda* (#:key native-inputs inputs #:allow-other-keys)

                   (invoke "sh" "-c"
                           (string-append
                            "unzip -p "
                            (assoc-ref (or native-inputs inputs)
                                       "kernel-packages-x86-64-ci.zip")
                            " '*/vmlinux-7.4-shirudo-ci-20261123.btf'"
                            " > vmlinux.btf"))))
               (replace 'install
                 (lambda* (#:key make-flags #:allow-other-keys)

                   (apply invoke "make" "install-operator" make-flags))))))
    (native-inputs
     (list clang-23
           llvm-23
           pkg-config
           unzip

           %shirudo-ci-kernel-zip))
    (inputs
     (list curl
           elfutils

           luajit
           openssl
           (list openssl "static")
           tpm2-tss-4
           zlib))
    (home-page "https://github.com/shirudo-dev/shirudo")
    (synopsis "BPF-based security platform for Linux")
    (description
     "Shirudo is a BPF-based security platform for Linux.  Once boot-time
initialization completes, it restricts the @code{bpf()} system call to
signed loaders, applies signed live patches (@dfn{upatches}) to a running
system, and produces TPM-signed evidence of the system's state.")
    (license license:bsd-2)))

(define-public shirudo-target
  (package/inherit shirudo
    (name "shirudo-target")
    (arguments
     (substitute-keyword-arguments (package-arguments shirudo)
       ((#:make-flags flags #~'())
        #~(append #$flags

                  (list "TARGET_DEPS_PREBUILT=1"

                        (string-append "systemdunitdir=" #$output
                                       "/lib/systemd/system")
                        (string-append "udevrulesdir=" #$output
                                       "/lib/udev/rules.d")
                        (string-append "dracutmodulesdir=" #$output
                                       "/lib/dracut/modules.d"))))
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-before 'build 'stage-target-deps
              (lambda* (#:key inputs #:allow-other-keys)
                (let ((libdir "target-deps/lib"))
                  (mkdir-p libdir)

                  (for-each
                   (lambda (archive)
                     (copy-file (search-input-file inputs archive)
                                (string-append libdir "/"
                                               (basename archive))))
                   '("lib/libssl.a" "lib/libcrypto.a" "lib/libcurl.a"
                     "lib/libtss2-esys.a" "lib/libtss2-tctildr.a"
                     "lib/libtss2-tcti-device.a" "lib/libtss2-sys.a"
                     "lib/libtss2-mu.a" "lib/libelf.a" "lib/libz.a"
                     "lib/libzstd.a" "lib/libluajit-5.1.a"))
                  (setenv "SHIRUDO_TARGET_STATIC_LIBDIR"
                          (string-append (getcwd) "/" libdir))

                  (let* ((bindir "target-deps/bin")
                         (ldbin "target-deps/ldbin")
                         (specs "target-deps/norpath.specs")
                         (real-gcc (which "gcc"))

                         (real-ld (string-append
                                   (assoc-ref inputs "binutils")
                                   "/bin/ld"))
                         (wrapper (string-append bindir "/gcc")))
                    (mkdir-p bindir)
                    (mkdir-p ldbin)
                    (symlink real-ld (string-append ldbin "/ld"))

                    (let ((tmp "target-deps/dumpspecs.tmp"))
                      (with-output-to-file tmp
                        (lambda ()
                          (system* real-gcc "-dumpspecs")))
                      (call-with-output-file specs
                        (lambda (port)
                          (display
                           (string-join
                            (filter
                             (lambda (token) token)
                             (map
                              (lambda (token)

                                (let ((index (string-contains
                                              token "-rpath=")))
                                  (if index
                                      (let ((head (string-take
                                                   token index)))
                                        (and (not (string-null? head))
                                             head))
                                      token)))
                              (string-split
                               (call-with-input-file tmp
                                 (@ (ice-9 textual-ports)
                                    get-string-all))
                               #\space)))
                            " ")
                           port)))
                      (delete-file tmp))
                    (call-with-output-file wrapper
                      (lambda (port)
                        (display
                         (string-append
                          "#!" (which "bash") "
case \" $* \" in
  *\" -static-pie \"*)
    exec " real-gcc " --specs=" (getcwd) "/" specs
                          " -B" (getcwd) "/" ldbin "/ \"$@\" ;;
  *)
    exec " real-gcc " \"$@\" ;;
esac
")
                         port)))
                    (chmod wrapper #o755)
                    (setenv "PATH"
                            (string-append (getcwd) "/" bindir ":"
                                           (getenv "PATH"))))

                  (let ((staged-pc (string-append libdir "/pkgconfig")))
                    (mkdir-p staged-pc)
                    (for-each
                     (lambda (pc)
                       (let* ((src (search-input-file inputs pc))
                              (pkg-root (dirname
                                         (dirname
                                          (dirname src))))
                              (content (call-with-input-file src
                                         (@ (ice-9 textual-ports)
                                            get-string-all))))
                         (call-with-output-file
                             (string-append staged-pc "/"
                                            (basename pc))
                           (lambda (port)
                             (display ((@ (ice-9 string-fun)
                                          string-replace-substring)
                                       content pkg-root
                                       (string-append (getcwd) "/"
                                                      "target-deps"))
                                      port)))))
                     '("lib/pkgconfig/libcurl.pc"
                       "lib/pkgconfig/libssl.pc"
                       "lib/pkgconfig/libcrypto.pc"
                       "lib/pkgconfig/openssl.pc")))

                  (setenv "SHIRUDO_TARGET_PKG_CONFIG_PATH"
                          (string-join
                           (cons (string-append (getcwd) "/"
                                                libdir "/pkgconfig")
                                 (map (lambda (pc)
                                        (dirname (search-input-file
                                                  inputs pc)))
                                      '("lib/pkgconfig/tss2-esys.pc"
                                        "lib/pkgconfig/luajit.pc"
                                        "lib/pkgconfig/libelf.pc"
                                        "lib/pkgconfig/zlib.pc")))
                           ":")))))
            (replace 'install
              (lambda* (#:key make-flags #:allow-other-keys)

                (apply invoke "make" "install-target" make-flags)))))))
    (inputs

     (append (modify-inputs (package-inputs shirudo)
               (replace "curl" curl-static-openssl)

               (replace "elfutils" elfutils-static-pic)

               (replace "luajit" luajit-static-pic))

             (list (list "zlib" zlib-static-pic "static")
                   (list "zstd" zstd "static"))))
    (synopsis "BPF-based security platform for Linux (target profile)")
    (description
     "Shirudo is a BPF-based security platform for Linux.  This package
provides the target profile: a statically linked @code{shirudo} binary
(static PIE) and @code{shirudo-gen-initrd}, meant to run inside the
initrd of a protected machine.")))
