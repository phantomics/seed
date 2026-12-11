;;;; modes.lisp
;;;;
;;;; Mode tables: a mode declares its operations once (SEED-D56) and lays
;;;; them out in matrices — the directions or the triggers across, slot sets
;;;; down (SEED-D52) — one layout for each number of slots a device may have.
;;;; A trigger's cell names an intention (SEED-D51).

(in-package #:seed.keys)

(defstruct (keymode (:constructor %make-keymode))
  name doc
  (opaque nil)       ; swallows presses it does not bind (SEED-D69)
  (local nil)        ; pushed and popped by the client (SEED-D69)
  (reported t)       ; reported to the server while it is on the stack
  (operations nil)   ; plists (:name :label :description :arguments :group)
  (layouts nil))     ; (slots . cells), each cell (slot-set term operation)

(defun keymode-opaque-p (keymode)
  "True if KEYMODE swallows the presses it does not bind, rather than pass
   them down the stack (SEED-D69)."
  (and (keymode-opaque (find-keymode keymode)) t))

(defun keymode-local-p (keymode)
  "True if the client pushes and pops KEYMODE itself, reporting the change
   to the server (SEED-D69)."
  (and (keymode-local (find-keymode keymode)) t))

(defun keymode-reported-p (keymode)
  "True if KEYMODE, while on the stack, is reported to the server with each
   request.  Only a local mode may go unreported, as one that needs nothing
   from the server until it ends, and that a reload should end rather than
   restore (SEED-0022, SEED-D116)."
  (and (keymode-reported (find-keymode keymode)) t))

(defvar *keymodes* (make-hash-table)
  "The modes defined, by name.")

(defun find-keymode (name)
  "The mode named NAME, or NAME itself if it is one."
  (if (keymode-p name)
      name
      (or (gethash name *keymodes*)
          (keys-error "no mode is named ~s" name))))

(defun register-keymode (keymode)
  (setf (gethash (keymode-name keymode) *keymodes*) keymode))

(defun parse-operation (spec)
  "An operation's declaration, (NAME LABEL DESCRIPTION &key ARGUMENTS
   GROUP), as a plist."
  (destructuring-bind (name label description &key arguments group) spec
    (unless (keywordp name)
      (keys-error "the operation ~s is not named by a keyword" name))
    (list :name name :label label :description description
          :arguments arguments :group group)))

(defun cell-operation (cell)
  "The operation a cell names, as a list of the operation and its
   arguments."
  (if (consp cell) cell (list cell)))

