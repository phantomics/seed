;;;; form.lisp
;;;;
;;;; The properties form derived from a figure's definition (SEED-D137): a
;;;; collection of fields — each anchor's time and value, entered; a family's
;;;; ratios, a list field; an extension, chosen; a note's text, entered —
;;;; whose record is the figure's identifier (SEED-D136), and its inverse,
;;;; the figure a submission of the collection gives.
;;;;
;;;; Fields hold values as the chart presents them: a time as ISO 8601 text,
;;;; or, in a blind view, as its count of bars back from the last
;;;; (SEED-D140), to two decimal places; a value to the series' precision,
;;;; with all its places; a ratio as a percentage, in decimal.  A submitted
;;;; field whose value is the one it was presented with keeps the figure's
;;;; own, so that a count rounded for the form moves no anchor that was not
;;;; edited.  Everything else is converted exactly.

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

(defun time-presenter (blind bars)
  "The function presenting a time, in milliseconds, as text: ISO 8601, or,
   if BLIND, its count among BARS."
  (if blind
      (lambda (time) (count-text (time-count bars time)))
      #'format-time))

(defun time-reader (blind bars)
  "The function reading a time presented as TIME-PRESENTER presents it back
   into milliseconds, or NIL for text that writes none: a count, if BLIND,
   converted to the real time it counts among BARS, to the nearest
   millisecond."
  (lambda (text)
    (and (stringp text)
         (let ((text (string-trim '(#\Space #\Tab) text)))
           (if blind
               (let ((count (parse-decimal text)))
                 (and count (round (count-time bars count))))
               (parse-time text))))))

(defun option-text (option)
  "OPTION, a keyword a choice chooses, as the form shows it."
  (string-downcase (symbol-name option)))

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

(defun figure-fields (figure &key blind bars)
  "The fields of FIGURE's form, derived from its definition, presenting its
   anchors' times as dates, or, if BLIND, as counts among BARS."
  (let* ((definition (figure-definition figure))
         (anchors (definition-anchors definition))
         (single (= 1 (length anchors)))
         (present-time (time-presenter blind bars))
         (precision (figure-precision figure)))
    (append
     (loop :for anchor :in anchors
           :for (time units) :in (figure-anchors figure)
           ;; A time is a date, or in a blind view a count, a number.
           :collect (construct (append (if blind '(:is :float) '(:is :- :time))
                                       (list :by :entering :required
                                             :name (anchor-field anchor :time)
                                             :label (anchor-label anchor :time single blind)))
                               (funcall present-time time))
           :collect (construct (list :is :float :by :entering :required
                                     :name (anchor-field anchor :value)
                                     :label (anchor-label anchor :value single blind))
                               (units-text units precision)))
     (loop :for parameter :in (definition-parameters definition)
           :for key := (parameter-key parameter)
           :for value := (figure-parameter figure key)
           :collect (ecase (parameter-type parameter)
                      (:choice (construct (list :by :choosing
                                                (cons :options (mapcar #'option-text
                                                                       (parameter-options parameter)))
                                                :name key :label (parameter-label parameter))
                                          (option-text value)))
                      (:ratios (construct (list :by :extending :reducing
                                                :name key :label (parameter-label parameter))
                                          (mapcar #'ratio-text value)))
                      (:text (construct (list :by :entering :name key :label (parameter-label parameter))
                                        value)))))))

(defun ratio-text (ratio)
  "RATIO, a percentage, in decimal: exactly, or to six places if no decimal
   writes it."
  (or (decimal-text ratio) (decimal-text (/ (round (* ratio 1000000)) 1000000))))

(defun figure-collection (figure &key blind bars controls)
  "FIGURE's form: the :figure collection, whose record is FIGURE's
   identifier, of its fields, as FIGURE-FIELDS derives them, followed by
   CONTROLS."
  (construct (list :as :figure-properties :by :collecting :name :figure :record (figure-id figure))
             (append (figure-fields figure :blind blind :bars bars) controls)))

(defun submitted-figure (figure fields &key blind bars)
  "The figure a submission of FIGURE's form gives, FIELDS being its plist of
   field names and values: FIGURE with each anchor, time and value, and each
   parameter as submitted, read back from what the form presents, a time as
   a date, or, if BLIND, as a count among BARS.  A field not submitted, or
   submitted with the value it was presented with, keeps FIGURE's own.
   Return two values: the figure, checked against its definition, or NIL;
   and the errors, each a plist (:field NAME :message MESSAGE), or
   (:message MESSAGE) for one of the whole figure."
  (let* ((definition (figure-definition figure))
         (precision (figure-precision figure))
         (present-time (time-presenter blind bars))
         (read-time (time-reader blind bars))
         (errors nil))
    (labels ((fail (name message)
               (push (list :field name :message message) errors)
               nil)
             (edited (name presented)
               ;; The value submitted for NAME, and whether it differs from
               ;; the one PRESENTED.
               (let ((value (getf fields name presented)))
                 (values value (not (equal value presented)))))
             (field (name presented keep reader message)
               ;; KEEP, unless NAME was edited: then what READER reads from
               ;; its value, or, if it reads nothing, NIL, failing with
               ;; MESSAGE.  READER returns what it reads and whether it read.
               (multiple-value-bind (value changed) (edited name presented)
                 (if changed
                     (multiple-value-bind (read readp) (funcall reader value)
                       (if readp read (fail name message)))
                     keep)))
             (some-value (value)
               ;; VALUE as a reader returns it: read if it is not NIL.
               (values value (and value t))))
      (let ((anchors
              (loop :for anchor :in (definition-anchors definition)
                    :for (time units) :in (figure-anchors figure)
                    :collect (list (field (anchor-field anchor :time) (funcall present-time time) time
                                          (lambda (text) (some-value (funcall read-time text)))
                                          (if blind
                                              "A count of bars, in decimal, is required."
                                              "A date, as 2011-12-06, or a date and time in UTC, as 2011-12-06T14:30Z, is required."))
                                   (field (anchor-field anchor :value) (units-text units precision) units
                                          (lambda (text)
                                            (let ((number (and (stringp text) (parse-decimal text))))
                                              (some-value (and number (to-units number precision)))))
                                          (format nil "A number of at most ~d decimal place~:p is required."
                                                  precision)))))
            (parameters
              (loop :for parameter :in (definition-parameters definition)
                    :for key := (parameter-key parameter)
                    :for value := (figure-parameter figure key)
                    :append (list key
                                  (ecase (parameter-type parameter)
                                    (:choice
                                     (field key (option-text value) value
                                            (lambda (text)
                                              (some-value
                                               (and (stringp text)
                                                    (find (string-trim " " text) (parameter-options parameter)
                                                          :key #'option-text :test #'string-equal))))
                                            (format nil "One of ~{~a~^, ~} is required."
                                                    (mapcar #'option-text (parameter-options parameter)))))
                                    (:ratios
                                     (field key (mapcar #'ratio-text value) value
                                            ;; A family may have no ratios.
                                            (lambda (items)
                                              (if (and (listp items) (every #'stringp items))
                                                  (let ((ratios (mapcar #'parse-decimal items)))
                                                    (values ratios (every #'identity ratios)))
                                                  (values nil nil)))
                                            "Each ratio is a percentage, in decimal, as 61.8."))
                                    (:text
                                     (field key value value
                                            (lambda (text) (values text (stringp text)))
                                            "Text is required.")))))))
        (if errors
            (values nil (nreverse errors))
            (handler-case
                (values (read-figure (list* (definition-name definition)
                                            :id (figure-id figure)
                                            :anchors (loop :for (time units) :in anchors
                                                           :collect (list (format-time time)
                                                                          (/ units (expt 10 precision))))
                                            parameters)
                                     :precision precision)
                        nil)
              (figure-error (condition)
                (values nil (list (list :message (figure-error-message condition)))))))))))

(defun new-figure (definition id anchors &key precision blind bars)
  "The figure of DEFINITION, with the identifier ID and its parameters'
   defaults, whose ANCHORS are as the chart presents them when a figure is
   drawn: a list of each anchor's time, as a date, or, if BLIND, as a count
   among BARS, and its value, both text, the value at PRECISION.  Return two
   values: the figure, checked against its definition, or NIL; and its
   errors, each a plist (:message MESSAGE)."
  (let ((read-time (time-reader blind bars))
        (names (definition-anchors definition)))
    (flet ((fail (control &rest arguments)
             (return-from new-figure
               (values nil (list (list :message (apply #'format nil control arguments)))))))
      (unless (and (listp anchors) (= (length anchors) (length names)))
        (fail "A ~a has ~d anchor~:p, not ~s." (preset-label definition) (length names) anchors))
      (let ((stored
              (loop :for anchor :in anchors
                    :for name :in names
                    :collect (destructuring-bind (&optional time-text value-text &rest more)
                                 (if (listp anchor) anchor (list anchor))
                               (let ((time (funcall read-time time-text))
                                     (units (let ((number (and (stringp value-text)
                                                               (parse-decimal value-text))))
                                              (and number (to-units number precision)))))
                                 (unless (and time units (null more))
                                   (fail "The anchor ~(~a~) is ~s, not a time and a value of at most ~d decimal place~:p."
                                         name anchor precision))
                                 (list (format-time time) (/ units (expt 10 precision))))))))
        (handler-case (values (read-figure (list (definition-name definition) :id id :anchors stored)
                                           :precision precision)
                              nil)
          (figure-error (condition)
            (fail "~a" (figure-error-message condition))))))))
