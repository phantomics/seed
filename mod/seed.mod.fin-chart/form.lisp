;;;; form.lisp
;;;;
;;;; The properties form derived from a figure's definition (SEED-D137): a
;;;; collection of fields — each anchor's time and value, entered; a family's
;;;; ratios, a list field; an extension, chosen; a note's text, entered —
;;;; whose record is the figure's identifier (SEED-D136), and its inverse,
;;;; the figure a submission of the collection gives.
;;;;
;;;; Fields hold what a figure stores — a time in milliseconds, a value as
;;;; an exact rational, a choice as its keyword, ratios as rationals — and
;;;; their IS chooses how each is presented and read back (SEED-0028, step
;;;; B6; SEED-D154): a time as ISO 8601 text, or, in a blind view, as its
;;;; count of bars back from the last (SEED-D140), to two decimal places; a
;;;; value with all its precision's places; a ratio as a percentage, in
;;;; decimal.  A field submitted as it was presented keeps the figure's own,
;;;; so that a count rounded for the form moves no anchor that was not
;;;; edited.  The count of bars is this add-on's presentation, reading the
;;;; series' bars from the presentation context its branch supplies.

(in-package #:seed.mod.fin-chart)

(defun anchor-field (anchor axis)
  "The name of the field of ANCHOR's AXIS, :time or :value, as :a-time."
  (intern (format nil "~a-~a" (symbol-name anchor) (symbol-name axis)) :keyword))

(defun figure-field-names (definition)
  "The names of the fields the form of a figure of DEFINITION declares, in
   its order: each anchor's time and value, then each parameter's."
  (append (loop :for anchor :in (definition-anchors definition)
                :collect (anchor-field anchor :time)
                :collect (anchor-field anchor :value))
          (mapcar #'parameter-key (definition-parameters definition))))

(defun figure-title (figure)
  "What FIGURE is called in a list: its identifier and its definition's
   name, as f1, trend line."
  (format nil "~a, ~a" (figure-id figure)
          (substitute #\Space #\- (string-downcase (symbol-name (definition-name (figure-definition figure)))))))

(defun preset-label (definition)
  "The label of a control drawing a figure of DEFINITION: its name, in
   words, as Trend line."
  (let ((text (substitute #\Space #\- (string-downcase (symbol-name (definition-name definition))))))
    (setf (char text 0) (char-upcase (char text 0)))
    text))

(defun count-text (count)
  "COUNT, a count of bars, as a blind form presents it: in decimal, to two
   places at most."
  (decimal-text (/ (round (* count 100)) 100)))

;;; A time counted among a series' bars, for a blind view (SEED-D140): IS's
;;; entry :counted names the key of the presentation context holding the
;;; bars, which the branch supplies.

(seed.modulate2:define-axis-entry :is :counted
  :parse #'first :check #'keywordp
  :write (lambda (value) (list :counted value))
  :documentation "For a time, the key of the presentation context holding the bars it is counted
                  among, as a blind view presents it (SEED-D140).")

(seed.modulate2:define-presentation :counted (is)
  :rank 20
  :test (and (seed.modulate2:axis-term-p is :time) (seed.modulate2:axis-entry is :counted))
  :documentation "A time, in milliseconds, as its count of bars back from the last among the
                  bars the presentation context holds under its IS's :counted, to two places,
                  read back to the real time a count counts, to the nearest millisecond."
  :present (lambda (value is node)
             (declare (ignore node))
             (if (null value)
                 ""
                 (count-text (time-count (seed.modulate2:presentation-context
                                          (seed.modulate2:axis-entry is :counted))
                                         value))))
  :read (lambda (text is node)
          (declare (ignore node))
          (let ((count (and (stringp text) (parse-decimal text))))
            (cond ((and (stringp text) (zerop (length (string-trim " " text)))) (values nil t))
                  (count (values (round (count-time (seed.modulate2:presentation-context
                                                     (seed.modulate2:axis-entry is :counted))
                                                    count))
                                 t))
                  (t (values nil nil "A count of bars, in decimal, is required."))))))

(defun time-is (blind)
  "The IS of an anchor's time: a time, counted among the context's :bars if
   BLIND."
  (if blind '(:- :time (:counted :bars)) '(:- :time)))

(defun value-is (precision)
  "The IS of an anchor's value: a decimal of PRECISION places."
  (list :float (list :places precision)))

(defun parameter-label (parameter)
  "The label of PARAMETER's field: its name, and for ratios, that they are
   percentages."
  (format nil "~:(~a~)~:[~; (%)~]" (symbol-name (parameter-key parameter))
          (eq :ratios (parameter-type parameter))))

(defun anchor-label (anchor axis single blind)
  "The label of the field of ANCHOR's AXIS: Time, Bar in a BLIND view, or
   Value, preceded by the anchor's name unless it is the figure's SINGLE
   anchor."
  (let ((axis-text (if (eq axis :value) "value" (if blind "bar" "time"))))
    (if single
        (string-capitalize axis-text)
        (format nil "~:@(~a~): ~a" (symbol-name anchor) axis-text))))

(defun figure-fields (figure &key blind)
  "The fields of FIGURE's form, derived from its definition, holding what it
   stores, its IS choosing how each is presented: its anchors' times as
   dates, or, if BLIND, as counts among the presentation context's :bars."
  (let* ((definition (figure-definition figure))
         (anchors (definition-anchors definition))
         (single (= 1 (length anchors)))
         (precision (figure-precision figure)))
    (append
     (loop :for anchor :in anchors
           :for (time units) :in (figure-anchors figure)
           ;; A time is a date, or in a blind view a count.
           :collect (construct (append (list :is) (time-is blind)
                                       (list :by :entering :required
                                             :name (anchor-field anchor :time)
                                             :label (anchor-label anchor :time single blind)))
                               time)
           :collect (construct (append (list :is) (value-is precision)
                                       (list :by :entering :required
                                             :name (anchor-field anchor :value)
                                             :label (anchor-label anchor :value single blind)))
                               (/ units (expt 10 precision))))
     (loop :for parameter :in (definition-parameters definition)
           :for key := (parameter-key parameter)
           :for value := (figure-parameter figure key)
           :collect (ecase (parameter-type parameter)
                      (:choice (construct (list :by :choosing
                                                (cons :options (parameter-options parameter))
                                                :name key :label (parameter-label parameter))
                                          value))
                      (:ratios (construct (list :is :- '(:items :float)
                                                :by :extending :reducing
                                                :name key :label (parameter-label parameter))
                                          value))
                      (:text (construct (list :by :entering :name key :label (parameter-label parameter))
                                        value)))))))

(defun figure-collection (figure &key blind controls)
  "FIGURE's form: the :figure collection, whose record is FIGURE's
   identifier, of its fields, as FIGURE-FIELDS derives them, followed by
   CONTROLS."
  (construct (list :as :figure-properties :by :collecting :name :figure :record (figure-id figure))
             (append (figure-fields figure :blind blind) controls)))

(defun submitted-figure (figure fields &key blind bars)
  "The figure a submission of FIGURE's form gives, FIELDS being its plist of
   field names and text: FIGURE with each anchor, time and value, and each
   parameter read back as its field's IS reads it, a time as a date, or, if
   BLIND, as a count among BARS (SEED-0028, step B6).  A field not
   submitted, or submitted as it was presented, keeps FIGURE's own.  Return
   two values: the figure, checked against its definition, or NIL; and the
   errors, each a plist (:field NAME :message MESSAGE), or (:message
   MESSAGE) for one of the whole figure."
  (let ((definition (figure-definition figure))
        (precision (figure-precision figure)))
    (seed.modulate2:with-presentation-context (:bars bars)
      (multiple-value-bind (values errors)
          (seed.modulate2:read-submission (figure-collection figure :blind blind) :figure fields)
        (if errors
            (values nil errors)
            (handler-case
                (values (read-figure
                         (list* (definition-name definition)
                                :id (figure-id figure)
                                :anchors (loop :for anchor :in (definition-anchors definition)
                                               :collect (list (format-time (getf values (anchor-field anchor :time)))
                                                              (getf values (anchor-field anchor :value))))
                                (loop :for parameter :in (definition-parameters definition)
                                      :for key := (parameter-key parameter)
                                      :append (list key (getf values key))))
                         :precision precision)
                        nil)
              (figure-error (condition)
                (values nil (list (list :message (figure-error-message condition)))))))))))

(defun new-figure (definition id anchors &key precision blind bars)
  "The figure of DEFINITION, with the identifier ID and its parameters'
   defaults, whose ANCHORS are as the chart presents them when a figure is
   drawn: a list of each anchor's time, as a date, or, if BLIND, as a count
   among BARS, and its value, both text, the value at PRECISION, read as
   the form's fields read them.  Return two values: the figure, checked
   against its definition, or NIL; and its errors, each a plist (:message
   MESSAGE)."
  (let ((names (definition-anchors definition)))
    (flet ((fail (control &rest arguments)
             (return-from new-figure
               (values nil (list (list :message (apply #'format nil control arguments)))))))
      (unless (and (listp anchors) (= (length anchors) (length names)))
        (fail "A ~a has ~d anchor~:p, not ~s." (preset-label definition) (length names) anchors))
      (seed.modulate2:with-presentation-context (:bars bars)
        (let ((stored
                (loop :for anchor :in anchors
                      :for name :in names
                      :collect (destructuring-bind (&optional time-text value-text &rest more)
                                   (if (listp anchor) anchor (list anchor))
                                 (let ((time (and (stringp time-text)
                                                  (seed.modulate2:read-as (cons :integer (rest (time-is blind)))
                                                                          time-text)))
                                       (value (and (stringp value-text)
                                                   (seed.modulate2:read-as (value-is precision) value-text))))
                                   (unless (and time value (null more))
                                     (fail "The anchor ~(~a~) is ~s, not a time and a value of at most ~d decimal place~:p."
                                           name anchor precision))
                                   (list (format-time time) value))))))
          (handler-case (values (read-figure (list (definition-name definition) :id id :anchors stored)
                                             :precision precision)
                                nil)
            (figure-error (condition)
              (fail "~a" (figure-error-message condition)))))))))