(defun parse-matrix (clause family layout-slots operations mode)
  "The cells of the matrix CLAUSE, of FAMILY, in a layout for LAYOUT-SLOTS
   slots, checked against the declared OPERATIONS."
  (let ((what (format nil "~(~a~) of the mode ~s's layout for ~d slots"
                      family mode layout-slots))
        (heads nil) (cells nil))
    (multiple-value-bind (terms rows)
        (parse-grid clause (if (eq family :directions) +directions+ +triggers+) what)
      (dolist (row rows)
        (destructuring-bind (head &rest row-cells) row
          (unless (listp head)
            (keys-error "the ~a has a row headed ~s, which is not a list of slots" what head))
          (dolist (slot head)
            (unless (slot-rank slot)
              (keys-error "the ~a has a row headed by ~s, which is not a slot" what slot))
            (when (> (slot-rank slot) layout-slots)
              (keys-error "the ~a has a row needing the slot ~s" what slot)))
          (let ((head (sort-slots head)))
            (when (member head heads :test #'equal)
              (keys-error "the ~a has two rows headed ~s" what head))
            (push head heads)
            (flet ((add (term cell)
                     (unless (empty-cell-p cell)
                       (let ((operation (cell-operation cell)))
                         (unless (find (first operation) operations
                                       :key (lambda (o) (getf o :name)))
                           (keys-error "the ~a names the operation ~s, which the mode does not declare"
                                       what (first operation)))
                         (push (list head term operation) cells)))))
              (cond ((and (= 1 (length row-cells)) (> (length terms) 1))
                     ;; One cell: its operation for every column, with the
                     ;; column's term as argument (SEED-D52).
                     (let ((cell (first row-cells)))
                       (dolist (term terms)
                         (add term (if (empty-cell-p cell) cell (list cell term))))))
                    ((= (length row-cells) (length terms))
                     (loop :for term :in terms :for cell :in row-cells :do (add term cell)))
                    (t (keys-error "the ~a has a row headed ~s with ~d cells for ~d columns"
                                   what head (length row-cells) (length terms)))))))))
    (nreverse cells)))

(defun keymode-from-spec (name doc &rest clauses)
  "The mode NAME, from CLAUSES as DEFKEYMODE takes them: (:opaque t),
   (:local t), (:reported nil) for a local mode, (:operations SPEC ...),
   and (:layout SLOTS MATRIX ...), each matrix a :directions or :triggers
   grid.  Checked as SEED-D58 requires."
  (let ((opaque nil) (local nil) (reported t) (operations nil) (layouts nil))
    (dolist (clause clauses)
      (when (eq (first clause) :operations)
        (setf operations (append operations (mapcar #'parse-operation (rest clause))))))
    (dolist (clause clauses)
      (case (first clause)
        (:opaque (setf opaque (second clause)))
        (:local (setf local (second clause)))
        (:reported (setf reported (second clause)))
        (:operations)
        (:layout
         (destructuring-bind (slots &rest matrices) (rest clause)
           (unless (and (integerp slots) (<= 0 slots (length +slots+)))
             (keys-error "the mode ~s has a layout for ~s slots" name slots))
           (when (assoc slots layouts)
             (keys-error "the mode ~s has two layouts for ~d slots" name slots))
           (push (cons slots
                       (loop :for matrix :in matrices
                             :append (if (member (first matrix) '(:directions :triggers))
                                         (parse-matrix matrix (first matrix) slots operations name)
                                         (keys-error "the mode ~s's layout has a clause ~s it does not know"
                                                     name (first matrix)))))
                 layouts)))
        (t (keys-error "the mode ~s has a clause ~s it does not know" name (first clause)))))
    (unless (or reported local)
      (keys-error "the mode ~s goes unreported, which only a local mode may" name))
    (%make-keymode :name name :doc doc :opaque opaque :local local :reported reported
                   :operations operations
                   :layouts (sort layouts #'< :key #'car))))

(defmacro defkeymode (name doc &body clauses)
  "Define the mode NAME (SEED-D52, SEED-D56): its operations, and its
   layouts, each two matrices laid out as code charts:

     (defkeymode form-tree \"...\"
       (:operations (:move \"Move\" \"...\" :arguments (:direction)) ...)
       (:layout 2
        (:directions
         (_        :left  :right  :up                :down)
         (()       :move)
         ((:beta)  _      _       (:bank :previous)  (:bank :next)))
        (:triggers ...)))"
  `(register-keymode
    (keymode-from-spec ',name ,doc ,@(mapcar (lambda (clause) `',clause) clauses))))

;;; Lookups

(defun keymode-layout (keymode slots)
  "The slot count and cells of the layout KEYMODE uses on a device with
   SLOTS slots: the one with the most slots the device can supply, or else
   the smallest, without the rows needing slots the device lacks
   (SEED-D56)."
  (let ((fitting (remove-if (lambda (layout) (> (car layout) slots)) (keymode-layouts keymode))))
    (if fitting
        (let ((layout (first (last fitting))))
          (values (cdr layout) (car layout)))
        (let ((layout (first (keymode-layouts keymode))))
          (values (remove-if (lambda (cell)
                               (some (lambda (slot) (> (slot-rank slot) slots)) (first cell)))
                             (cdr layout))
                  (car layout))))))

(defun term-form-parts (form)
  "The slots and term of FORM: a term, or (SLOT ... TERM)."
  (if (consp form)
      (values (sort-slots (butlast form)) (first (last form)))
      (values nil form)))

(defun mode-operation (keymode form &key (slots (length +slots+)))
  "The operation KEYMODE's layout for a device with SLOTS slots gives FORM,
   a term or (SLOT ... TERM), as a list of the operation and its arguments;
   or NIL if no cell binds it."
  (multiple-value-bind (slot-set term) (term-form-parts form)
    (loop :for (head cell-term operation) :in (keymode-layout (find-keymode keymode) slots)
          :when (and (equal head slot-set) (eq cell-term term))
            :return operation)))

(defun operation-presses (keymode operation vocabulary &key enable slots)
  "The presses that perform OPERATION in KEYMODE on VOCABULARY's device:
   each cell naming it, with the vocabulary's controls for its term and
   modifiers for its slots.  SLOTS defaults to those the device supplies."
  (let* ((keymode (find-keymode keymode))
         (vocabulary (find-vocabulary vocabulary))
         (slots (or slots (vocabulary-slot-count vocabulary :enable enable))))
    (loop :for (head term cell-operation) :in (keymode-layout keymode slots)
          :when (equal cell-operation operation)
            :append (let ((modifiers (loop :for slot :in head
                                           :collect (or (slot-modifier vocabulary slot :enable enable)
                                                        (return nil)))))
                      (when (= (length modifiers) (length head))
                        (loop :for control :in (term-presses vocabulary term :enable enable)
                              :collect (multiple-value-bind (control-modifiers key)
                                           (control-parts vocabulary control)
                                         (if (vocabulary-keys vocabulary)
                                             (parts-press (append modifiers control-modifiers) key)
                                             (append modifiers control-modifiers (list key))))))))))

(defun resolve-press (vocabulary press &key enable)
  "Resolve PRESS by the rule of SEED-D67, returning its plane and form: if
   it is a control of VOCABULARY in an enabled alias set, :ABSTRACT and its
   term with the slots of its modifiers; otherwise :KEYBOARD and the press,
   canonical, for the key tables."
  (let ((term (press-term vocabulary press :enable enable)))
    (if term
        (values :abstract term)
        (values :keyboard (canonical-press press)))))
