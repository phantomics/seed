;;;; seed.generate.asd

(asdf:defsystem #:seed.generate
  :description "Seed's core: the seed and branch macros that define systems and their
branches, growing a branch's output with session state and the branch's
context, adapters for its input, and Philo's file access."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("cl-csv" "arrow-macros" "clack" "woo" "ningle" "symbol-munger" "parse-number"
                        "quickproject" "spinneret" "cl-who" "trivia"
                        "parenscript" "paren6" "jonathan"
                        "seed.sublimate" "symbol-munger"
                        "com.inuoe.jzon" "trivial-package-local-nicknames"
                        ;; "pla.browser.common"
                        )
  ;; The tests, which (asdf:test-system :seed.generate) runs (SEED-D91).
  :in-order-to ((test-op (test-op "seed.generate.test")))
  :components ((:file "package")
               (:file "setup")
               (:file "generate")
               (:file "philo")))
