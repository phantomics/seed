;;;; test/test-definitions.lisp
;;;;
;;;; Tests of figure definitions (SEED-D132, SEED-D133): the presets, what a
;;;; definition holds, the language's forms recognised by name, and the
;;;; checks made when a definition is made, reported in the figure's terms.
;;;;
;;;; Isolated: definitions are made within WITH-CLEAN-FIGURES, so that the
;;;; registry of presets is left as it was.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-definitions)

(defun define (&rest clauses)
  "Make, without registering, the figure definition TEST-FIGURE of CLAUSES."
  (make-figure-definition 'test-figure clauses))

(def-test the-five-presets-are-defined ()
  "The vocabulary holds the five presets SEED-D133 names."
  (assert-that (mapcar #'definition-name (chart-figures))
               (contains :channel :note :price-retracement :time-retracement :trend-line)))

(def-test the-retracements-levels-are-traders ()
  "The price retracement's levels default to those traders draw, as
   percentages, with 78.6; the time retracement's to SEED-0012's sketch;
   both as exact rationals."
  (flet ((levels (name)
           (parameter-default (first (definition-parameters (find-chart-figure name))))))
    (assert-that (levels :price-retracement) (contains 0 236/10 382/10 50 618/10 786/10 100))
    (assert-that (levels :time-retracement) (contains 0 382/10 618/10 100))))

(def-test a-definition-holds-what-its-clauses-state ()
  "DEFINE-CHART-FIGURE registers, under the keyword of its name, a
   definition holding its documentation, role, anchors, parameters, forms,
   families and magnet."
  (with-clean-figures ()
    (define-chart-figure fan
      "Rays from one anchor."
      (:role :fan)
      (:anchors a b)
      (:parameters (extend :choice :options (:right :both))
                   (spokes :ratios :default (50 100)))
      (:figures (segment a b :extend extend))
      (:family spokes (circle a :through b))
      (:magnet :strong))
    (assert-that (find-chart-figure :fan)
                 (has-accessors 'definition-name :fan
                                'definition-documentation "Rays from one anchor."
                                'definition-role :fan
                                'definition-magnet :strong
                                'definition-figures (has-length 1)
                                'definition-families (has-length 1)
                                'definition-parameters (has-length 2)))
    (assert-that (first (definition-parameters (find-chart-figure 'fan)))
                 (has-accessors 'parameter-key :extend
                                'parameter-type :choice
                                'parameter-options (contains :right :both)
                                'parameter-default :right))))

(def-test a-definition-without-a-magnet-is-weakly-drawn ()
  "A definition that states no magnet draws its anchors weakly to the
   bars' prices."
  (is (eq :weak (definition-magnet (define '(:anchors a b) '(:figures (segment a b)))))))

(def-test forms-are-recognised-by-name-in-any-package ()
  "A definition written in another package, whose forms' operators are that
   package's symbols, is made, and its figures derive what the operators
   name."
  (with-clean-figures ()
    (register-chart-figure
     (make-figure-definition 'other-package-line
                             '((:anchors cl-user::p cl-user::q)
                               (:figures (cl-user::segment cl-user::p cl-user::q)))))
    (let ((shapes (evaluate-figure (read-figure '(:other-package-line :id "o1"
                                                   :anchors (("2011-12-06" 1) ("2011-12-07" 2)))
                                                 :precision 0))))
      (assert-that (mapcar #'first shapes) (contains :segment))
      (assert-that (mapcar #'rest shapes) (contains (has-plist-entries :extend :none))))))

(def-test defining-a-name-again-replaces-its-definition ()
  "A definition made under a name already defined takes its place."
  (with-clean-figures ()
    (define-chart-figure twice (:anchors a b) (:figures (segment a b)))
    (define-chart-figure twice (:anchors a b c) (:figures (segment a c)))
    (assert-that (definition-anchors (find-chart-figure :twice)) (has-length 3))))

(def-test what-cannot-be-derived-is-not-defined ()
  "A definition whose clauses, parameters or forms cannot be derived as
   written signals a DEFINITION-ERROR when it is made."
  (dolist (clauses
           '(((:figures (segment a b)))
             ((:anchors) (:figures (segment a b)))
             ((:anchors a a) (:figures (segment a a)))
             ((:anchors a b))
             ((:anchors a b) (:figures (ray a b)))
             ((:anchors a b) (:figures (segment a c)))
             ((:anchors a b) (:figures (segment a)))
             ((:anchors a b) (:figures (segment a b :extend :up)))
             ((:anchors a b) (:figures (segment a b :colour :red)))
             ((:anchors a b) (:parameters (x :choice :options (:red :blue)))
              (:figures (segment a b :extend x)))
             ((:anchors a b) (:parameters (x :ratios)) (:family x (level :price a b)))
             ((:anchors a b) (:parameters (x :ratios)) (:family x (level :time a b :extend :right)))
             ((:anchors a b) (:parameters (x :ratios)) (:family x (level :value a b :label (:colour))))
             ((:anchors a b c) (:parameters (x :ratios)) (:family x (parallel (segment a b))))
             ((:anchors a b c) (:parameters (x :ratios)) (:family x (parallel (level :value a b) :through c)))
             ((:anchors a b) (:figures (circle a)))
             ((:anchors a b) (:figures (rectangle a)))
             ((:anchors a b) (:figures (rectangle a c)))
             ((:anchors a) (:parameters (x :choice :options (:one))) (:figures (text a x)))
             ((:anchors a) (:figures (text a)))
             ((:anchors a b) (:parameters (x :text)) (:family x (segment a b)))
             ((:anchors a b) (:parameters (x :ratios)) (:family x))
             ((:anchors a b) (:family y (segment a b)))
             ((:anchors a b) (:parameters (x :number)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :choice :options (:one :two) :default :three))
              (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :choice)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :ratios :default (a))) (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :text :default 3)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :text :colour :red)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (x :text) (x :text)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (a :text)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (id :text)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (anchors :text)) (:figures (segment a b)))
             ((:anchors a b) (:parameters (parameters :text)) (:figures (segment a b)))
             ((:anchors a b) (:figures (segment a b)) (:colour :red))
             ((:anchors a b) (:figures (segment a b)) (:magnet :sticky))
             ((:anchors a b) (:figures (segment a b)) "late documentation")))
    (signals definition-error (apply #'define clauses))))

(def-test a-definitions-error-names-the-figure ()
  "The error a definition signals names the figure, and what is wrong with
   it."
  (let ((message (handler-case (progn (define '(:anchors a b) '(:figures (segment a c))) nil)
                   (definition-error (condition) (princ-to-string condition)))))
    (is-true (search "test-figure" message))
    (is-true (search "not one of its anchors" message))))
