;;;; seed.modulate.asd

(asdf:defsystem #:seed.modulate
  :description "Seed's first interface grammar: the dx forms, aspects and components by
which a branch's output is expressed and rendered for a medium, in use
until seed.modulate2 supplants it."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("symbol-munger" "spinneret" "parenscript" "com.inuoe.jzon"
                               "seed.generate" ;; "seed.modulate2"
                               )
  :components ((:file "package")
               (:file "modulate")))
