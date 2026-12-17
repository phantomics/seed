;;;; test/helpers.lisp
;;;;
;;;; Shared test infrastructure for seed.mod.fin-chart: the suite hierarchy
;;;; and the test runners.

(in-package #:seed.mod.fin-chart.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite mod.fin-chart :description "All seed.mod.fin-chart tests")

(def-suite fc-system :in mod.fin-chart
  :description "The system: its place among Seed's layers")

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every seed.mod.fin-chart test.  Returns T if all pass."
  (let ((results (fiveam:run 'mod.fin-chart)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.mod.fin-chart.test))
                  (string (find-symbol (string-upcase name) :seed.mod.fin-chart.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.mod.fin-chart.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
