;;;; seed.bridge.classic.asd

(asdf:defsystem #:seed.bridge.classic
  :description "The Classic→fx bridge: interface fields generated from Classic's
                slot metadata and lenses (SEED-0011, SEED-0015)."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("seed.modulate2" "classic" "classic.schema.alpha"
               "closer-mop" "local-time")
  :components ((:file "package")
               (:file "bridge")))
