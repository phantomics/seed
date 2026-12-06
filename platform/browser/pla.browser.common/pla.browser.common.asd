;;;; pla.browser.common.asd

(asdf:defsystem #:pla.browser.common
  :description "Tools shared by Seed's browser platforms: writing and joining generated
files, the Parenscript collections a client is built from, and
downloading the browser's libraries, pinned and checked."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  ;; seed.generate, whose package pla.browser.common's uses.
  :depends-on ("seed.generate" "cl-ppcre" "dexador" "ironclad" "symbol-munger" "spinneret" "lass"
               "parenscript" "paren6")
  :components ((:file "package")
               (:file "common")))
