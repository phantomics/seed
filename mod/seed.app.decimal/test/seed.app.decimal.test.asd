;;;; seed.app.decimal.test.asd
;;;;
;;;; Test suite for seed.app.decimal, using FiveAM and cl-hamcrest.  It
;;;; travels with the library, in its own test directory (SEED-D131).

(asdf:defsystem #:seed.app.decimal.test
  :description "Test suite for seed.app.decimal: exact decimals read and written."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.app.decimal" "fiveam" "hamcrest/fiveam")
  :components ((:file "package")
               (:file "helpers")
               (:file "test-system")
               (:file "test-decimal"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.app.decimal.test :run-all-tests)))
