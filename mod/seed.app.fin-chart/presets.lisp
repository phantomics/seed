;;;; presets.lisp
;;;;
;;;; The five presets SEED-D133 names, each a definition of the vocabulary:
;;;; trend line, price retracement, time retracement, channel and note.
;;;; Ratios are written as decimals, and kept as the exact rationals they
;;;; write, whatever float the reader reads them as.

(in-package #:seed.app.fin-chart)

(define-chart-figure trend-line
  "A straight line through two anchors, which may extend past either."
  (:role :trend)
  (:anchors a b)
  (:parameters (extend :choice :options (:none :left :right :both) :default :none))
  (:figures (segment a b :extend extend)))

(define-chart-figure price-retracement
  "Levels in value at ratios of a move from the first anchor to the second,
   measured back from the move's end: 0% at the second anchor's value, 100%
   at the first's.  The levels run from the earlier anchor to the right."
  (:role :retracement)
  (:anchors a b)
  (:parameters (levels :ratios :default (0 23.6 38.2 50 61.8 78.6 100)))
  (:figures (segment a b))
  (:family levels (level :value b a :label (:ratio :value))))

(define-chart-figure time-retracement
  "Levels in time at ratios of the span from the first anchor to the
   second: 0% at the first anchor's time, 100% at the second's."
  (:role :retracement)
  (:anchors a b)
  (:parameters (levels :ratios :default (0 38.2 61.8 100)))
  (:figures (segment a b))
  (:family levels (level :time a b :label (:ratio))))

(define-chart-figure channel
  "Parallel lines: the line through the first two anchors, at 0%, and its
   copies moved toward the third anchor by ratios of its offset from it,
   reaching it at 100%."
  (:role :channel)
  (:anchors a b c)
  (:parameters (extend :choice :options (:none :left :right :both) :default :none)
               (lines :ratios :default (0 100)))
  (:family lines (parallel (segment a b) :through c :extend extend)))

(define-chart-figure note
  "Text at an anchor."
  (:role :note)
  (:anchors at)
  (:parameters (text :text :default ""))
  (:figures (text at text)))
