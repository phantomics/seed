;;;; analysis.lisp — an analysis of abcd, as data (SEED-D135): its
;;;; properties, the path of its series of bars, and its figures.  Read and
;;;; written through Philo; nothing here is run.

:properties
(:name "EURCAD Proto" :description "Description of this analysis." :precision 2)

:series
"price.csv"

:figures
(:trend-line :id "f1" :anchors (("2011-12-14" 377.68) ("2012-02-14" 509.56)) :extend :none)
(:price-retracement :id "f2" :anchors (("2011-12-14" 397.68) ("2012-02-14" 509.56)) :levels (0 23.6 38.2 50 61.8 78.6 100))
