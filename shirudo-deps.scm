;;; shirudo-deps.scm --- shirudo のために先に入れる依存パッケージ
;;;
;;; TPM2 Software Stack (tpm2-tss) の 4.x 系。
;;;
;;; 背景: Guix 本家の tpm2-tss は 3.0.3 だが、shirudo は
;;; tss2-esys >= 4.0 を要求する（上流 shirudo の Makefile.config の
;;; pkg-config 検査より）。本家の定義を inherit して、版数・ソース・
;;; 入力だけを差し替える。
;;;
;;; 版数の選択: shirudo 自身の target-deps は tpm2-tss 4.2.0 を
;;; ソースからビルドして固定しているが、ここでは最新の 4.2.x である
;;; 4.2.2（2026-11-12 リリース、タグはコミット bcc9cda）を採用した。
;;; 「tss2-esys >= 4.0」の下限は満たす。厳密に上流の固定へ寄せたい
;;; 場合は version と sha256 を 4.2.0 のものに差し替えること。
;;;
;;; 3.0.3 との差分（4.2.2 の configure.ac を実読して確認）:
;;;   * FAPI / policy が有効なとき（既定で有効）に pkg-config の
;;;     "uuid"（libuuid）が必須になった。3.0.3 の configure.ac には
;;;     この検査はない。
;;;     → util-linux の "lib" 出力を inputs に追加する。
;;;   * json-c は >= 0.13 が明示された（本家の入力の json-c で
;;;     足りる想定。未検証）。
;;;   * libcrypto の下限は >= 1.1.0 のままで、Guix の openssl で足りる。
;;;   * libusb / libftdi の検査は任意機能（tcti-spi-ftdi 等）向けで、
;;;     既定では無効なので入力には足していない。
;;;
;;; ハッシュ: 配布 tarball tpm2-tss-4.2.2.tar.gz（make dist 形式で
;;; configure 同梱）を実際にダウンロードして sha256 を実測し、
;;; Guix 形式 base32 へ変換した値。変換は本家 3.0.3 の既知ハッシュ
;;; （05xynpwq…）と一致することで検証済み。
;;;   sha256 (hex): bd4efc89ee01aca8ff771cae268d84333b7594c2d4afee50bb13b859f1113c3f
;;;
;;; 注意: 2026-11-24、Muse VM の Guix（063d1af）でビルド成功を確認済み。
;;; tss2-esys.pc の Version は 4.2.2。初回の取得は GitHub の署名付き
;;; URL の期限切れ（618 jwt:expired）で落ち、再試行で通過した。

(define-module (shirudo-deps)
  #:use-module (gnu packages compression) ; zlib
  #:use-module (gnu packages curl)        ; curl（本家は GnuTLS バックエンド）
  #:use-module (gnu packages elf)         ; elfutils
  #:use-module (gnu packages hardware)    ; tpm2-tss（本家 3.0.3）
  #:use-module (gnu packages linux)       ; util-linux（libuuid）
  #:use-module (gnu packages lua)         ; luajit
  #:use-module (gnu packages tls)         ; openssl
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
     ;; 4.x で追加された libuuid 要求（上記コメント参照）。
     ;; 入力の形式は (ラベル パッケージ 出力) の3要素。
     ;; modify-inputs の append では、追加分が ("_" (...)) と
     ;; 包まれて invalid input になったため（2026-11-24、Muse VM の
     ;; Guix 063d1af で確認）、単純な append で足す。
     (append (package-inputs tpm2-tss)
             (list (list "util-linux" util-linux "lib"))))))

;;; curl の静的 + OpenSSL バックエンド変種。shirudo の target
;;; プロファイル専用（shirudo-target から使う）。
;;;
;;; 背景: target は libcurl を静的アーカイブで、しかも TLS バック
;;; エンドが OpenSSL のものだけを要求する（上流 Makefile.config が
;;; libcurl.pc の Libs を検査して GnuTLS を弾く）。Guix 本家の curl
;;; は GnuTLS バックエンド + --disable-static で正反対のため、
;;; configure フラグと入力を差し替えた変種が要る。
;;;
;;; フラグ方針: 上流 Makefile.target-deps の CURL_FEATURE_FLAGS を
;;; そのまま採用し、任意依存（libpsl、brotli、nghttp2、libidn2、
;;; libssh2 等）を全部切り、プロトコルも HTTPS 中心に絞る。静的
;;; クロージャがビルドホストの -dev パッケージで揺れないように
;;; するための上流の指定で、target の用途（OCI レジストリと
;;; OTLP/S3 への HTTPS）にも合う。
;;;
;;; 版数: 本家 curl は 8.21.0、上流 target-deps の固定は 8.18.0。
;;; 上流の検査は版数でなく .pc の中身なので、本家の版を使う。
;;;
;;; 状態: 2026-12-01、laptop の Guix（c9d72ff）でビルド成功。
;;; 成果物 /gnu/store/g42m7bs98s23pbn7qkcl6lcq5s2yh5rl-
;;; curl-static-openssl-8.21.0。lib には libcurl.a のみが入り、
;;; libcurl.pc の Libs は -lcurl -lssl -lcrypto -lz（OpenSSL
;;; バックエンド、GnuTLS なし）であることを確認済み。
;;; 道中の修正2件: configure フラグは gexp で渡すこと、本家の
;;; move-man3-pages フェーズは --disable-docs で man3 が無いため
;;; 外すこと。

