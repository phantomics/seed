;;;; seed.modulate2.asd

(asdf:defsystem #:seed.modulate2
  :description "Seed interface manifestation system using the IS/AS/BY taxonomy."
  :author "Andrew Sengul"
  :license "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("symbol-munger" "spinneret" "parenscript" "com.inuoe.jzon"
               "seed.generate" "seed.modulate" "seed.app.time" "seed.app.decimal")
  ;; The tests, which (asdf:test-system :seed.modulate2) runs (SEED-D91).
  :in-order-to ((test-op (test-op "seed.modulate2.test")))
  :components ((:file "package")
               (:file "modulate2")))
