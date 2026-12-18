;;;; seed.app.fin-chart.asd
;;;;
;;;; Financial charts on the server: figure definitions, their geometry and
;;;; its evaluation, for Seed applications (SEED-0029).  An add-on of the
;;;; layer of applications (SEED-D131), it depends on nothing of Seed's
;;;; interface or branch system, so that code in any image may evaluate
;;;; figures without loading the form system.

(asdf:defsystem #:seed.app.fin-chart
  :description "Financial chart figures for Seed applications: definitions, geometry and evaluation."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("cl-csv")
  ;; The tests, which (asdf:test-system :seed.app.fin-chart) runs.
  :in-order-to ((test-op (test-op "seed.app.fin-chart.test")))
  :components ((:file "package")
               (:file "time")
               (:file "number")
               (:file "definition")
               (:file "figure")
               (:file "evaluate")
               (:file "presets")
               (:file "bars")
               (:file "blind")))
