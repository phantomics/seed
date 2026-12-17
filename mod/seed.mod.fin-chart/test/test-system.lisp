;;;; test/test-system.lisp
;;;;
;;;; Tests of seed.mod.fin-chart's place among Seed's layers (SEED-D131;
;;;; SEED-0029, "The Two Systems"): it extends modulate2's forms, drawing its
;;;; figures from seed.app.fin-chart and compiling them with Parenscript.
;;;;
;;;; Pure: the tests read ASDF's definitions of systems, and load nothing.

(in-package #:seed.mod.fin-chart.test)

(in-suite fc-system)

(def-test mod-builds-on-the-app-and-the-forms ()
  "seed.mod.fin-chart depends directly on the figures of seed.app.fin-chart,
   on modulate2's forms, which it extends, and on Parenscript, with which it
   compiles figures for the browser."
  (assert-that (mapcar #'asdf:coerce-name
                       (asdf:system-depends-on (asdf:find-system "seed.mod.fin-chart")))
               (has-items "seed.app.fin-chart" "seed.modulate2" "parenscript")))
