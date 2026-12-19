;;;; package.lisp

(defpackage #:seed.mod.fin-chart
  (:use #:cl #:parenscript)
  (:documentation "Financial charts in Seed's forms: the chart a :provision-chart node
                   renders, the properties form derived from a figure's definition, and
                   the compiling of definitions for chart libraries (SEED-0029).")
  (:import-from #:seed.app.fin-chart
                #:chart-figures #:definition-name #:definition-anchors #:definition-parameters
                #:definition-figures #:definition-families #:definition-magnet
                #:parameter-name #:parameter-key #:parameter-type #:parameter-default
                #:figure-id #:figure-definition #:figure-anchors #:figure-precision #:figure-parameter
                #:bar-time #:bar-open #:bar-high #:bar-low #:bar-close #:bar-volume
                #:time-count #:count-time #:count-timestamp #:+blind-origin+ #:+blind-unit+
                #:parameter-options #:read-figure #:figure-error #:figure-error-message
                #:parse-time #:format-time #:parse-decimal #:to-units #:units-text #:decimal-text)
  (:import-from #:seed.modulate2 #:construct #:make-control)
  (:export ;; compiling definitions for chart libraries (SEED-D132)
           #:compile-figure
           #:template-name
           #:figure-templates-script
           #:client-key
           #:client-parameter-value
           ;; the chart in the browser (SEED-D138)
           #:series-period
           #:client-bars
           #:client-figure
           #:chart-data
           #:chart-preset-controls
           #:chart-component-script
           ;; the properties form (SEED-D137)
           #:anchor-field
           #:figure-field-names
           #:figure-title
           #:figure-fields
           #:figure-collection
           #:submitted-figure
           #:new-figure))
