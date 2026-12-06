;;;; seed.contact.http.asd

(asdf:defsystem #:seed.contact.http
  :description "Seed's HTTP contact: the web service through which a portal's page has
its views rendered and posts to its systems' branches, with a session
for each visitor, and serves the portal's static files."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("woo" "clack" "ningle")
  :components ((:file "package")
               (:file "contact.http")))
