;;;; seed.mod.fin-chart.test.asd
;;;;
;;;; Test suite for seed.mod.fin-chart, using FiveAM and cl-hamcrest.  It
;;;; travels with the add-on, in the add-on's own test directory (SEED-D131).

(asdf:defsystem #:seed.mod.fin-chart.test
  :description "Test suite for seed.mod.fin-chart: the chart, its figures' properties, and their compiling."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.mod.fin-chart" "fiveam" "hamcrest/fiveam" "com.inuoe.jzon")
  :components ((:file "package")
               (:file "helpers")
               (:file "test-system")
               (:file "test-compile")
               (:file "test-client")
               (:file "test-form"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.mod.fin-chart.test :run-all-tests)))
