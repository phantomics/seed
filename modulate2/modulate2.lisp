;;;; modulate2.lisp
;;;;
;;;; The Seed manifestation system using the IS/AS/BY taxonomy.
;;;;
;;;; IS - What is this? (intrinsic data character and structural identity)
;;;; AS - Why is this here? (semantic role in program or interface)
;;;; BY - How is this accessed? (interaction modality, including layout)
;;;;
;;;; This system provides an alternate expression path for (fx) forms
;;;; annotated with the new taxonomy keywords (:is, :as, :by).
;;;;
;;;; The expression pipeline runs in two tiers:
;;;;   Tier 2 (named): branch-supplied :adapting processors, applied to the
;;;;                   manifestation tree in series (medium-independent).
;;;;   Tier 1 (default): modality-driven affordances (:reducing -> remove
;;;;                   controls, etc.), derived by each rendering when the
;;;;                   medium is known, and kept by it beside the tree.

(in-package #:seed.modulate2)

;;; ===================================================================
;;; SECTION: IS vocabulary — data character and structural identity
;;; ===================================================================

;;; The :is axis is mostly inferred from the wrapped value's Lisp type.
;;; Explicit :is annotations are needed only when inference would err
;;; (e.g., nil as boolean vs. absent, string as pathname vs. plain text).
;;;
;;; Two strata live within IS:
;;;   Stratum 1 — structural identity that the type system verifies
;;;               (:integer, :string, :list ...). Ground truth.
;;;   Stratum 2 — conventional interpretation the developer asserts
;;;               (:properties, :associations, :pathname). Not provable
;;;               from the data alone; the decimal point that the packed
;;;               format does not itself carry. Never inferred presumptuously
;;;               — only via explicit annotation or (eventually) an explicit
;;;               contextual directive that authorizes the inference.

(defun infer-data-character (value)
  "Infer the stratum-1 data character of a value from its Common Lisp type.
   Returns a keyword describing the value's intrinsic structural nature."
  (typecase value
    (null        :null)
    (boolean     :boolean)
    (integer     :integer)
    (ratio       :ratio)
    (float       :float)
    (number      :number)
    (keyword     :keyword)
    (symbol      :symbol)
    (character   :character)
    (string      :string)
    (cons        :list)
    (vector      :vector)
    (array       :array)
    (hash-table  :hash-table)
    (function    :function)
    (t           :object)))

;;; Structural specializers for :is (used as refinements of the base type):
;;;
;;; (:is :- :associations)   — list structured as an alist
;;; (:is :- :properties)     — list structured as a plist
;;; (:is :pathname)          — string that is a filesystem path
;;; (:is :boolean)           — nil/t representing true/false (not absent/empty)
;;; (:is :- :time)           — string that is a time in ISO 8601, in UTC: a date,
;;;                            or a date and time (SEED-D137)

;;; ===================================================================
;;; SECTION: AS vocabulary — semantic roles
;;; ===================================================================

;;; Program-element roles (for fx forms describing code at rest):

(defparameter +as-program-roles+
  '(;; Structural disambiguators — resolve code/data ambiguity
    :fn-called       ; this list is a function invocation
    :macro-spec      ; this list is a macro invocation with non-obvious structure
    :data-literal    ; this list is quoted/literal data, not a call
    :definition      ; this form defines a named entity
    :binding-form    ; this form establishes bindings (let-like)
    :iteration       ; this form is iterative/mapping

    ;; Semantic roles — irreducible meaning not determinable from position
    :range-from      ; lower bound of an interval
    :range-to        ; upper bound of an interval
    :counter         ; value that advances systematically
    :accumulator     ; value that aggregates
    :selector        ; value that chooses among alternatives
    :flag            ; value indicating a binary state
    :transformation  ; value always computed from others
    :identifier      ; value that names or labels something
    :path            ; value that locates or addresses something

    ;; Code-string language identifiers
    :code            ; (followed by language specifier: :apl, :regex, :sql, :format, etc.)
    )
  "The vocabulary of program-element semantic roles for the :as axis.")

;;; Roles that mark a list value as compound-atomic: the list is a unit
;;; (a call, a definition) rather than a sequence of expressible members.

(defparameter +as-atomic-roles+
  '(:fn-called :macro-spec :definition :binding-form :iteration :code :data-literal)
  "AS roles whose list values are treated as a single atom, not a sequence.")

;;; Interface-structural roles (for dx forms describing live interface objects).
;;; AS in dx answers the same question as in fx — "what is your role in the
;;; containing whole?" — but the containing whole is the interface rather than
;;; the program.  Layout directives are structured sub-forms under :as,
;;; parsed out by parse-as-spec, e.g. (:as :workspace (:layout :horizontal :even)).

(defparameter +as-interface-roles+
  '(:navigation     ; helps the user find/traverse content
    :workspace      ; primary area where interaction happens
    :controls       ; provides action affordances
    :status         ; displays current system state
    :summary        ; provides overview of content/state
    :disclosure     ; expandable/collapsible content region
    :notification   ; alerts and transient messages
    :decoration     ; purely aesthetic, non-functional element
    )
  "The vocabulary of interface-structural semantic roles for the :as axis (dx forms).
   Layout directives appear as structured sub-forms: (:layout ...).  The layout
   vocabulary grows from usage; no fixed enumeration is imposed.")

;;; ===================================================================
;;; SECTION: BY vocabulary — interaction modality and presentation
;;; ===================================================================

;;; The :by axis describes how an element is accessed, viewed, and modified.
;;; Default is non-interactive (observation) for fx forms unless an
;;; ancestor marks the context as interactive.

(defparameter +by-modalities+
  '(;; Interaction gestures
    :observing            ; non-interactive display (default for fx)
    :entering             ; user provides/edits arbitrary value
    :choosing             ; user selects from options (its BY's entry :options)
    :choosing-multiple    ; user selects multiple from options
    :cycling              ; user cycles through ordered states (its BY's entry :display)
    :activating           ; user triggers an action (generated controls use this)
    :submitting           ; activating submits a collection; implies :activating
                          ; (structured form: (:submitting [collection] [:action a]))
    :linking              ; user follows a link to the address the value holds (SEED-D81)

    ;; Collections
    :collecting           ; the node is a named collection of fields, entered as a group

    ;; Constraints on entry
    :required             ; a field must be given a value when its collection is submitted

    ;; Manipulation modes (for sequences/containers)
    :sorting              ; items can be reordered
    :reducing             ; items can be removed
    :extending            ; items can be added

    ;; Provisioning — abstract engagement modes for rich content.  The medium's
    ;; generate methods choose the concrete widget (CodeMirror, dygraph, etc.).
    :provision-text       ; engage with character data through an editor
    :provision-sheet      ; engage with tabular data
    :provision-chart      ; engage with time-series / plotted data
    :provision-graph      ; engage with a node-link network

    ;; Suppression
    :bare                 ; suppress Tier-1 default affordances for this node
    )
  "The vocabulary of interaction modalities for the :by axis: its terms.  Its
   sub-forms, such as (:valence ...), (:adapting ...) and (:submitting ...),
   are its entries, declared with DEFINE-AXIS-ENTRY.")

;;; ===================================================================
;;; SECTION: The axes as objects (SEED-0028, step B1; SEED-D144)
;;; ===================================================================

;;; An axis is one value of plain data (SEED-O87): its flat terms — AS's
;;; roles, BY's modalities — and its typed entries, each declared once, with
;;; the sub-form the grammar writes it as, how that is read, what a value
;;; must be, and its default.  A feature adds an entry, not a slot to the
;;; class (SEED-O89); an axis writes itself back as the grammar's spec, so
;;; that a tree, or the forms that build it, can cross between images and be
;;; rebuilt there; and a sub-form no entry declares is refused, naming it.

(define-condition axis-error (error)
  ((message :initarg :message :reader axis-error-message))
  (:report (lambda (condition stream)
             (format stream "~a" (axis-error-message condition))))
  (:documentation "Signalled for an axis written as no entry declares it."))

(defun axis-error (control &rest arguments)
  (error 'axis-error :message (apply #'format nil control arguments)))

(defstruct (axis (:constructor %make-axis (name terms entries)) (:copier nil))
  "One axis of a manifestation, as one value of plain data: its NAME, :as or
   :by; its TERMS, the flat keywords it is written with, in order — AS's
   roles, BY's modalities; and its ENTRIES, a plist of its typed entries'
   values, each one an entry declared for the axis holds."
  (name nil :read-only t)
  (terms nil :read-only t)
  (entries nil :read-only t))

(defstruct (axis-entry-definition (:conc-name entry-) (:copier nil))
  "An entry an axis may hold: its AXIS, :as or :by; its KEY; the HEAD of the
   sub-form the grammar writes it as; the function PARSE reading the rest of
   that sub-form into its value; CHECK, true of a value it may take; its
   DEFAULT; the TERM its sub-form asserts too, if any, and the value IMPLIED
   when that term is written alone; whether its sub-form may be REPEATED,
   its values appended; the function WRITE giving its sub-form from a value;
   and its DOCUMENTATION."
  axis key head parse check default term implied repeated write documentation)

(defvar *axis-entries* (make-hash-table :test #'equal)
  "The entries declared for the axes, by (AXIS . KEY).")

(defun axis-entry-definitions (axis)
  "The entries declared for AXIS, :as or :by."
  (loop :for definition :being :the :hash-values :of *axis-entries*
        :when (eq axis (entry-axis definition)) :collect definition))

(defun register-axis-entry (definition)
  (setf (gethash (cons (entry-axis definition) (entry-key definition)) *axis-entries*) definition))

(defmacro define-axis-entry (axis key &key (head key) (parse '#'identity) (check '(constantly t))
                                            default term implied repeated write documentation)
  "Declare the entry KEY of AXIS, :as or :by (SEED-O89): the grammar writes
   it as the sub-form (HEAD . REST), whose REST PARSE reads into its value;
   CHECK is true of the values it may take, and DEFAULT is its value where it
   is not written.  TERM, if given, is a flat term its sub-form asserts as
   well, and IMPLIED the value it takes when TERM is written alone.  A
   REPEATED sub-form's values are appended; another is written once.  WRITE
   gives its sub-form from a value, by default (HEAD . VALUE)."
  `(register-axis-entry
    (make-axis-entry-definition :axis ,axis :key ,key :head ,head :parse ,parse :check ,check
                                :default ,default :term ,term :implied ,implied
                                :repeated ,repeated
                                :write ,(or write `(lambda (value) (cons ,head value)))
                                :documentation ,documentation)))

