;;;; seed.contact.http.test.asd
;;;;
;;;; Tests of Seed's HTTP contact, using FiveAM and cl-hamcrest: the public
;;;; route through which a portal serves the public faces of its systems'
;;;; branches (SEED-D77), as functions, and, in a slow suite, through the
;;;; running service, on a port of its own.

(asdf:defsystem #:seed.contact.http.test
  :description "Tests of Seed's HTTP contact: its public route, as functions and over loopback."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.contact.http" "fiveam" "hamcrest/fiveam" "dexador" "usocket")
  :components ((:file "package-http")
               (:file "helpers-http")
               (:file "test-http"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.contact.http.test :run-all-tests)))
