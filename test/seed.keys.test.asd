;;;; seed.keys.test.asd
;;;;
;;;; Tests of Seed's keys system (SEED-0015, step 8b; SEED-0017), using
;;;; FiveAM: the notation, vocabulary and mode tables, the rule that resolves
;;;; a press, the lookups, and the manifests served to a client.

(asdf:defsystem #:seed.keys.test
  :description "Tests of the keys system: keymap tables and their lookups."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.keys" "fiveam" "hamcrest/fiveam" "com.inuoe.jzon")
  :components ((:file "package-keys")
               (:file "helpers-keys")
               (:file "test-keys"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.keys.test :run-all-tests)))
