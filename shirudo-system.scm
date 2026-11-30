;;; shirudo-system.scm --- Guix System で shirudo を使うための土台（operator 側）
;;;
;;; 状態: 検証済み（2026-11-30、laptop の Guix c9d72ff で確認）。
;;;   定義元は laptop の Guix ソース実物で特定済み:
;;;     pam-limits-service-type … (gnu services base)
;;;     pam-limits-entry        … (gnu system pam)。record-type* ではなく
;;;                               (pam-limits-entry domain type item value)
;;;                               という位置引数のコンストラクタ関数。
;;;     e2fsprogs … (gnu packages linux)、llvm … (gnu packages llvm)
;;;                 （この Guix では llvm = llvm-22。ここで使うのは
;;;                  llvm-strip の実行時ツールとしての llvm）
;;;   最小 OS 設定（shirudo-test-os.scm）で `guix system build -n` が
;;;   RC=0 で通過し、`guix system extension-graph` でも
;;;   shirudo-operator から profile と limits（pam-limits）の両方へ
;;;   拡張が伸びていることを確認済み。実機への reconfigure は未実施。
;;;
;;; 設計の線引き（なぜ service-type が daemon でないか）:
;;;   * operator 側の shirudo はワンショットの CLI で常駐 daemon ではない。
;;;     target 側にも常駐 daemon は無く、心臓部は「ブート時に読み込まれる
;;;     eBPF 制御プレーン＋署名付きローダ」である（上流ドキュメント）。
;;;   * target の要件は bpf-next 系カーネル（署名付きローダ ABI＋未取り込み
;;;     パッチ）、TPM 2.0、systemd 256 以上、UKI＋systemd-stub、dracut 製
;;;     initrd、dm-verity ルートであり、shepherd／GRUB／Guile initrd の
;;;     Guix System とはブートチェーンごと噛み合わない。
;;;     → target の Guix 化はこのファイルの範囲外（別プロジェクト）。
;;;   * このファイルがやるのは operator ホスト（例: laptop）を
;;;     Guix System の宣言だけで再現可能にすることだけ:
;;;       - shirudo 本体＋実行時ツールを profile に入れる
;;;       - memlock を unlimited にする（pam-limits）
;;;         ※ shirudo は起動直後に mlock で 8192 KiB の既定上限に当たり
;;;           落ちることを 2026-11-25 に laptop で実測済み。
;;;           毎回の `sudo prlimit` を恒常化するのがこの設定の主目的。
;;;   * docker／kvm グループや docker-service-type は、テストハーネス
;;;     （stack／テストVM）向けの前提として OS 側に既に入っている想定で、
;;;     ここには含めない（利用側の config.scm で足すこと）。

(define-module (shirudo-system)
  ;; 定義元は 2026-11-30 に laptop の Guix ソースで確認済み（冒頭参照）。
  #:use-module (gnu packages base)        ; binutils, coreutils
  #:use-module (gnu packages bash)        ; bash
  #:use-module (gnu packages cryptsetup)  ; cryptsetup（veritysetup を含む）
  #:use-module (gnu packages linux)       ; e2fsprogs
  #:use-module (gnu packages llvm)        ; llvm（llvm-strip）
  #:use-module (gnu services)
  #:use-module (gnu services base)        ; pam-limits-service-type
  #:use-module (gnu system pam)           ; pam-limits-entry
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (shirudo)                  ; shirudo 本体（myguixpack）
  #:export (%shirudo-operator-packages
            shirudo-operator-configuration
            shirudo-operator-configuration?
            shirudo-operator-service-type))

;;; 実行時ツール依存は shirudo.scm の冒頭コメントからの転記:
;;;   veritysetup（cryptsetup）、mkfs.ext4（e2fsprogs）、llvm-strip、
;;;   readelf（binutils）、bash、coreutils。
(define %shirudo-operator-packages
  (list shirudo
        cryptsetup
        e2fsprogs
        llvm
        binutils
        bash
        coreutils))

(define-record-type* <shirudo-operator-configuration>
  shirudo-operator-configuration make-shirudo-operator-configuration
  shirudo-operator-configuration?
  ;; 追加で profile に入れたいパッケージ（既定は無し）。
  (extra-packages shirudo-operator-configuration-extra-packages
                  (default '()))
  ;; memlock の pam-limits を入れるか（既定は入れる）。
  (memlock-unlimited? shirudo-operator-configuration-memlock-unlimited?
                      (default #t)))

(define (shirudo-operator-profile-packages config)
  (append %shirudo-operator-packages
          (shirudo-operator-configuration-extra-packages config)))

(define (shirudo-operator-pam-limits config)
  (if (shirudo-operator-configuration-memlock-unlimited? config)
      (list (pam-limits-entry "*" 'both 'memlock 'unlimited))
      '()))

;;; daemon は立てない。やるのは profile へのパッケージ追加と
;;; pam-limits への memlock 無制限の追加だけ。
(define shirudo-operator-service-type
  (service-type
   (name 'shirudo-operator)
   (extensions
    (list (service-extension profile-service-type
                             shirudo-operator-profile-packages)
          (service-extension pam-limits-service-type
                             shirudo-operator-pam-limits)))
   (default-value (shirudo-operator-configuration))
   (description
    "Shirudo の operator ホスト向け土台。shirudo 本体と実行時ツールを
profile に入れ、memlock の上限を unlimited にする。常駐プロセスは
起動しない（operator はワンショット CLI のため）。target 側の
ブートチェーン（専用カーネル／TPM／UKI／verity）は対象外。")))

;;; 使い方（利用側の operating-system の services に足す）:
;;;
;;;   (use-modules (shirudo-system))
;;;   ...
;;;   (services (cons (service shirudo-operator-service-type)
;;;                   %desktop-services))  ; 等、既存のサービス列へ
;;;
;;; テストVM前提（kvm／docker）が要る場合は、利用側で別途:
;;;   - ユーザーの supplementary-groups に "kvm" "docker"
;;;   - (service docker-service-type) 等
;;; を足すこと（このモジュールの責務には含めていない）。
