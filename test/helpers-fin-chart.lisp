;;;; test/helpers-fin-chart.lisp
;;;;
;;;; Shared test infrastructure for abcd: the suite hierarchy, an analysis
;;;; in a directory of its own, and the test runners.

(in-package #:seed.fin-chart.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite fin-chart :description "All tests of abcd, Seed's financial chart tool")

(def-suite fc-analyses :in fin-chart
  :description "Analyses as data: read and written through Philo, nothing run")

(def-suite fc-chart :in fin-chart
  :description "abcd's chart: its pane, its data, and the portal's client holding its assets")

;;; -----------------------------------------------------------------------
;;; Fixtures
;;; -----------------------------------------------------------------------

(defparameter +bars+
  '("Date,Open,Close,High,Low"
    "2011-12-06,392.54,390.95,394.63,389.38"
    "2011-12-07,389.93,389.09,390.94,386.76"
    "2011-12-08,391.45,390.66,395.50,390.23")
  "The lines of a small series of bars, at two places.")

(defun write-lines (path lines)
  "Write LINES to the file PATH, replacing it."
  (with-open-file (out path :direction :output :if-exists :supersede :external-format :utf-8)
    (format out "~{~a~%~}" lines)))

(defun file-text (path)
  "The text of the file PATH."
  (uiop:read-file-string path))

(defmacro with-analysis ((directory &rest lines) &body body)
  "Run BODY with DIRECTORY bound to a fresh directory holding an analysis
   whose file is LINES, and a file of bars, price.csv; delete the directory
   after, however BODY ends."
  `(let ((,directory (uiop:ensure-directory-pathname
                      (merge-pathnames (format nil "seed-fin-chart-test-~36r" (random (expt 36 8)
                                                                                     (make-random-state t)))
                                       (uiop:temporary-directory)))))
     (ensure-directories-exist ,directory)
     (unwind-protect
          (progn (write-lines (analysis-file ,directory) (list ,@lines))
                 (write-lines (merge-pathnames "price.csv" ,directory) +bars+)
                 ,@body)
       (uiop:delete-directory-tree ,directory :validate t :if-does-not-exist :ignore))))

(defparameter +analysis-lines+
  '(";;;; An analysis, for a test."
    ""
    ":properties"
    "(:name \"Test\" :description \"For a test.\" :precision 2)"
    ""
    ":series"
    "\"price.csv\""
    ""
    ":figures"
    "(:trend-line :id \"f1\" :anchors ((\"2011-12-06\" 389.38) (\"2011-12-08\" 395.5)) :extend :none)"
    ";; The second figure."
    "(:note :id \"n1\" :anchors ((\"2011-12-07\" 390)) :text \"Look\")")
  "The lines of an analysis's file, with a comment among its figures.")

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every test of abcd.  Returns T if all pass."
  (let ((results (fiveam:run 'fin-chart)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.fin-chart.test))
                  (string (find-symbol (string-upcase name) :seed.fin-chart.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.fin-chart.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
