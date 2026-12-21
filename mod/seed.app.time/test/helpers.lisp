;;;; test/helpers.lisp
;;;;
;;;; Shared test infrastructure for seed.app.time: the suite hierarchy, a
;;;; reading of systems' dependencies, and the test runners.

(in-package #:seed.app.time.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite app.time :description "All seed.app.time tests")

;; The suites.

(def-suite time-system :in app.time
  :description "The library: its place among Seed's layers")

(def-suite time-iso :in app.time
  :description "Times as ISO 8601 text, read into milliseconds and written back")

;;; -----------------------------------------------------------------------
;;; Systems' dependencies
;;; -----------------------------------------------------------------------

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
  "Run every seed.app.time test.  Returns T if all pass."
  (let ((results (fiveam:run 'app.time)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.app.time.test))
                  (string (find-symbol (string-upcase name) :seed.app.time.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.app.time.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
