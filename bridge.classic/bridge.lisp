;;;; bridge.lisp
;;;;
;;;; The Classic→fx bridge (SEED-0011, "Classic's Self-Describing Model";
;;;; SEED-DRAFT-classiccms-D19 to SEED-DRAFT-classiccms-D21).  For an
;;;; instance and a Classic lens, it generates one field for each of the
;;;; lens's properties, from the slot's metadata — its persistence, type and
;;;; format, read through Classic's metaclass — the lens entry's display
;;;; mode, and whether the branch can write the slot.  The branch places the
;;;; fields in a collection of its own.

(in-package #:seed.bridge.classic)

(define-condition bridge-error (error)
  ((message :initarg :message :reader bridge-error-message))
  (:report (lambda (condition stream)
             (format stream "Classic→fx bridge: ~a" (bridge-error-message condition))))
  (:documentation "Signalled when a lens or a branch asks the bridge for a field it
                   cannot generate, rather than generate a panel missing it."))

(defun bridge-error (control &rest arguments)
  (error 'bridge-error :message (apply #'format nil control arguments)))

;;; -------------------------------------------------------------------
;;; Finding the lens
;;; -------------------------------------------------------------------

(defun lens-fits-p (lens class purpose)
  "True when LENS describes CLASS, or a superclass of it, for PURPOSE."
  (and lens
       (eq purpose (classic.schema.alpha:lens-purpose lens))
       (find-class (classic.schema.alpha:lens-class lens) nil)
       (subtypep class (classic.schema.alpha:lens-class lens))))

(defun panel-lens (class purpose &key theme-lenses default)
  "The lens for the class named CLASS and PURPOSE: the one Classic's
   find-lens finds in THEME-LENSES, a theme's resolved lenses, for the class
   or a superclass; or else DEFAULT, the branch's own lens, if it describes
   the class for that purpose; or else NIL."
  (or (and theme-lenses
           (classic.schema.alpha:find-lens theme-lenses class :purpose purpose))
      (and (lens-fits-p default class purpose) default)))

;;; -------------------------------------------------------------------
;;; Generating fields
;;; -------------------------------------------------------------------

(defun lens-slot (class name)
  "The effective slot definition of CLASS named NAME, or NIL."
  (find name (c2mop:class-slots (c2mop:ensure-finalized class))
        :key #'c2mop:slot-definition-name))

(defun slot-option (slot reader)
  "The value of a Classic slot option, through READER, for SLOT; NIL for a
   slot without Classic's options."
  (and (typep slot 'classic:classic-effective-slot-definition)
       (funcall reader slot)))

(defun type-includes-p (type of)
  "True when the slot type TYPE admits values of the type OF."
  (and type (not (eq type t)) (subtypep of type)))

(defun slot-kind (slot display)
  "The kind of field SLOT is, shown with the lens's DISPLAY mode: :list,
   :date, :blob, :relation, :derived or :text."
  (let ((persistence (slot-option slot #'classic:slot-persistence))
        (type (slot-option slot #'classic:slot-type)))
    (cond ((or (eq display :list) (type-includes-p type 'cons)) :list)
          ((or (eq display :date) (type-includes-p type 'local-time:timestamp)) :date)
          ((and (eq persistence :blob) (slot-option slot #'classic:slot-format)) :blob)
          ((member persistence '(:relation :derived)) persistence)
          (t :text))))

(defun readable-name (name)
  "The symbol NAME made readable: date-created becomes \"Date created\"."
  (let ((text (substitute #\Space #\- (string-downcase (symbol-name name)))))
    (if (plusp (length text))
        (concatenate 'string (string-upcase (subseq text 0 1)) (subseq text 1))
        text)))

(defun display-text (value)
  "VALUE as text to show: empty for NIL, a list's items separated by commas."
  (cond ((null value) "")
        ((stringp value) value)
        ((listp value) (format nil "~{~a~^, ~}" (mapcar #'display-text value)))
        (t (princ-to-string value))))

(defun date-text (value)
  "VALUE, a timestamp, as a date; any other value as text."
  (if (typep value 'local-time:timestamp)
      (local-time:format-timestring nil value
                                    :format '((:year 4) #\- (:month 2) #\- (:day 2)))
      (display-text value)))

(defun slot-field (instance slot name kind writable label &key sorting)
  "The field for the slot named NAME, of KIND, of INSTANCE (or of none).  A
   writable list field whose items can be reordered, as SORTING says, is
   :sorting too (SEED-0022)."
  (let* ((value (and instance (slot-boundp instance name) (slot-value instance name)))
         (field-name (intern (symbol-name name) :keyword))
         (identity (list :name field-name :label label)))
    (if writable
        (case kind
          (:list (seed.modulate2:construct
                  (append (if sorting '(:by :extending :reducing :sorting) '(:by :extending :reducing))
                          identity)
                  (mapcar #'display-text (if (listp value) value (list value)))))
          (:text (seed.modulate2:construct (append '(:by :entering) identity)
                                           (display-text value)))
          (:blob (seed.modulate2:construct
                  (append (list :as (slot-option slot #'classic:slot-format)
                                :by :provision-text)
                          identity)
                  (display-text value)))
          (t (bridge-error "there is no field for writing the slot ~s, which is ~(~a~)"
                           name kind)))
        (case kind
          (:date (seed.modulate2:construct (append '(:as :date) identity) (date-text value)))
          (t (seed.modulate2:construct identity (display-text value)))))))

(defun lens-fields (lens instance &key writable labels)
  "One field for each of LENS's properties, in its order, for INSTANCE
   (SEED-DRAFT-classiccms-D19).  WRITABLE lists the slots the branch can
   write, which become fields of their kind; every other slot is an
   :observing value (SEED-DRAFT-classiccms-D20).  LABELS is an alist of
   slots to their labels; a slot without one is labelled with its name made
   readable.  When INSTANCE is NIL, as when creating one, only the writable
   slots are generated, empty.  A property's :SORTING lets a writable list
   field's items be reordered.  Slots are named by symbol, as Classic's
   lenses name them; a property naming no slot of the lens's class signals
   a BRIDGE-ERROR."
  (let ((class (or (find-class (classic.schema.alpha:lens-class lens) nil)
                   (bridge-error "the lens's class ~s is not defined"
                                 (classic.schema.alpha:lens-class lens)))))
    (when (and instance (not (typep instance class)))
      (bridge-error "~s is not of the lens's class ~s" instance (class-name class)))
    (loop :for property :in (classic.schema.alpha:lens-properties lens)
          :for name := (getf property :slot)
          :for slot := (or (lens-slot (if instance (class-of instance) class) name)
                           (bridge-error "the lens names ~s, which is not a slot of ~s"
                                         name (class-name class)))
          :for writable-p := (and (member name writable) t)
          :when (or instance writable-p)
            :collect (slot-field instance slot name
                                 (slot-kind slot (getf property :display))
                                 writable-p
                                 (or (rest (assoc name labels)) (readable-name name))
                                 :sorting (getf property :sorting)))))
