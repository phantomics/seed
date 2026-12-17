;;;; test/test-compile.lisp
;;;;
;;;; Tests of compiling figure definitions to KLineChart's overlay templates
;;;; (SEED-D132): the templates and the script that holds them, and, run in
;;;; Node, the agreement of each template's shapes with the evaluator's, and
;;;; the figures it draws in pixels against stub axes.
;;;;
;;;; Isolated: definitions of figures for the tests are made within
;;;; WITH-CLEAN-FIGURES.  The slow suite writes its fixtures into the Node
;;;; tests' directory, which git ignores, and runs Node.

(in-package #:seed.mod.fin-chart.test)

(in-suite fc-compile)

(defun test-definitions ()
  "Definitions, beyond the presets, that use the forms and labels the
   presets do not: a family of circles, one of rectangles, and levels
   labelled with every part."
  (list (seed.app.fin-chart:make-figure-definition
         'circles '((:anchors centre rim)
                    (:parameters (radii :ratios :default (50 100 200)))
                    (:family radii (circle centre :through rim))))
        (seed.app.fin-chart:make-figure-definition
         'boxes '((:anchors a b)
                  (:parameters (sizes :ratios :default (50 100)))
                  (:family sizes (rectangle a b))))
        (seed.app.fin-chart:make-figure-definition
         'labelled-levels '((:anchors a b)
                            (:parameters (levels :ratios :default (25 75)))
                            (:family levels
                                     (level :value a b :label (:ratio :value :time))
                                     (level :time a b :label (:value :time)))))))

(def-test every-preset-has-a-template ()
  "The script of the templates holds a template for every preset, named for
   it, and a definition's template counts a step for each anchor and one to
   finish, as KLineChart counts them."
  (let ((script (figure-templates-script :klinechart)))
    (dolist (name '("seed-trend-line" "seed-price-retracement" "seed-time-retracement"
                    "seed-channel" "seed-note"))
      (is-true (search (format nil "'~a'" name) script) "~a" name)))
  (assert-that (subseq (compile-figure :klinechart (seed.app.fin-chart:find-chart-figure :channel)) 0 4)
               (contains 'seed.mod.fin-chart::seed-fc-template "seed-channel" 3 "weak_magnet")))

(def-test the-script-is-the-same-in-any-image ()
  "The script of the templates is the same each time it is made, so that a
   tracked build does not change for no reason."
  (is (string= (figure-templates-script :klinechart) (figure-templates-script :klinechart))))

(def-test a-provider-without-a-compiler-is-refused ()
  "Compiling for a chart library that has no compiler signals an error."
  (signals error (compile-figure :plotly (seed.app.fin-chart:find-chart-figure :trend-line))))

(def-test parameters-reach-the-client-as-it-takes-them ()
  "A choice reaches the client as the lowercase name of its keyword, ratios
   as decimals, and text as it is."
  (let ((parameters (seed.app.fin-chart:definition-parameters
                     (seed.app.fin-chart:find-chart-figure :channel))))
    (is (equal "right" (client-parameter-value (first parameters) :right)))
    (assert-that (client-parameter-value (second parameters) '(0 309/5 100))
                 (contains 0 61.8d0 100)))
  (is (equal "Look" (client-parameter-value
                     (first (seed.app.fin-chart:definition-parameters
                             (seed.app.fin-chart:find-chart-figure :note)))
                     "Look"))))

(in-suite fc-node-slow)

(defparameter +agreement-forms+
  '((2 (:trend-line :id "t1" :anchors (("2011-12-06" 392.54) ("2012-01-17" 401.2))))
    (2 (:trend-line :id "t2" :anchors (("2011-12-06" 392.54) ("2012-01-17" 401.2)) :extend :right))
    (5 (:trend-line :id "t3" :anchors (("2011-12-06T13:45:00Z" 1.23456) ("2011-12-07" 1.2)) :extend :both))
    (2 (:price-retracement :id "r1" :anchors (("2011-12-14" 377.68) ("2012-02-14" 509.56))))
    (2 (:price-retracement :id "r2" :anchors (("2012-02-14" 509.56) ("2011-12-14" 377.68))
        :levels (0 38.2 61.8 100 161.8)))
    (5 (:price-retracement :id "r3" :anchors (("2011-12-06" 1.30001) ("2011-12-16" 1.29876))
        :levels (23.6 78.6)))
    (2 (:time-retracement :id "x1" :anchors (("2011-12-06" 100) ("2011-12-16" 200))))
    (2 (:time-retracement :id "x2" :anchors (("2011-12-16T09:30:00Z" 200) ("2011-12-06" 100))
        :levels (0 50 161.8)))
    (2 (:channel :id "c1" :anchors (("2011-12-06" 100) ("2011-12-16" 110) ("2011-12-11" 125))))
    (2 (:channel :id "c2" :anchors (("2011-12-06" 100) ("2011-12-16" 110) ("2011-12-09" 95))
        :lines (0 50 100 161.8) :extend :right))
    (2 (:channel :id "c3" :anchors (("2011-12-06" 100) ("2011-12-06" 110) ("2011-12-16" 125))))
    (2 (:note :id "n1" :anchors (("2011-12-06" 100.5)) :text "Breakout"))
    (2 (:circles :id "o1" :anchors (("2011-12-06" 100) ("2011-12-16" 120))))
    (2 (:boxes :id "b1" :anchors (("2011-12-16" 120) ("2011-12-06" 100)) :sizes (25 50 100)))
    (3 (:labelled-levels :id "l1" :anchors (("2011-12-06" 100.125) ("2011-12-16" 99.5)))))
  "The figures of the agreement tests, each with the precision it is read at.")

(def-test compiled-templates-agree-with-the-evaluator-in-node ()
  "Run in Node, the chart component registers itself, loads its data from
   its branch, shows its bars and locked figures, and is disposed of, against
   stubs of Alpine and KLineChart; and each compiled template's shapes, from
   a figure's points and
   parameters as the client has them, agree with the shapes the evaluator
   derives, within the error of double floats; and its figures, drawn
   against stub axes and bars, fall where the axes place them — between
   bars and across gaps by interpolation, beyond them by the nearest
   interval, extensions clipped to the pane, labels in the series'
   precision, defaults filling the parameters an overlay lacks, and a line
   through the points of a figure still being drawn."
  (with-clean-figures ()
    (let ((definitions (append (seed.app.fin-chart:chart-figures) (test-definitions))))
      (mapc #'seed.app.fin-chart:register-chart-figure (test-definitions))
      (write-node-fixtures definitions
                           (loop :for (precision form) :in +agreement-forms+
                                 :collect (agreement-case form precision)))
      (multiple-value-bind (passed report) (run-node-tests)
        (is-true passed "~a" report)))))
