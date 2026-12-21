;;;; seed.app.time.asd
;;;;
;;;; Times for Seed's applications: ISO 8601 text in UTC, read into
;;;; milliseconds since the Unix epoch and written back.  A utility library
;;;; of the layer of applications (SEED-D131), beneath the form system, which
;;;; presents and reads times with it (SEED-0028, step B6), and beneath the
;;;; financial charts, which store figures' times with it (SEED-D134).

(asdf:defsystem #:seed.app.time
  :description "Times for Seed's applications: ISO 8601 text in UTC, read into milliseconds and written back."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  ;; The tests, which (asdf:test-system :seed.app.time) runs.
  :in-order-to ((test-op (test-op "seed.app.time.test")))
  :components ((:file "package")
               (:file "time")))
