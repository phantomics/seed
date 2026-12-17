;;;; portal.demo1.asd

(asdf:defsystem #:portal.demo1
  :description "Seed's demonstration portal: a browser interface to the demonstration
systems, among them Philo's file access and the Classic CMS."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on (;; "seed" ;; "clarion" ;; "spinneret"
               "symbol-munger"
               ;; "panic"
               "arrow-macros"
               "cl-who" ;; "trivia"
               "parenscript" "paren6" "lass"
               "quickproject"
               "seed.access"
               "seed.generate"
               "seed.modulate"
               "seed.modulate2"
               "seed.sublimate"
               "seed.contact.http"
                "pla.browser.maple"
                "app.chart"
                "abcd/analysis"
                "seed.mod.fin-chart"
                "classic.models.common"
                "demo.access"
                )
  ;; The CMS's tests: the CMS branch, systems/demo.access/seed.lisp, is
  ;; loaded by this portal (SEED-D91).
  :in-order-to ((test-op (test-op "seed.cms.test")))
  :components ((:file "package")
               (:file "setup")
               (:file "demo1")
               (:file "seed")))
