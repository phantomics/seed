;;;; seed.mod.fin-chart.asd
;;;;
;;;; Financial charts in Seed's forms: the rendering of :provision-chart, the
;;;; properties form derived from a figure's definition, and the compiling
;;;; of definitions for chart libraries in the browser (SEED-0029).  An
;;;; add-on of the layer of modulate2's forms (SEED-D131), drawing its
;;;; figures from seed.app.fin-chart.

(asdf:defsystem #:seed.mod.fin-chart
  :description "Financial charts in Seed's forms: the chart, its figures' properties, and their compiling for the browser."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("parenscript" "seed.modulate2" "seed.app.fin-chart" "pla.browser.common" "seed.keys")
  ;; The tests, which (asdf:test-system :seed.mod.fin-chart) runs.
  :in-order-to ((test-op (test-op "seed.mod.fin-chart.test")))
  :components ((:file "package")
               (:file "compile")
               (:file "form")
               (:file "keys")
               (:file "client")))
