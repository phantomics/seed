;;;; package.lisp

(defpackage #:seed.app.decimal
  (:use #:cl)
  (:documentation "Exact decimals for Seed's applications: decimal text read into exact
                   rationals and written back.")
  (:export #:+most-decimal-places+
           #:parse-decimal
           #:exact-number
           #:decimal-places
           #:decimal-text
           #:units-text
           #:to-units
           #:from-units
           #:decimal-number))
