;;;; test/test-figures.lisp
;;;;
;;;; Tests of figures read as data (SEED-D135): a figure's stored form,
;;;; checked against its definition, its parameters' defaults, and the form
;;;; it is written back in; and the errors a form that does not suit its
;;;; definition signals, in the figure's terms.
;;;;
;;;; Pure: the tests read forms against the presets, and change nothing.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-figures)

(def-test a-figure-is-read-from-its-stored-form ()
  "A figure's stored form is read into a figure of its definition, with its
   identifier, its anchors as milliseconds and double floats, and its
   parameters."
  (let ((figure (read-figure '(:trend-line :id "f1"
                               :anchors (("2011-12-06" 392.54d0) ("2012-01-17" 401))
                               :extend :right))))
    (is (eq (find-chart-figure :trend-line) (figure-definition figure)))
    (is (equal "f1" (figure-id figure)))
    (assert-that (figure-anchors figure)
                 (contains (list (ms "2011-12-06") 392.54d0) (list (ms "2012-01-17") 401d0)))
    (is (eq :right (figure-parameter figure :extend)))))

(def-test parameters-not-stated-take-their-defaults ()
  "A parameter a figure does not state takes its definition's default, as a
   value of the figure's own."
  (let* ((figure (read-figure '(:price-retracement :id "r1"
                                :anchors (("2011-12-06" 1) ("2011-12-16" 2)))))
         (default (parameter-default (first (definition-parameters (figure-definition figure))))))
    (assert-that (figure-parameter figure :levels) (contains 0 23.6d0 38.2d0 50 61.8d0 78.6d0 100))
    (is (not (eq default (figure-parameter figure :levels))))))

(def-test a-figure-is-written-in-its-stored-form ()
  "A figure is written as its definition's name, its identifier, its
   anchors as ISO 8601 times and values, and every parameter in its
   definition's order, and the form written is read back as the figure it
   was."
  (let* ((form '(:channel :id "c1"
                 :anchors (("2011-12-06" 1d0) ("2011-12-16T13:45:00Z" 2d0) ("2011-12-10" 3d0))
                 :lines (0 50 100)))
         (written (figure-form (read-figure form))))
    (is (equal '(:channel :id "c1"
                 :anchors (("2011-12-06" 1d0) ("2011-12-16T13:45:00Z" 2d0) ("2011-12-10" 3d0))
                 :extend :none :lines (0 50 100))
               written))
    (is (equal written (figure-form (read-figure written))))))

(def-test what-does-not-suit-its-definition-is-not-read ()
  "A stored form that does not suit its definition signals a FIGURE-ERROR:
   one that names no definition, or one not defined; properties not stated
   as keywords and values; a missing or empty identifier; anchors missing,
   too few or too many, or with a time that is not ISO 8601 or a value that
   is not real; a parameter its definition does not have; and a value a
   parameter may not take."
  (dolist (form '("f1"
                  ("trend-line" :id "f1")
                  (:ray :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                  (:trend-line :id)
                  (:trend-line "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                  (:trend-line :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                  (:trend-line :id "" :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                  (:trend-line :id 1 :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                  (:trend-line :id "f1")
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1)))
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2) ("2011-12-08" 3)))
                  (:trend-line :id "f1" :anchors (("2011-13-06" 1) ("2011-12-07" 2)))
                  (:trend-line :id "f1" :anchors ((1323129600000 1) ("2011-12-07" 2)))
                  (:trend-line :id "f1" :anchors (("2011-12-06" "1") ("2011-12-07" 2)))
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1 0) ("2011-12-07" 2)))
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)) :colour :red)
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)) :extend :up)
                  (:price-retracement :id "r1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)) :levels 50)
                  (:price-retracement :id "r1" :anchors (("2011-12-06" 1) ("2011-12-07" 2)) :levels (0 "a"))
                  (:note :id "n1" :anchors (("2011-12-06" 1)) :text 3)))
    (signals figure-error (read-figure form))))

(def-test a-figures-error-is-in-its-terms ()
  "The error a figure's form signals names the figure, its definition, and
   what the definition asks for."
  (flet ((message (form)
           (handler-case (progn (read-figure form) nil)
             (figure-error (condition) (princ-to-string condition)))))
    (let ((anchors (message '(:trend-line :id "f1" :anchors (("2011-12-06" 1)))))
          (extend (message '(:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2))
                             :extend :up))))
      (is-true (search "\"f1\", a trend-line" anchors))
      (is-true (search "takes 2 (a, b)" anchors))
      (is-true (search "one of :none, :left, :right, :both" extend)))))
