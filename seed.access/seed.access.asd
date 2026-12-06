;;;; seed.access.asd

(asdf:defsystem #:seed.access
  :description "Access to Seed's portals: the authorize macro, which shows a portal's
interface to a session that has signed in, and another to one that has
not."
  :author "Andrew Sengul"
  :license  "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("hermetic" "uuid")
  :components ((:file "package")
               (:file "seed.access")))
