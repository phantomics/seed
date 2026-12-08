;;;; test/helpers-keys.lisp
;;;;
;;;; Shared infrastructure for the keys tests: the suite hierarchy, small
;;;; tables to test against, and the test runners.

(in-package #:seed.keys.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite keys :description "All tests of the keys system")

(def-suite keys-notation   :in keys :description "Reading and canonicalising keys, chords and sequences")
(def-suite keys-vocabulary :in keys :description "Vocabulary tables: their checks, terms and presses")
(def-suite keys-modes      :in keys :description "Mode tables: their checks, layouts and operations")
(def-suite keys-resolution :in keys :description "The rule that resolves a press to a plane")
(def-suite keys-manifest   :in keys :description "Mode manifests, as JSON for a client")
(def-suite keys-standard   :in keys :description "The keyboard's vocabulary and the standard modes")

;;; -----------------------------------------------------------------------
;;; Tables to test against
;;; -----------------------------------------------------------------------

(defun test-vocabulary (&rest replacing)
  "A small keyboard vocabulary, with sub-tables in REPLACING, a plist of
   sub-table names to clauses, used in place of its own."
  (let ((clauses
          (list (list :directions
                      '(_      :left  :right  :up  :down)
                      '(:arrows :left :right  :up  :down)
                      '(:vi    #\h    #\l     #\k  #\j))
                (list :triggers
                      '(_      :primary :secondary :cross :anti)
                      '(:keys  :enter   :space     :tab   :escape))
                (list :slots
                      '(_      :alpha  :beta     :gamma)
                      '(:keys  :shift  :control  :meta))
                (list :commands
                      '(_      :menu           :exit-mode)
                      '(:keys  :context-menu   _)
                      '(:letters _             #\a)))))
    (apply #'vocabulary-from-spec 'test "A test vocabulary."
           '(:keys t) '(:off :vi)
           (loop :for clause :in clauses
                 :collect (or (getf replacing (first clause)) clause)))))

(defun test-mode (&rest extra)
  "A small mode, with EXTRA clauses appended."
  (apply #'keymode-from-spec 'test-mode "A test mode."
         '(:operations
           (:move    "Move"    "Move the point." :arguments (:direction))
           (:bank    "Bank"    "Move along the pane's row." :arguments ((:previous :next)))
           (:engage  "Engage"  "Engage the node at the point.")
           (:cancel  "Cancel"  "Cancel, or leave the mode."))
         '(:layout 2
           (:directions
            (_        :left :right :up               :down)
            (()       :move)
            ((:beta)  _     _      (:bank :previous) (:bank :next)))
           (:triggers
            (_        :primary :secondary :cross :anti)
            (()       :engage  _          _      :cancel)))
         extra))

(defun spreadsheet-mode ()
  "Appendix C's spreadsheet mode, with a three-slot and a two-slot layout."
  (keymode-from-spec 'spreadsheet "A spreadsheet's navigation."
   '(:operations
     (:move "Move" "" :arguments (:direction))
     (:extend "Extend" "" :arguments (:direction))
     (:jump "Jump" "" :arguments (:direction))
     (:extend-jump "Extend to edge" "" :arguments (:direction))
     (:shift-cells "Shift cells" "" :arguments (:direction)))
   '(:layout 3
     (:directions
      (_               :left :right :up :down)
      (()              :move)
      ((:alpha)        :extend)
      ((:beta)         :jump)
      ((:alpha :beta)  :extend-jump)
      ((:gamma)        :shift-cells)))
   '(:layout 2
     (:directions
      (_               :left :right :up :down)
      (()              :move)
      ((:alpha)        :extend)
      ((:beta)         :jump)
      ((:alpha :beta)  :shift-cells)))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every keys test.  Returns T if all pass."
  (let ((results (fiveam:run 'keys)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.keys.test))
                  (string (find-symbol (string-upcase name) :seed.keys.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.keys.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
