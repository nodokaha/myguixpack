(define-module (shirudo-system)

  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages cryptsetup)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages llvm)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu system pam)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (shirudo)
  #:export (%shirudo-operator-packages
            shirudo-operator-configuration
            shirudo-operator-configuration?
            shirudo-operator-service-type))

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

  (extra-packages shirudo-operator-configuration-extra-packages
                  (default '()))

  (memlock-unlimited? shirudo-operator-configuration-memlock-unlimited?
                      (default #t)))

(define (shirudo-operator-profile-packages config)
  (append %shirudo-operator-packages
          (shirudo-operator-configuration-extra-packages config)))

(define (shirudo-operator-pam-limits config)
  (if (shirudo-operator-configuration-memlock-unlimited? config)
      (list (pam-limits-entry "*" 'both 'memlock 'unlimited))
      '()))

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

