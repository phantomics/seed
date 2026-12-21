;;;; seed.app.decimal.asd
;;;;
;;;; Exact decimals for Seed's applications: decimal text read into exact
;;;; rationals and written back, with the fewest places or a number of its
;;;; own, and a float recovered as the decimal it was written as.  A utility
;;;; library of the layer of applications (SEED-D131), beneath the form
;;;; system, which presents and reads decimals with it (SEED-0028, step B6),
;;;; and beneath the financial charts, which keep prices exactly with it
;;;; (SEED-D146).

(asdf:defsystem #:seed.app.decimal
  :description "Exact decimals for Seed's applications: decimal text read into rationals and written back."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  ;; The tests, which (asdf:test-system :seed.app.decimal) runs.
  :in-order-to ((test-op (test-op "seed.app.decimal.test")))
  :components ((:file "package")
               (:file "decimal")))
