;;;; test/test-blind.lisp
;;;;
;;;; Tests of counted time, for a blind view of an analysis (SEED-D140):
;;;; times counted as bars back from the last, between bars and beyond them
;;;; as the chart places times, exactly, and converted back; and the
;;;; synthetic timestamps a blind chart is sent.
;;;;
;;;; Pure: each test builds its own bars.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-blind)

(defun day (n)
  "The time N days after 2011-12-05, in milliseconds."
  (+ (ms "2011-12-05") (* n 86400000)))

(defun bars-at (&rest times)
  "A vector of bars at TIMES."
  (coerce (loop :for time :in times :collect (seed.app.fin-chart::make-bar time 1 1 1 1)) 'vector))

(defparameter *week* (bars-at (day 1) (day 2) (day 5) (day 6))
  "Four daily bars, a weekend between the second and third.")

(def-test bars-are-counted-back-from-the-last ()
  "Each bar's time counts as its place back from the last bar, which is 0,
   so that the weekend between two bars takes no count."
  (assert-that (map 'list (lambda (bar) (time-count *week* (bar-time bar))) *week*)
               (contains -3 -2 -1 0)))

(def-test a-time-between-bars-counts-between-them ()
  "A time between two bars counts the fraction of the way between their
   counts: a day into a weekend of three is a third of the way."
  (is (= -5/3 (time-count *week* (day 3))))
  (is (= -1/2 (time-count *week* (+ (day 5) 43200000)))))

(def-test a-time-beyond-the-bars-counts-by-the-nearest-interval ()
  "A time before the first bar counts back by the first interval, and one
   after the last forward by the last."
  (is (= -4 (time-count *week* (day 0))))
  (is (= 2 (time-count *week* (day 8))))
  (is (= 1/2 (time-count (bars-at (day 1) (day 3)) (day 4)))))

(def-test a-single-bar-counts-by-days ()
  "A series of one bar counts days from it."
  (let ((bars (bars-at (day 1))))
    (is (= -2 (time-count bars (day -1))))
    (is (= (day 3) (count-time bars 2)))))

(def-test a-series-without-bars-counts-nothing ()
  "A series without bars cannot count a time, nor time a count."
  (signals error (time-count (vector) (day 1)))
  (signals error (count-time (vector) 0)))

(def-test counts-convert-back-to-their-times ()
  "A count converts back to the time it counts, exactly, on bars, between
   them, and beyond them."
  (dolist (time (list (day 0) (day 1) (day 3) (+ (day 3) 1) (day 6) (day 8) (+ (day 9) 7)))
    (is (= time (count-time *week* (time-count *week* time))) "~a" (format-time time))))

(def-test counts-are-sent-as-synthetic-timestamps ()
  "A count is sent as a synthetic timestamp, a count's worth of days from
   the origin, which converts back to the count exactly: a series' bars
   become a day apart, ending at the origin, whatever their own times."
  (is (= +blind-origin+ (count-timestamp 0)))
  (is (= (- +blind-origin+ (* 3 +blind-unit+)) (count-timestamp -3)))
  (assert-that (map 'list (lambda (bar) (count-timestamp (time-count *week* (bar-time bar)))) *week*)
               (contains (- +blind-origin+ (* 3 86400000)) (- +blind-origin+ (* 2 86400000))
                         (- +blind-origin+ 86400000) +blind-origin+))
  (dolist (count '(-47 -5/3 0 2 1/2))
    (is (= count (timestamp-count (count-timestamp count))) "~a" count))
  (is (= -2 (timestamp-count (float (count-timestamp -2) 1d0)))))
