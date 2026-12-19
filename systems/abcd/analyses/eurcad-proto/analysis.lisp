;;;; analysis.lisp — an analysis of abcd, as data (SEED-D135): its
;;;; properties, the path of its series of bars, and its figures.  Read and
;;;; written through Philo; nothing here is run.

:properties
(:name "EURCAD Proto" :description "Description of this analysis." :precision 2)

:series
"price.csv"

:figures
(:trend-line :id "f1" :anchors (("2011-12-14" 377.68) ("2012-02-14" 509.56)) :extend :none)
(:price-retracement :id "f2" :anchors (("2011-12-16" 380.71) ("2012-02-22" 521.21)) :levels (0 23.6 38.2 50 61.8 78.6 100))
(:trend-line :id "f3" :anchors (("2011-12-09" 429.07) ("2012-01-31" 498.55)) :extend :none)
(:time-retracement :id "f4" :anchors (("2012-01-13" 391.68) ("2012-02-17" 386.02)) :levels (0 38.2 61.8 100))