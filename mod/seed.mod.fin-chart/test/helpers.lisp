;;;; test/helpers.lisp
;;;;
;;;; Shared test infrastructure for seed.mod.fin-chart: the suite hierarchy,
;;;; a registry of figure definitions of a test's own, the fixtures of the
;;;; agreement tests and the running of Node, and the test runners.

(in-package #:seed.mod.fin-chart.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite mod.fin-chart :description "All seed.mod.fin-chart tests")

(def-suite fc-system :in mod.fin-chart
  :description "The system: its place among Seed's layers")

(def-suite fc-compile :in mod.fin-chart
  :description "Compiling figure definitions to KLineChart's overlay templates")

(def-suite fc-client :in mod.fin-chart
  :description "The chart in the browser's client: KLineChart pinned, the add-on's assets, and a chart's data")

(def-suite fc-form :in mod.fin-chart
  :description "The properties form derived from a figure's definition, and the figure a submission gives back")

(def-suite fc-node-slow :in mod.fin-chart
  :description "The compiled templates and the chart component run in Node (excluded by :skip-slow)")

;;; -----------------------------------------------------------------------
;;; Fixtures
;;; -----------------------------------------------------------------------

(defmacro with-clean-figures (() &body body)
  "Run BODY with a registry of figure definitions of its own, holding the
   presets, so that the definitions BODY makes leave no trace."
  `(let ((seed.app.fin-chart:*chart-figures*
           (let ((copy (make-hash-table)))
             (maphash (lambda (name definition) (setf (gethash name copy) definition))
                      seed.app.fin-chart:*chart-figures*)
             copy)))
     ,@body))

(defun node-directory ()
  "The directory of the Node tests of the compiled templates."
  (asdf:system-relative-pathname :seed.mod.fin-chart.test "node/"))

(defun object (&rest keys-and-values)
  "A hash table of KEYS-AND-VALUES, which JSON writes as an object."
  (let ((table (make-hash-table :test #'equal)))
    (loop :for (key value) :on keys-and-values :by #'cddr
          :do (setf (gethash key table) value))
    table))

(defun client-number (number)
  "NUMBER, exact, as the double float the client computes with."
  (float number 1d0))

(defun client-point (point precision)
  "POINT, a time and a value in units of PRECISION, as the client has it: a
   time in milliseconds and the value as a decimal, both double floats."
  (vector (client-number (first point))
          (client-number (/ (second point) (expt 10 precision)))))

(defun client-shape (shape precision)
  "SHAPE, as the evaluator derives it, as the client's shapes function
   derives it: an object of its kind, points, extension, text, and a
   label's ratio, value and time."
  (destructuring-bind (kind &rest plist) shape
    (let ((object (object "kind" (string-downcase (symbol-name kind)))))
      (loop :for (key value) :on plist :by #'cddr
            :do (setf (gethash (string-downcase (symbol-name key)) object)
                      (case key
                        ((:from :to :at :centre :through) (client-point value precision))
                        (:extend (string-downcase (symbol-name value)))
                        (:value (client-number (/ value (expt 10 precision))))
                        ((:ratio :time) (client-number value))
                        (t value))))
      object)))

(defun client-parameters (figure)
  "FIGURE's parameters, as the client takes them."
  (let ((object (object)))
    (loop :for parameter :in (seed.app.fin-chart:definition-parameters
                              (seed.app.fin-chart:figure-definition figure))
          :for key := (seed.app.fin-chart:parameter-key parameter)
          :do (setf (gethash (client-key key) object)
                    (let ((value (client-parameter-value parameter
                                                         (seed.app.fin-chart:figure-parameter figure key))))
                      (if (listp value) (coerce value 'vector) value))))
    object))

(defun agreement-case (form precision)
  "The case of the agreement tests for the figure FORM, read at PRECISION:
   its template's name, its points and parameters as the client has them,
   and the shapes the evaluator derives, as the client should derive them."
  (let ((figure (seed.app.fin-chart:read-figure form :precision precision)))
    (object "template" (template-name (seed.app.fin-chart:figure-definition figure))
            "points" (map 'vector (lambda (point) (client-point point precision))
                          (seed.app.fin-chart:figure-anchors figure))
            "params" (client-parameters figure)
            "expected" (map 'vector (lambda (shape) (client-shape shape precision))
                            (seed.app.fin-chart:evaluate-figure figure)))))

(defun write-node-fixtures (definitions cases)
  "Write, into the Node tests' fixtures, the script of the templates of
   DEFINITIONS, the script of the chart component, and CASES, the cases of
   the agreement tests, as JSON."
  (let ((directory (merge-pathnames "fixtures/" (node-directory))))
    (ensure-directories-exist directory)
    (with-open-file (out (merge-pathnames "templates.js" directory)
                         :direction :output :if-exists :supersede :external-format :utf-8)
      (write-string (figure-templates-script :klinechart definitions) out))
    (with-open-file (out (merge-pathnames "component.js" directory)
                         :direction :output :if-exists :supersede :external-format :utf-8)
      (write-string (chart-component-script) out))
    (with-open-file (out (merge-pathnames "cases.json" directory)
                         :direction :output :if-exists :supersede :external-format :utf-8)
      (com.inuoe.jzon:stringify (coerce cases 'vector) :stream out :pretty t))
    directory))

(defparameter *node-timeout* 120
  "How many seconds the Node tests may run before they are stopped.")

(defun run-node-tests ()
  "Run the Node tests of the compiled templates and of the chart component,
   stopping them if they run
   longer than *NODE-TIMEOUT* seconds.  Return two values: true if they
   pass, and Node's report, or an explanation when Node cannot be run or
   the tests overran."
  (uiop:with-temporary-file (:pathname report :keep nil)
    (handler-case
        (let ((process (uiop:launch-program (list "node" "--test" "templates.test.js" "component.test.js")
                                            :directory (node-directory)
                                            :output report :if-output-exists :supersede
                                            :error-output :output))
              (deadline (+ (get-universal-time) *node-timeout*)))
          (unwind-protect
               (progn
                 (loop :while (and (uiop:process-alive-p process)
                                   (< (get-universal-time) deadline))
                       :do (sleep 0.2))
                 (if (uiop:process-alive-p process)
                     (values nil (format nil "The Node tests ran longer than ~d seconds, and were stopped.~%~a"
                                         *node-timeout* (uiop:read-file-string report)))
                     (values (zerop (uiop:wait-process process))
                             (uiop:read-file-string report))))
            (when (uiop:process-alive-p process)
              (uiop:terminate-process process :urgent t)
              (uiop:wait-process process))))
      (error (condition)
        (values nil (format nil "Node could not be run (is node on the PATH?): ~a" condition))))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests (&key skip-slow)
  "Run every seed.mod.fin-chart test, or, with SKIP-SLOW, those that do not
   run Node.  Returns T if all pass."
  (let ((results (if skip-slow
                     (append (fiveam:run 'fc-system) (fiveam:run 'fc-compile) (fiveam:run 'fc-client))
                     (fiveam:run 'mod.fin-chart))))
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
