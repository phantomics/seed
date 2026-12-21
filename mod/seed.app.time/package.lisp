;;;; package.lisp

(defpackage #:seed.app.time
  (:use #:cl)
  (:documentation "Times for Seed's applications: ISO 8601 text in UTC, read into
                   milliseconds since the Unix epoch and written back.")
  (:export #:+milliseconds-per-day+
           #:days-from-civil
           #:civil-from-days
           #:parse-time
           #:format-time))
