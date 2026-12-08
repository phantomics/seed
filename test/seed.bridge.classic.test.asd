;;;; seed.bridge.classic.test.asd
;;;;
;;;; Tests of the Classic→fx bridge (SEED-0015, step 7b), using FiveAM: the
;;;; fields it generates from a lens for an instance of a test class defined
;;;; with Classic's metaclass.

(asdf:defsystem #:seed.bridge.classic.test
  :description "Tests of the Classic→fx bridge: finding lenses and generating fields."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.bridge.classic" "fiveam" "hamcrest/fiveam" "local-time")
  :components ((:file "package-bridge")
               (:file "helpers-bridge")
               (:file "test-bridge"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.bridge.classic.test :run-all-tests)))
