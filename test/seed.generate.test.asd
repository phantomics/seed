;;;; seed.generate.test.asd
;;;;
;;;; Test suite for seed.generate, using FiveAM.

(asdf:defsystem #:seed.generate.test
  :description "Test suite for seed.generate: philo and the branch context."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.generate" "fiveam" "hamcrest/fiveam")
  :components ((:file "package")
               (:file "helpers")
               (:file "test-philo")
               (:file "test-branch"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.generate.test :run-all-tests)))