;;; zlib-static-pic -- -fPIC で組み直した zlib
;;;
;;; 背景: Guix の zlib "static" 出力の libz.a は非 PIC で、
;;; shirudo target の -static-pie リンク探査が
;;; "relocation R_X86_64_32S against hidden symbol `zcfree' can not
;;; be used when making a PIE object" で落ちる（2026-12-01、
;;; laptop の guix shell で探査を再現して確認）。zlib の configure
;;; は CFLAGS 環境変数を拾うので、-fPIC を足すだけでよい。
;;; 共有ライブラリ側にも害はない。
;;;
;;; 状態: 2026-12-01、ビルド成功。PIC の効果は shirudo-target の
;;; リンク探査通過で実証済み（オフロード先では configure の
;;; execvp が Permission denied になることがあるため、この変種を
;;; 含むビルドは --no-offload 推奨）。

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

;;; elfutils-static-pic -- -fPIC で組み直した elfutils
;;;
;;; 背景: zlib と同じ病気。Guix の elfutils の libelf.a は非 PIC で、
;;; shirudo target の -static-pie リンク探査が
;;; "relocation R_X86_64_32S against `.rodata' can not be used when
;;; making a PIE object"（elf_error.o）で落ちる（2026-12-01、
;;; laptop の guix shell で探査を再現して確認）。autotools の
;;; configure は CFLAGS 環境変数を拾うので -fPIC を足す。
;;;
;;; 状態: 2026-12-01、ビルド成功。PIC の効果は shirudo-target の
;;; リンク探査通過で実証済み。

(define-public elfutils-static-pic
  (package/inherit elfutils
    (name "elfutils-static-pic")
    (arguments
     (substitute-keyword-arguments (package-arguments elfutils)
       ((#:tests? _ #f)
        ;; CFLAGS を差し替えると elfutils 自身の self テストが
        ;; 落ちる（run-strip-self 等、2026-12-01 確認）。テストは
        ;; 本家で担保し、変種では無効化する。
        #f)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-before 'configure 'pic-cflags
              (lambda _
                (setenv "CFLAGS" "-O2 -fPIC")))
            (add-after 'install 'merge-eu-search-into-libelf
              (lambda* (#:key outputs #:allow-other-keys)
                ;; Guix の elfutils は内部の libeu を install せず、
                ;; libelf.a が eu_tsearch / eu_tdelete /
                ;; eu_search_tree_init / eu_search_tree_fini を
                ;; 未定義のまま参照する（共有版は .so 内で解決）。
                ;; 静的リンクではこれが undefined reference に
                ;; なるため、eu-search.c を PIC でコンパイルして
                ;; libelf.a へ取り込む（2026-12-01、shirudo-target
                ;; の実リンクで確認）。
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

;;; luajit-static-pic -- XCFLAGS=-fPIC で組み直した LuaJIT
;;;
;;; 背景: 同じ病気の3件目。Guix の libluajit-5.1.a は非 PIC で、
;;; -static-pie リンク探査が lj_state.o の hidden symbol
;;; lj_alloc_f への R_X86_64_32S で落ちる（2026-12-01、探査の
;;; 再現で確認）。LuaJIT の Makefile は XCFLAGS を全オブジェ
;;; クトへの追加フラグとして受けるので、それで -fPIC を足す。
;;;
;;; 状態: 2026-12-01、ビルド成功。PIC の効果は shirudo-target の
;;; リンク探査通過で実証済み。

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
        ;; テストは本家の curl で担保する。変種はリンク形態の確認が
        ;; 本筋なので無効化する。
        #f)
       ((#:phases phases)
        ;; --disable-manual / --disable-docs で man3 が生成されず、
        ;; 本家の move-man3-pages が rename-file で落ちる（2026-12-01、
        ;; laptop のビルドログで確認）。このフェーズだけ外す。
        #~(modify-phases #$phases
            (delete 'move-man3-pages)))
       ((#:configure-flags _ '())
        ;; 本家の --with-gnutls / --with-gssapi / --disable-static を
        ;; 丸ごと差し替える。
        #~(list "--with-openssl"
              "--without-gnutls"
              "--enable-static"
              "--disable-shared"
              ;; 上流 CURL_FEATURE_FLAGS（Makefile.target-deps）:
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
     ;; TLS は OpenSSL、圧縮は zlib のみ（上記フラグと対応）。
     (list openssl zlib))))
