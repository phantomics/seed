;;;; test/helpers.lisp
;;;;
;;;; Shared test infrastructure for seed.app.fin-chart: the suite hierarchy,
;;;; a reading of systems' dependencies, and the test runners.

(in-package #:seed.app.fin-chart.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite app.fin-chart :description "All seed.app.fin-chart tests")

(def-suite fc-system :in app.fin-chart
  :description "The system: its place among Seed's layers")

(def-suite fc-time :in app.fin-chart
  :description "Times as figures store them: ISO 8601 text, read into milliseconds")

(def-suite fc-definitions :in app.fin-chart
  :description "Figure definitions: their clauses, their language, and the checks made when they are made")

(def-suite fc-figures :in app.fin-chart
  :description "Figures read as data and checked against their definitions, and their stored forms")

(def-suite fc-geometry :in app.fin-chart
  :description "The evaluator: the geometry each preset derives from its anchors")

(def-suite fc-series :in app.fin-chart
  :description "Series of bars read from CSV")

;;; -----------------------------------------------------------------------
;;; Helpers
;;; -----------------------------------------------------------------------

(defmacro with-clean-figures (() &body body)
  "Run BODY with a registry of figure definitions of its own, holding the
   presets, so that the definitions BODY makes leave no trace."
  `(let ((*chart-figures* (let ((copy (make-hash-table)))
                            (maphash (lambda (name definition)
                                       (setf (gethash name copy) definition))
                                     *chart-figures*)
                            copy)))
     ,@body))

(defun ms (text)
  "The time TEXT states, in milliseconds since the Unix epoch."
  (or (parse-time text) (error "~s is not a time." text)))

(defun near (a b &optional (tolerance 1d-9))
  "True if the numbers A and B differ by no more than TOLERANCE of the
   larger, or by no more than TOLERANCE where both are small."
  (<= (abs (- a b)) (* tolerance (max 1 (abs a) (abs b)))))

(defun point-near (a b)
  "True if the points A and B, each a list of a time and a value, are near."
  (and (near (first a) (first b)) (near (second a) (second b))))

(defun shapes-of (kind shapes)
  "The SHAPES whose kind is KIND."
  (remove kind shapes :key #'first :test-not #'eq))

(defun dependency-name (dependency)
  "The name of the system DEPENDENCY, an entry of a :depends-on list, or NIL
   for a module the implementation provides."
  (cond ((or (stringp dependency) (symbolp dependency))
         (asdf:coerce-name dependency))
        ((and (consp dependency) (eq :version (first dependency)))
         (dependency-name (second dependency)))
        ((and (consp dependency) (eq :feature (first dependency)))
         (dependency-name (third dependency)))))

(defun system-dependencies (name)
  "The names of every system the system NAME depends on, directly or
   through others."
  (let ((seen '()))
    (labels ((walk (system-name)
               (dolist (dependency (asdf:system-depends-on (asdf:find-system system-name)))
                 (let ((dependency-name (dependency-name dependency)))
                   (when (and dependency-name (not (member dependency-name seen :test #'string=)))
                     (push dependency-name seen)
                     (walk dependency-name))))))
      (walk name))
    seen))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every seed.app.fin-chart test.  Returns T if all pass."
  (let ((results (fiveam:run 'app.fin-chart)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.app.fin-chart.test))
                  (string (find-symbol (string-upcase name) :seed.app.fin-chart.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.app.fin-chart.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
