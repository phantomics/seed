;;;; package.lisp

(defpackage #:seed.contact.http
  (:use #:cl)
  (:shadowing-import-from #:http-body.util #:slurp-stream #:detect-charset)
  (:export #:http-contact-service-start
           ;; The public route (SEED-D77)
           #:public-prefix-of #:static-path-p #:public-response))