(defun find-axis-entry (axis key)
  "The definition of AXIS's entry KEY; an error if AXIS declares none."
  (or (gethash (cons axis key) *axis-entries*)
      (axis-error "~:@(~a~) declares no entry ~s, only ~{~s~^, ~}"
                  axis key (mapcar #'entry-key (axis-entry-definitions axis)))))

(defun axis-entry (axis key)
  "The value of AXIS's entry KEY, or the entry's default where AXIS does not
   hold it; an error for a KEY its axis declares no entry for."
  (let ((definition (find-axis-entry (axis-name axis) key)))
    (getf (axis-entries axis) key (entry-default definition))))

(defun checked-entry (axis key value)
  "VALUE, checked as AXIS's entry KEY may hold it."
  (unless (funcall (entry-check (find-axis-entry axis key)) value)
    (axis-error "~:@(~a~)'s entry ~s may not hold ~s" axis key value))
  value)

(defun make-axis (name &key terms entries)
  "The axis NAME, :as or :by, of TERMS and ENTRIES, a plist of declared
   entries' values, each checked."
  (unless (and (listp terms) (every #'keywordp terms))
    (axis-error "~:@(~a~)'s terms are keywords, not ~s" name terms))
  (loop :for (key value) :on entries :by #'cddr :do (checked-entry name key value))
  (%make-axis name (remove-duplicates terms :from-end t) entries))

(defun parse-axis (name spec)
  "The axis NAME, :as or :by, that SPEC writes: flat keywords are its terms,
   in order, and each sub-form (HEAD . REST) the entry whose head is HEAD,
   read from REST.  A term an entry asserts, written alone, gives the entry
   its implied value.  Signal an AXIS-ERROR for anything else in SPEC: a
   sub-form no entry of the axis declares, an entry written twice that may
   not be, or a value its entry may not hold."
  (let ((definitions (axis-entry-definitions name))
        (terms nil) (entries nil))
    (unless (listp spec)
      (axis-error "~:@(~a~) is written as a list, not ~s" name spec))
    (dolist (item spec)
      (cond ((keywordp item) (push item terms))
            ((and (consp item) (keywordp (first item)))
             (let ((definition (find (first item) definitions :key #'entry-head)))
               (unless definition
                 (axis-error "~:@(~a~) has no entry written as ~s, in ~s; its entries are written as ~{~s~^, ~}"
                             name (first item) item (mapcar #'entry-head definitions)))
               (let* ((key (entry-key definition))
                      (value (funcall (entry-parse definition) (rest item)))
                      (held (getf entries key :absent)))
                 (when (entry-term definition)
                   (push (entry-term definition) terms))
                 (cond ((eq held :absent) (setf entries (append entries (list key value))))
                       ((entry-repeated definition) (setf (getf entries key) (append held value)))
                       (t (axis-error "~:@(~a~) writes its entry ~s twice, in ~s" name key spec))))))
            (t (axis-error "~:@(~a~) holds ~s, which is neither a term nor a sub-form of an entry"
                           name item))))
    ;; A term an entry asserts, written alone, implies the entry.
    (dolist (definition definitions)
      (when (and (entry-term definition)
                 (member (entry-term definition) terms)
                 (eq :absent (getf entries (entry-key definition) :absent)))
        (setf entries (append entries (list (entry-key definition) (entry-implied definition))))))
    (make-axis name :terms (nreverse terms) :entries entries)))

(defun axis-spec (axis)
  "AXIS written as the grammar writes it: its terms, then the sub-form of
   each entry it holds, unless an entry holds the value its term implies.
   PARSE-AXIS reads it back as AXIS."
  (append (axis-terms axis)
          (loop :for (key value) :on (axis-entries axis) :by #'cddr
                :for definition := (find-axis-entry (axis-name axis) key)
                :unless (and (entry-term definition) (equal value (entry-implied definition)))
                  :collect (funcall (entry-write definition) value))))

(defun axis-term-p (axis term)
  "True if AXIS is written with TERM."
  (and (member term (axis-terms axis)) t))

(defun keyword-list-p (value)
  (and (listp value) (every #'keywordp value)))

(defun parse-submitting (rest)
  "Parse the rest of a (:submitting [collection] [:action action]) sub-form
   into a plist (:collection NAME :action ACTION)."
  (let ((collection (if (and rest (not (eq :action (first rest))))
                        (pop rest)
                        :nearest)))
    (list :collection collection :action (getf rest :action))))

;;; The entries of the forms written so far.  AS: layout and membership.
;;; BY: submission, the second tier's hooks, valence, a choice's options, a
;;; cycle's display, a control's operation in the client, and the
;;; affordances a node declares.

(define-axis-entry :as :layout
  :check #'listp
  :documentation "A layout directive, as (:horizontal :even); open-ended, read by the medium.")

(define-axis-entry :as :member
  :check #'keyword-list-p :repeated t
  :documentation "Collections the node is also a member of, beside those nesting gives (SEED-D35).")

(define-axis-entry :by :submits
  :head :submitting :term :submitting :parse #'parse-submitting
  :implied (list :collection :nearest :action nil)
  :check (lambda (value) (and (listp value) (evenp (length value))))
  :write (lambda (value)
           (destructuring-bind (&key collection action) value
             (append (list :submitting)
                     (and (not (eq collection :nearest)) (list collection))
                     (and action (list :action action)))))
  :documentation "What a :submitting node submits, (:collection NAME :action ACTION), NAME being
                  :nearest for the nearest enclosing collection.")

(define-axis-entry :by :adapting
  :check #'keyword-list-p
  :documentation "The second tier's hooks the node is receptive to, in order (SEED-D128).")

(define-axis-entry :by :valence
  :parse #'first :check (lambda (value) (and (listp value) (every #'integerp value)))
  :write (lambda (value) (list :valence value))
  :documentation "Grouping for display: (-2 4) puts two members in the header, the rest in fours.")

(define-axis-entry :by :options
  :check (lambda (value) (and (consp value) (every #'atom value)))
  :documentation "The options a :choosing node chooses among.")

(define-axis-entry :by :display
  :check #'listp
  :documentation "What a :cycling node shows for each of its states.")

(defparameter +declared-control-keys+ '(:label :args :submitting :operation)
  "What a declared control may be given, as MAKE-CONTROL takes it.")

(defun affording-p (value)
  "True of what BY's entry :affording may hold: a plist of actions, each
   naming the control the node declares for it — a plist with a :label, and
   any of :args, :submitting and :operation — or NIL, withholding it.  A
   sortable sequence's drag handle is its marks', not an action to declare
   (SEED-D113)."
  (and (listp value) (evenp (length value))
       (loop :for (action spec) :on value :by #'cddr
             :always (and (keywordp action) (not (eq :drag-handle action))
                          (or (null spec)
                              (and (listp spec) (evenp (length spec))
                                   (stringp (getf spec :label))
                                   (loop :for key :in spec :by #'cddr
                                         :always (member key +declared-control-keys+))))))))

(define-axis-entry :by :affording
  :check #'affording-p
  :documentation "The affordances the node declares (SEED-0028, step B3): a plist of actions, each
                  naming a control for its header, as (:remove (:label \"Delete\")), or NIL,
                  withholding it.  What a node declares outranks what is inferred for it.")

;;; IS: the parameters of how a value is presented (SEED-0028, step B6).

(define-axis-entry :is :places
  :parse #'first :check (lambda (value) (and (integerp value) (<= 0 value +most-decimal-places+)))
  :write (lambda (value) (list :places value))
  :documentation "For a decimal, the places it is presented with, and the most it may be read with.")

(define-axis-entry :is :items
  :check #'listp
  :documentation "For a list field, the IS of its items, as the grammar writes an IS: what each item
                  is, and how it is presented and read.")

(define-axis-entry :by :operation
  :check (lambda (value) (and (consp value) (keywordp (first value)) (keywordp (second value))))
  :documentation "For a control, the operation of the client's library of handlers it runs in place
                  of posting an action: a mode, the operation and its arguments (SEED-D69).")

;;; ===================================================================
;;; SECTION: Manifestation class hierarchy
;;; ===================================================================

;;; The primary class axis is compositional structure.
;;; Other axes (IS, AS, BY) are stored as slot values and consulted
;;; by generate methods during rendering.

(defclass manifestation ()
  ((%value :accessor mfn-value
           :initform nil
           :initarg  :value
           :documentation "The wrapped datum — the actual content this manifestation expresses.")
   (%is    :accessor mfn-is-axis
           :initform (make-axis :is)
           :initarg  :is
           :documentation "Data character, an axis (SEED-0028, step B6): its terms, the type and
                          structural identity of its value, often inferred; and its entries,
                          the parameters of how the value is presented, as its places.
                          Given as a list, it is read as the grammar's spec.")
   (%as    :accessor mfn-as-axis
           :initform (make-axis :as)
           :initarg  :as
           :documentation "Semantic role, an axis (SEED-0028, step B1): its roles, and its
                          entries, as the layout and the collections the node is also a
                          member of.  Given as a list, it is read as the grammar's spec.")
   (%by    :accessor mfn-by-axis
           :initform (make-axis :by)
           :initarg  :by
           :documentation "Interaction modality, an axis: its modalities, and its entries, as
                          what it submits, the second tier's hooks, valence, a choice's
                          options and a control's operation.  Given as a list, it is read as
                          the grammar's spec.")
   (%name  :accessor mfn-name
           :initform nil
           :initarg  :name
           :documentation "Identifying name for reference and state attachment.")
   (%label :accessor mfn-label
           :initform nil
           :initarg  :label
           :documentation "The text people see for the node, as :name is the program's
                          (SEED-D96).  A field without one is labelled
                          with its name.")
   (%context :accessor mfn-context
             :initform seed.generate:*branch-context*
             :initarg  :context
             :documentation "The branch this manifestation was built in, as a plist
                            (:system SYSTEM :branch BRANCH), recorded when it is built.
                            Some manifestations, such as the controls in a control bank,
                            are rendered after their branch's call has returned, so the
                            context cannot be read when rendering.")
   (%record :accessor mfn-record
            :initform nil
            :initarg  :record
            :documentation "For a collection, the record it edits — an article's index,
                           later its URI.  Nested collections without one inherit it.
                           For a row of a list of records, the record it shows, which
                           keys it in the navigation projection (SEED-D40)."))
  (:documentation
   "Base class for all manifestations — objects produced by expressing fx-annotated forms
    through the IS/AS/BY taxonomy. A manifestation carries its datum along with the three
    axis values that describe its character, role, and interaction mode, AS and BY each
    one value holding its terms and its entries (SEED-0028, step B1).  What the passes of
    a rendering derive from it is kept by the rendering, not here (SEED-D124)."))

(defmethod initialize-instance :after ((m manifestation) &key)
  "Read an IS, AS or BY given as a list as the grammar's spec of its axis."
  (with-slots (%is %as %by) m
    (when (listp %is) (setf %is (parse-axis :is %is)))
    (when (listp %as) (setf %as (parse-axis :as %as)))
    (when (listp %by) (setf %by (parse-axis :by %by)))))

;;; The axes read as they were before they were objects: AS and BY as their
;;; terms, and each entry by a reader of its own.

(defun mfn-is (m)
  "M's data character: the terms of its IS."
  (axis-terms (mfn-is-axis m)))

(defun mfn-as (m)
  "M's roles: the terms of its AS."
  (axis-terms (mfn-as-axis m)))

(defun mfn-by (m)
  "M's modalities: the terms of its BY."
  (axis-terms (mfn-by-axis m)))

(defun mfn-layout (m)
  "M's layout directive, its AS's entry :layout."
  (axis-entry (mfn-as-axis m) :layout))

(defun mfn-member (m)
  "The collections M is also a member of, its AS's entry :member."
  (axis-entry (mfn-as-axis m) :member))

(defun mfn-submits (m)
  "What M submits, its BY's entry :submits."
  (axis-entry (mfn-by-axis m) :submits))

(defun mfn-adapting (m)
  "The second tier's hooks M is receptive to, its BY's entry :adapting."
  (axis-entry (mfn-by-axis m) :adapting))

(defun mfn-valence (m)
  "M's valence, its BY's entry :valence."
  (axis-entry (mfn-by-axis m) :valence))

(defclass mfn-atom (manifestation)
  ()
  (:documentation
   "A leaf manifestation — wraps a single atomic value (number, string, symbol, boolean)
    or a compound value treated as indivisible (a function call form, a code string)."))

(defclass mfn-sequence (manifestation)
  ((%members :accessor mfn-members
             :initform nil
             :initarg  :members
             :documentation "Ordered list of child manifestations."))
  (:documentation
   "A sequence manifestation — an ordered collection of child manifestations.
    Corresponds to lists, series of form fields, sortable collections, etc."))

(defclass mfn-container (manifestation)
  ((%members :accessor mfn-members
             :initform nil
             :initarg  :members
             :documentation "Named or structured child manifestations."))
  (:documentation
   "A container manifestation — holds structured content with named regions or slots.
    Used for frames, panels, binding-form bodies, and other compound structures."))

;;; ===================================================================
;;; SECTION: Metadata extraction from fx forms
;;; ===================================================================

(defun extract-axis (metadata axis-key)
  "Extract the value associated with an axis keyword from fx metadata.
   Metadata is an alist/rest-list of the form ((:as :fn-called) (:by :entering) ...).
   Returns the CDR of the matching entry, or nil if not present."
  (let ((entry (assoc axis-key metadata)))
    (when entry (rest entry))))

(defun parse-fx-metadata (raw-metadata)
  "Parse the metadata portion of an fx form (everything after the wrapped value)
   into a structured plist of (:is ... :as ... :by ... :name ...).
   Metadata entries are alist-style: ((:as :fn-called) (:by :choosing (:options ...)))."
  (let ((is-val  (extract-axis raw-metadata :is))
        (as-val  (extract-axis raw-metadata :as))
        (by-val  (extract-axis raw-metadata :by))
        (name    (extract-axis raw-metadata :name))
        (record  (extract-axis raw-metadata :record))
        (label   (extract-axis raw-metadata :label)))
    (list :is is-val :as as-val :by by-val :name name :record record :label label)))

(defun parse-as-spec (as-spec)
  "AS-SPEC's parts, as PARSE-AXIS reads it, e.g.
     (:workspace (:layout :horizontal :even) (:member :article))
   Returns three values: the roles, the layout directive (or nil), and the
   collections named by its (:member ...) sub-forms (or nil)."
  (let ((axis (parse-axis :as as-spec)))
    (values (axis-terms axis) (axis-entry axis :layout) (axis-entry axis :member))))

(defun parse-by-spec (by-spec)
  "BY-SPEC's parts, as PARSE-AXIS reads it, e.g.
     (:sorting :reducing (:valence (-2 4)) (:adapting :upload-spec :info-spec))
   Returns four values: the modalities, the valence (or nil), the second
   tier's hooks (or nil), and, for a :submitting node, what it submits as a
   plist (:collection NAME :action ACTION), NAME being :nearest unless a
   (:submitting NAME ...) sub-form gives one.  A choice's options and a
   control's operation are entries of the axis, which PARSE-AXIS gives."
  (let ((axis (parse-axis :by by-spec)))
    (values (axis-terms axis) (axis-entry axis :valence) (axis-entry axis :adapting)
            (axis-entry axis :submits))))

;;; ===================================================================
;;; SECTION: Expression — transforming fx-annotated data into manifestations
;;; ===================================================================

(defun resolve-is (value explicit-is)
  "Determine the data character for a value, using explicit :is if provided,
   otherwise inferring from the Lisp type. The :- sentinel means
   'inferred base type plus these developer-asserted specializers'."
  (if explicit-is
      (if (not (eq :- (first explicit-is)))
          explicit-is (cons (infer-data-character value) (rest explicit-is)))
      (list (infer-data-character value))))

(defun resolve-by (modalities context-interactive-p)
  "Determine the interaction modalities. If none are specified, default based
   on context: non-interactive (observing) unless the context is interactive."
  (cond (modalities modalities)
        (context-interactive-p (list :entering))
        (t (list :observing))))

(defun axis-with-terms (axis terms)
  "AXIS, with TERMS in place of its own."
  (make-axis (axis-name axis) :terms terms :entries (axis-entries axis)))

(defun fx-form-p (form)
  "Test whether a form is an fx-annotated expression (a list starting with the symbol FX)."
  (and (listp form)
       (symbolp (first form))
       (string= "FX" (string (first form)))))

(defun atomic-as-p (as-spec)
  "True when an :as role marks a list value as compound-atomic (a unit, not a
   sequence of expressible members) — e.g. :fn-called, :definition, :code."
  (loop :for role :in as-spec :thereis (member role +as-atomic-roles+)))

(defun express-new (form &key context-interactive-p)
  "Express an fx-annotated form into a manifestation tree using the IS/AS/BY taxonomy.
   FORM is an s-expression, possibly fx-wrapped.  CONTEXT-INTERACTIVE-P
   indicates whether the enclosing context enables interaction.  Named
   :adapting processors and Tier-1 modality defaults are applied later, by
   MANIFEST and by the generate pipeline respectively.  A node's data address
   is its name or record, never its position (SEED-D127)."
  (cond
    ;; Atom — not a list, just a bare value
    ((atom form)
     (make-instance 'mfn-atom
                    :value form
                    :is (list (infer-data-character form))))

    ;; FX-annotated form
    ((fx-form-p form)
     (let* ((value    (second form))
            (metadata (cddr form))
            (parsed   (parse-fx-metadata metadata))
            (is-spec  (getf parsed :is))
            (as-raw   (getf parsed :as))
            (by-raw   (getf parsed :by))
            (name     (getf parsed :name))
            (record   (getf parsed :record))
            (label    (getf parsed :label))
            (resolved-is (resolve-is value is-spec)))
       (let* ((as (parse-axis :as as-raw))
              (by-written (parse-axis :by by-raw))
              (modalities (axis-terms by-written))
              (by (axis-with-terms by-written (resolve-by modalities context-interactive-p)))
              ;; A context becomes interactive for children when an explicit
              ;; interactive modality (anything other than :observing) is present.
              (children-interactive-p
                (or context-interactive-p
                    (and modalities (not (member :observing modalities)))))
              ;; A list value is a sequence unless its :as role marks it atomic.
              (sequence-p (and (listp value)
                               (not (atomic-as-p (axis-terms as))))))
         (if sequence-p
             (make-instance 'mfn-sequence
                            :value value :is resolved-is :as as :by by
                            :name name :record record :label label
                            :members (loop :for item :in value
                                           :collect (express-new item
                                                                 :context-interactive-p
                                                                 children-interactive-p)))
             (make-instance 'mfn-atom
                            :value value :is resolved-is :as as :by by
                            :name name :record record :label label)))))

    ;; Plain list of forms (no fx wrapper) — treat as implicit sequence
    ((and (listp form) (some #'fx-form-p form))
     (make-instance 'mfn-sequence
                    :value form
                    :is (list :list)
                    :members (loop :for item :in form
                                   :collect (express-new item
                                                         :context-interactive-p
                                                         context-interactive-p))))

    ;; Unrecognized form — wrap as atom
    (t
     (make-instance 'mfn-atom
                    :value form
                    :is (list (infer-data-character form))))))

;;; ===================================================================
;;; SECTION: Tier 2 — named :adapting processors
;;; ===================================================================

(defun map-members (fn node)
  "Apply FN to each member of a sequence/container node, replacing the
   member list with the results. Returns NODE."
  (when (typep node '(or mfn-sequence mfn-container))
    (setf (mfn-members node) (mapcar fn (mfn-members node))))
  node)

(defun apply-named-processors (tree processors)
  "Walk the manifestation TREE depth-first; for each node, apply any named
   :adapting processors found in the PROCESSORS lexicon (a plist of
   hook-keyword -> function-of-one-node), in declared order. Each processor
   receives a manifestation and returns a manifestation (possibly the same one,
   possibly a replacement). A hook with no matching processor is silently
   skipped, so the same data expresses differently across branches. Children
   are processed before their parent, so a parent processor sees adapted
   children. Returns the (possibly replaced) tree."
  (when tree
    (map-members (lambda (m) (apply-named-processors m processors)) tree)
    (let ((result tree))
      (dolist (hook (mfn-adapting tree))
        (let ((fn (getf processors hook)))
          (when fn (setf result (funcall fn result)))))
      result)))

;;; ===================================================================
;;; SECTION: Orchestration
;;; ===================================================================

(defun manifest (form &key processors)
  "Express FORM into a manifestation tree and apply the branch-supplied
   Tier-2 :adapting PROCESSORS. Tier-1 modality defaults are derived later,
   by each rendering, when the medium is known. Returns a tree ready to render."
  (apply-named-processors (express-new form) processors))

;;; ===================================================================
;;; SECTION: Renderings — the results of the passes, kept beside the tree
;;; ===================================================================

;;; A rendering is made for the root of one call of generate (SEED-D124).
;;; It runs the passes over the tree in order (SEED-D125) — membership, from
;;; the root down; then affordances and stops, from the leaves up, for its
;;; medium — and keeps their results in tables keyed by node, compared with
;;; EQ, so that generation reads the tree and writes nothing into it.  The
;;; controls the Tier-1 defaults generate belong to the rendering, not the
;;; tree (SEED-D126), and the next rendering builds its own.  A node's
;;; affordances are held by their sources, ranked, and for each action the
;;; one of highest rank is shown (SEED-0028, step B3).

(defstruct (rendering (:constructor %make-rendering (medium)))
  "The results of the passes over one tree, for one medium."
  (medium nil)
  ;; node -> plist: a field's :COLLECTIONS and :RECORD, a collection's
  ;; :RECORD, a submitting node's :SUBMITS-TO (the membership pass).
  (membership (make-hash-table :test #'eq))
  ;; node -> every affordance held for it, (:ACTION :SOURCE :CONTROL), in
  ;; the order held (the affordance pass).
  (affordances (make-hash-table :test #'eq))
  ;; node -> the controls in effect for its header, in the order shown.
  (controls (make-hash-table :test #'eq))
  ;; node -> an item of a sortable sequence's marks.
  (sorting (make-hash-table :test #'eq))
  ;; node -> the number of stops it holds.
  (stops (make-hash-table :test #'eq)))

(defvar *rendering* nil
  "The rendering whose tree is being generated, or NIL outside one.")

(defun current-rendering ()
  "The rendering whose tree is being generated; an error outside one, since
   the passes' results exist only while their tree is rendered."
  (or *rendering*
      (error "No rendering is current: the results of the passes are read while a tree is rendered.")))

(defmacro with-rendering ((rendering) &body body)
  "Run BODY with RENDERING current, so that generation reads its tables."
  `(let ((*rendering* ,rendering))
     ,@body))

(defun rendered-collections (node &optional (rendering (current-rendering)))
  "For a field, every collection it belongs to, innermost first."
  (getf (gethash node (rendering-membership rendering)) :collections))

(defun rendered-record (node &optional (rendering (current-rendering)))
  "For a field, the record of its collection; for a collection, its own
   record, given or inherited."
  (getf (gethash node (rendering-membership rendering)) :record))

(defun rendered-submits-to (node &optional (rendering (current-rendering)))
  "For a :submitting node, the collection it submits."
  (getf (gethash node (rendering-membership rendering)) :submits-to))

(defun rendered-controls (node &optional (rendering (current-rendering)))
  "The controls in effect for NODE's header, in the order they are shown."
  (values (gethash node (rendering-controls rendering))))

(defun rendered-affordances (node &optional (rendering (current-rendering)))
  "Every affordance held for NODE, each a plist (:ACTION :SOURCE :CONTROL),
   in the order held: those outranked as well as those in effect, and those
   withheld, whose control is NIL."
  (values (gethash node (rendering-affordances rendering))))

(defun rendered-sorting (node &optional (rendering (current-rendering)))
  "For an item of a sortable sequence, a plist: its :KEY, which a move names
   it by, the name of its :SEQUENCE, and whether it is a :GROUP, holding
   stops of its own (SEED-D113, SEED-D114); else NIL."
  (values (gethash node (rendering-sorting rendering))))

(defun rendered-stop-count (node &optional (rendering (current-rendering)))
  "How many stops NODE holds, itself and its controls included; none, for
   anything not a manifestation.  Every manifestation the passes visit is
   counted, so one without a count was skipped by them: that signals an
   error rather than count it now, which would hide the skip (SEED-D125)."
  (if (not (typep node 'manifestation))
      0
      (multiple-value-bind (count found) (gethash node (rendering-stops rendering))
        (if found
            count
            (error "The passes of the rendering did not visit ~(~a~)~@[ ~s~]: a manifestation ~
                    generation reaches must be built before the rendering, not during it."
                   (type-of node) (mfn-name node))))))

(defun tally-stops (node controls)
  "How many stops NODE holds, its header showing CONTROLS: two for a list
   field, which is a group; one for a stop; two for an item of a sortable
   sequence that holds stops, which is a group however few they are; else
   its controls' stops and its members'.  Its members must be counted
   already; a control, a leaf, is counted here."
  (cond ((not (typep node 'manifestation)) 0)
        ((list-field-p node) 2)
        ((nav-stop-p node) 1)
        ((sort-group-p node) 2)
        (t (+ (loop :for control :in controls :sum (tally-stops control nil))
              (if (typep node '(or mfn-sequence mfn-container))
                  (loop :for member :in (mfn-members node) :sum (rendered-stop-count member))
                  0)))))

(defun add-rendered-controls (rendering node controls)
  "Give NODE the CONTROLS in RENDERING, shown before any it has, and count
   each control's stops, as generation marks each for the navigation
   projection."
  (with-rendering (rendering)
    (dolist (control controls)
      (setf (gethash control (rendering-stops rendering)) (tally-stops control nil)))
    (setf (gethash node (rendering-controls rendering))
          (append controls (gethash node (rendering-controls rendering))))))

;;; Affordances are ranked by their sources, as Causeway ranks facets
;;; (SEED-0024; SEED-O85): what the Tier-1 defaults infer from a sequence's
;;; modalities is outranked by what the second tier attaches, which no
;;; processor does yet (step B5), and both by what a node declares, in its
;;; BY's entry :affording.  Each is held, for the action it performs, and the
;;; one of highest rank is in effect: its control is shown, in the place the
;;; action was first held, or none, where a declaration withholds it.

(defparameter +affordance-precedence+ '(:inferred :attached :declared)
  "The sources of affordances, the lowest ranked first.")

(defun affordance-action (control)
  "The action CONTROL performs, by which it is ranked among a node's
   affordances: its value's :action, or :drag-handle for a drag handle."
  (if (member :drag-handle (mfn-as control))
      :drag-handle
      (getf (mfn-value control) :action)))

(defun hold-affordance (rendering node action source control)
  "Hold, in RENDERING, NODE's affordance for ACTION from SOURCE, one of
   +AFFORDANCE-PRECEDENCE+: CONTROL, or NIL, withholding ACTION."
  (unless (member source +affordance-precedence+)
    (error "~s is no source of affordances, only ~{~s~^, ~}." source +affordance-precedence+))
  (setf (gethash node (rendering-affordances rendering))
        (append (gethash node (rendering-affordances rendering))
                (list (list :action action :source source :control control)))))

(defun controls-in-effect (affordances)
  "Of AFFORDANCES, those held for a node, the controls in effect: for each
   action, in the order first held, the control of the affordance of highest
   rank, the latest held among equals, unless it withholds the action."
  (let ((actions (remove-duplicates (mapcar (lambda (held) (getf held :action)) affordances)
                                    :from-end t)))
    (loop :for action :in actions
          :for chosen := (let ((chosen nil))
                           (dolist (held affordances chosen)
                             (when (and (eq action (getf held :action))
                                        (or (null chosen)
                                            (>= (position (getf held :source) +affordance-precedence+)
                                                (position (getf chosen :source) +affordance-precedence+))))
                               (setf chosen held))))
          :when (getf chosen :control) :collect (getf chosen :control))))

(defun declared-affordances (node position)
  "The affordances NODE, at POSITION among its sequence's members or NIL,
   declares in its BY's entry :affording: for each action, its control,
   targeting NODE by its navigation key and acting in its context, or NIL
   where it withholds the action."
  (loop :for (action spec) :on (axis-entry (mfn-by-axis node) :affording) :by #'cddr
        :collect (list action
                       (and spec
                            (destructuring-bind (&key label args submitting operation) spec
                              (make-control action label :target (navigation-key node position)
                                                         :args args :submitting submitting
                                                         :operation operation
                                                         :context (mfn-context node)))))))

(defun record-affordances (rendering affordances)
  "Hold in RENDERING the AFFORDANCES the Tier-1 defaults returned, as
   inferred: each node's controls, by the actions they perform; and keep an
   item of a sortable sequence's marks, its :GROUP left for RESOLVE-NODE to
   decide."
  (dolist (entry affordances)
    (destructuring-bind (node &key controls sorting) entry
      (dolist (control controls)
        (hold-affordance rendering node (affordance-action control) :inferred control))
      (when sorting
        (setf (gethash node (rendering-sorting rendering)) sorting)))))

(defun resolve-node (rendering node position)
  "Settle NODE's affordances in RENDERING, once its parent's defaults have
   given it theirs: hold those it declares, at POSITION among its
   sequence's members; give its header the controls in effect; mark an item
   of a sortable sequence a group if they or its members hold stops
   (SEED-D114); and count its stops."
  (when (typep node 'manifestation)
    (loop :for (action control) :in (declared-affordances node position)
          :do (hold-affordance rendering node action :declared control))
    (add-rendered-controls rendering node (controls-in-effect (rendered-affordances node rendering)))
    (with-rendering (rendering)
      (let ((sorting (gethash node (rendering-sorting rendering))))
        (when sorting
          (remhash node (rendering-sorting rendering))
          (setf (gethash node (rendering-sorting rendering))
                (append (list :group (plusp (tally-stops node (rendered-controls node))))
                        (loop :for (key value) :on sorting :by #'cddr
                              :unless (eq key :group) :append (list key value))))))
      (setf (gethash node (rendering-stops rendering))
            (tally-stops node (rendered-controls node))))))

(defun run-affordance-pass (rendering root)
  "The second pass over the tree rooted at ROOT, from the leaves up: each
   node's Tier-1 affordances for RENDERING's medium are held, as inferred;
   then each of its members is resolved — its declared affordances held, the
   controls in effect given it and its stops counted — final once the
   node's defaults have given them theirs; last, the root (SEED-D125;
   SEED-0028, step B3)."
  (let ((medium (rendering-medium rendering)))
    (labels ((visit (node)
               (when (typep node 'manifestation)
                 (let ((members (and (typep node '(or mfn-sequence mfn-container))
                                     (mfn-members node))))
                   (mapc #'visit members)
                   (record-affordances rendering
                                       (with-rendering (rendering)
                                         (apply-modality-defaults medium node)))
                   (loop :for member :in members
                         :for position :from 0
                         :do (resolve-node rendering member position))))))
      (visit root)
      (resolve-node rendering root nil))))

(defun make-rendering (medium root)
  "Make a rendering of the tree rooted at ROOT for MEDIUM, running its
   passes in order: membership from the root down, then affordances and
   stops from the leaves up (SEED-D125).  The tree is not changed."
  (let ((rendering (%make-rendering medium)))
    (setf (rendering-membership rendering) (nth-value 1 (resolve-membership root)))
    (run-affordance-pass rendering root)
    rendering))

;;; ===================================================================
;;; SECTION: Tier 1 — default modality processors (affordances)
;;; ===================================================================

;;; Tier-1 defaults derive the affordances a node's :by modalities give:
;;; controls for the headers of its members, and marks for the items of a
;;; sortable sequence.  They run in a rendering's second pass, when the
;;; medium is known, and return what they make, which the rendering holds
;;; as inferred, outranked by what a node declares (SEED-D125, SEED-D126;
;;; SEED-0028, step B3).  They dispatch on (medium node-class), so a
;;; uim-web sorting default can differ from a future uim-terminal one.  A
;;; node tagged :bare opts out.

(defun make-control (action label &key target args submitting operation
                                      (context seed.generate:*branch-context*))
  "Build a control manifestation: a leaf with interface role :controls and
   modality :activating. ACTION is a keyword naming the action and LABEL the
   display text. TARGET is the navigation key of the node the control acts
   upon — a name, or a position for an anonymous member — never a path.
   ARGS is a plist of arguments posted with the action. SUBMITTING makes the
   control submit a collection: T for its nearest enclosing collection, or
   a collection's name.  OPERATION, given in place of an action, makes the
   control run an operation of the client's library of handlers (SEED-D69)
   rather than post anything: a list of a mode, the operation and its
   arguments, as a mode's table names it, such as (:chart :draw
   \"seed-trend-line\"), kept as its BY's entry :operation.  CONTEXT is the
   branch the control acts in: by default the one bound as it is built; a
   control a rendering generates takes its node's (SEED-D126)."
  (make-instance 'mfn-atom
                 :value (list :action action :label label :target target :args args)
                 :as (make-axis :as :terms (list :controls))
                 :by (make-axis :by
                                :terms (if submitting (list :submitting :activating) (list :activating))
                                :entries (append
                                          (and submitting
                                               (list :submits
                                                     (list :collection (if (eq t submitting) :nearest submitting)
                                                           :action action)))
                                          (and operation (list :operation operation))))
                 :context context))

(defun navigation-key (node position)
  "The navigation key of NODE, a member at POSITION in its sequence: its name,
   or its position when it has none."
  (or (and (typep node 'manifestation) (mfn-name node))
      position))

(defun apply-reducing-default (medium node)
  "Tier-1 :reducing — each member of the sequence may be removed.  Return,
   for each member, a remove control for its header, targeting the member by
   its navigation key.  The control is built during rendering, so it is
   given the member's context rather than the one bound then."
  (declare (ignore medium))
  (loop :for member :in (mfn-members node)
        :for position :from 0
        :when (typep member 'manifestation)
          :collect (list member
                         :controls (list (make-control :remove "×"
                                                       :target (navigation-key member position)
                                                       :context (mfn-context member))))))

(define-condition sorting-error (error)
  ((message :initarg :message :reader sorting-error-message))
  (:report (lambda (condition stream)
             (format stream "A sequence cannot be sorted: ~a"
                     (sorting-error-message condition))))
  (:documentation "Signalled when a view holds a sortable sequence whose moves
                   could not name it or its members unambiguously, or which runs
                   in two directions, rather than render it (SEED-D113,
                   SEED-D115)."))

(defun sorting-error (control &rest arguments)
  (error 'sorting-error :message (apply #'format nil control arguments)))

(defun sort-member-key (member)
  "The key a move names MEMBER, an item of a sortable sequence, by
   (SEED-D113): its name, camel-cased as navigation keys are; else its
   record; else, for an atom, its value as text; else NIL."
  (cond ((mfn-name member) (lisp->camel-case (mfn-name member)))
        ((mfn-record member) (princ-to-string (mfn-record member)))
        ((typep member 'mfn-atom) (item-value member))))

(defun sort-axis (sequence)
  "The axis along which SEQUENCE's items run, and a move's cursor seeks:
   :horizontal for a horizontal layout, :vertical for a vertical one or
   none; NIL for a layout in any other direction (SEED-D115)."
  (let ((layout (mfn-layout sequence)))
    (cond ((null layout) :vertical)
          ((and (consp layout) (member (first layout) '(:horizontal :vertical)))
           (first layout)))))

(defun sort-hint-id (sequence-name)
  "The id of the element instructing how to pick up an item of the sortable
   sequence named SEQUENCE-NAME, camel-cased."
  (format nil "seed-sort-hint-~a" sequence-name))

(defun sort-hint (sequence-name)
  "The element, hidden from view, that describes each item of the sortable
   sequence named SEQUENCE-NAME."
  `(:span :class "is-sr-only" :id ,(sort-hint-id sequence-name) "Press Space to pick up."))

(defun make-drag-handle (&optional (context seed.generate:*branch-context*))
  "A drag handle for an item of a sortable sequence, acting in CONTEXT: for
   the pointer only, so not a stop, and hidden from screen readers
   (SEED-D114)."
  (make-instance 'mfn-atom :value nil :as (list :drag-handle) :by (list :bare)
                           :context context))

(defun apply-sorting-default (medium node)
  "Tier-1 :sorting (SEED-D113, SEED-D114) — each member of the sequence may
   be moved.  Return, for each member, its marks — the key a move names it
   by, and the sequence's name — and a drag handle for its header.  Whether
   it holds stops, which makes it a group rather than a stop, the rendering
   decides once its controls are final.  Signal SORTING-ERROR for a
   sequence without a name, one that runs in two directions, or a member
   with no key, or whose key another member shares."
  (declare (ignore medium))
  (let ((name (mfn-name node)))
    (unless name
      (sorting-error "it has no name, to say which sequence a move means"))
    (when (mfn-valence node)
      (sorting-error "~s runs in two directions, with valence groups" name))
    (unless (sort-axis node)
      (sorting-error "~s has a layout in no direction a move can follow" name))
    (let ((sequence (lisp->camel-case name))
          (keys nil))
      (loop :for member :in (mfn-members node)
            :for position :from 0
            :collect (let ((key (and (typep member 'manifestation) (sort-member-key member))))
                       (unless key
                         (sorting-error "member ~d of ~s has neither a name nor a record" position name))
                       (when (member key keys :test #'string=)
                         (sorting-error "two members of ~s have the key ~s" name key))
                       (push key keys)
                       (list member
                             :controls (list (make-drag-handle (mfn-context member)))
                             :sorting (list :key key :sequence sequence)))))))

(defun apply-extending-default (medium node)
  "Tier-1 :extending for a sequence that is not a field — STUB.  An 'add
   item' action for the branch should be returned for the sequence's own
   header; not yet implemented.  A list field's entry and add control are
   rendered with it (SEED-D95)."
  (declare (ignore medium node))
  ;; TODO: return an add-item control for NODE's own header.
  nil)

(defun merge-affordances (affordances additions)
  "AFFORDANCES with ADDITIONS, from a later default, merged in: a node's
   controls from ADDITIONS are shown before those it had, as its header has
   shown them, and its marks are added."
  (let ((merged (mapcar #'copy-list affordances)))
    (dolist (addition additions merged)
      (destructuring-bind (node &key controls sorting) addition
        (let ((entry (assoc node merged)))
          (if entry
              (setf (rest entry) (list :controls (append controls (getf (rest entry) :controls))
                                       :sorting (or sorting (getf (rest entry) :sorting))))
              (setf merged (append merged (list (list node :controls controls :sorting sorting))))))))))

(defgeneric apply-modality-defaults (medium node)
  (:documentation
   "Return the Tier-1 default affordances NODE's :by modalities give, for
    the given MEDIUM: a list of entries (TARGET :CONTROLS controls :SORTING
    marks), one for each node they give any — a member of NODE, or NODE
    itself.  Writes nothing into the tree: a rendering keeps what it returns
    (SEED-D125).  Specialize per medium and per manifestation class."))

(defmethod apply-modality-defaults ((medium seed.modulate::uim-web) (node manifestation))
  "Default: no affordances."
  (declare (ignore medium node))
  nil)

(defmethod apply-modality-defaults ((medium seed.modulate::uim-web) (node mfn-sequence))
  "Sequence-level default affordances, unless the node is :bare.  A list
   field's controls edit its draft, not the branch's records, and are
   rendered with it, so it gets none here."
  (let ((by (mfn-by node))
        (affordances nil))
    (unless (or (member :bare by) (list-field-p node))
      (when (member :reducing by)
        (setf affordances (merge-affordances affordances
                                             (apply-reducing-default medium node))))
      (when (member :sorting by)
        (setf affordances (merge-affordances affordances
                                             (apply-sorting-default medium node))))
      (when (member :extending by)
        (setf affordances (merge-affordances affordances
                                             (apply-extending-default medium node)))))
    affordances))

;;; ===================================================================
;;; SECTION: Collections — membership, resolved on the server
;;; ===================================================================

;;; A collection is a named node with the modality :collecting (SEED-D35).
;;; A named field belongs to every collection enclosing it, to those its
;;; (:as (:member ...)) names (SEED-D36), and to every collection those are
;;; members of in turn; a field outside every collection is a collection of
;;; one, named by its field name.  Membership is resolved once per rendered
;;; tree, on the server, by the rendering's first pass (SEED-D125), and the
;;; medium renders what the client needs to gather a collection by name.

(define-condition membership-error (error)
  ((message :initarg :message :reader membership-error-message))
  (:report (lambda (condition stream)
             (format stream "Ambiguous or invalid collections: ~a"
                     (membership-error-message condition))))
  (:documentation "Signalled when a view's collections and fields cannot be
                   resolved unambiguously, rather than render an ambiguous form."))

(defun membership-error (control &rest arguments)
  (error 'membership-error :message (apply #'format nil control arguments)))

(defparameter +field-modalities+ '(:entering :choosing :choosing-multiple)
  "Modalities whose node, when named, is a field with a value to submit.
   Named nodes of the provisioning modalities are fields too.")

(defparameter +list-modalities+ '(:extending :reducing)
  "Modalities whose sequence, when named, is a list field: a field whose value
   is the list of its items' values (SEED-D95).")

(defun collection-node-p (node)
  (and (typep node 'manifestation) (member :collecting (mfn-by node))))

(defun list-field-p (node)
  "A named sequence that can gain or lose items: a list field."
  (and (typep node 'mfn-sequence)
       (mfn-name node)
       (not (collection-node-p node))
       (intersection +list-modalities+ (mfn-by node))
       t))

(defun field-node-p (node)
  "A named node whose modality enters a value: a field."
  (and (typep node 'manifestation)
       (mfn-name node)
       (not (collection-node-p node))
       (or (intersection +field-modalities+ (mfn-by node))
           (provisioning-modality (mfn-by node))
           (list-field-p node))))

(defun resolve-membership (root)
  "Resolve the collections of the view rooted at ROOT: each field's
   collections and record, and what each :submitting node submits.  Signal a
   MEMBERSHIP-ERROR where names are ambiguous or a membership names no
   collection.  Return two values: the view's field descriptors, each a plist
   (:name :collections :collection :record :node), in the order of the tree;
   and the membership, a hash table keyed by node, compared with EQ, whose
   entries are plists — a field's :COLLECTIONS and :RECORD, a collection's
   :RECORD, and a submitting node's :SUBMITS-TO.  Nothing is written into the
   tree."
  (let ((collections (make-hash-table)) ; name -> (:parent :member :record)
        (membership (make-hash-table :test #'eq))
        (fields) (submitters))
    (labels ((walk (node enclosing record)
               (when (typep node 'manifestation)
                 (cond ((collection-node-p node)
                        (let ((name (mfn-name node))
                              (record (or (mfn-record node) record)))
                          (unless name
                            (membership-error "a collection has no name"))
                          (when (gethash name collections)
                            (membership-error "two collections are named ~s" name))
                          (setf (gethash name collections)
                                (list :parent enclosing :member (mfn-member node)
                                      :record record)
                                (gethash node membership) (list :record record))
                          (walk-members node name record)))
                       (t
                        (when (field-node-p node)
                          (push (list node enclosing record) fields))
                        (when (mfn-submits node)
                          (push (list node enclosing) submitters))
                        ;; A field's members are its value, not further fields.
                        (unless (field-node-p node)
                          (walk-members node enclosing record))))))
             (walk-members (node enclosing record)
               (when (typep node '(or mfn-sequence mfn-container))
                 (dolist (member (mfn-members node))
                   (walk member enclosing record))))
             (closure (name &optional seen)
               (cond ((member name seen) nil)
                     (t (let ((entry (or (gethash name collections)
                                         (membership-error "no collection is named ~s" name))))
                          (remove-duplicates
                           (cons name (loop :for next :in (append (and (getf entry :parent)
                                                                         (list (getf entry :parent)))
                                                                    (getf entry :member))
                                            :append (closure next (cons name seen))))
                           :from-end t))))))
      (walk root nil nil)
      (setf fields (nreverse fields))
      ;; Collections included in one another through (:member ...).
      (maphash (lambda (name entry)
                 (declare (ignore name))
                 (mapc #'closure (getf entry :member)))
               collections)
      (let ((seen-names))
        (multiple-value-prog1
            (values
             (loop :for (node enclosing record) :in fields
                   :collect
                   (let* ((name (mfn-name node))
                          (named (append (and enclosing (closure enclosing))
                                         (loop :for target :in (mfn-member node)
                                               :append (closure target))))
                          (own (or enclosing (first (mfn-member node))))
                          (loose (null named))
                          (record (if enclosing
                                      record
                                      (and own (getf (gethash own collections) :record)))))
                     (when (member name seen-names)
                       (membership-error "two fields are named ~s" name))
                     (push name seen-names)
                     (when (and loose (gethash name collections))
                       (membership-error "a field outside every collection shares the name ~s with a collection"
                                         name))
                     (let ((collections (if loose
                                            (list name)
                                            (remove-duplicates named :from-end t))))
                       (setf (gethash node membership)
                             (list :collections collections :record record))
                       (list :name name :collections collections
                             :collection (if loose name own) :record record
                             :node node))))
             membership)
          ;; What each :submitting node submits.
          (loop :for (node enclosing) :in submitters
                :do (when (and (field-node-p node) (null (getf (mfn-submits node) :action)))
                      (membership-error "the field ~s submits, but names no action"
                                        (mfn-name node)))
                    (let ((target (getf (mfn-submits node) :collection)))
                      (setf (getf (gethash node membership) :submits-to)
                            (cond ((not (eq :nearest target)) target)
                                  (enclosing enclosing)
                                  ((field-node-p node)
                                   (first (getf (gethash node membership) :collections)))
                                  (t (membership-error
                                      "a control submits its nearest collection, but none encloses it")))))))))))

(defun view-fields (root)
  "The field descriptors of the view rooted at ROOT, or of each tree when
   ROOT is a list of trees: see RESOLVE-MEMBERSHIP."
  (if (listp root)
      (mapcan #'resolve-membership (remove nil root))
      (resolve-membership root)))

;;; Validation: a submission is checked against what its form declares
;;; (SEED-D28) — the form the branch renders, rebuilt for the request.  A
;;; field's constraints are written on its BY axis, as properties of entry
;;; (:required); its IS gives the character its value must have.

(defun blank-value-p (value)
  (or (null value)
      (and (stringp value)
           (zerop (length (string-trim '(#\Space #\Tab #\Newline #\Return) value))))))

(defun whole-number-p (value)
  (or (integerp value)
      (and (stringp value)
           (handler-case (progn (parse-integer (string-trim '(#\Space #\Tab) value)) t)
             (error () nil)))))

(defun decimal-number-p (value)
  "True if VALUE is a real, or text writing one in decimal: a sign, if any,
   and digits, with a point among or after them, as 61.8, -3 or .5."
  (or (realp value)
      (and (stringp value)
           (let* ((text (string-trim '(#\Space #\Tab) value))
                  (start (if (and (plusp (length text)) (find (char text 0) "+-")) 1 0))
                  (point (position #\. text :start start))
                  (digits (remove #\. (subseq text start))))
             (and (plusp (length digits))
                  (every #'digit-char-p digits)
                  (or (null point) (null (position #\. text :start (1+ point)))))))))

;;; ===================================================================
;;; SECTION: Presentations — how a value is presented and read (SEED-0028, step B6)
;;; ===================================================================

;;; A field holds what is stored — a time in milliseconds, a decimal as an
;;; exact rational, a choice as its keyword — and presents it as text, from
;;; which a submission is read back.  Its IS chooses how, from a table of
;;; presentations, by tests over IS and ranks, as renderers are chosen (step
;;; B4): each presents a value as text and reads text back, refusing what it
;;; cannot read with a message.  A value submitted as it was presented keeps
;;; the stored one (SEED-D154), so that a presentation that rounds moves
;;; nothing not edited.  A presentation that needs what IS cannot carry as
;;; plain data, as a count of bars needs its series, reads it from the
;;; presentation context its branch supplies, by the key IS names.

(defstruct (presentation (:copier nil))
  "A presentation: its NAME; TEST, a function of an IS axis, true if it
   presents values of that IS; RANK, a number, higher preferred; PRESENT, a
   function of a value, its IS and its node, returning text; READ, a
   function of text, the IS and the node, returning the value and true, or
   NIL, NIL and a message; and its DOCUMENTATION."
  name test (rank 0) present read documentation)

(defvar *presentations* nil
  "The presentations registered, the latest first.")

(defun register-presentation (presentation)
  "Make PRESENTATION the one its name names, the latest registered."
  (setf *presentations* (cons presentation (remove (presentation-name presentation) *presentations*
                                                   :key #'presentation-name)))
  presentation)

(defmacro define-presentation (name (is-var) &key (rank 0) (test t) present read documentation)
  "Register the presentation NAME: TEST, a form over IS-VAR, an IS axis, is
   true for the values it presents; RANK, a number, orders it among those;
   PRESENT, a function of a value, its IS and its node, gives its text; and
   READ, a function of text, the IS and the node, gives the value and true,
   or NIL, NIL and a message saying what is required."
  `(register-presentation
    (make-presentation :name ,name :rank ,rank :documentation ,documentation
                       :test (lambda (,is-var) (declare (ignorable ,is-var)) ,test)
                       :present ,present :read ,read)))

(defun select-presentation (is)
  "The presentation of values whose IS is the axis IS: of those whose test
   it passes, the one of highest rank, the latest registered among equals."
  (let ((chosen nil))
    (dolist (presentation *presentations* chosen)
      (when (and (funcall (presentation-test presentation) is)
                 (or (null chosen) (> (presentation-rank presentation) (presentation-rank chosen))))
        (setf chosen presentation)))))

(defvar *presentation-context* nil
  "A plist of what presentations read that IS cannot carry, as a series'
   bars, bound by a branch, or else its envelope stage's, kept in its
   reported state.")

(defmacro with-presentation-context ((&rest plist) &body body)
  "Run BODY with the presentation context PLIST."
  `(let ((*presentation-context* (list ,@plist)))
     ,@body))

(defun presentation-context (key)
  "What the presentation context holds under KEY; an error if it holds
   nothing there."
  (let* ((context (or *presentation-context*
                      (getf seed.generate:*reported-state* :presentation-context)))
         (value (getf context key :absent)))
    (when (eq value :absent)
      (error "The presentation context holds nothing under ~s." key))
    value))

(defun present-as (is value &optional node)
  "VALUE, whose IS is the axis or spec IS, presented as text."
  (let ((is (if (axis-p is) is (parse-axis :is is))))
    (funcall (presentation-present (select-presentation is)) value is node)))

(defun read-as (is text &optional node)
  "The value TEXT reads as, for the IS axis or spec IS: the value and true,
   or NIL, NIL and a message saying what is required."
  (let ((is (if (axis-p is) is (parse-axis :is is))))
    (funcall (presentation-read (select-presentation is)) text is node)))

(defun item-is (list-field)
  "The IS of LIST-FIELD's items: its IS's entry :items, or else text."
  (parse-axis :is (or (axis-entry (mfn-is-axis list-field) :items) '(:string))))

(defun presented-value (node)
  "NODE's value as its IS presents it: for a list field, its items' values,
   each presented as its items' IS gives."
  (if (list-field-p node)
      (let ((is (item-is node)))
        (mapcar (lambda (item) (present-as is (if (typep item 'manifestation) (mfn-value item) item) node))
                (mfn-members node)))
      (present-as (mfn-is-axis node) (mfn-value node) node)))

(defun stored-value (node)
  "What NODE holds: its value, or for a list field its items' values."
  (if (list-field-p node)
      (mapcar (lambda (item) (if (typep item 'manifestation) (mfn-value item) item)) (mfn-members node))
      (mfn-value node)))

(defun read-field (node text)
  "The value TEXT, submitted for the field NODE, reads as: the value and
   true, or NIL, NIL and a message.  A list field's items are each read as
   its items' IS gives."
  (if (list-field-p node)
      (if (and (listp text) (every #'stringp text))
          (let ((is (item-is node)) (items nil))
            (dolist (item text (values (nreverse items) t))
              (multiple-value-bind (value readp message) (read-as is item node)
                (unless readp
                  (return (values nil nil (format nil "~a is not read: ~a" item message))))
                (push value items))))
          (values nil nil "A list of items is required."))
      (read-as (mfn-is-axis node) text node)))

(defun trimmed (text)
  (string-trim '(#\Space #\Tab #\Newline #\Return) text))

;;; The presentations of the values forms hold so far.

(define-presentation :text (is)
  :documentation "Anything else: text as it is, and any other value as it prints."
  :present (lambda (value is node)
             (declare (ignore is node))
             (cond ((null value) "") ((stringp value) value) (t (princ-to-string value))))
  :read (lambda (text is node) (declare (ignore is node)) (values text t)))

(define-presentation :integer (is)
  :rank 5 :test (eq :integer (first (axis-terms is)))
  :documentation "A whole number, as it prints, read back by its digits."
  :present (lambda (value is node)
             (declare (ignore is node))
             (if (null value) "" (princ-to-string value)))
  :read (lambda (text is node)
          (declare (ignore is node))
          (cond ((blank-value-p text) (values nil t))
                ((whole-number-p text) (values (parse-integer (trimmed text)) t))
                (t (values nil nil "A whole number is required.")))))

(define-presentation :float (is)
  :rank 5 :test (eq :float (first (axis-terms is)))
  :documentation "A decimal, held exactly: with all its IS's :places, if it names them, and
                  read with no more; else with the fewest places that write it, or six.  A
                  decimal held as text is presented as it is."
  :present (lambda (value is node)
             (declare (ignore node))
             (if (or (null value) (stringp value))
                 (or value "")
                 (let ((places (axis-entry is :places))
                       (number (exact-number value)))
                   (if places
                       (units-text (round (* number (expt 10 places))) places)
                       (or (decimal-text number)
                           (decimal-text (/ (round (* number 1000000)) 1000000)))))))
  :read (lambda (text is node)
          (declare (ignore node))
          (let ((places (axis-entry is :places)))
            (cond ((blank-value-p text) (values nil t))
                  ((not (decimal-number-p text))
                   (values nil nil (if places
                                       (format nil "A number of at most ~d decimal place~:p is required." places)
                                       "A number, in decimal, is required.")))
                  (places
                   (let ((units (to-units (parse-decimal text) places)))
                     (if units
                         (values (/ units (expt 10 places)) t)
                         (values nil nil (format nil "A number of at most ~d decimal place~:p is required."
                                                 places)))))
                  (t (values (parse-decimal text) t))))))

(define-presentation :time (is)
  :rank 10 :test (axis-term-p is :time)
  :documentation "A time, held in milliseconds since the Unix epoch, as ISO 8601 text in UTC:
                  a date at midnight, a date and time otherwise (SEED-D137)."
  :present (lambda (value is node)
             (declare (ignore is node))
             (cond ((null value) "") ((stringp value) value) (t (format-time value))))
  :read (lambda (text is node)
          (declare (ignore is node))
          (cond ((blank-value-p text) (values nil t))
                ((and (stringp text) (parse-time (trimmed text))) (values (parse-time (trimmed text)) t))
                (t (values nil nil "A date, as 2011-12-06, or a date and time in UTC, as 2011-12-06T14:30Z, is required.")))))

(define-presentation :keyword (is)
  :rank 5 :test (eq :keyword (first (axis-terms is)))
  :documentation "A keyword, as its name in lower case, read back as one of its node's BY's
                  :options, which no name from a client is interned beyond."
  :present (lambda (value is node)
             (declare (ignore is node))
             (if (null value) "" (string-downcase (symbol-name value))))
  :read (lambda (text is node)
          (declare (ignore is))
          (let ((options (and node (axis-entry (mfn-by-axis node) :options))))
            (cond ((blank-value-p text) (values nil t))
                  ((and (stringp text)
                        (find (trimmed text) options :test #'string-equal
                              :key (lambda (option) (if (symbolp option) (symbol-name option) option))))
                   (values (find (trimmed text) options :test #'string-equal
                                 :key (lambda (option) (if (symbolp option) (symbol-name option) option)))
                           t))
                  (t (values nil nil (format nil "One of ~{~(~a~)~^, ~} is required." options)))))))

(defun validate-submission (tree collection fields)
  "Check FIELDS, a submission's plist of declared field names to text,
   against the fields TREE declares in COLLECTION.  Return the errors, each a
   plist (:field NAME :message MESSAGE), or NIL when there are none.  A
   :required field must not be blank or missing; any other, submitted as it
   was presented, passes; and the rest must be read as their IS's
   presentation reads them — a whole number, a decimal, a time in ISO 8601,
   one of a choice's options (SEED-D137; SEED-0028, step B6)."
  (loop :for field :in (view-fields tree)
        :for node := (getf field :node)
        :for name := (getf field :name)
        :for value := (getf fields name)
        :when (member collection (getf field :collections))
          :append (cond ((blank-value-p value)
                         (when (member :required (mfn-by node))
                           (list (list :field name :message "A value is required."))))
                        ((equal value (presented-value node)) nil)
                        (t (multiple-value-bind (read readp message) (read-field node value)
                             (declare (ignore read))
                             (unless readp
                               (list (list :field name :message message))))))))

(defun read-submission (tree collection fields)
  "The values FIELDS, a submission's plist of declared field names to text,
   give the fields TREE declares in COLLECTION, read back as their IS's
   presentations read them (SEED-0028, step B6): a field not submitted, or
   submitted as it was presented, keeps what it holds (SEED-D154).  Return
   two values: a plist of field names and values; and the errors, each a
   plist (:field NAME :message MESSAGE), a :required field blank among
   them."
  (let ((read nil) (errors nil))
    (dolist (field (view-fields tree))
      (let* ((node (getf field :node))
             (name (getf field :name))
             (text (getf fields name :absent)))
        (when (member collection (getf field :collections))
          (cond ((eq text :absent) (setf (getf read name) (stored-value node)))
                ((and (blank-value-p text) (member :required (mfn-by node)))
                 (push (list :field name :message "A value is required.") errors))
                ((equal text (presented-value node)) (setf (getf read name) (stored-value node)))
                (t (multiple-value-bind (value readp message) (read-field node text)
                     (if readp
                         (setf (getf read name) value)
                         (push (list :field name :message message) errors))))))))
    (values read (nreverse errors))))

;;; ===================================================================
;;; SECTION: Rendering — generate methods for uim-web
;;; ===================================================================

;;; The generate generic here is distinct from seed.modulate's generate, by
;;; design: seed.modulate delegates to it via the *generate-foreign* hook for
;;; manifestation objects, and we delegate back via the (uim-web t) catch-all
;;; for any old-grammar component embedded in a manifestation tree. This lets
;;; the two systems coexist during the migration.

(defgeneric generate (medium component)
  (:documentation "Generate output markup for a manifestation on a given medium."))

(defmethod generate ((medium seed.modulate::uim-web) (m t))
  "Catch-all: a non-manifestation component (e.g. an old-grammar uic object,
   produced by an :adapting processor) embedded in a manifestation tree.
   Delegate to seed.modulate's generate.  A rendering does not pass through
   old-grammar components, so a manifestation inside one begins a rendering
   of its own, with its own membership and stops (SEED-O122)."
  (let ((*rendering* nil))
    (seed.modulate::generate medium m)))

;;; The root of a rendered tree begins a rendering, which runs the passes
;;; over the whole tree before any of it is generated (SEED-D124,
;;; SEED-D125); generation then reads the rendering's tables, and the
;;; controls it holds are rendered by the header helper.

;;; A manifestation whose recorded context differs from the one being
;;; rendered around it is the root of its branch's view, or of a part of one
;;; embedded elsewhere: it declares the context, and its members are rendered
;;; within it, so they do not repeat it.

(defun declare-context (tree context)
  "Add the attributes declaring CONTEXT to the top element of a Spinneret
   TREE, with the place stored for its branch (SEED-D71)."
  (if (and (consp tree) (keywordp (first tree)))
      (list* (first tree) (append (seed.modulate::context-attributes context)
                                  (place-attributes context)
                                  (rest tree)))
      tree))

;;; The navigation projection (SEED-D38, SEED-D40) is marked on the tree as
;;; it is rendered, from the stops the rendering's second pass counted.
;;; Stops are fields, widgets and controls; groups are nodes holding two or
;;; more stops; a node holding one stop collapses into it, and the stop
;;; takes its key.  Toolbars, list fields and the root of each rendered tree
;;; are groups even with one stop, so that a client finds a pane's row of
;;; banks and work area among its outermost marked elements (SEED-D70).
;;; Anything not a manifestation, such as an old-grammar region, is left
;;; unmarked, so that navigation does not enter it.

(defvar *nav-root* nil
  "True while generating the root of a rendered tree.")

(defvar *nav-parent* nil
  "The manifestation whose members are being generated, for positional
   keys.")

(defvar *nav-collapsed-key* nil
  "The key of the outermost node collapsed into the single stop it holds,
   for that stop to take.")

(defparameter +stop-modalities+ '(:entering :choosing :cycling :activating :submitting)
  "Modalities that make an atom a stop (SEED-D38).")

(defun link-address (value)
  "VALUE, if it is an address a link may lead to (SEED-D81): a path from the
   root, or an http or https URL; else NIL.  Other schemes, such as
   javascript:, and protocol-relative and relative addresses, are not."
  (and (stringp value)
       (flet ((starts (prefix)
                (and (> (length value) (length prefix))
                     (string-equal prefix value :end2 (length prefix)))))
         (or (and (starts "/") (not (starts "//")))
             (starts "http://")
             (starts "https://")))
       value))

(defun link-p (m)
  "True if M is a link whose address may be followed."
  (and (typep m 'mfn-atom)
       (member :linking (mfn-by m))
       (link-address (mfn-value m))
       t))

(defun sort-item-p (m)
  "True if M is an item of a sortable sequence (SEED-D114)."
  (and (typep m 'manifestation) (rendered-sorting m) t))

(defun sort-group-p (m)
  "True if M is an item of a sortable sequence that holds stops of its own,
   and so is a group, however few they are."
  (and (sort-item-p m) (getf (rendered-sorting m) :group) t))

(defun nav-stop-p (m)
  "True if M is a stop: a widget, an atom whose modality is interactive, a
   link with an address it may lead to, or an item of a sortable sequence
   that holds no stops, which is picked up as a stop is reached."
  (and (typep m 'manifestation)
       (not (list-field-p m))
       (or (and (provisioning-modality (mfn-by m)) t)
           (and (typep m 'mfn-atom) (intersection +stop-modalities+ (mfn-by m)) t)
           (link-p m)
           (and (sort-item-p m) (not (sort-group-p m))))))

(defun nav-field-p (m)
  "True if M is a stop whose wrapper takes focus, a field or a widget, which
   a person edits after entering it (SEED-D39)."
  (and (nav-stop-p m)
       (or (provisioning-modality (mfn-by m))
           (intersection '(:entering :choosing) (mfn-by m)))
       t))

(defun toolbar-p (m)
  (and (typep m 'mfn-sequence) (member :controls (mfn-as m)) t))

(defun nav-kind (m)
  "What M is in the projection: :STOP, :GROUP, :COLLAPSED into the one stop
   it holds, or NIL."
  (cond ((nav-stop-p m) :stop)
        ((list-field-p m) :group)
        ((sort-group-p m) :group)
        (t (let ((count (rendered-stop-count m)))
             (cond ((zerop count) nil)
                   ((or (>= count 2) (toolbar-p m) *nav-root*) :group)
                   (t :collapsed))))))

(defun nav-key (m)
  "M's navigation key (SEED-D40): its name; else its record, as the rows of
   a list of records carry; else a control's action; else its position
   among its parent's members, written with #."
  (let ((value (mfn-value m))
        (position (and *nav-parent* (typep *nav-parent* '(or mfn-sequence mfn-container))
                       (position m (mfn-members *nav-parent*)))))
    (cond ((sort-item-p m) (getf (rendered-sorting m) :key))
          ((mfn-name m) (lisp->camel-case (mfn-name m)))
          ((mfn-record m) (princ-to-string (mfn-record m)))
          ((and (typep m 'mfn-atom)
                (intersection '(:activating :submitting) (mfn-by m))
                (consp value) (getf value :action))
           (string-downcase (string (getf value :action))))
          (position (format nil "#~d" position)))))

(defun tree-parts (tree)
  "The tag, attributes and children of a Spinneret element TREE."
  (let ((rest (rest tree)) (attributes nil))
    (loop :while (and rest (keywordp (first rest)) (rest rest))
          :do (push (first rest) attributes)
              (push (second rest) attributes)
              (setf rest (cddr rest)))
    (values (first tree) (nreverse attributes) rest)))

(defun tree-has-id-p (tree id)
  "True if an element of TREE has the id ID."
  (and (consp tree)
       (or (and (keywordp (first tree))
                (equal id (multiple-value-bind (tag attributes) (tree-parts tree)
                            (declare (ignore tag))
                            (getf attributes :id))))
           (some (lambda (child) (tree-has-id-p child id))
                 (if (keywordp (first tree))
                     (nth-value 2 (tree-parts tree))
                     tree)))))

(defun nav-hint-id (m)
  (and (mfn-name m) (format nil "seed-hint-~a" (lisp->camel-case (mfn-name m)))))

(defun nav-hint (id)
  "The element describing how to edit a field, read by assistive technology
   and hidden from view."
  `(:span :class "is-sr-only" :id ,id "Press Enter to edit."))

(defun nav-annotate (tree kind key m)
  "TREE, M's rendering, with the attributes marking it as a stop or group of
   KIND with KEY, and the roles and focus of SEED-D73: a group takes the
   role group unless it has a role; a field's wrapper is focusable from
   script, a group labelled by the field's label and described by how to
   edit it."
  (if (not (and (consp tree) (keywordp (first tree))))
      tree
      (multiple-value-bind (tag attributes children) (tree-parts tree)
        (let* ((field (and (eq kind :stop) (nav-field-p m)))
               (label-id (field-label-id m))
               (hint-id (and field (nav-hint-id m)))
               (sort-hint (and (sort-item-p m) (sort-hint-id (getf (rendered-sorting m) :sequence))))
               (added
                 (append (list :data-nav (string-downcase (string kind)))
                         (and key (list :data-nav-key key))
                         ;; An item of a sortable sequence is an item of its
                         ;; list, described by how to pick it up (SEED-D114).
                         (and (sort-item-p m) (not (getf attributes :role))
                              (list :role "listitem"))
                         (and (or (eq kind :group) field)
                              (not (sort-item-p m))
                              (not (getf attributes :role))
                              (list :role "group"))
                         (and field (list :tabindex "-1"))
                         (and field
                              (if (and label-id (tree-has-id-p tree label-id))
                                  (list :aria-labelledby label-id)
                                  (and (not (getf attributes :aria-label))
                                       (list :aria-label (field-label m)))))
                         (and (or hint-id sort-hint)
                              (list :aria-describedby
                                    (format nil "~{~a~^ ~}" (remove nil (list hint-id sort-hint)))))
                         (and (eq kind :group) (mfn-label m)
                              (not (getf attributes :aria-label))
                              (not (getf attributes :aria-labelledby))
                              (list :aria-label (mfn-label m))))))
          `(,tag ,@added ,@attributes ,@children ,@(and hint-id (list (nav-hint hint-id))))))))

(defmethod generate :around ((medium seed.modulate::uim-web) (m manifestation))
  ;; The root of a rendered tree begins a rendering first.
  (unless *rendering*
    (return-from generate
      (let ((*rendering* (make-rendering medium m)) (*nav-root* t))
        (generate medium m))))
  (let* ((kind (nav-kind m))
         (key (case kind
                (:stop (or *nav-collapsed-key* (nav-key m)))
                (:group (nav-key m))))
         (tree (let ((*nav-root* nil)
                     (*nav-parent* m)
                     (*nav-collapsed-key* (and (eq kind :collapsed)
                                               (or *nav-collapsed-key* (nav-key m))))
                     (context (mfn-context m)))
                 (if (and context (not (equal context seed.modulate::*rendered-context*)))
                     (declare-context (let ((seed.modulate::*rendered-context* context))
                                        (call-next-method))
                                      context)
                     (call-next-method)))))
    (if (member kind '(:stop :group))
        (nav-annotate tree kind key m)
        tree)))

;;; ===================================================================
;;; SECTION: Provisioning — generate methods for BY :provision-* modalities
;;; ===================================================================

;;; Provisioning modalities describe abstract modes of human engagement with
;;; rich content.  The generate methods here are specialized per medium; the
;;; uim-web methods emit the HTML structure and JavaScript setup for the
;;; concrete browser widgets.

(defun provisioning-modality (by-spec)
  "Return the first :provision-* keyword found in a :by modality list, or nil."
  (find-if (lambda (k) (and (keywordp k)
                             (> (length (string k)) 10)
                             (string= "PROVISION-" (string k) :end2 10)))
           by-spec))

(defun provision-token (name system branch)
  "Build an element-id token from NAME, SYSTEM and BRANCH keywords, matching
   the naming convention used by the existing Seed client-side code."
  (format nil "~@[~a-~]~a~@[-~a~]"
          (when name (string-downcase (string name)))
          (if system (string-downcase (string system)) "local")
          (when branch (string-downcase (string branch)))))

(defparameter +editor-languages+ '((:markdown . "markdown"))
  "The editor language for each AS format role that names one.  A body with
   none gets the editor's default.")

(defun editor-language (m)
  "The editor language M's AS format role names, or NIL."
  (loop :for role :in (mfn-as m)
        :thereis (rest (assoc role +editor-languages+))))

;;; ===================================================================
;;; SECTION: Renderers — a table per medium (SEED-0028, step B4)
;;; ===================================================================

;;; How a node is rendered is chosen from a table, not a closed `case`
;;; (SEED-O88): each renderer is registered for a medium's class, with a
;;; test over the node's axes — IS among them — and a rank; the renderer
;;; whose test passes with the highest rank renders the node, the latest
;;; registered among equals, so that an add-on registers its own, or
;;; overrides one, as JSON Forms ranks its testers and Causeway chains its
;;; factories (SEED-0024).  Renderers return the node's body; the generate
;;; methods add what every node of their class takes, as a header of
;;; controls.

(defstruct (renderer (:copier nil))
  "A renderer: its NAME; the class of MEDIUM it renders for; TEST, a
   function of a node, true if it renders it; RANK, a number, higher
   preferred; FUNCTION, of the medium and the node, returning the node's
   body; and its DOCUMENTATION."
  name medium test (rank 0) function documentation)

(defvar *renderers* nil
  "The renderers registered, the latest first.")

(defun register-renderer (renderer)
  "Make RENDERER the one its name names, the latest registered."
  (setf *renderers* (cons renderer (remove (renderer-name renderer) *renderers*
                                           :key #'renderer-name)))
  renderer)

(defmacro define-renderer (name ((medium-var medium-class) node-var) &body body)
  "Register the renderer NAME for media of MEDIUM-CLASS: BODY, with
   MEDIUM-VAR and NODE-VAR bound, returns a node's body.  BODY may begin
   with a documentation string, then :RANK, a number (0 by default), and
   :TEST, a form over NODE-VAR, true for the nodes it renders (every node,
   by default)."
  (let ((documentation (and (stringp (first body)) (rest body) (pop body)))
        (rank 0) (test t))
    (loop :while (member (first body) '(:rank :test))
          :do (ecase (pop body)
                (:rank (setf rank (pop body)))
                (:test (setf test (pop body)))))
    `(register-renderer
      (make-renderer :name ,name :medium ',medium-class :rank ,rank
                     :documentation ,documentation
                     :test (lambda (,node-var) (declare (ignorable ,node-var)) ,test)
                     :function (lambda (,medium-var ,node-var)
                                 (declare (ignorable ,medium-var ,node-var))
                                 ,@body)))))

(defun select-renderer (medium node)
  "The renderer of NODE for MEDIUM: of those registered for its class whose
   test NODE passes, the one of highest rank, the latest registered among
   equals; or NIL."
  (let ((chosen nil))
    (dolist (renderer *renderers* chosen)
      (when (and (typep medium (renderer-medium renderer))
                 (funcall (renderer-test renderer) node)
                 (or (null chosen) (> (renderer-rank renderer) (renderer-rank chosen))))
        (setf chosen renderer)))))

(defun render-body (medium node)
  "NODE's body for MEDIUM, as its renderer gives it, or NIL if none renders
   it."
  (let ((renderer (select-renderer medium node)))
    (and renderer (funcall (renderer-function renderer) medium node))))

(defun provisioning-p (node kind)
  "True if NODE's BY provisions KIND, as :provision-text."
  (eq kind (provisioning-modality (mfn-by node))))

;;; Provisioned nodes, ranked above the modalities', since a provisioned
;;; node's widget is what engages with it.  The chart's renderer is its
;;; add-on's (seed.mod.fin-chart).

(define-renderer :provision ((medium seed.modulate::uim-web) m)
  "A provisioned node no renderer of its own renders, as a sheet or a graph
   is now: an element marked with its kind, which a widget may fill."
  :rank 15
  :test (provisioning-modality (mfn-by m))
  `(:div :class ,(format nil "mfn-provision ~(~a~)" (provisioning-modality (mfn-by m)))
         ,@(when (mfn-name m) (list :id (string-downcase (string (mfn-name m)))))))

(define-renderer :provision-text ((medium seed.modulate::uim-web) m)
  "The text editor, the registered seedEditor component (SEED-D32):
   server-fetched content, when the value is (system branch), loaded from
   the branch its parameters name, through that branch's text protocol,
   which supplies any draft; direct content the text, or its draft.  Its
   language follows the field's AS format role (SEED-D30).  A named editor
   is a field."
  :rank 20
  :test (provisioning-p m :provision-text)
  (let* ((name (mfn-name m))
         (value (mfn-value m))
         (sys-branch (and (listp value) (= 2 (length value)) value))
         (system (first sys-branch))
         (branch (second sys-branch))
         (token  (if sys-branch
                     (format nil "cm-texteditor-~a-~a"
                             (string-downcase (string system))
                             (string-downcase (string branch)))
                     (format nil "cm-~a" (or (and name (string-downcase (string name)))
                                             "editor"))))
         (language (editor-language m))
         (params (append (and sys-branch
                              (list :system (string-downcase (string system))
                                    :branch (string-downcase (string branch))))
                         (and language (list :language language))))
         (editor `(:div :id ,token
                        :class "mfn-provision provision-text"
                        :x-data "seedEditor"
                        ,@(and params
                               (list :data-seed-params (seed.generate::json-convert-to params)))
                        ,@(unless sys-branch
                            (list :data-content (or (field-draft-value m)
                                                    (if (stringp value) value ""))))
                        ,@(and (mfn-label m) (list :aria-label (mfn-label m)))
                        ,@(field-attributes m)
                        ,@(error-attributes m))))
    (if (error-message m)
        `(:div :class "mfn-field" ,editor ,@(error-message m))
        editor)))

;;; ===================================================================
;;; SECTION: Layout — CSS grid positioning for sequence items
;;; ===================================================================

(defun locate-item (layout index total-members item-html)
  "Apply CSS grid positioning to a rendered item according to a LAYOUT
   directive.  LAYOUT is e.g. (:horizontal :even) or (:vertical :of 3 1 1 1).
   INDEX is the item's position; TOTAL-MEMBERS is the count.  ITEM-HTML is
   the spinneret tree for the item.  Returns the tree with :style added."
  (when (and layout (consp layout) (>= (length layout) 2))
    (destructuring-bind (direction style &rest props) layout
      (when (member direction '(:horizontal :vertical))
        (let ((default-segments 12))
          (case style
            ((:even :of)
             (let* ((divisions (or (first props) default-segments))
                    (width (/ divisions total-members))
                    (start-index index)
                    (next-index 0))
               (if (eq :of style)
                   ;; Proportional: each item gets its declared proportion.
                   ;; Props = (total p1 p2 p3 ...) where p1+p2+... = total.
                   (setf width 1
                         start-index (loop :for i :in (rest props)
                                           :for x :below index
                                           :summing i)
                         next-index (if (= index (1- total-members))
                                        (first props)
                                        (+ start-index (nth index (rest props)))))
                   ;; Even: each item gets equal width.
                   (setf start-index (floor (* width index))
                         next-index  (floor (* width (1+ index)))))
               ;; Splice :style into the item-html tree. The tree is
               ;; (:div :class "..." ... content) — we insert after the tag.
               (let* ((grid-prop (if (eq direction :horizontal)
                                     "grid-column" "grid-row"))
                      (style-val (format nil "~a-start: ~a; ~a-end: ~a;"
                                         grid-prop (1+ start-index)
                                         grid-prop (1+ next-index))))
                 ;; Find existing :style in the item's plist and extend it,
                 ;; or insert a new one.
                 (if (and (consp item-html) (keywordp (first item-html)))
                     (let ((rest-items (rest item-html))
                           (existing-style-pos (position :style (rest item-html))))
                       (if existing-style-pos
                           (setf (nth (1+ existing-style-pos) rest-items)
                                 (format nil "~a ~a"
                                         (nth (1+ existing-style-pos) rest-items)
                                         style-val))
                           ;; Insert :style after the tag keyword.
                           (setf rest-items (list* :style style-val rest-items)))
                       (cons (first item-html) rest-items))
                     item-html))))))))))


(defun operation-attributes (operation)
  "The attributes by which a control runs OPERATION, a list of a mode, the
   operation and its arguments, in the client: the operation's name, as
   mode:operation, and its arguments, as a JSON array, keywords written as
   names in lower case."
  (destructuring-bind (mode name &rest arguments) operation
    (list :data-seed-operation (format nil "~(~a~):~(~a~)" mode name)
          :data-seed-arguments (com.inuoe.jzon:stringify
                                (map 'vector (lambda (argument)
                                               (if (keywordp argument)
                                                   (string-downcase (symbol-name argument))
                                                   argument))
                                     arguments)))))

(defun field-draft-value (m)
  "The draft of the field M for its record, if the reported state holds one."
  (and (rendered-collections m)
       (field-draft (mfn-name m) (rendered-record m))))

(defun field-attributes (m)
  "The attributes by which the client gathers and submits collections, for a
   field or a :submitting node M: the field's name and every collection it
   belongs to; the collection a node submits; a self-submitting field's
   action; and aria-required for a :required field."
  (let ((field-p (rendered-collections m)))
    (append
     (when field-p
       (list :data-seed-field (lisp->camel-case (mfn-name m))
             :data-seed-in (format nil "~{~a~^ ~}"
                                   (mapcar #'lisp->camel-case (rendered-collections m)))))
     (when (rendered-submits-to m)
       (list :data-seed-submits (lisp->camel-case (rendered-submits-to m))))
     (when (and field-p (mfn-submits m))
       (list :data-action (string-downcase (string (getf (mfn-submits m) :action)))))
     (when (and field-p (member :required (mfn-by m)))
       (list :aria-required "true")))))

(defun field-error-id (m)
  (format nil "seed-error-~a" (lisp->camel-case (mfn-name m))))

(defun field-label-id (m)
  "The id of the element labelling the named node M, or NIL when M has no
   name to make it from."
  (and (mfn-name m) (format nil "seed-label-~a" (lisp->camel-case (mfn-name m)))))

(defun field-label (m)
  "The label of M (SEED-D96): its own, or else its name."
  (or (mfn-label m)
      (and (mfn-name m) (lisp->camel-case (mfn-name m)))
      ""))

(defun label-element (m)
  "The element holding M's label, with the id its field refers to."
  (let ((id (field-label-id m)))
    `(:label ,@(and id (list :id id)) (:span ,(field-label m)))))

(defun labelled-by (m)
  "The attributes associating the field M with its label."
  (let ((id (field-label-id m)))
    (and id (list :aria-labelledby id))))

(defun field-error-messages (m)
  (and (rendered-collections m) (field-errors (mfn-name m) (rendered-record m))))

(defun error-attributes (m)
  "For a field M with errors, the attributes marking it invalid and linking
   it to their message."
  (when (field-error-messages m)
    (list :aria-invalid "true" :aria-describedby (field-error-id m))))

(defun error-message (m)
  "For a field M with errors, the element holding their message, as a list
   of one, to follow the field."
  (let ((messages (field-error-messages m)))
    (when messages
      (list `(:p :class "help is-danger mfn-error" :id ,(field-error-id m)
                 ,(format nil "~{~a~^ ~}" messages))))))

(defun collection-alert (m)
  "For a collection M with errors of the whole collection, an alert holding
   their messages, as a list of one."
  (let ((messages (and (collection-node-p m)
                       (collection-errors (mfn-name m) (rendered-record m)))))
    (when messages
      (list `(:div :role "alert" :class "notification is-danger mfn-errors"
                   ,@(loop :for message :in messages :collect `(:p ,message)))))))

(defun collection-attributes (m)
  "The attributes of a collection M: the ARIA role form, with its name as the
   accessible name and as data-seed-collection, and the record it edits, if
   any, as data-seed-record, which the client's envelopes name (SEED-D136).
   A collection is never an HTML form, which could not nest (SEED-D26)."
  (when (collection-node-p m)
    (let ((name (lisp->camel-case (mfn-name m)))
          (record (record-key (rendered-record m))))
      (list* :role "form" :aria-label name :data-seed-collection name
             (and record (list :data-seed-record record))))))

(defun record-key (record)
  "RECORD as the client names it: a name camel-cased, a position as a
   decimal, a string as it is; NIL for no record."
  (and record (navigation-key-string record)))

(defun navigation-key-string (key)
  "Render a navigation KEY for the client: a name camel-cased as field names
   are, or a position as a decimal string.  A positional path is not a key,
   and signals a type error rather than reaching the markup."
  (etypecase key
    (symbol  (lisp->camel-case key))
    (integer (princ-to-string key))
    (string  key)))

(defun emit-header (medium node &optional header-members)
  "Produce the header div for NODE if the rendering gave it controls or it
   has designated header members, else NIL. Controls and valence header
   members share the header region. Even a node with no valence has a header
   when it has controls."
  (let ((controls (rendered-controls node)))
    (when (or controls header-members)
      `(:div :class "mfn-header"
             ,@(loop :for hm :in header-members :collect (generate medium hm))
             ,@(loop :for c :in controls :collect (generate medium c))))))

(defun drag-handle-element ()
  "The element of a drag handle (SEED-D114): where a drag of its item
   begins, hidden from screen readers, who pick an item up from the
   keyboard.  The handle is not itself draggable: the client makes its item
   draggable, from the handle alone (SEED-D117), and a draggable handle
   would be dragged in its item's place."
  '(:span :class "mfn-drag-handle" :aria-hidden "true" "⠿"))

;;; An atom's renderers, by its first modality, as its `case` chose them.

(defun first-modality-p (node &rest modalities)
  "True if NODE's first modality is one of MODALITIES."
  (and (member (first (mfn-by node)) modalities) t))

(define-renderer :drag-handle ((medium seed.modulate::uim-web) m)
  "A drag handle (SEED-D114), marked by its AS."
  :rank 30
  :test (member :drag-handle (mfn-as m))
  (drag-handle-element))

(define-renderer :control ((medium seed.modulate::uim-web) m)
  "A control: a button the client's delegated listener handles by its
   data-action, posting data-args and data-target, and gathering the
   collection named by data-seed-submits; or, if its BY's entry :operation
   names one, running that operation in the client, posting no action."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :activating :submitting))
  (destructuring-bind (&key action label target args) (mfn-value m)
    (let ((operation (axis-entry (mfn-by-axis m) :operation)))
      `(:button :class ,(format nil "button mfn-control~@[ ~a~]"
                                (when action (string-downcase (string action))))
                ,@(when (and action (not operation))
                    (list :data-action (string-downcase (string action))))
                ,@(when operation (operation-attributes operation))
                ,@(when args
                    (list :data-args (seed.generate::json-convert-to args)))
                ,@(when target
                    (list :data-target (navigation-key-string target)))
                ,@(field-attributes m)
                ,(or label "")))))

(define-renderer :entering ((medium seed.modulate::uim-web) m)
  "A field entered as text, labelled, its value as its IS presents it, or
   its draft if it has one."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :entering))
  (let* ((display-value (or (field-draft-value m) (presented-value m)))
         (field-name (or (and (mfn-name m) (lisp->camel-case (mfn-name m))) "")))
    `(:div :class "mfn-atom entering"
           ,(label-element m)
           (:input :class "input" :type "text"
                   :value ,display-value
                   :name ,field-name
                   ,@(labelled-by m)
                   ,@(field-attributes m)
                   ,@(error-attributes m))
           ,@(error-message m))))

(define-renderer :choosing ((medium seed.modulate::uim-web) m)
  "A field chosen among its BY's entry :options, each as its IS presents
   it, the one its value or draft names selected."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :choosing))
  (let* ((options (axis-entry (mfn-by-axis m) :options))
         (field-name (or (and (mfn-name m) (lisp->camel-case (mfn-name m))) ""))
         (current-value (or (field-draft-value m) (presented-value m))))
    `(:div :class "mfn-atom choosing"
           ,(label-element m)
           (:span :class "select"
                  (:select :name ,field-name
                           ,@(labelled-by m)
                           ,@(field-attributes m)
                           ,@(error-attributes m)
                           ,@(loop :for opt :in options
                                   :collect (let* ((opt-str (present-as (mfn-is-axis m) opt m))
                                                   (selected (and (equalp opt-str current-value)
                                                                  '(:selected "selected"))))
                                              `(:option ,@selected ,opt-str)))))
           ,@(error-message m))))

(define-renderer :cycling ((medium seed.modulate::uim-web) m)
  "A field cycled through its states, showing its BY's entry :display."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :cycling))
  (let ((display (axis-entry (mfn-by-axis m) :display))
        (field-name (or (and (mfn-name m) (lisp->camel-case (mfn-name m))) "")))
    `(:div :class "mfn-atom cycling"
           (:button :name ,field-name
                    :class "button"
                    ,(or (and display (princ-to-string (first display)))
                         (princ-to-string (mfn-value m)))))))

(define-renderer :linking ((medium seed.modulate::uim-web) m)
  "A link: an anchor to its address, opening in a new tab, which it says to
   those who listen (SEED-D81).  An address it may not lead to is shown as
   its label, not linked."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :linking))
  (let* ((value (mfn-value m))
         (address (link-address value))
         (label (or (mfn-label m) (and (stringp value) value) "")))
    (if address
        `(:a :class "mfn-link" :href ,address
             :target "_blank" :rel "noopener noreferrer"
             ,label
             (:span :class "is-sr-only" " (opens in a new tab)"))
        `(:span :class "mfn-atom observing" ,label))))

(define-renderer :observing ((medium seed.modulate::uim-web) m)
  "A value observed, as its IS presents it, beside its label if it has one,
   marked with its first role."
  :rank 10
  :test (and (typep m 'mfn-atom) (first-modality-p m :observing))
  (let* ((as (mfn-as m))
         (display-value (presented-value m)))
    `(:span :class ,(format nil "mfn-atom observing~@[ ~a~]"
                            (when as (string-downcase (princ-to-string (first as)))))
            ,@(if (mfn-label m)
                  `((:span :class "mfn-label" ,(mfn-label m))
                    " "
                    (:span :class "mfn-value" ,display-value))
                  (list display-value)))))

(define-renderer :atom ((medium seed.modulate::uim-web) m)
  "Any other atom: its value, as text."
  :test (typep m 'mfn-atom)
  (let ((value (mfn-value m)))
    `(:span :class "mfn-atom" ,(if value (princ-to-string value) ""))))

(defmethod generate ((medium seed.modulate::uim-web) (m mfn-atom))
  "Generate HTML for an atomic manifestation: its body, as the renderer the
   table chooses for it gives it (SEED-0028, step B4), wrapped with a header
   when the rendering gave it controls (e.g. a per-item remove button)."
  (let ((body (render-body medium m))
        (header (emit-header medium m)))
    (if header
        `(:div :class "mfn-item-wrap" ,header ,body)
        body)))

(defun generate-item-list (medium items layout)
  "Generate a list of mfn-item divs from ITEMS, applying CSS grid positioning
   via LAYOUT when present."
  (let ((total (length items)))
    (loop :for item :in items
          :for ix :from 0
          :collect (let ((rendered `(:div :class "mfn-item" :index ,ix
                                         ,(generate medium item))))
                    (if layout
                        (or (locate-item layout ix total rendered) rendered)
                        rendered)))))

(defun list-field-items (m)
  "The values of the list field M's items: its draft's, if it has one, even
   an empty one; else its members'."
  (multiple-value-bind (draft found) (field-draft-value m)
    (if found draft (presented-value m))))

(defun generate-list-field (medium m)
  "Generate HTML for the list field M (SEED-D95): a group
   labelled by its label, carrying its field attributes, holding its items
   from its draft or its members — each with a remove control if it is
   :reducing — and, if it is :extending, an entry and an add control.  The
   controls name list edits, not actions; the entry is not a field."
  (declare (ignore medium))
  (let* ((by (mfn-by m))
         (label (field-label m))
         ;; A sortable list field's items are stops, or groups holding
         ;; their remove controls, keyed by their values (SEED-D114).
         (sorting (member :sorting by))
         (sort-name (and sorting (lisp->camel-case (mfn-name m)))))
    `(:div :class ,(format nil "mfn-list-field~{ ~(~a~)~}"
                           (remove-if-not (lambda (k) (member k by)) +list-modalities+))
           :role "group"
           ,@(labelled-by m)
           :data-seed-list "true"
           ,@(field-attributes m)
           ,@(error-attributes m)
           (:span :class "mfn-label" :id ,(field-label-id m) ,label)
           (:ul :class "mfn-list-items"
                ,@(when sorting
                    (list :data-seed-sort sort-name :data-seed-sort-axis "vertical"))
                ,@(loop :for item :in (list-field-items m)
                        :for index :from 0
                        :collect `(:li :class "mfn-list-item" :data-seed-item ,item
                                       ,@(when sorting
                                           (list :data-nav (if (member :reducing by) "group" "stop")
                                                 :data-nav-key (format nil "item-~a" item)
                                                 :aria-describedby (sort-hint-id sort-name)))
                                       ,@(when sorting (list (drag-handle-element)))
                                       (:span ,item)
                                       ,@(when (member :reducing by)
                                           `((:button :type "button"
                                                      :class "button mfn-control remove"
                                                      :data-nav "stop"
                                                      :data-nav-key ,(if sorting
                                                                         "remove"
                                                                         (format nil "item-~a" item))
                                                      :data-seed-list-op "reduce"
                                                      :data-seed-list-index ,(princ-to-string index)
                                                      :aria-label ,(format nil "Remove ~a" item)
                                                      "×"))))))
           ,@(when sorting (list (sort-hint sort-name)))
           ,@(when (member :extending by)
               (let ((hint-id (and (nav-hint-id m) (format nil "~a-entry" (nav-hint-id m)))))
                 `((:span :class "mfn-list-entry"
                          ;; The entry's wrapper is its stop, as a field's is (SEED-D39).
                          (:span :class "mfn-list-entry-field"
                                 :data-nav "stop" :data-nav-key "entry"
                                 :role "group" :tabindex "-1"
                                 :aria-label ,(format nil "New item for ~a" label)
                                 ,@(and hint-id (list :aria-describedby hint-id))
                                 (:input :class "input" :type "text" :data-seed-list-entry "true"
                                         :aria-label ,(format nil "New item for ~a" label))
                                 ,@(and hint-id (list (nav-hint hint-id))))
                          (:button :type "button" :class "button mfn-control add"
                                   :data-nav "stop" :data-nav-key "add"
                                   :data-seed-list-op "extend"
                                   "Add")))))
           ,@(error-message m))))

(defmethod generate ((medium seed.modulate::uim-web) (m mfn-sequence))
  "Generate HTML for a sequence manifestation. Items the rendering gave
   controls render those in their own headers; the sequence itself renders a
   header for any controls given at its level (plus valence header
   members). When a layout directive is present, items are positioned
   via CSS grid within each body group (or the whole member list if no
   valence)."
  (when (list-field-p m)
    (return-from generate (generate-list-field medium m)))
  (let* ((by (mfn-by m))
         (valence (mfn-valence m))
         (layout  (and (typep m 'mfn-sequence) (mfn-layout m)))
         (members (mfn-members m))
         (provisioned (and (provisioning-modality by)
                           (render-body medium m)))
         (class-parts (list "mfn-sequence"))
         (is-sorting  (member :sorting by))
         (is-reducing (member :reducing by)))

    (when is-sorting  (push "sortable" class-parts))
    (when is-reducing (push "reducable" class-parts))
    (when layout      (push "grid-layout" class-parts))
    (dolist (role (mfn-as m))
      (push (string-downcase (string role)) class-parts))

    (or provisioned
        (let ((class-string (format nil "~{~a~^ ~}" (reverse class-parts)))
              ;; A collection is a form; a sequence of controls, as a control
              ;; bank is, is a toolbar.
              (role (or (collection-attributes m)
                        (and (member :controls (mfn-as m)) (list :role "toolbar"))))
              (sort-parts nil))
          (when is-sorting
            ;; A sortable sequence is a list, marked with its name and its
            ;; axis, holding the instruction its items are described by and
            ;; the errors reported on it (SEED-D113, SEED-D114).
            (let ((name (lisp->camel-case (mfn-name m))))
              (setf role (append (list :data-seed-sort name
                                       :data-seed-sort-axis (string-downcase (string (sort-axis m))))
                                 (or role (list :role "list")))
                    sort-parts (append (sequence-alert m) (list (sort-hint name))))))
          (if valence
              (multiple-value-bind (header-members body-groups) (split-by-valence members valence)
                `(:div :class ,class-string ,@role
                       ,@(collection-alert m)
                       ,@(let ((h (emit-header medium m header-members))) (when h (list h)))
                       ,@(loop :for group :in body-groups
                               :collect `(:div :class "mfn-body-group"
                                               ,@(generate-item-list medium group layout)))))
              `(:div :class ,class-string ,@role
                     ,@(collection-alert m)
                     ,@sort-parts
                     ,@(let ((h (emit-header medium m))) (when h (list h)))
                     ,@(generate-item-list medium members layout)))))))

(defmethod generate ((medium seed.modulate::uim-web) (m mfn-container))
  "Generate HTML for a container manifestation."
  (let ((members (mfn-members m))
        (name (mfn-name m)))
    `(:div :class "mfn-container"
           ,@(when name (list :id (lisp->camel-case name)))
           ,@(collection-attributes m)
           ,@(collection-alert m)
           ,@(let ((h (emit-header medium m))) (when h (list h)))
           ,@(loop :for member :in members
                   :collect (generate medium member)))))

;;; Default methods for non-manifestation values passed through

(defmethod generate ((medium seed.modulate::uim-web) (m string))
  m)

(defmethod generate ((medium seed.modulate::uim-web) (m symbol))
  (when m (lisp->camel-case m)))

(defmethod generate ((medium seed.modulate::uim-web) (m null))
  nil)

;;; ===================================================================
;;; SECTION: Valence splitting helper
;;; ===================================================================

(defun split-by-valence (members valence)
  "Split sequence MEMBERS according to a VALENCE spec. Negative numbers take
   that many items into the header; positive numbers group the remaining items
   by that size. Returns two values: the header members, and a list of body
   groups. E.g. (-2 4) over 10 members => 2 header items, then groups of 4."
  (let ((header-items)
        (body-groups)
        (index 0)
        (member-count (length members)))
    (dolist (v valence)
      (if (minusp v)
          (let ((count (abs v)))
            (loop :for i :below count :while (< index member-count)
                  :do (push (nth index members) header-items)
                      (incf index)))
          (loop :while (< index member-count)
                :do (let ((group))
                      (loop :for i :below v :while (< index member-count)
                            :do (push (nth index members) group)
                                (incf index))
                      (push (nreverse group) body-groups)))))
    ;; Any members beyond the valence spec become a final group.
    (when (< index member-count)
      (push (nthcdr index members) body-groups))
    (values (nreverse header-items)
            (nreverse body-groups))))

;;; ===================================================================
;;; SECTION: Construction — building manifestations from dx-style specs
;;; ===================================================================

;;; construct is the runtime counterpart of express-new.  Where express-new
;;; walks a stored (fx) form, construct builds from live values in the branch's
;;; lexical scope.  It is called by the *dx-foreign* hook when the dx macro
;;; encounters a new-grammar (IS/AS/BY keyword) spec list.

(defun parse-dx-spec (spec-list)
  "Parse a dx spec list into its axis components. The spec list is a flat
   interleaving of axis keywords and their values, where values may be atoms
   or structured sub-forms:
     (:as :workspace (:layout :horizontal :even) :by :provision-text :name :main)
   Returns a plist of (:is ... :as-raw ... :by-raw ... :name ...) where the
   -raw values are lists ready for parse-as-spec / parse-by-spec."
  (let ((is) (as-parts) (by-parts) (name) (record) (label) (current-axis nil) (identity nil))
    (dolist (item spec-list)
      (cond
        ;; The value after an identity keyword is that value, whatever it is,
        ;; so that a field may be named :name (SEED-0028, step B1).
        (identity
         (case identity
           (:name   (setf name item))
           (:record (setf record item))
           (:label  (setf label item)))
         (setf identity nil))
        ((member item '(:name :record :label))
         (setf identity item current-axis nil))
        ;; An axis keyword: switch the current axis.
        ((member item '(:is :as :by))
         (setf current-axis item))
        ;; A value — an atom or a structured sub-form: append it to the
        ;; current axis.
        (current-axis
         (case current-axis
           (:as     (push item as-parts))
           (:by     (push item by-parts))
           (:is     (push item is))))))
    (list :is (nreverse is) :as-raw (nreverse as-parts)
          :by-raw (nreverse by-parts) :name name :record record :label label)))

(defun construct (spec-plist children)
  "Build a manifestation from a dx-style spec list and child values.
   SPEC-PLIST is the evaluated spec list from the dx macro, e.g.
     (:as :workspace (:layout :horizontal :even) :by :provision-text :name :main).
   CHILDREN is the content: nil, a single value, or a list of values (which may
   themselves be manifestations, strings, symbols, or other objects).

   Classification rules:
     - If CHILDREN is nil or atomic, build an mfn-atom.
     - If CHILDREN is a list, build an mfn-sequence with each element as a member.
       Elements that are already manifestations pass through; other values are
       wrapped as mfn-atoms."
  (let* ((parsed (parse-dx-spec spec-plist))
         (is-spec (getf parsed :is))
         (as-raw  (getf parsed :as-raw))
         (by-raw  (getf parsed :by-raw))
         (name    (getf parsed :name))
         (record  (getf parsed :record))
         (label   (getf parsed :label))
         ;; A single manifestation child is a sequence of one, not a value.
         (children (if (typep children 'manifestation) (list children) children)))
    (let* ((as (parse-axis :as as-raw))
           (by-written (parse-axis :by by-raw))
           (by (axis-with-terms by-written (or (axis-terms by-written) (list :observing)))))
      ;; A sequence that can gain or lose items is one even while it has
      ;; none, as an empty list field is.
      (if (or (and children (listp children))
              (and (null children) (intersection +list-modalities+ (axis-terms by))))
          ;; Sequence: each child is a member.
          (make-instance 'mfn-sequence
                         :value children
                         :is (resolve-is children (or is-spec (list :list)))
                         :as as :by by :name name :record record :label label
                         :members (loop :for child :in children
                                        :collect (ensure-manifestation child)))
          ;; Atom: single value or nil.
          (make-instance 'mfn-atom
                         :value children
                         :is (resolve-is children is-spec)
                         :as as :by by :name name :record record :label label)))))

(defun ensure-manifestation (value)
  "If VALUE is already a manifestation, return it unchanged.  Otherwise wrap
   it as an mfn-atom with inferred IS.  This lets dx children mix
   manifestations, strings, symbols, and other values freely."
  (if (typep value 'manifestation)
      value
      (make-instance 'mfn-atom
                     :value value
                     :is (list (infer-data-character value)))))

;;; ===================================================================
;;; SECTION: The envelope — submissions, drafts and focus
;;; ===================================================================

;;; Every request the client's dispatcher makes posts one envelope
;;; (SEED-D26).  ADAPT-ENVELOPE is the stage of a branch's pipeline that
;;; reads it: it loads the branch's reported state — its drafts and focus
;;; (SEED-D34) — from the session into *REPORTED-STATE*, for the rest of the
;;; branch's call; stores the drafts and focus an envelope reports, accepting
;;; drafts only for fields the view declares; applies an edit of a list
;;; field to its draft (SEED-D95); answers a request that
;;; only sends drafts or edits a list itself; and passes a submission to the
;;; branch as a plist,
;;; with only the declared fields of the submitted collection.  The fields
;;; the view declares are those of the forms the branch's VIEW-FN returns,
;;; the same forms it renders (SEED-D28).

(define-condition envelope-rejected (error)
  ((message :initarg :message :reader envelope-rejected-message))
  (:report (lambda (condition stream)
             (format stream "Envelope rejected: ~a" (envelope-rejected-message condition)))))

(defun reject-envelope (control &rest arguments)
  (error 'envelope-rejected :message (apply #'format nil control arguments)))

(defun json-value (value)
  "VALUE as parsed from JSON, with null as NIL and an array as a list."
  (cond ((eq value 'null) nil)
        ((and (vectorp value) (not (stringp value)))
         (map 'list #'json-value value))
        (t value)))

(defun json-alist (table)
  "The entries of a parsed JSON object TABLE as an alist of (name . value)."
  (when (hash-table-p table)
    (loop :for key :being :the :hash-keys :of table :using (hash-value value)
          :collect (cons key (json-value value)))))

(defun parse-envelope (input)
  "The envelope INPUT holds, as a hash table, or NIL when INPUT is not the
   JSON text of an envelope.  Every envelope has a drafts object."
  (when (stringp input)
    (let ((parsed (ignore-errors (com.inuoe.jzon:parse input))))
      (and (hash-table-p parsed)
           (nth-value 1 (gethash "drafts" parsed))
           parsed))))

(defun known-keyword (name)
  "The keyword for the camel-cased NAME if the image already has it.  Names
   from the client are never interned."
  (find-symbol (string-upcase (camel-case->lisp-name name)) :keyword))

(defun declared-field (fields name)
  "The descriptor among FIELDS of the field whose camel-cased name is NAME."
  (find name fields :key (lambda (f) (lisp->camel-case (getf f :name))) :test #'string=))

(defun item-value (item)
  "The value of a list field's ITEM, as a string."
  (let ((value (if (typep item 'manifestation) (mfn-value item) item)))
    (if (stringp value) value (princ-to-string value))))

(defun rendered-value (field)
  "The value FIELD's descriptor renders with, as its IS presents it: text,
   the list of a list field's items, or NIL when it is loaded separately,
   as server-fetched editor content is."
  (let ((node (getf field :node)))
    (cond ((list-field-p node) (presented-value node))
          ((typep node 'mfn-atom) (presented-value node)))))

(defun checked-value (field value)
  "VALUE, reported for FIELD; reject one a list field cannot hold."
  (when (and (list-field-p (getf field :node))
             (not (and (listp value) (every #'stringp value))))
    (reject-envelope "a value for the list field ~s that is not a list of strings"
                     (getf field :name)))
  value)

(defun merge-drafts (drafts fields reported &optional record)
  "DRAFTS with the REPORTED drafts, an alist of (camel-name . value), merged
   in: each replaces the draft of its field for its record, and a value equal
   to the one the field renders with removes it.  Reject a draft for a field
   FIELDS does not declare, or a value its field cannot hold; and, when the
   envelope names the RECORD its drafts belong to, as RECORD-KEY writes it,
   a draft for a field of another record, which is never attributed to the
   record the view declares (SEED-D136)."
  (dolist (entry reported drafts)
    (destructuring-bind (name . value) entry
      (let ((field (or (declared-field fields name)
                       (reject-envelope "a draft for ~s, which the view does not declare" name))))
        (when (and record (not (equal record (record-key (getf field :record)))))
          (reject-envelope "a draft for ~s of the record ~s, where the view's is ~s"
                           name record (record-key (getf field :record))))
        (checked-value field value)
        (setf drafts (remove-if (lambda (d) (and (eq (getf field :name) (getf d :field))
                                                 (equal (getf field :record) (getf d :record))))
                                drafts))
        (unless (equal value (rendered-value field))
          (push (list :field (getf field :name) :collection (getf field :collection)
                      :record (getf field :record) :value value)
                drafts))))))

(defun submitted-collection (fields name)
  "The collection named by the camel-cased NAME, among those FIELDS belong
   to; reject a name the view does not declare."
  (or (loop :for field :in fields
            :thereis (find name (getf field :collections)
                           :key #'lisp->camel-case :test #'string=))
      (reject-envelope "a submission of ~s, which the view does not declare" name)))

(defun submitted-fields (fields collection submitted)
  "The SUBMITTED fields, an alist of (camel-name . value), as a plist keyed
   by their declared names; reject any not in COLLECTION."
  (loop :for (name . value) :in submitted
        :for field := (declared-field fields name)
        :unless (and field collection (member collection (getf field :collections)))
          :do (reject-envelope "the field ~s, which is not in the submitted collection" name)
        :append (list (getf field :name) (checked-value field value))))

(defun list-draft (drafts field)
  "The value of FIELD's draft among DRAFTS, or else the value it renders
   with."
  (let ((draft (find-if (lambda (d) (and (eq (getf field :name) (getf d :field))
                                         (equal (getf field :record) (getf d :record))))
                        drafts)))
    (if draft (getf draft :value) (rendered-value field))))

(defun reposition (items item before &key (key #'identity))
  "ITEMS with the one whose KEY is ITEM moved before the one whose key is
   BEFORE, or to the end when BEFORE is NIL; ITEMS as they are when BEFORE
   is ITEM.  Keys are compared as text.  NIL when the move does not
   resolve: when ITEM, or BEFORE, is the key of no item, or of more than
   one (SEED-D112, SEED-D113)."
  (flet ((only-one-p (k)
           (= 1 (count k items :key key :test #'string=))))
    (when (and (stringp item) (only-one-p item)
               (or (null before) (and (stringp before) (only-one-p before))))
      (if (equal item before)
          (copy-list items)
          (let* ((moved (find item items :key key :test #'string=))
                 (rest (remove moved items :count 1))
                 (at (if before (position before rest :key key :test #'string=) (length rest))))
            (append (subseq rest 0 at) (list moved) (nthcdr at rest)))))))

(defparameter +unresolved-move-message+ "The list has changed; the item was not moved."
  "The error shown with a list whose move did not resolve, which its
   refreshed view shows as it now is.")

(defun note-unresolved-move (field resolved)
  "Record that a move in the list FIELD, a field's descriptor, did not
   resolve, as an error on the field, or, when RESOLVED, clear that error."
  (let ((errors (remove-if (lambda (e) (and (getf e :move)
                                            (eq (getf field :name) (getf e :field))
                                            (equal (getf field :record) (getf e :record))))
                           (getf seed.generate:*reported-state* :errors))))
    (setf (getf seed.generate:*reported-state* :errors)
          (if resolved
              errors
              (cons (list :collection (getf field :collection) :record (getf field :record)
                          :field (getf field :name) :message +unresolved-move-message+
                          :move t)
                    errors)))))

(defun apply-list-edit (drafts fields edit &optional record)
  "DRAFTS with EDIT, an envelope's list element, applied to the draft of the
   list field it names (SEED-D95): extend adds its item,
   trimmed, unless it is blank or already in the list; reduce removes the
   item at its index; reposition moves the item named by its value before
   the one named by BEFORE, or to the end (SEED-D112).  A move that does not
   resolve leaves the draft as it is, and is reported as an error on the
   field, which the refreshed view shows.  Reject an edit naming no declared
   list field, an edit the field does not allow, an item or index out of
   place, or a field of another RECORD than the envelope names."
  (let* ((name (json-value (gethash "field" edit)))
         (field (or (and (stringp name) (declared-field fields name))
                    (reject-envelope "a list edit of ~s, which the view does not declare" name)))
         (node (getf field :node))
         (op (json-value (gethash "op" edit))))
    (unless (list-field-p node)
      (reject-envelope "a list edit of ~s, which is not a list field" name))
    (flet ((allowed (modality)
             (unless (member modality (mfn-by node))
               (reject-envelope "a list edit of ~s, which is not ~(~s~)" name modality))))
      (let* ((items (list-draft drafts field))
             (edited
               (cond ((equal op "extend")
                      (allowed :extending)
                      (let ((item (json-value (gethash "item" edit))))
                        (unless (stringp item)
                          (reject-envelope "an item for ~s that is not a string" name))
                        (let ((item (string-trim '(#\Space #\Tab #\Newline #\Return) item)))
                          (if (or (zerop (length item)) (member item items :test #'string=))
                              items
                              (append items (list item))))))
                     ((equal op "reduce")
                      (allowed :reducing)
                      (let ((index (json-value (gethash "index" edit))))
                        (unless (and (integerp index) (< -1 index (length items)))
                          (reject-envelope "no item ~s in ~s" index name))
                        (append (subseq items 0 index) (nthcdr (1+ index) items))))
                     ((equal op "reposition")
                      (allowed :sorting)
                      (let ((item (json-value (gethash "item" edit)))
                            (before (json-value (gethash "before" edit))))
                        (unless (and (stringp item) (or (null before) (stringp before)))
                          (reject-envelope "a move in ~s whose item or place is not a string" name))
                        (let ((moved (reposition items item before)))
                          (note-unresolved-move field moved)
                          (or moved items))))
                     (t (reject-envelope "the list edit ~s, which is not extend, reduce or reposition" op)))))
        (merge-drafts drafts fields (list (cons name edited)) record)))))

(defun envelope-args (table)
  "The arguments of an envelope as a plist, keeping only names the image
   already knows."
  (loop :for (name . value) :in (json-alist table)
        :for key := (known-keyword name)
        :when key :append (list key value)))

(defun save-reported-state ()
  "Write the running branch's drafts, place and errors back to its session."
  (destructuring-bind (&key session system branch drafts focus visited modes errors
                       &allow-other-keys)
      seed.generate:*reported-state*
    (when session
      (let ((all (funcall session system :seed-reported)))
        (setf (getf all branch) (list :drafts drafts :focus focus :visited visited
                                      :modes modes :errors errors))
        (funcall session system :seed-reported all)))))

;;; A pane's place (SEED-D71): its focus, the path of navigation keys from
;;; the pane's row to the point; its visited map, from each group's path to
;;; the key of its child last visited; and its local modes (SEED-D69).  The
;;; client keeps it, reports it with each request, and the server keeps it
;;; to render for a reload or a new session.

(defparameter +place-limits+ '(:text 512 :visited 256 :modes 8 :mode 64)
  "The largest place a client may report: the length of a path or key, the
   entries of a visited map, the local modes, and the length of a mode's
   name.")

(defun place-text-p (value &optional (limit (getf +place-limits+ :text)))
  (and (stringp value) (<= (length value) limit)))

(defun envelope-place (envelope)
  "The place ENVELOPE reports, as five values: its focus, its visited map
   as an alist, whether it reports one, its local modes, a list, and
   whether it reports them, an empty list clearing them.  Reject a place
   that is malformed or too large."
  (let ((focus (json-value (gethash "focus" envelope)))
        (visited (gethash "visited" envelope))
        (modes (gethash "modes" envelope)))
    (unless (or (null focus) (place-text-p focus))
      (reject-envelope "a focus that is not a path of at most ~d characters"
                       (getf +place-limits+ :text)))
    (when visited
      (unless (and (hash-table-p visited)
                   (<= (hash-table-count visited) (getf +place-limits+ :visited))
                   (loop :for key :being :the :hash-keys :of visited :using (hash-value value)
                         :always (and (place-text-p key) (place-text-p value))))
        (reject-envelope "a visited map that is not an object of at most ~d paths and keys"
                         (getf +place-limits+ :visited))))
    (when modes
      (unless (and (vectorp modes) (not (stringp modes))
                   (<= (length modes) (getf +place-limits+ :modes))
                   (every (lambda (mode) (place-text-p mode (getf +place-limits+ :mode))) modes))
        (reject-envelope "local modes that are not a list of at most ~d names"
                         (getf +place-limits+ :modes))))
    (values focus
            (and visited (json-alist visited))
            (and visited t)
            (and modes (coerce modes 'list))
            (and modes t))))

(defun envelope-record (envelope)
  "The record ENVELOPE names its drafts as belonging to, as RECORD-KEY
   writes it, or NIL when it names none; reject one that is not text."
  (let ((record (json-value (gethash "record" envelope))))
    (unless (or (null record) (place-text-p record))
      (reject-envelope "a record that is not text of at most ~d characters"
                       (getf +place-limits+ :text)))
    record))

(defun receive-envelope (envelope state view-fn)
  "Store the drafts and focus ENVELOPE reports, and apply its edit of a list
   field, then return what the branch receives: for a request that names no
   action, a reply that ends the pipeline; for any other, a plist of its
   action, arguments, target, collection and fields.  Drafts, submitted
   fields and a list edit are checked against the record the envelope
   names, if it names one (SEED-D136).  Nothing is stored if any part is
   rejected."
  (let* ((fields (view-fields (funcall view-fn state)))
         (record (envelope-record envelope))
         (action (json-value (gethash "action" envelope)))
         (collection-name (json-value (gethash "collection" envelope)))
         (submitted-alist (json-alist (gethash "fields" envelope)))
         (collection (and collection-name (submitted-collection fields collection-name)))
         (submitted (submitted-fields fields collection submitted-alist))
         ;; A submission's fields are kept as drafts too, so that a form whose
         ;; submission fails re-renders with them (SEED-D28); the branch
         ;; clears them when the submission succeeds.
         (drafts (merge-drafts (merge-drafts (getf seed.generate:*reported-state* :drafts)
                                             fields (json-alist (gethash "drafts" envelope)) record)
                               fields submitted-alist record))
         (list-edit (gethash "list" envelope))
         (drafts (if (hash-table-p list-edit)
                     (apply-list-edit drafts fields list-edit record)
                     drafts)))
    (multiple-value-bind (focus visited visited-p modes modes-p) (envelope-place envelope)
      (setf (getf seed.generate:*reported-state* :drafts) drafts
            (getf seed.generate:*reported-state* :focus) focus)
      (when visited-p
        (setf (getf seed.generate:*reported-state* :visited) visited))
      (when modes-p
        (setf (getf seed.generate:*reported-state* :modes) modes)))
    (save-reported-state)
    (if (null action)
        (values (list :ok t) t)
        (list :action action
              :args (envelope-args (gethash "args" envelope))
              :target (json-value (gethash "target" envelope))
              :collection collection
              :fields submitted))))

(defun adapt-envelope (view-fn &key context)
  "A stage for a branch's pipeline that reads the client's envelope
   (SEED-D26) and keeps its reported state (SEED-D34).  VIEW-FN, a function
   of the branch's session state, returns the forms of the branch's current
   view — a manifestation tree, or a list of them.  CONTEXT, if given, a
   function of the state, returns the presentation context its view's
   presentations read (SEED-0028, step B6), kept with the reported state for
   the rest of the branch's call, so that its drafts are compared, its view
   rendered and a submission read back with it.  Input that is not an
   envelope passes through, after the reported state is loaded.  A rejected
   envelope ends the pipeline with a reply of (:error MESSAGE)."
  (lambda (state input)
    (destructuring-bind (&key system branch) seed.generate:*branch-context*
      (let ((stored (and state (getf (funcall state system :seed-reported) branch))))
        (setf seed.generate:*reported-state*
              (list :session state :system system :branch branch :view-fn view-fn
                    :drafts (getf stored :drafts) :focus (getf stored :focus)
                    :visited (getf stored :visited) :modes (getf stored :modes)
                    :errors (getf stored :errors)
                    :presentation-context (and context state (funcall context state))))))
    (let ((envelope (parse-envelope input)))
      (if (null envelope)
          input
          (handler-case (receive-envelope envelope state view-fn)
            (envelope-rejected (condition)
              (values (list :error (envelope-rejected-message condition)) t))
            (membership-error (condition)
              (values (list :error (membership-error-message condition)) t)))))))

(defun branch-drafts (state system branch)
  "The drafts the session STATE keeps for BRANCH of SYSTEM, each a plist of
   its :field, :collection, :record and :value: for a branch that draws
   what another's view declares, as a chart draws the drafts of its figures'
   form (SEED-D136)."
  (and state (getf (getf (funcall state system :seed-reported) branch) :drafts)))

(defun field-draft (field record)
  "The draft of FIELD for RECORD that the running branch's client reports,
   or NIL, and as a second value whether there is one, since a list field's
   draft may be empty.  A widget that loads its own value, such as the
   editor through a branch's text protocol, uses it (SEED-D34)."
  (let ((draft (find-if (lambda (d) (and (eq field (getf d :field))
                                         (equal record (getf d :record))))
                        (getf seed.generate:*reported-state* :drafts))))
    (values (and draft (getf draft :value)) (and draft t))))

(defun reported-focus ()
  "The navigation key of the element the running branch's client reports as
   focused, or NIL."
  (getf seed.generate:*reported-state* :focus))

(defun reported-place ()
  "The running branch's place as its client last reported it (SEED-D71): a
   plist of its focus, its visited map as an alist, and its local modes."
  (list :focus (getf seed.generate:*reported-state* :focus)
        :visited (getf seed.generate:*reported-state* :visited)
        :modes (getf seed.generate:*reported-state* :modes)))

(defun place-attributes (context)
  "For the root of the view of the branch CONTEXT names, the attribute
   carrying its stored place as JSON, for the client to restore after a
   reload or in a new session; NIL if the running branch is another, or has
   no place stored."
  (destructuring-bind (&key system branch focus visited modes &allow-other-keys)
      seed.generate:*reported-state*
    (when (and (or focus visited modes)
               (eq system (getf context :system))
               (eq branch (getf context :branch)))
      (let ((place (make-hash-table :test #'equal))
            (visited-table (make-hash-table :test #'equal)))
        (loop :for (key . value) :in visited :do (setf (gethash key visited-table) value))
        (setf (gethash "focus" place) (or focus 'null)
              (gethash "visited" place) visited-table
              (gethash "modes" place) (coerce modes 'vector))
        (list :data-seed-place (com.inuoe.jzon:stringify place))))))

(defun collection-members (collection)
  "The descriptors of the fields of COLLECTION, nested collections included,
   in the running branch's current view."
  (destructuring-bind (&key session view-fn &allow-other-keys) seed.generate:*reported-state*
    (and view-fn
         (remove-if-not (lambda (f) (member collection (getf f :collections)))
                        (view-fields (funcall view-fn session))))))

(defun clear-drafts (collection &optional (record nil record-p))
  "Clear the drafts and errors of COLLECTION's fields, nested collections
   included, and its own errors, for its RECORD — by default, the record it
   edits in the current view — as a successful submit of it does."
  (when (getf seed.generate:*reported-state* :view-fn)
    (let* ((members (collection-members collection))
           (record (if record-p record (getf (first members) :record)))
           (memberp (lambda (entry) (and (equal record (getf entry :record))
                                         (or (find (getf entry :field) members
                                                   :key (lambda (f) (getf f :name)))
                                             (and (null (getf entry :field))
                                                  (eq collection (getf entry :collection))))))))
      (setf (getf seed.generate:*reported-state* :drafts)
            (remove-if memberp (getf seed.generate:*reported-state* :drafts))
            (getf seed.generate:*reported-state* :errors)
            (remove-if memberp (getf seed.generate:*reported-state* :errors)))
      (save-reported-state))))

(defun discard-drafts ()
  "Discard every draft and error of the running branch's view, as leaving it
   does."
  (when seed.generate:*reported-state*
    (setf (getf seed.generate:*reported-state* :drafts) nil
          (getf seed.generate:*reported-state* :errors) nil)
    (save-reported-state)))

;;; Errors are annotations the medium renders (SEED-O47): kept in the
;;; reported state beside the drafts, per collection and record, and marked
;;; on the fields they concern or shown for the whole collection.

(defun report-errors (collection errors &optional (record nil record-p))
  "Report ERRORS for a submission of COLLECTION, for its RECORD — by default,
   the record it edits in the current view — replacing those reported
   before.  Each error is a plist (:field NAME :message MESSAGE), or
   (:message MESSAGE) for an error of the whole collection, such as a
   refused write.  The errors replace the collection's own, and those
   reported before on its fields, nested collections' included, since its
   submission carried them."
  (when seed.generate:*reported-state*
    (let* ((members (collection-members collection))
           (record (if record-p record (getf (first members) :record))))
      (setf (getf seed.generate:*reported-state* :errors)
            (append (remove-if (lambda (e)
                                 (and (equal record (getf e :record))
                                      (or (eq collection (getf e :collection))
                                          (and (getf e :field)
                                               (find (getf e :field) members
                                                     :key (lambda (f) (getf f :name)))))))
                               (getf seed.generate:*reported-state* :errors))
                    (loop :for error :in errors
                          :collect (list :collection collection :record record
                                         :field (getf error :field)
                                         :message (getf error :message)))))
      (save-reported-state))))

(defun sequence-errors (sequence)
  "The messages of the errors reported for the sortable SEQUENCE, by name."
  (loop :for error :in (getf seed.generate:*reported-state* :errors)
        :when (eq sequence (getf error :sequence))
          :collect (getf error :message)))

(defun report-sequence-error (sequence message)
  "Report MESSAGE as the error of the sortable SEQUENCE, by name, replacing
   any reported before, as a branch does for a move it cannot resolve
   (SEED-D113); the sequence shows it until it is cleared."
  (when seed.generate:*reported-state*
    (setf (getf seed.generate:*reported-state* :errors)
          (cons (list :sequence sequence :message message)
                (remove sequence (getf seed.generate:*reported-state* :errors)
                        :key (lambda (e) (getf e :sequence)))))
    (save-reported-state)))

(defun clear-sequence-errors (sequence)
  "Clear the errors reported for the sortable SEQUENCE, as a branch does
   once a move in it resolves."
  (when seed.generate:*reported-state*
    (setf (getf seed.generate:*reported-state* :errors)
          (remove sequence (getf seed.generate:*reported-state* :errors)
                  :key (lambda (e) (getf e :sequence))))
    (save-reported-state)))

(defun sequence-alert (m)
  "For a sortable sequence M with errors, an alert holding their messages,
   as a list of one."
  (let ((messages (and (mfn-name m) (sequence-errors (mfn-name m)))))
    (when messages
      (list `(:div :role "alert" :class "notification is-danger mfn-errors"
                   ,@(loop :for message :in messages :collect `(:p ,message)))))))

(defun field-errors (field record)
  "The messages of the errors reported for FIELD, for RECORD."
  (loop :for error :in (getf seed.generate:*reported-state* :errors)
        :when (and (eq field (getf error :field)) (equal record (getf error :record)))
          :collect (getf error :message)))

(defun collection-errors (collection record)
  "The messages of the errors reported for the whole of COLLECTION, for
   RECORD."
  (loop :for error :in (getf seed.generate:*reported-state* :errors)
        :when (and (null (getf error :field))
                   (eq collection (getf error :collection))
                   (equal record (getf error :record)))
          :collect (getf error :message)))

;;; ===================================================================
;;; SECTION: Render method — produces HTML string from manifestation tree
;;; ===================================================================

(defmethod seed.modulate::render ((medium seed.modulate::uim-web) (component manifestation))
  "Render a manifestation tree to an HTML string via spinneret."
  (let* ((out-stream (make-string-output-stream))
         (spinneret:*html-style* :tree)
         (spinneret:*always-quote* t)
         (spinneret:*html* out-stream))
    (spinneret:interpret-html-tree (generate medium component))
    (values (get-output-stream-string out-stream)
            (close out-stream))))

;;; ===================================================================
;;; SECTION: Bridge registration
;;; ===================================================================

;;; Fill in seed.modulate's hooks so it can delegate new-grammar expression and
;;; manifestation generation to us. seed.modulate2 depends on seed.modulate, so
;;; these references are safe; the reverse direction never names this package.

(setf seed.modulate::*express-foreign*
      ;; seed.modulate passes the path it tracks for the old grammar; a
      ;; manifestation is addressed by name or record (SEED-D127).
      (lambda (form &key params path processors)
        (declare (ignore params path))
        (manifest form :processors processors)))

(setf seed.modulate::*generate-foreign*
      (lambda (medium component)
        (generate medium component)))

(setf seed.modulate::*dx-foreign*
      (lambda (spec-plist children)
        (construct spec-plist children)))
