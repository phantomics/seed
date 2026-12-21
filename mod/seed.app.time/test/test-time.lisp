;;;; test/test-time.lisp
;;;;
;;;; Tests of times as Seed's applications write them, and figures store
;;;; them (SEED-D134): ISO 8601 text in UTC, read into milliseconds since the
;;;; Unix epoch and written back, a date at midnight and a date and time
;;;; otherwise.  Moved with the code from seed.app.fin-chart.  The oracle for dates is
;;;; Common Lisp's own ENCODE-UNIVERSAL-TIME, in UTC.
;;;;
;;;; Pure: the functions under test hold no state.

(in-package #:seed.app.time.test)

(in-suite time-iso)

(defun unix-milliseconds (year month day &optional (hour 0) (minute 0) (second 0))
  "The Unix time in milliseconds of the date and time given, by Common Lisp's
   own clock, in UTC."
  (* 1000 (- (encode-universal-time second minute hour day month year 0)
             (encode-universal-time 0 0 0 1 1 1970 0))))

(def-test dates-are-read-as-midnight-utc ()
  "A date is read as the millisecond of midnight that begins it, in UTC,
   across years, months, and leap days."
  (loop :for (text year month day) :in '(("2011-12-06" 2011 12 6) ("2000-02-29" 2000 2 29)
                                         ("1999-12-31" 1999 12 31) ("2024-03-01" 2024 3 1)
                                         ("1970-01-01" 1970 1 1) ("1969-12-31" 1969 12 31))
        :do (is (eql (unix-milliseconds year month day) (parse-time text)) "~a" text)))

(def-test dates-and-times-are-read-in-utc ()
  "A date and time is read in UTC, with or without its seconds, a fraction
   of a second, and a closing Z."
  (let ((midnight (unix-milliseconds 2011 12 6)))
    (is (eql (+ midnight (* 1000 (+ (* 13 3600) (* 45 60)))) (parse-time "2011-12-06T13:45")))
    (is (eql (unix-milliseconds 2011 12 6 13 45 30) (parse-time "2011-12-06T13:45:30Z")))
    (is (eql (+ (unix-milliseconds 2011 12 6 13 45 30) 250) (parse-time "2011-12-06T13:45:30.250Z")))
    (is (eql (+ (unix-milliseconds 2011 12 6 13 45 30) 500) (parse-time "2011-12-06T13:45:30.5")))))

(def-test what-is-not-a-time-is-read-as-nil ()
  "Text that is not an ISO 8601 date, or a date and time in UTC, is read as
   NIL: dates that do not exist, hours past the day, other time zones, other
   separators and shapes, and what is not text."
  (dolist (text '("2011-13-01" "2011-00-10" "2011-02-29" "1900-02-29" "2011-04-31"
                  "2011-12-06T24:00" "2011-12-06T13:60" "2011-12-06T13:45:60"
                  "2011-12-06T13:45+01:00" "2011-12-06 13:45" "2011-12-06T13"
                  "2011-12-06T13:45:30.1234Z" "2011-12-06Z" "11-12-06" "2011-12-6"
                  "2011/12/06" "" 1323129600000 nil))
    (is (null (parse-time text)) "~s" text)))

(def-test times-are-written-as-they-are-stored ()
  "A time is written as a date when it falls at midnight UTC, as a daily
   bar does; else as a date and time in UTC, with its fraction of a second
   if it has one."
  (is (equal "2011-12-06" (format-time (unix-milliseconds 2011 12 6))))
  (is (equal "1969-12-31" (format-time (unix-milliseconds 1969 12 31))))
  (is (equal "2011-12-06T13:45:30Z" (format-time (unix-milliseconds 2011 12 6 13 45 30))))
  (is (equal "2011-12-06T13:45:30.250Z" (format-time (+ (unix-milliseconds 2011 12 6 13 45 30) 250)))))

(def-test times-written-are-read-back ()
  "A time written and read back is the time it was, for dates and for dates
   and times; a fraction of a millisecond is rounded away."
  (dolist (text '("2011-12-06" "2000-02-29" "1969-12-31" "2011-12-06T13:45:30Z"
                  "2011-12-06T00:00:01Z" "2011-12-06T23:59:59.999Z"))
    (is (equal text (format-time (parse-time text))) "~a" text))
  (is (equal "1970-01-01T00:00:00.002Z" (format-time 1.6d0))))
