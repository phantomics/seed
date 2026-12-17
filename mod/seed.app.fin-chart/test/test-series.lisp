;;;; test/test-series.lisp
;;;;
;;;; Tests of series of bars read from CSV: columns found by name, in any
;;;; order and case; prices read exactly, as integers at the series'
;;;; precision, given or found; bars ordered by time; and the errors of a
;;;; series that cannot be read.
;;;;
;;;; Pure: each series is read from a string stream.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-series)

(defun csv (&rest lines)
  "A stream of the CSV LINES."
  (make-string-input-stream (format nil "~{~a~%~}" lines)))

(def-test bars-are-read-by-their-columns-names ()
  "Bars are read from the columns named for their time and prices, in the
   order abcd's files give them — open, close, high, low — as integers in
   units of the series' precision, the fewest places that write every
   price, with no volume when the series has none."
  (multiple-value-bind (bars precision)
      (read-bars (csv "Date,Open,Close,High,Low"
                      "2011-12-06,392.54,390.95,394.63,389.38"
                      "2011-12-07,389.9,389.09,390.94,386.76"))
    (is (= 2 precision))
    (assert-that (aref bars 0)
                 (has-accessors 'bar-time (ms "2011-12-06")
                                'bar-open 39254 'bar-high 39463
                                'bar-low 38938 'bar-close 39095
                                'bar-volume nil))
    (is (= 38990 (bar-open (aref bars 1))))))

(def-test bars-are-read-at-a-precision-given ()
  "A series read at a precision given has its prices in units of it, and a
   price with more places than it is refused."
  (multiple-value-bind (bars precision)
      (read-bars (csv "Date,Open,High,Low,Close" "2011-12-06,1.5,2,1,1.25") :precision 4)
    (is (= 4 precision))
    (assert-that (aref bars 0) (has-accessors 'bar-open 15000 'bar-high 20000
                                              'bar-low 10000 'bar-close 12500)))
  (signals series-error
    (read-bars (csv "Date,Open,High,Low,Close" "2011-12-06,1.555,2,1,1") :precision 2)))

(def-test bars-are-ordered-by-time ()
  "A series' bars are ordered by time, whatever their order in the file,
   so that a bar's index is its place in time."
  (let ((bars (read-bars (csv "Date,Open,High,Low,Close"
                              "2011-12-08,3,3,3,3" "2011-12-06,1,1,1,1" "2011-12-07,2,2,2,2"))))
    (assert-that (map 'list #'bar-open bars) (contains 1 2 3))))

(def-test headers-are-read-in-any-case-and-order ()
  "A header's names are read in any case, with spaces around them, in any
   order; the column of times may be named time or timestamp; a volume is
   read when there is one; and times may be dates and times."
  (let ((bars (read-bars (csv " TIME , close ,HIGH,Low,Open,Volume"
                              "2011-12-06T14:30:00Z,2,3,0.5,1,1200"))))
    (assert-that (aref bars 0)
                 (has-accessors 'bar-time (+ (ms "2011-12-06") (* 1000 (+ (* 14 3600) (* 30 60))))
                                'bar-open 10 'bar-close 20 'bar-high 30 'bar-low 5
                                'bar-volume 1200)))
  (is (= 1 (length (read-bars (csv "timestamp,open,high,low,close" "2011-12-06,1,1,1,1"))))))

(def-test blank-rows-are-passed-over ()
  "A blank row in a series is not a bar."
  (is (= 2 (length (read-bars (csv "Date,Open,High,Low,Close"
                                   "2011-12-06,1,1,1,1" "" "2011-12-07,2,2,2,2"))))))

(def-test a-series-that-cannot-be-read-is-refused ()
  "A series lacking a column of times or of a price, with a row whose time
   is not ISO 8601 or whose price is not a number, or with two bars at one
   time, signals a SERIES-ERROR."
  (dolist (lines '(("Open,High,Low,Close" "1,1,1,1")
                   ("Date,Open,High,Low" "2011-12-06,1,1,1")
                   ("Date,Open,High,Low,Close" "06/12/2011,1,1,1,1")
                   ("Date,Open,High,Low,Close" "2011-12-06,1,n/a,1,1")
                   ("Date,Open,High,Low,Close" "2011-12-06,1,1,1")
                   ("Date,Open,High,Low,Close" "2011-12-06,1,1,1,1" "2011-12-06,2,2,2,2")))
    (signals series-error (read-bars (apply #'csv lines)))))
