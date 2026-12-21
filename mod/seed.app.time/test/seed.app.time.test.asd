;;;; seed.app.time.test.asd
;;;;
;;;; Test suite for seed.app.time, using FiveAM and cl-hamcrest.  It travels
;;;; with the library, in its own test directory (SEED-D131).

(asdf:defsystem #:seed.app.time.test
  :description "Test suite for seed.app.time: ISO 8601 times read and written."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.app.time" "fiveam" "hamcrest/fiveam")
  :components ((:file "package")
               (:file "helpers")
               (:file "test-system")
               (:file "test-time"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.app.time.test :run-all-tests)))
