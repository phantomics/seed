;;;; blind.lisp
;;;;
;;;; Counted time, for a blind view of an analysis (SEED-D140): a time is
;;;; presented as a count of bars back from the series' last, which is 0, so
;;;; that weekends and sessions take no counts.  A time between two bars is
;;;; the fraction of the way between their counts, and a time beyond the
;;;; bars is counted by the nearest interval, as the chart places times
;;;; (SEED-DRAFT-fin-chart-log-D6).  The chart is sent each count as a
;;;; synthetic timestamp, a count's worth of days from a fixed origin, never
;;;; the series' own times.  All of it is exact.

(in-package #:seed.app.fin-chart)

(defconstant +blind-origin+ 946684800000
  "The synthetic timestamp of the count 0, the last bar: 2000-01-01, in
   milliseconds since the Unix epoch.")

(defconstant +blind-unit+ 86400000
  "The synthetic milliseconds of one count: a day.")

(defun time-count (bars time)
  "The count of TIME, in milliseconds, among BARS, a vector ordered by time:
   the last bar's time is 0 and each bar before it one less; a time between
   bars, the fraction of the way between their counts; a time beyond them,
   counted by the first or last interval, or by a day for a single bar.
   Exact."
  (let ((count (length bars)))
    (when (zerop count)
      (error "A series without bars counts no time."))
    (flet ((at (index) (bar-time (aref bars index))))
      (- (cond ((= count 1)
                (/ (- time (at 0)) +milliseconds-per-day+))
               ((< time (at 0))
                (/ (- time (at 0)) (- (at 1) (at 0))))
               ((>= time (at (1- count)))
                (+ (1- count) (/ (- time (at (1- count))) (- (at (1- count)) (at (- count 2))))))
               (t (let ((low 0) (high (1- count)))
                    (loop :while (> (- high low) 1)
                          :do (let ((middle (floor (+ low high) 2)))
                                (if (<= (at middle) time) (setf low middle) (setf high middle))))
                    (+ low (/ (- time (at low)) (- (at high) (at low)))))))
         (1- count)))))

(defun count-time (bars count)
  "The time, in milliseconds, of COUNT among BARS, as TIME-COUNT counts:
   its inverse, exact, so that a count a blind chart reports is converted
   back to the series' own time."
  (let ((total (length bars)))
    (when (zerop total)
      (error "A series without bars counts no time."))
    (flet ((at (index) (bar-time (aref bars index))))
      (let ((position (+ count (1- total))))
        (cond ((= total 1)
               (+ (at 0) (* position +milliseconds-per-day+)))
              ((< position 0)
               (+ (at 0) (* position (- (at 1) (at 0)))))
              ((>= position (1- total))
               (+ (at (1- total)) (* (- position (1- total)) (- (at (1- total)) (at (- total 2))))))
              (t (multiple-value-bind (index fraction) (floor position)
                   (+ (at index) (* fraction (- (at (1+ index)) (at index)))))))))))

(defun count-timestamp (count)
  "The synthetic timestamp of COUNT: a count's worth of days from the
   origin."
  (+ +blind-origin+ (* count +blind-unit+)))

(defun timestamp-count (timestamp)
  "The count of the synthetic TIMESTAMP, exact."
  (/ (- (exact-number timestamp) +blind-origin+) +blind-unit+))
