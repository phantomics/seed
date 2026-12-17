;;;; package.lisp

(defpackage #:seed.mod.fin-chart
  (:use #:cl #:parenscript)
  (:documentation "Financial charts in Seed's forms: the chart a :provision-chart node
                   renders, the properties form derived from a figure's definition, and
                   the compiling of definitions for chart libraries (SEED-0029).")
  (:import-from #:seed.app.fin-chart
                #:chart-figures #:definition-name #:definition-anchors #:definition-parameters
                #:definition-figures #:definition-families #:definition-magnet
                #:parameter-name #:parameter-key #:parameter-type #:parameter-default)
  (:export ;; compiling definitions for chart libraries (SEED-D132)
           #:compile-figure
           #:template-name
           #:figure-templates-script
           #:client-key
           #:client-parameter-value))
