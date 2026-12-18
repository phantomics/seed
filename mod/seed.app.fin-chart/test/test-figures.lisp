;;;; test/test-figures.lisp
;;;;
;;;; Tests of figures read as data (SEED-D135): a figure's stored form,
;;;; read at its series' precision and checked against its definition, its
;;;; parameters' defaults, and the form it is written back in, of readable
;;;; decimals; decimals as exact text, as forms present them; and the errors
;;;; a form that does not suit its definition signals, in the figure's terms.
;;;;
;;;; Pure: the tests read forms against the presets, and change nothing.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-figures)

(def-test a-figure-is-read-from-its-stored-form ()
  "A figure's stored form is read, at its series' precision, into a figure
   of its definition, with its identifier, its anchors as milliseconds and
   integers in units of its precision, and its parameters."
  (let ((figure (read-figure '(:trend-line :id "f1"
                               :anchors (("2011-12-06" 392.54) ("2012-01-17" 401))
                               :extend :right)
                             :precision 2)))
    (is (eq (find-chart-figure :trend-line) (figure-definition figure)))
    (is (equal "f1" (figure-id figure)))
    (is (= 2 (figure-precision figure)))
    (assert-that (figure-anchors figure)
                 (contains (list (ms "2011-12-06") 39254) (list (ms "2012-01-17") 40100)))
    (is (eq :right (figure-parameter figure :extend)))))

(def-test decimals-read-as-floats-are-kept-exactly ()
  "A value or ratio the reader read as a float, single or double, is kept
   as the decimal it was written as: 1.23456 is 123456 units at five
   places, and 61.8 is 309/5."
  (let ((figure (read-figure '(:price-retracement :id "r1"
                               :anchors (("2011-12-06" 1.23456) ("2011-12-16" 1.30001d0))
                               :levels (0 61.8 61.8d0))
                             :precision 5)))
    (assert-that (mapcar #'second (figure-anchors figure)) (contains 123456 130001))
    (assert-that (figure-parameter figure :levels) (contains 0 309/5 309/5))))

(def-test a-figure-is-read-at-a-precision ()
  "A figure is read at the precision of its series, which must be given."
  (signals error (read-figure '(:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2))))))

(def-test parameters-not-stated-take-their-defaults ()
  "A parameter a figure does not state takes its definition's default, as a
   value of the figure's own."
  (let* ((figure (read-figure '(:price-retracement :id "r1"
                                :anchors (("2011-12-06" 1) ("2011-12-16" 2)))
                              :precision 0))
         (default (parameter-default (first (definition-parameters (figure-definition figure))))))
    (assert-that (figure-parameter figure :levels) (contains 0 236/10 382/10 50 618/10 786/10 100))
    (is (not (eq default (figure-parameter figure :levels))))))

(def-test a-figure-is-written-in-its-stored-form ()
  "A figure is written as its definition's name, its identifier, its
   anchors as ISO 8601 times and values, and every parameter in its
   definition's order, values and ratios as numbers that print as readable
   decimals, and the form written is read back as the figure it was."
  (let* ((form '(:channel :id "c1"
                 :anchors (("2011-12-06" 1.5) ("2011-12-16T13:45:00Z" 2) ("2011-12-10" 3.25))
                 :lines (0 61.8 100)))
         (written (figure-form (read-figure form :precision 2))))
    (is (equal '(:channel :id "c1"
                 :anchors (("2011-12-06" 1.5d0) ("2011-12-16T13:45:00Z" 2) ("2011-12-10" 3.25d0))
                 :extend :none :lines (0 61.8d0 100))
               written))
    (is (equal "(0 61.8 100)" (let ((*read-default-float-format* 'double-float))
                                (prin1-to-string (getf (rest written) :lines)))))
    (is (equal written (figure-form (read-figure written :precision 2))))))

(def-test what-does-not-suit-its-definition-is-not-read ()
  "A stored form that does not suit its definition signals a FIGURE-ERROR:
   one that names no definition, or one not defined; properties not stated
   as keywords and values; a missing or empty identifier; anchors missing,
   too few or too many, or with a time that is not ISO 8601 or a value that
   is not real or has more decimal places than the precision; a parameter
   its definition does not have; and a value a parameter may not take."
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
                  (:note :id "n1" :anchors (("2011-12-06" 1)) :text 3)
                  (:trend-line :id "f1" :anchors (("2011-12-06" 1.234) ("2011-12-07" 2)))))
    (signals figure-error (read-figure form :precision 2))))

(def-test a-figures-error-is-in-its-terms ()
  "The error a figure's form signals names the figure, its definition, and
   what the definition asks for."
  (flet ((message (form)
           (handler-case (progn (read-figure form :precision 2) nil)
             (figure-error (condition) (princ-to-string condition)))))
    (let ((anchors (message '(:trend-line :id "f1" :anchors (("2011-12-06" 1)))))
          (extend (message '(:trend-line :id "f1" :anchors (("2011-12-06" 1) ("2011-12-07" 2))
                             :extend :up))))
      (is-true (search "\"f1\", a trend-line" anchors))
      (is-true (search "takes 2 (a, b)" anchors))
      (is-true (search "one of :none, :left, :right, :both" extend)))))

(def-test decimals-are-written-as-exact-text ()
  "A value in units of a precision is written with exactly that many
   places, and a rational with the fewest places that write it exactly, or
   not at all if no decimal does; text read back gives the number written."
  (assert-that (list (units-text 39250 2) (units-text -5 2) (units-text 7 0) (units-text -120 1))
               (contains "392.50" "-0.05" "7" "-12.0"))
  (assert-that (list (decimal-text 118/5) (decimal-text 100) (decimal-text -1/2) (decimal-text 0))
               (contains "23.6" "100" "-0.5" "0"))
  (is (null (decimal-text 1/3)))
  (dolist (units '(39250 -5 0 123456789))
    (is (= units (to-units (parse-decimal (units-text units 4)) 4)))))
