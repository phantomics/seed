;;;; seed.app.fin-chart.test.asd
;;;;
;;;; Test suite for seed.app.fin-chart, using FiveAM and cl-hamcrest.  It
;;;; travels with the add-on, in the add-on's own test directory (SEED-D131).

(asdf:defsystem #:seed.app.fin-chart.test
  :description "Test suite for seed.app.fin-chart: figure definitions, geometry and evaluation."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.app.fin-chart" "fiveam" "hamcrest/fiveam")
  :components ((:file "package")
               (:file "helpers")
               (:file "test-system")
               (:file "test-time")
               (:file "test-definitions")
               (:file "test-figures")
               (:file "test-geometry")
               (:file "test-series")
               (:file "test-blind"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.app.fin-chart.test :run-all-tests)))
