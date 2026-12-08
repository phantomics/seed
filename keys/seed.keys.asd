;;;; seed.keys.asd

(asdf:defsystem #:seed.keys
  :description "Seed's keys system: keymap tables laid out as code charts, their
                lookups, and the manifests a client binds (SEED-0017)."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("com.inuoe.jzon")
  ;; The tests, which (asdf:test-system :seed.keys) runs (SEED-D91).
  :in-order-to ((test-op (test-op "seed.keys.test")))
  :components ((:file "package")
               (:file "notation")
               (:file "tables")
               (:file "vocabulary")
               (:file "modes")
               (:file "manifest")
               (:file "standard")))
