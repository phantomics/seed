;;;; definition.lisp
;;;;
;;;; Figure definitions (SEED-D132, SEED-D133): a figure's anchors, its
;;;; parameters, and the geometry it derives from them, in a small language
;;;; that both the evaluator in Lisp and the compilers for chart libraries
;;;; read.  A definition is checked when it is made, so that an error is
;;;; reported in the figure's terms, not when it is drawn.
;;;;
;;;; The language's forms, each deriving geometry in data space — times and
;;;; values — from anchors (A, B, C stand for anchors' names):
;;;;
;;;;   (segment A B :extend E)      the segment from A to B, extended to the
;;;;                                left, the right or both, or neither
;;;;   (level :value A B :extend E :label PARTS)
;;;;                                a level in value, at the ratio between
;;;;                                A's value and B's, over the anchors' span
;;;;                                in time, extended to the right by default
;;;;   (level :time A B :label PARTS)
;;;;                                a level in time, at the ratio between A's
;;;;                                time and B's, across every value
;;;;   (parallel (segment A B) :through C :extend E)
;;;;                                the segment from A to B, moved toward C
;;;;                                by the ratio of its offset from C
;;;;   (circle A :through B)        the circle about A through B, its radius
;;;;                                scaled by the ratio
;;;;   (rectangle A B)              the rectangle with corners at A and B,
;;;;                                its far corner moved toward A by the ratio
;;;;   (text A TEXT)                text at A
;;;;
;;;; The ratio is that of a family (SEED-0012, "Families"): a definition's
;;;; (:family LEVELS FORM ...) clause derives its forms once for each ratio
;;;; of the parameter LEVELS, written as a percentage; outside a family the
;;;; ratio is 100%; ratios are kept as exact rationals, so that 61.8% is
;;;; 309/500 of the way.  E names an extension or a parameter choosing one, TEXT a
;;;; string or a parameter of text, and PARTS lists what a label shows:
;;;; :ratio, :value and :time.  Forms are recognised by their operators'
;;;; names, so a definition may be written in any package.

(in-package #:seed.app.fin-chart)

(define-condition definition-error (error)
  ((name :initarg :name :reader definition-error-name)
   (message :initarg :message :reader definition-error-message))
  (:report (lambda (condition stream)
             (format stream "The chart figure ~(~a~) is not well defined: ~a"
                     (definition-error-name condition) (definition-error-message condition))))
  (:documentation "Signalled when a figure's definition cannot be made as written."))

(defun definition-error (name control &rest arguments)
  (error 'definition-error :name name :message (apply #'format nil control arguments)))

(defparameter +parameter-types+ '(:choice :ratios :text)
  "The types of a figure's parameters: one of a list of options, a list of
   ratios written as percentages, and text.")

(defparameter +extensions+ '(:none :left :right :both)
  "How a segment extends past its ends.")

(defparameter +magnets+ '(:none :weak :strong)
  "How strongly a figure's anchors are drawn to the prices of the bars.")

(defparameter +label-parts+ '(:ratio :value :time)
  "What a label may show.")

(defparameter +reserved-keys+ '("ID" "ANCHORS" "PARAMETERS")
  "The names of a figure's stored form's own keys, which no parameter may
   take: its identifier, its anchors, and the key kept for a reference to
   shared parameters (SEED-DRAFT-finchart-O5).")

;;; -----------------------------------------------------------------------
;;; Parameters
;;; -----------------------------------------------------------------------

(defclass chart-figure-parameter ()
  ((name :initarg :name :reader parameter-name
         :documentation "The symbol naming the parameter in the definition's forms.")
   (key :initarg :key :reader parameter-key
        :documentation "The keyword naming the parameter in a figure's stored form.")
   (type :initarg :type :reader parameter-type
         :documentation "One of +PARAMETER-TYPES+.")
   (options :initarg :options :initform nil :reader parameter-options
            :documentation "For a :CHOICE, the keywords it chooses among.")
   (default :initarg :default :reader parameter-default
            :documentation "The value a figure that does not state the parameter takes; for
                           ratios, a list of exact rationals."))
  (:documentation "A parameter of a figure, which a figure's stored form may state."))

(defun parameter-value-p (parameter value)
  "True if VALUE is a value PARAMETER may take."
  (ecase (parameter-type parameter)
    (:choice (and (member value (parameter-options parameter)) t))
    (:ratios (and (listp value) (every #'realp value)))
    (:text (stringp value))))

(defun make-parameter (name spec)
  "The parameter of the figure NAME that SPEC, from a definition's
   :parameters clause, describes: (SYMBOL TYPE [:options OPTIONS]
   [:default DEFAULT])."
  (unless (and (consp spec) (symbolp (first spec)) (keywordp (second spec)))
    (definition-error name "a parameter is written (name type [:options …] [:default …]), not ~s" spec))
  (destructuring-bind (symbol type &rest keys) spec
    (when (member (symbol-name symbol) +reserved-keys+ :test #'string=)
      (definition-error name "a parameter may not be named ~(~a~), a key of every figure's stored form~
                              ~:[~; or one kept for references to shared parameters (SEED-DRAFT-finchart-O5)~]"
                        symbol (string= "PARAMETERS" (symbol-name symbol))))
    (unless (member type +parameter-types+)
      (definition-error name "the parameter ~(~a~) is of the type ~s, not one of ~{~s~^, ~}"
                        symbol type +parameter-types+))
    (unless (and (evenp (length keys))
                 (loop :for key :in keys :by #'cddr :always (member key '(:options :default))))
      (definition-error name "the parameter ~(~a~) takes :options and :default, not ~s" symbol keys))
    (let ((options (getf keys :options)))
      (when (eq type :choice)
        (unless (and options (listp options) (every #'keywordp options))
          (definition-error name "the choice ~(~a~) needs :options, a list of keywords" symbol)))
      (when (and options (not (eq type :choice)))
        (definition-error name "the parameter ~(~a~) is not a choice, and has no options" symbol))
      (let ((parameter (make-instance 'chart-figure-parameter
                                      :name symbol
                                      :key (intern (symbol-name symbol) :keyword)
                                      :type type
                                      :options options
                                      :default (getf keys :default
                                                     (ecase type
                                                       (:choice (first options))
                                                       (:ratios nil)
                                                       (:text ""))))))
        (unless (parameter-value-p parameter (parameter-default parameter))
          (definition-error name "the default of ~(~a~), ~s, is not a value it may take"
                            symbol (parameter-default parameter)))
        (when (eq type :ratios)
          (setf (slot-value parameter 'default)
                (mapcar #'exact-number (parameter-default parameter))))
        parameter))))

;;; -----------------------------------------------------------------------
;;; Definitions
;;; -----------------------------------------------------------------------

(defclass chart-figure ()
  ((name :initarg :name :reader definition-name
         :documentation "The keyword naming the definition, as a figure's stored form names it.")
   (documentation :initarg :documentation :initform nil :reader definition-documentation)
   (role :initarg :role :initform nil :reader definition-role
         :documentation "The figure's role in a chart, as its AS axis states it (SEED-0012).")
   (anchors :initarg :anchors :reader definition-anchors
            :documentation "The symbols naming the figure's anchors, in order.")
   (parameters :initarg :parameters :initform nil :reader definition-parameters
               :documentation "The figure's parameters, in order.")
   (figures :initarg :figures :initform nil :reader definition-figures
            :documentation "The forms derived once.")
   (families :initarg :families :initform nil :reader definition-families
             :documentation "Each family, a list of the symbol naming its ratios and its forms.")
   (magnet :initarg :magnet :initform :weak :reader definition-magnet
           :documentation "How strongly the anchors are drawn to the bars' prices."))
  (:documentation "A figure's definition: what it is, and what geometry it derives."))

(defun definition-parameter (definition symbol)
  "The parameter of DEFINITION named by SYMBOL in its forms, or NIL."
  (find symbol (definition-parameters definition) :key #'parameter-name))

(defun operator-p (form name)
  "True if FORM is a form of the language whose operator is named NAME."
  (and (consp form) (symbolp (first form)) (string= name (symbol-name (first form)))))

(defun check-form (definition form)
  "Signal a DEFINITION-ERROR unless FORM is a form of the language that
   DEFINITION's anchors and parameters can derive."
  (let ((name (definition-name definition)))
    (labels ((fail (control &rest arguments)
               (apply #'definition-error name control arguments))
             (anchor (symbol)
               (unless (member symbol (definition-anchors definition))
                 (fail "~s in ~s is not one of its anchors, ~{~(~a~)~^, ~}"
                       symbol form (definition-anchors definition))))
             (parameter-of (symbol type)
               (let ((parameter (definition-parameter definition symbol)))
                 (unless (and parameter (eq type (parameter-type parameter)))
                   (fail "~s in ~s is not one of its parameters of the type ~s" symbol form type))
                 parameter))
             (extension (value)
               (cond ((keywordp value)
                      (unless (member value +extensions+)
                        (fail "~s in ~s is not an extension, one of ~{~s~^, ~}"
                              value form +extensions+)))
                     ((symbolp value)
                      (unless (subsetp (parameter-options (parameter-of value :choice)) +extensions+)
                        (fail "the parameter ~(~a~) in ~s chooses among values that are not extensions"
                              value form)))
                     (t (fail "~s in ~s is not an extension" value form))))
             (label (parts)
               (unless (and (listp parts) parts (subsetp parts +label-parts+))
                 (fail "the label ~s in ~s shows parts other than ~{~s~^, ~}"
                       parts form +label-parts+)))
             (keys (keys allowed)
               (unless (and (evenp (length keys))
                            (loop :for key :in keys :by #'cddr :always (member key allowed)))
                 (fail "~s takes ~:[no keys~;~:*~{~s~^, ~}~], not ~s" form allowed keys))))
      (cond ((operator-p form "SEGMENT")
             (destructuring-bind (&optional a b &rest more) (rest form)
               (unless (and a b) (fail "~s names two anchors" form))
               (anchor a) (anchor b)
               (keys more '(:extend))
               (when (getf more :extend) (extension (getf more :extend)))))
            ((operator-p form "LEVEL")
             (destructuring-bind (&optional axis a b &rest more) (rest form)
               (unless (member axis '(:value :time))
                 (fail "~s names its axis, :value or :time, first" form))
               (unless (and a b) (fail "~s names two anchors after its axis" form))
               (anchor a) (anchor b)
               (keys more (if (eq axis :value) '(:extend :label) '(:label)))
               (when (getf more :extend) (extension (getf more :extend)))
               (when (getf more :label) (label (getf more :label)))))
            ((operator-p form "PARALLEL")
             (destructuring-bind (&optional base &rest more) (rest form)
               (unless (and (operator-p base "SEGMENT") (= 3 (length base)))
                 (fail "~s moves a segment between two anchors, (segment A B)" form))
               (anchor (second base)) (anchor (third base))
               (keys more '(:through :extend))
               (unless (getf more :through) (fail "~s names the anchor it moves :through" form))
               (anchor (getf more :through))
               (when (getf more :extend) (extension (getf more :extend)))))
            ((operator-p form "CIRCLE")
             (destructuring-bind (&optional centre &rest more) (rest form)
               (unless centre (fail "~s names its centre" form))
               (anchor centre)
               (keys more '(:through))
               (unless (getf more :through) (fail "~s names the anchor it passes :through" form))
               (anchor (getf more :through))))
            ((operator-p form "RECTANGLE")
             (unless (= 3 (length form)) (fail "~s names the two anchors at its corners" form))
             (anchor (second form)) (anchor (third form)))
            ((operator-p form "TEXT")
             (unless (= 3 (length form)) (fail "~s names an anchor and its text" form))
             (anchor (second form))
             (unless (stringp (third form)) (parameter-of (third form) :text)))
            (t (fail "~s is not a form of the language: segment, level, parallel, circle, rectangle or text"
                     form))))))

(defun make-figure-definition (name clauses)
  "The figure definition named NAME, a symbol or keyword, that CLAUSES state,
   checked: a documentation string first, if any, then (:anchors …),
   (:parameters …), (:figures …), (:family RATIOS …), (:role ROLE) and
   (:magnet MAGNET).  Signal a DEFINITION-ERROR for anything it cannot
   derive."
  (let* ((key (intern (symbol-name name) :keyword))
         (documentation (and (stringp (first clauses)) (pop clauses)))
         (anchors nil) (anchors-p nil) (parameters nil) (figures nil) (families nil)
         (role nil) (magnet :weak))
    (dolist (clause clauses)
      (unless (and (consp clause) (keywordp (first clause)))
        (definition-error key "a clause is a list beginning with a keyword, not ~s" clause))
      (case (first clause)
        (:anchors (setf anchors (rest clause) anchors-p t))
        (:parameters (setf parameters (mapcar (lambda (spec) (make-parameter key spec)) (rest clause))))
        (:figures (setf figures (append figures (rest clause))))
        (:family (setf families (append families (list (rest clause)))))
        (:role (setf role (second clause)))
        (:magnet (setf magnet (second clause)))
        (t (definition-error key "~s is not a clause of a definition" (first clause)))))
    (unless (and anchors-p anchors (every (lambda (a) (and (symbolp a) (not (keywordp a)))) anchors))
      (definition-error key "its (:anchors …) clause names one anchor or more, by symbols"))
    (unless (= (length anchors) (length (remove-duplicates anchors)))
      (definition-error key "two of its anchors share a name"))
    (let ((names (mapcar #'parameter-name parameters)))
      (unless (= (length names) (length (remove-duplicates names)))
        (definition-error key "two of its parameters share a name"))
      (when (intersection names anchors)
        (definition-error key "a parameter shares its name with an anchor")))
    (unless (member magnet +magnets+)
      (definition-error key "its magnet is ~s, not one of ~{~s~^, ~}" magnet +magnets+))
    (unless (or figures families)
      (definition-error key "it derives nothing: it has neither (:figures …) nor (:family …)"))
    (let ((definition (make-instance 'chart-figure
                                     :name key :documentation documentation :role role
                                     :anchors anchors :parameters parameters
                                     :figures figures :families families :magnet magnet)))
      (dolist (family families)
        (destructuring-bind (&optional ratios &rest forms) family
          (let ((parameter (and (symbolp ratios) (definition-parameter definition ratios))))
            (unless (and parameter (eq :ratios (parameter-type parameter)))
              (definition-error key "a family is ratios first, a parameter of the type :ratios, not ~s"
                                ratios)))
          (unless forms (definition-error key "the family of ~(~a~) derives nothing" ratios))
          (mapc (lambda (form) (check-form definition form)) forms)))
      (mapc (lambda (form) (check-form definition form)) figures)
      definition)))

;;; -----------------------------------------------------------------------
;;; The registry
;;; -----------------------------------------------------------------------

(defvar *chart-figures* (make-hash-table)
  "The figure definitions, by the keywords naming them.")

(defun find-chart-figure (name)
  "The figure definition named NAME, a keyword or symbol, or NIL."
  (and (symbolp name) (values (gethash (intern (symbol-name name) :keyword) *chart-figures*))))

(defun chart-figures ()
  "Every figure definition, ordered by name."
  (sort (loop :for definition :being :the :hash-values :of *chart-figures* :collect definition)
        #'string< :key (lambda (definition) (symbol-name (definition-name definition)))))

(defun register-chart-figure (definition)
  "Make DEFINITION the one its name names, and return it."
  (setf (gethash (definition-name definition) *chart-figures*) definition))

(defmacro define-chart-figure (name &body clauses)
  "Define the chart figure NAME by CLAUSES, as MAKE-FIGURE-DEFINITION reads
   them, and register it under the keyword of NAME's name."
  `(register-chart-figure (make-figure-definition ',name ',clauses)))
