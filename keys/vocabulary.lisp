;;;; vocabulary.lisp
;;;;
;;;; Vocabulary tables (SEED-D50): a device's controls for each direction,
;;;; trigger, modifier slot and universal command, in alias sets that may be
;;;; on or off.  A vocabulary is also its device's profile.

(in-package #:seed.keys)

(defstruct (vocabulary (:constructor %make-vocabulary))
  name doc
  (keys nil)      ; whether the device has a keyboard's keys
  (off nil)       ; alias sets off until enabled
  (columns nil)   ; plist of family to the terms its header names
  (entries nil)   ; (family set term control), in table order
  (slots nil))    ; (set slot modifier), in table order

(defvar *vocabularies* (make-hash-table)
  "The vocabularies defined, by name.")

(defun find-vocabulary (name)
  "The vocabulary named NAME, or NAME itself if it is one."
  (if (vocabulary-p name)
      name
      (or (gethash name *vocabularies*)
          (keys-error "no vocabulary is named ~s" name))))

(defun register-vocabulary (vocabulary)
  (setf (gethash (vocabulary-name vocabulary) *vocabularies*) vocabulary))

(defun vocabulary-control (keys control)
  "CONTROL, a cell's control, canonical: in the notation for a keyboard
   (KEYS), as a keyword otherwise."
  (cond (keys (canonical-press control))
        ((keywordp control) control)
        (t (keys-error "~s is not a control" control))))

(defun vocabulary-from-spec (name doc &rest clauses)
  "The vocabulary NAME, from CLAUSES as DEFVOCABULARY takes them: options —
   (:keys t) for a device with a keyboard's keys, (:off SET ...) for alias
   sets off until enabled — and the sub-tables :directions, :triggers,
   :slots and :commands.  Checked as SEED-D58 requires."
  (let ((keys nil) (off nil) (columns nil) (entries nil) (slots nil))
    (dolist (clause clauses)
      (case (first clause)
        (:keys (setf keys (second clause)))
        (:off (setf off (append off (rest clause))))
        ((:directions :triggers :commands :slots)
         (let ((family (first clause)))
           (multiple-value-bind (terms rows)
               (parse-grid clause (ecase family
                                    (:directions +directions+) (:triggers +triggers+)
                                    (:commands +commands+) (:slots +slots+))
                           (format nil "~(~a~) of the vocabulary ~s" family name))
             (setf (getf columns family) terms)
             (dolist (row rows)
               (destructuring-bind (set &rest cells) row
                 (unless (= (length cells) (length terms))
                   (keys-error "the row ~s of the vocabulary ~s's ~(~a~) has ~d cells for ~d columns"
                               set name family (length cells) (length terms)))
                 (loop :for term :in terms
                       :for cell :in cells
                       :unless (empty-cell-p cell)
                         :do (if (eq family :slots)
                                 (progn
                                   (when (and keys (not (member cell (remove :mod +modifiers+))))
                                     (keys-error "the slot ~s of the vocabulary ~s is given ~s, which is not a modifier"
                                                 term name cell))
                                   (push (list set term cell) slots))
                                 (push (list family set term (vocabulary-control keys cell))
                                       entries))))))))
        (t (keys-error "the vocabulary ~s has a clause ~s it does not know" name (first clause)))))
    (let ((vocabulary (%make-vocabulary :name name :doc doc :keys keys :off off
                                        :columns columns :entries (nreverse entries)
                                        :slots (nreverse slots))))
      (check-vocabulary vocabulary)
      vocabulary)))

(defun check-vocabulary (vocabulary)
  "Signal a KEYS-ERROR if two cells of VOCABULARY bind one control, or if
   it does not bind both universal commands in alias sets that are on —
   the menu by a control that is not printable, so that every operation
   stays reachable when printable keys are turned off (SEED-D62)."
  (let ((seen (make-hash-table :test #'equal)))
    (loop :for (nil set term control) :in (vocabulary-entries vocabulary)
          :for other := (gethash control seen)
          :do (when other
                (keys-error "the vocabulary ~s binds ~s to both ~s and ~s"
                            (vocabulary-name vocabulary) control other term))
              (setf (gethash control seen) term)))
  (let ((slots-of (make-hash-table)))
    (loop :for (nil slot modifier) :in (vocabulary-slots vocabulary)
          :do (pushnew slot (gethash modifier slots-of)))
    (maphash (lambda (modifier slots)
               (when (rest slots)
                 (keys-error "the vocabulary ~s gives ~s to more than one slot"
                             (vocabulary-name vocabulary) modifier)))
             slots-of))
  (flet ((bound-p (command &optional not-printable)
           (loop :for (family set term control) :in (vocabulary-entries vocabulary)
                 :thereis (and (eq family :commands) (eq term command)
                               (not (member set (vocabulary-off vocabulary)))
                               (or (not not-printable) (not (characterp control)))))))
    (unless (bound-p :menu (vocabulary-keys vocabulary))
      (keys-error "the vocabulary ~s does not bind :menu~:[~; to a key that is not printable~]"
                  (vocabulary-name vocabulary) (vocabulary-keys vocabulary)))
    (unless (bound-p :exit-mode)
      (keys-error "the vocabulary ~s does not bind :exit-mode" (vocabulary-name vocabulary)))))

(defmacro defvocabulary (name doc &body clauses)
  "Define the vocabulary NAME (SEED-D50).  Its CLAUSES are options and
   sub-tables, laid out as code charts:

     (defvocabulary keyboard \"...\"
       (:keys t) (:off :vi)
       (:directions
        (_        :left  :right  :up  :down)
        (:arrows  :left  :right  :up  :down)
        (:vi      #\\h    #\\l     #\\k  #\\j))
       ...)"
  `(register-vocabulary
    (vocabulary-from-spec ',name ,doc ,@(mapcar (lambda (clause) `',clause) clauses))))

;;; Lookups

(defun set-enabled-p (vocabulary set enable)
  (or (member set enable) (not (member set (vocabulary-off vocabulary)))))

(defun modifier-slot (vocabulary modifier &key enable)
  "The slot VOCABULARY gives MODIFIER in its enabled alias sets, or NIL."
  (loop :for (set slot control) :in (vocabulary-slots vocabulary)
        :when (and (eq control modifier) (set-enabled-p vocabulary set enable))
          :return slot))

(defun slot-modifier (vocabulary slot &key enable)
  "The modifier VOCABULARY gives SLOT in its enabled alias sets, or NIL."
  (loop :for (set name control) :in (vocabulary-slots vocabulary)
        :when (and (eq name slot) (set-enabled-p vocabulary set enable))
          :return control))

(defun control-parts (vocabulary control)
  "The modifiers and key of CONTROL in VOCABULARY's notation."
  (if (vocabulary-keys vocabulary)
      (press-parts control)
      (if (consp control)
          (values (butlast control) (first (last control)))
          (values nil control))))

(defun press-term (vocabulary press &key enable)
  "The term PRESS gives in VOCABULARY, with the slots of the modifiers it
   adds to its control, as (SLOT ... TERM) in rank order, or the term alone;
   or NIL if PRESS is not one of the vocabulary's controls in an enabled
   alias set, or adds a modifier that has no slot (SEED-D67).  ENABLE lists
   alias sets to enable beyond those on by default."
  (let* ((vocabulary (find-vocabulary vocabulary))
         (press (vocabulary-control (vocabulary-keys vocabulary) press)))
    (unless (vectorp press)
      (multiple-value-bind (modifiers key) (control-parts vocabulary press)
        (let ((best nil) (best-modifiers nil))
          (loop :for (nil set term control) :in (vocabulary-entries vocabulary)
                :when (set-enabled-p vocabulary set enable)
                  :do (multiple-value-bind (cell-modifiers cell-key)
                          (control-parts vocabulary control)
                        (when (and (eql key cell-key)
                                   (subsetp cell-modifiers modifiers)
                                   (or (null best) (> (length cell-modifiers) (length best-modifiers))))
                          (setf best term best-modifiers cell-modifiers))))
          (when best
            (let ((slots (loop :for modifier :in (set-difference modifiers best-modifiers)
                               :collect (or (modifier-slot vocabulary modifier :enable enable)
                                            (return-from press-term nil)))))
              (if slots
                  (append (sort-slots slots) (list best))
                  best))))))))

(defun term-presses (vocabulary term &key enable)
  "The controls that give TERM in VOCABULARY's enabled alias sets, in the
   table's order."
  (let ((vocabulary (find-vocabulary vocabulary)))
    (loop :for (nil set name control) :in (vocabulary-entries vocabulary)
          :when (and (eq name term) (set-enabled-p vocabulary set enable))
            :collect control)))

(defun vocabulary-slot-count (vocabulary &key enable)
  "How many slots VOCABULARY's enabled alias sets supply."
  (count-if (lambda (slot) (slot-modifier vocabulary slot :enable enable)) +slots+))

(defun vocabulary-profile (vocabulary &key enable)
  "VOCABULARY's device profile (SEED-D50): a plist of how many slots it
   supplies, whether it has a keyboard's keys, and the directions, triggers
   and commands its sub-tables name."
  (let ((vocabulary (find-vocabulary vocabulary)))
    (list :slots (vocabulary-slot-count vocabulary :enable enable)
          :keys (vocabulary-keys vocabulary)
          :directions (getf (vocabulary-columns vocabulary) :directions)
          :triggers (getf (vocabulary-columns vocabulary) :triggers)
          :commands (getf (vocabulary-columns vocabulary) :commands))))

(defun printable-alias-sets (vocabulary)
  "The alias sets of VOCABULARY whose every control is a printable
   character, in the order they first appear: those a person must be able
   to turn off or remap (SEED-D62)."
  (let ((vocabulary (find-vocabulary vocabulary)) (sets nil))
    (loop :for (nil set) :in (vocabulary-entries vocabulary)
          :do (pushnew set sets))
    (remove-if-not (lambda (set)
                     (every (lambda (entry)
                              (or (not (eq set (second entry))) (characterp (fourth entry))))
                            (vocabulary-entries vocabulary)))
                   (nreverse sets))))
