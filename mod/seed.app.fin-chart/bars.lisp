;;;; bars.lisp
;;;;
;;;; A series of bars, read from CSV: a header naming the columns, among them
;;;; the bar's time and its open, high, low and close, in any order and of
;;;; any case, and its volume if it has one; then a row for each bar.  Times
;;;; are ISO 8601, as figures' anchors are (SEED-D134), and prices are read
;;;; exactly, as integers in units of the series' precision; a bar's index is
;;;; its position in the series, derived when the series is read, and never
;;;; stored.

(in-package #:seed.app.fin-chart)

(define-condition series-error (error)
  ((message :initarg :message :reader series-error-message))
  (:report (lambda (condition stream)
             (write-string (series-error-message condition) stream)))
  (:documentation "Signalled when a series of bars cannot be read."))

(defstruct (bar (:constructor make-bar (time open high low close &optional volume)))
  "A bar: its time, in milliseconds since the Unix epoch, its prices, as
   integers in units of its series' precision, and its volume, exact, if
   the series has one."
  (time 0 :read-only t)
  (open 0 :read-only t)
  (high 0 :read-only t)
  (low 0 :read-only t)
  (close 0 :read-only t)
  (volume nil :read-only t))

(defparameter +time-columns+ '("date" "time" "timestamp")
  "The names a series' column of times may have.")

(defun read-bars (source &key precision)
  "The bars of the CSV SOURCE, a pathname or a stream, as a vector ordered
   by time, and the precision of their prices in decimal places, as two
   values.  Prices are read exactly, as integers in units of PRECISION, or,
   if it is not given, of the fewest decimal places that write every price.
   Signal a SERIES-ERROR for a header lacking a column of times or of
   prices, a row whose time or number cannot be read, a price with more
   decimal places than PRECISION, or two bars at one time."
  (let* ((rows (cl-csv:read-csv (if (stringp source) (pathname source) source)))
         (header (mapcar (lambda (name) (string-downcase (string-trim " " name))) (first rows))))
    (flet ((column (names &optional required)
             (let ((index (position-if (lambda (name) (member name names :test #'string=)) header)))
               (when (and required (null index))
                  (error 'series-error
                         :message (format nil "The series has no column named ~{~a~^ or ~}, among ~{~a~^, ~}."
                                          names header)))
               index)))
      (let* ((time (column +time-columns+ t))
             (prices (mapcar (lambda (name) (column (list name) t)) '("open" "high" "low" "close")))
             (volume (column '("volume")))
             (rows
               (loop :for row :in (rest rows)
                     :for line :from 2
                     :unless (every (lambda (cell) (zerop (length (string-trim " " cell)))) row)
                       :collect
                       (flet ((cell (index)
                                (and index (< index (length row)) (string-trim " " (nth index row)))))
                         (let ((milliseconds (parse-time (cell time)))
                               (numbers (mapcar (lambda (index) (parse-decimal (or (cell index) "")))
                                                (append prices (and volume (list volume))))))
                           (unless milliseconds
                             (error 'series-error
                                    :message (format nil "Row ~d of the series has the time ~s, not an ISO 8601 time in UTC."
                                                     line (cell time))))
                           (unless (every #'identity numbers)
                             (error 'series-error
                                    :message (format nil "Row ~d of the series has a price or volume that is not a decimal number: ~s."
                                                     line row)))
                           (list* line milliseconds numbers)))))
             (places (loop :for (nil nil . numbers) :in rows
                           :maximize (loop :for price :in (subseq numbers 0 4)
                                           :maximize (or (decimal-places price) (1+ +most-decimal-places+)))))
             (precision (or precision (min places +most-decimal-places+)))
             (bars
               (loop :for (line milliseconds . numbers) :in rows
                     :collect (apply #'make-bar milliseconds
                                     (append (loop :for price :in (subseq numbers 0 4)
                                                   :collect (or (to-units price precision)
                                                                (error 'series-error
                                                                       :message (format nil "Row ~d of the series has a price with more decimal places than its precision of ~d."
                                                                                        line precision))))
                                             (nthcdr 4 numbers)))))
             (ordered (sort (coerce bars 'vector) #'< :key #'bar-time)))
        (loop :for i :from 1 :below (length ordered)
              :when (= (bar-time (aref ordered i)) (bar-time (aref ordered (1- i))))
                :do (error 'series-error
                           :message (format nil "The series has two bars at ~a."
                                            (format-time (bar-time (aref ordered i))))))
        (values ordered precision)))))
