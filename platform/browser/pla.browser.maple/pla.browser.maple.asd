;;;; pla.browser.maple.asd

(asdf:defsystem #:pla.browser.maple
  :description "Seed's browser platform: a portal's page and styles, and its client,
int.js, built with Parenscript, with the keyboard's manifest and the
interfaces to the CodeMirror and ProseMirror editors."
  :author "Andrew Sengul"
  :license  "GPL-3.0"
  :version "0.0.1"
  :serial t
  :depends-on ("seed.generate" "seed.contact.http" "pla.browser.common" "seed.keys")
  ;; The client's tests, which (asdf:test-system :pla.browser.maple) runs
  ;; (SEED-D91).
  :in-order-to ((test-op (test-op "seed.client.test")))
  :components ((:file "package")
               (:file "maple")))
