;;;; test/test-system.lisp
;;;;
;;;; Tests of seed.app.fin-chart's place among Seed's layers (SEED-D131;
;;;; SEED-0029, "The Two Systems"): it holds analysis, not interface, and
;;;; so loads without Seed's interface or branch system.
;;;;
;;;; Pure: the tests read ASDF's definitions of systems, and load nothing.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-system)

(def-test app-depends-on-no-interface-or-branch-system ()
  "seed.app.fin-chart depends on nothing of Seed's interface or branch
   system, nor on the interface add-on built on it, directly or through
   other systems: code in any image may evaluate figures without them."
  (let ((dependencies (system-dependencies "seed.app.fin-chart")))
    (is (null (intersection dependencies
                            '("seed.generate" "seed.modulate" "seed.modulate2"
                              "pla.browser.common" "pla.browser.maple" "seed.mod.fin-chart")
                            :test #'string=)))))
