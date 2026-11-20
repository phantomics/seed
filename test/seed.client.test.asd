;;;; seed.client.test.asd
;;;;
;;;; Tests of Seed's browser client, int.js, using FiveAM.  The client's own
;;;; tests run in Node, in jsdom (test/client/client.test.js); this system
;;;; renders the views they need with seed.modulate2, builds the client from
;;;; the current source, runs them, and checks that the tracked build of the
;;;; client is current.  Requires node on the PATH and `npm install` in
;;;; test/client.

(asdf:defsystem #:seed.client.test
  :description "Tests of Seed's browser client: built from source, run in jsdom."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.modulate2" "pla.browser.maple" "fiveam" "com.inuoe.jzon" "parenscript")
  :components ((:file "package-client")
               (:file "helpers-client")
               (:file "test-client"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.client.test :run-all-tests)))
