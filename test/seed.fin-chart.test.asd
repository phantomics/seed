;;;; seed.fin-chart.test.asd
;;;;
;;;; Tests of abcd, Seed's financial chart tool, using FiveAM: its analyses,
;;;; read and written as data, and, as SEED-0029 moves them to modulate2,
;;;; its branches.  abcd is loaded by the portal, so the tests load
;;;; portal.demo1, as seed.cms.test does.

(asdf:defsystem #:seed.fin-chart.test
  :description "Tests of abcd: analyses as data, and its branches."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("portal.demo1" "abcd/analysis" "seed.app.fin-chart" "fiveam" "hamcrest/fiveam" "com.inuoe.jzon")
  :components ((:file "package-fin-chart")
               (:file "helpers-fin-chart")
               (:file "test-analysis")
               (:file "test-chart")
               (:file "test-figures")
               (:file "test-nav"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.fin-chart.test :run-all-tests)))
