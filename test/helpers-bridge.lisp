;;;; test/helpers-bridge.lisp
;;;;
;;;; Shared infrastructure for the bridge tests: the suite hierarchy, test
;;;; classes defined with Classic's metaclass, their lenses, and the test
;;;; runners.

(in-package #:seed.bridge.classic.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite bridge :description "All tests of the Classic→fx bridge")

(def-suite bridge-lens   :in bridge :description "Finding the lens for a class and purpose")
(def-suite bridge-fields :in bridge :description "Generating fields from a lens and an instance")

;;; -----------------------------------------------------------------------
;;; Test classes
;;; -----------------------------------------------------------------------

;;; One slot of each kind the bridge maps, with Classic's slot options.

(defclass test-work ()
  ((headline     :initarg :headline :initform nil
                 :persistence :triple :slot-type (or null string))
   (keywords     :initarg :keywords :initform nil
                 :persistence :triple :slot-type (or null list))
   (subjects     :initarg :subjects :initform nil
                 :persistence :triple)
   (date-created :initarg :date-created :initform nil
                 :persistence :triple :slot-type (or null local-time:timestamp))
   (author       :initarg :author :initform nil
                 :persistence :relation :slot-type (or null string))
   (word-count   :initarg :word-count :initform nil
                 :persistence :derived)
   (body         :initarg :body :initform nil
                 :persistence :blob :format :markdown :slot-type (or null string))
   (summary      :initarg :summary
                 :persistence :triple :slot-type (or null string)))
  (:metaclass classic:classic-class))

(defclass test-article (test-work)
  ()
  (:metaclass classic:classic-class))

(defclass test-other ()
  ((headline :initarg :headline :initform nil :persistence :triple))
  (:metaclass classic:classic-class))

(defun test-article (&rest initargs)
  "A test article, with INITARGS."
  (apply #'make-instance 'test-article initargs))

(defun lens (&rest properties)
  "A :metadata lens for test-work with PROPERTIES."
  (list :class 'test-work :purpose :metadata :properties properties))

;;; -----------------------------------------------------------------------
;;; Helpers
;;; -----------------------------------------------------------------------

(defun field-named (fields name)
  "The generated field named NAME among FIELDS."
  (find name fields :key #'mfn-name))

(defun generated (properties instance &rest keys)
  "The fields the bridge generates for INSTANCE from a lens with
   PROPERTIES, with KEYS for LENS-FIELDS."
  (apply #'lens-fields (apply #'lens properties) instance keys))

(defun render (manifestation)
  "MANIFESTATION rendered for the web, as a Spinneret tree."
  (seed.modulate2:generate (make-instance 'seed.modulate::uim-web) manifestation))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every bridge test.  Returns T if all pass."
  (let ((results (fiveam:run 'bridge)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.bridge.classic.test))
                  (string (find-symbol (string-upcase name) :seed.bridge.classic.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.bridge.classic.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
