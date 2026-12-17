;;;; figure.lisp
;;;;
;;;; Figures: instances of definitions, as an analysis's file stores them
;;;; (SEED-D135) — the definition's name, an identifier, the anchors in time
;;;; and value, and the parameters, for instance
;;;;
;;;;   (:trend-line :id "f1" :anchors (("2011-12-06" 392.54) ("2012-01-17" 401.2))
;;;;    :extend :right)
;;;;
;;;; A figure is read at the precision of the series it is drawn on: its
;;;; anchors' values are kept as integers in units of that precision, and
;;;; written back as readable decimals.  A figure read as data is checked
;;;; against its definition, and an error is reported in the figure's terms.

(in-package #:seed.app.fin-chart)

(define-condition figure-error (error)
  ((message :initarg :message :reader figure-error-message))
  (:report (lambda (condition stream)
             (write-string (figure-error-message condition) stream)))
  (:documentation "Signalled when a figure's stored form does not suit its definition."))

(defstruct (figure (:constructor %make-figure (definition id precision anchors parameters)))
  "A figure: its definition, its identifier, the precision of its values in
   decimal places, its anchors, each a list of a time in milliseconds since
   the Unix epoch and a value in units of its precision, both integers, and
   its parameters, a plist of every parameter of its definition, ratios as
   exact rationals."
  (definition nil :read-only t)
  (id nil :read-only t)
  (precision 0 :read-only t)
  (anchors nil :read-only t)
  (parameters nil :read-only t))

(defun figure-parameter (figure key)
  "The value of FIGURE's parameter KEY, a keyword."
  (getf (figure-parameters figure) key))

(defun parameter-description (parameter)
  "What PARAMETER's values are, for a message."
  (ecase (parameter-type parameter)
    (:choice (format nil "one of ~{~(~s~)~^, ~}" (parameter-options parameter)))
    (:ratios "a list of ratios, as real numbers written as percentages")
    (:text "text, a string")))

(defun read-figure (form &key (precision (error "A figure is read at the precision of its series, given as :precision.")))
  "The figure FORM, a figure's stored form, states, at PRECISION decimal
   places, checked against its definition: its identifier a string; its
   anchors as many as the definition's, each an ISO 8601 time and a real
   value of no more than PRECISION decimal places; and each parameter it
   states one of the definition's, with a value it may take.  The
   parameters it does not state take their defaults.  A value read as a
   float is taken as the decimal it was written as.  Signal a FIGURE-ERROR
   otherwise."
  (unless (and (integerp precision) (<= 0 precision +most-decimal-places+))
    (error "A precision is a number of decimal places from 0 to ~d, not ~s."
           +most-decimal-places+ precision))
  (unless (and (consp form) (keywordp (first form)))
    (error 'figure-error
           :message (format nil "A figure is a list beginning with the name of its definition, not ~s."
                            form)))
  (let* ((definition (or (find-chart-figure (first form))
                         (error 'figure-error
                                :message (format nil "No chart figure is named ~(~a~)." (first form)))))
         (name (definition-name definition))
         (plist (rest form))
         (id (and (listp plist) (evenp (length plist)) (getf plist :id))))
    (flet ((fail (control &rest arguments)
             (error 'figure-error
                    :message (format nil "The figure ~:[~*~;~s, ~]a ~(~a~), ~?."
                                     (stringp id) id name control arguments))))
      (unless (and (listp plist) (evenp (length plist))
                   (loop :for key :in plist :by #'cddr :always (keywordp key)))
        (fail "states its properties as keywords and values, not ~s" plist))
      (unless (and (stringp id) (plusp (length id)))
        (fail "has no identifier, a string given as :id"))
      (let* ((stored (getf plist :anchors))
             (names (definition-anchors definition))
             (anchors
               (progn
                 (unless (and (listp stored) (= (length stored) (length names)))
                   (fail "has ~:[no list of :anchors~;~:*~d anchor~:p~] where it takes ~d (~{~(~a~)~^, ~})"
                         (and (listp stored) (length stored)) (length names) names))
                 (loop :for anchor :in stored
                       :for anchor-name :in names
                       :collect (destructuring-bind (&optional time value &rest more)
                                    (if (listp anchor) anchor (list anchor))
                                  (let ((milliseconds (parse-time time)))
                                    (unless (and milliseconds (realp value) (null more))
                                      (fail "has the anchor ~(~a~) as ~s, not a list of an ISO 8601 time in UTC and a value"
                                            anchor-name anchor))
                                    (list milliseconds
                                          (or (to-units value precision)
                                              (fail "has the anchor ~(~a~) at the value ~s, which has more decimal places than its precision of ~d"
                                                    anchor-name value precision))))))))
             (parameters
               (loop :for parameter :in (definition-parameters definition)
                     :for key := (parameter-key parameter)
                     :for value := (getf plist key (parameter-default parameter))
                     :do (unless (parameter-value-p parameter value)
                           (fail "has ~s as its ~(~a~), which must be ~a"
                                 value key (parameter-description parameter)))
                     :append (list key (if (eq :ratios (parameter-type parameter))
                                           (mapcar #'exact-number value)
                                           value)))))
        (loop :for key :in plist :by #'cddr
              :unless (or (member key '(:id :anchors))
                          (find key (definition-parameters definition) :key #'parameter-key))
                :do (fail "states ~s, which is not one of its parameters~:[~;~:*, ~{~(~s~)~^, ~}~]"
                          key (mapcar #'parameter-key (definition-parameters definition))))
        (%make-figure definition id precision anchors parameters)))))

(defun figure-form (figure)
  "FIGURE's stored form: its definition's name, its identifier, its anchors
   as ISO 8601 times and values, and every parameter, in its definition's
   order (SEED-DRAFT-fin-chart-log-D3).  Values and ratios are numbers that
   print as readable decimals, when the float format the form is printed
   with is double-float."
  (list* (definition-name (figure-definition figure))
         :id (figure-id figure)
         :anchors (loop :for (time value) :in (figure-anchors figure)
                        :collect (list (format-time time)
                                       (from-units value (figure-precision figure))))
         (loop :for (key value) :on (figure-parameters figure) :by #'cddr
               :for parameter :in (definition-parameters (figure-definition figure))
               :append (list key (if (eq :ratios (parameter-type parameter))
                                     (mapcar #'decimal-number value)
                                     value)))))
