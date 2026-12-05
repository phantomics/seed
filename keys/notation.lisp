;;;; notation.lisp
;;;;
;;;; Keys, chords and sequences (SEED-D47), with the keyboard's modifiers
;;;; named as Emacs names them (SEED-D46) and the virtual :mod for the
;;;; platform's command key (SEED-D48).  Every lookup works on canonical
;;;; presses, so that two ways of writing one press are one press.

(in-package #:seed.keys)

(define-condition keys-error (error)
  ((message :initarg :message :reader keys-error-message))
  (:report (lambda (condition stream)
             (format stream "Keys: ~a" (keys-error-message condition))))
  (:documentation "Signalled for a press the notation cannot read, or a table that
                   fails its checks (SEED-D58)."))

(defun keys-error (control &rest arguments)
  (error 'keys-error :message (apply #'format nil control arguments)))

(defparameter +modifiers+ '(:shift :control :meta :super :hyper :mod)
  "The keyboard's modifiers, in canonical order, and the virtual :mod.")

(defparameter +named-keys+
  (append '(:left :right :up :down :enter :escape :tab :space :backspace :delete
            :insert :home :end :page-up :page-down :context-menu)
          (loop :for n :from 1 :to 24 :collect (intern (format nil "F~d" n) :keyword))
          '(:kp-left :kp-right :kp-up :kp-down :kp-home :kp-end :kp-page-up
            :kp-page-down :kp-insert :kp-delete :kp-enter :kp-add :kp-subtract
            :kp-multiply :kp-divide :kp-decimal)
          (loop :for n :from 0 :to 9 :collect (intern (format nil "KP-~d" n) :keyword)))
  "The keys named by keywords; keypad keys are named as Emacs names them.")

(defun modifierp (object)
  (and (member object +modifiers+) t))

(defun canonical-key (key)
  "KEY as the notation writes it: a named key, or a printable character."
  (cond ((and (keywordp key) (member key +named-keys+)) key)
        ((eql key #\Space) :space)
        ((and (characterp key) (graphic-char-p key)) key)
        (t (keys-error "~s is not a key" key))))

(defun canonical-chord (chord)
  "CHORD, a list of modifiers followed by a key, with its modifiers in
   canonical order, and Shift with a letter written as the capital letter.
   A chord without modifiers is its key."
  (let ((modifiers (butlast chord))
        (key (canonical-key (first (last chord)))))
    (dolist (modifier modifiers)
      (unless (modifierp modifier)
        (keys-error "~s in the chord ~s is not a modifier" modifier chord)))
    (when (/= (length modifiers) (length (remove-duplicates modifiers)))
      (keys-error "the chord ~s repeats a modifier" chord))
    (when (and (member :shift modifiers) (characterp key) (alpha-char-p key))
      (setf modifiers (remove :shift modifiers)
            key (char-upcase key)))
    (if modifiers
        (append (sort (copy-list modifiers) #'< :key (lambda (m) (position m +modifiers+)))
                (list key))
        key)))

(defun canonical-step (step)
  "One key or chord of a press, canonical."
  (if (consp step)
      (canonical-chord step)
      (canonical-key step)))

(defun canonical-press (press)
  "PRESS in canonical form (SEED-D47): a key, a chord — a list of
   modifiers followed by a key — or a sequence, a vector of keys and chords.
   A sequence of one is that press.  Signal a KEYS-ERROR for anything the
   notation cannot read."
  (cond ((stringp press) (keys-error "~s is not a key" press))
        ((vectorp press)
         (when (zerop (length press))
           (keys-error "a sequence of no keys"))
         (if (= 1 (length press))
             (canonical-step (aref press 0))
             (map 'vector #'canonical-step press)))
        (t (canonical-step press))))

(defun press-parts (press)
  "The modifiers and key of the canonical key or chord PRESS, with a capital
   letter taken as Shift with its small letter."
  (multiple-value-bind (modifiers key)
      (if (consp press)
          (values (butlast press) (first (last press)))
          (values nil press))
    (if (and (characterp key) (alpha-char-p key) (upper-case-p key))
        (values (cons :shift modifiers) (char-downcase key))
        (values modifiers key))))

(defun parts-press (modifiers key)
  "The canonical press of MODIFIERS held with KEY."
  (canonical-press (append (remove-duplicates modifiers) (list key))))

(defun resolve-mod (press &key platform)
  "PRESS with the virtual modifier :mod resolved for PLATFORM: Super on
   :macos, Control elsewhere (SEED-D48)."
  (let ((press (canonical-press press)))
    (if (and (consp press) (member :mod press))
        (parts-press (substitute (if (eq platform :macos) :super :control) :mod (butlast press))
                     (first (last press)))
        press)))
