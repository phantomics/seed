;;;; package.lisp

(defpackage #:seed.app.fin-chart
  (:use #:cl)
  (:documentation "Financial chart figures: their definitions, the geometry they derive
                   from their anchors, and its evaluation in Lisp (SEED-0029).")
  (:export ;; times (SEED-D134)
           #:parse-time
           #:format-time
           ;; exact numbers (SEED-DRAFT-fin-chart-log-D2)
           #:parse-decimal
           #:to-units
           #:units-text
           #:decimal-text
           ;; definitions (SEED-D132, SEED-D133)
           #:define-chart-figure
           #:make-figure-definition
           #:register-chart-figure
           #:find-chart-figure
           #:chart-figures
           #:*chart-figures*
           #:chart-figure
           #:definition-name
           #:definition-documentation
           #:definition-role
           #:definition-anchors
           #:definition-parameters
           #:definition-figures
           #:definition-families
           #:definition-magnet
           #:definition-error
           #:definition-error-message
           #:chart-figure-parameter
           #:parameter-name
           #:parameter-key
           #:parameter-type
           #:parameter-options
           #:parameter-default
           ;; figures (SEED-D135)
           #:figure
           #:read-figure
           #:figure-form
           #:figure-definition
           #:figure-id
           #:figure-precision
           #:figure-anchors
           #:figure-parameters
           #:figure-parameter
           #:figure-error
           #:figure-error-message
           ;; the evaluator
           #:evaluate-figure
           ;; series of bars
           #:read-bars
           #:bar
           #:bar-time
           #:bar-open
           #:bar-high
           #:bar-low
           #:bar-close
           #:bar-volume
           #:series-error
           #:series-error-message
           ;; counted time, for a blind view (SEED-D140)
           #:+blind-origin+
           #:+blind-unit+
           #:time-count
           #:count-time
           #:count-timestamp
           #:timestamp-count))
