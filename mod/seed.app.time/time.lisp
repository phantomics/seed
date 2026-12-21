;;;; time.lisp
;;;;
;;;; Times as Seed's applications write them: ISO 8601 text in UTC, a date at
;;;; midnight and a date and time otherwise, read into milliseconds since the
;;;; Unix epoch, as chart libraries count them, for computing.  Moved here
;;;; from seed.app.fin-chart, which stores figures' times so (SEED-D134), for
;;;; the form system to present and read times too (SEED-0028, step B6).

(in-package #:seed.app.time)

(defconstant +milliseconds-per-day+ 86400000)

(defun days-from-civil (year month day)
  "The number of days from 1970-01-01 to the date YEAR-MONTH-DAY of the
   proleptic Gregorian calendar, negative before it."
  (let* ((year (if (<= month 2) (1- year) year))
         (era (floor year 400))
         (year-of-era (- year (* era 400)))
         (day-of-year (+ (floor (+ (* 153 (+ month (if (> month 2) -3 9))) 2) 5) (1- day)))
         (day-of-era (+ (* year-of-era 365) (floor year-of-era 4) (- (floor year-of-era 100))
                        day-of-year)))
    (+ (* era 146097) day-of-era -719468)))

(defun civil-from-days (days)
  "The year, month and day, as three values, of the date DAYS after
   1970-01-01."
  (let* ((days (+ days 719468))
         (era (floor days 146097))
         (day-of-era (- days (* era 146097)))
         (year-of-era (floor (- day-of-era (floor day-of-era 1460) (- (floor day-of-era 36524))
                                (floor day-of-era 146096))
                             365))
         (day-of-year (- day-of-era (+ (* 365 year-of-era) (floor year-of-era 4)
                                       (- (floor year-of-era 100)))))
         (month-index (floor (+ (* 5 day-of-year) 2) 153))
         (day (1+ (- day-of-year (floor (+ (* 153 month-index) 2) 5))))
         (month (if (< month-index 10) (+ month-index 3) (- month-index 9))))
    (values (+ (* era 400) year-of-era (if (<= month 2) 1 0)) month day)))

(defun leap-year-p (year)
  (and (zerop (mod year 4))
       (or (not (zerop (mod year 100))) (zerop (mod year 400)))))

(defun days-in-month (year month)
  (case month
    (2 (if (leap-year-p year) 29 28))
    ((4 6 9 11) 30)
    (t 31)))

(defun parse-time (text)
  "The time TEXT states, in milliseconds since the Unix epoch, or NIL if it
   is not an ISO 8601 date (YYYY-MM-DD) or a date and time in UTC
   (YYYY-MM-DDTHH:MM, with seconds and their fraction if given, and Z if
   written)."
  (when (stringp text)
    (let ((length (length text)))
      (labels ((digits (start end)
                 (and (<= end length)
                      (loop :for i :from start :below end :always (digit-char-p (char text i)))
                      (parse-integer text :start start :end end)))
               (char-at-p (index char)
                 (and (< index length) (char= char (char text index)))))
        (let ((year (digits 0 4))
              (month (and (char-at-p 4 #\-) (digits 5 7)))
              (day (and (char-at-p 7 #\-) (digits 8 10)))
              (hour 0) (minute 0) (second 0) (millisecond 0)
              (scanned 10))
          (when (and year month day
                     (<= 1 month 12)
                     (<= 1 day (days-in-month year month)))
            (when (char-at-p 10 #\T)
              (setf hour (digits 11 13)
                    minute (and (char-at-p 13 #\:) (digits 14 16))
                    scanned 16)
              (when (char-at-p 16 #\:)
                (setf second (digits 17 19)
                      scanned 19)
                (when (char-at-p 19 #\.)
                  (let ((end (or (position-if-not #'digit-char-p text :start 20) length)))
                    (setf millisecond (and (< 20 end) (<= end 23)
                                           (* (digits 20 end) (expt 10 (- 23 end))))
                          scanned end))))
              (when (char-at-p scanned #\Z)
                (incf scanned)))
            (when (and hour minute second millisecond
                       (= scanned length)
                       (< hour 24) (< minute 60) (< second 60))
              (+ (* (days-from-civil year month day) +milliseconds-per-day+)
                 (* hour 3600000) (* minute 60000) (* second 1000) millisecond))))))))

(defun format-time (milliseconds)
  "MILLISECONDS since the Unix epoch, rounded to a whole millisecond, as ISO
   8601 text: a date, when it falls at midnight UTC, as a daily bar does;
   else a date and time in UTC, with its fraction of a second if it has
   one."
  (multiple-value-bind (days remainder) (floor (round milliseconds) +milliseconds-per-day+)
    (multiple-value-bind (year month day) (civil-from-days days)
      (if (zerop remainder)
          (format nil "~4,'0d-~2,'0d-~2,'0d" year month day)
          (multiple-value-bind (hour rest) (floor remainder 3600000)
            (multiple-value-bind (minute rest) (floor rest 60000)
              (multiple-value-bind (second millisecond) (floor rest 1000)
                (format nil "~4,'0d-~2,'0d-~2,'0dT~2,'0d:~2,'0d:~2,'0d~:[.~3,'0d~;~*~]Z"
                        year month day hour minute second (zerop millisecond) millisecond))))))))
