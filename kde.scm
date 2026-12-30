(define-module (kde)
  #:use-module (gnu packages)
  #:use-module (gnu packages kde-frameworks)
  #:use-module (gnu packages kde-graphics)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (srfi srfi-1))

(define (input-by-label pkg label)
  (let ((hit (find (lambda (inp)
                     (and (pair? inp) (equal? (car inp) label)))
                   (append (package-inputs pkg)
                           (package-propagated-inputs pkg)
                           (package-native-inputs pkg)))))
    (and hit (cadr hit))))

(define (swap-input pkg label new)
  (define (try inputs)
    (if (assoc label inputs)
        (modify-inputs inputs (replace label new))
        inputs))
  (package
    (inherit pkg)
    (inputs (try (package-inputs pkg)))
    (propagated-inputs (try (package-propagated-inputs pkg)))
    (native-inputs (try (package-native-inputs pkg)))))

(define (kio->no-tests pkg)
  (package
    (inherit pkg)
    (arguments
     (substitute-keyword-arguments (package-arguments pkg)
       ((#:tests? _ #t) #f)))))

(define stock-kinit-bootstrap
  (input-by-label kdbusaddons-5 "kinit"))

(define-public kio-5/fixed
  (package
    (inherit kio-5)
    (arguments
     (substitute-keyword-arguments (package-arguments kio-5)
       ((#:tests? _ #t) #f)))
    (inputs
     (modify-inputs (package-inputs kio-5)
       (replace "kdbusaddons" kdbusaddons-5/fixed)))))

(define-public kinit-bootstrap/fixed
  ((package-input-rewriting/spec
    `(("kio@5.116.0" . ,kio->no-tests))
    #:replace-hidden? #t)
   stock-kinit-bootstrap))

(define-public kdbusaddons-5/fixed
  (swap-input kdbusaddons-5 "kinit" kinit-bootstrap/fixed))

(define-public krita/fixed
  ((package-input-rewriting
    `((,kio-5 . ,kio-5/fixed)
      (,kdbusaddons-5 . ,kdbusaddons-5/fixed)
      (,stock-kinit-bootstrap . ,kinit-bootstrap/fixed))
    #:recursive? #t)
   krita))

(define-public kio-5-no-tests
  (let ((orig kio-5))
    (package
      (inherit orig)
      (name "kio-no-tests")
      (arguments
       (substitute-keyword-arguments (package-arguments orig)
         ((#:tests? _ #t) #f))))))
