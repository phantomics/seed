;;;; test/test-form.lisp
;;;;
;;;; Tests of the properties form derived from a figure's definition
;;;; (SEED-D137): its fields, their names, labels and characters, holding
;;;; what the figure stores, presented by their IS as the chart presents
;;;; them — dates, or counts of bars in a blind view (SEED-D140), through
;;;; the add-on's presentation (SEED-0028, step B6) — the collection whose
;;;; record is the figure's identifier (SEED-D136), and the figure a
;;;; submission gives back, exactly, with errors on the fields that cannot
;;;; be read.
;;;;
;;;; Pure: the tests derive forms from figures and bars made for them.

(in-package #:seed.mod.fin-chart.test)

(in-suite fc-form)

(defun figure (form &optional (precision 2))
  "The figure FORM states, at PRECISION."
  (seed.app.fin-chart:read-figure form :precision precision))

(defparameter *week* (bars-at (day 1) (day 2) (day 5) (day 6))
  "Four daily bars, 2011-12-06 to 2011-12-11, a weekend between the second
   and third.")

(defparameter +retracement+
  '(:price-retracement :id "r1" :anchors (("2011-12-06" 389.38) ("2011-12-08" 395.5)))
  "A price retracement whose second anchor falls in the weekend of *WEEK*, a
   third of the way from its second bar to its third.")

(defun form-fields (figure &key blind)
  "The descriptors of the fields of FIGURE's form, BLIND if true."
  (seed.modulate2:view-fields (figure-collection figure :blind blind)))

(defun field-nodes (figure &key blind)
  "The nodes of the fields of FIGURE's form, BLIND if true."
  (mapcar (lambda (field) (getf field :node)) (form-fields figure :blind blind)))

(defun field-values (figure &key blind bars)
  "The text the fields of FIGURE's form, BLIND if true, are presented with,
   BARS in the presentation context: text, or a list field's items."
  (seed.modulate2:with-presentation-context (:bars bars)
    (mapcar #'seed.modulate2:presented-value (field-nodes figure :blind blind))))

(defun edited-form (figure fields &rest keys)
  "The stored form of the figure FIELDS, submitted from FIGURE's form, give."
  (seed.app.fin-chart:figure-form (apply #'submitted-figure figure fields keys)))

(def-test a-figures-form-is-derived-from-its-definition ()
  "A figure's form is the :figure collection, whose record is its
   identifier, of each anchor's time and value, then each parameter, named
   and labelled from its definition."
  (let ((fields (form-fields (figure '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-08" 2)))))))
    (assert-that (mapcar (lambda (field) (getf field :name)) fields)
                 (contains :a-time :a-value :b-time :b-value :extend))
    (assert-that (mapcar (lambda (field) (seed.modulate2:mfn-label (getf field :node))) fields)
                 (contains "A: time" "A: value" "B: time" "B: value" "Extend"))
    (assert-that fields (every-item (has-plist-entries :collections '(:figure) :record "t1")))))

(def-test times-are-dates-and-values-have-all-their-places ()
  "An anchor's time, held in milliseconds, is presented as ISO 8601 text, a
   date at midnight and a date and time otherwise, its IS a :time; its
   value, held exactly, is presented with all the places of the precision,
   its IS a :float of those places; both are required."
  (let* ((figure (figure '(:trend-line :id "t1" :anchors (("2011-12-06" 389.38) ("2011-12-08T14:30Z" 395.5)))))
         (nodes (field-nodes figure)))
    (assert-that (subseq (field-values figure) 0 4)
                 (contains "2011-12-06" "389.38" "2011-12-08T14:30:00Z" "395.50"))
    (assert-that (seed.modulate2:mfn-is (first nodes)) (contains :integer :time))
    (is (= (seed.app.fin-chart:parse-time "2011-12-06") (seed.modulate2:mfn-value (first nodes))))
    (assert-that (seed.modulate2:mfn-is (second nodes)) (contains :float))
    (is (= 2 (seed.modulate2:axis-entry (seed.modulate2:mfn-is-axis (second nodes)) :places)))
    (is (= 38938/100 (seed.modulate2:mfn-value (second nodes))))
    (is (every (lambda (node) (member :required (seed.modulate2:mfn-by node))) (subseq nodes 0 4)))))

(def-test a-choice-is-chosen-among-its-options ()
  "A choice is chosen among its options, keywords presented by their names,
   its value its keyword."
  (let ((extend (fifth (field-nodes (figure '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-08" 2))
                                              :extend :right))))))
    (assert-that (seed.modulate2:mfn-by extend) (contains :choosing))
    (assert-that (seed.modulate2:axis-entry (seed.modulate2:mfn-by-axis extend) :options)
                 (contains :none :left :right :both))
    (is (eq :right (seed.modulate2:mfn-value extend)))
    (is (equal "right" (seed.modulate2:presented-value extend)))))

(def-test ratios-are-a-list-of-percentages ()
  "A family's ratios are a list field, extended and reduced, of the ratios,
   held exactly, presented as percentages in decimal."
  (let ((levels (fifth (field-nodes (figure +retracement+)))))
    (assert-that (seed.modulate2:mfn-by levels) (contains :extending :reducing))
    (is (equal "Levels (%)" (seed.modulate2:mfn-label levels)))
    (assert-that (seed.modulate2:stored-value levels) (contains 0 118/5 191/5 50 309/5 393/5 100))
    (assert-that (seed.modulate2:presented-value levels)
                 (contains "0" "23.6" "38.2" "50" "61.8" "78.6" "100"))))

(def-test a-notes-single-anchor-is-labelled-alone ()
  "The fields of a figure's single anchor are labelled without its name, and
   a note's text is entered."
  (let* ((figure (figure '(:note :id "n1" :anchors (("2011-12-07" 390)) :text "Look")))
         (nodes (field-nodes figure)))
    (assert-that (mapcar #'seed.modulate2:mfn-label nodes) (contains "Time" "Value" "Text"))
    (assert-that (seed.modulate2:mfn-by (third nodes)) (contains :entering))
    (assert-that (field-values figure) (contains "2011-12-07" "390.00" "Look"))))

(def-test a-blind-form-presents-counts-of-bars ()
  "In a blind view, an anchor's time is presented as its count of bars back
   from the last, among the bars the presentation context holds, to two
   places, and labelled as a bar; its IS says it is counted."
  (let* ((figure (figure +retracement+))
         (nodes (field-nodes figure :blind t)))
    (assert-that (subseq (field-values figure :blind t :bars *week*) 0 4)
                 (contains "-3" "389.38" "-1.67" "395.50"))
    (assert-that (mapcar #'seed.modulate2:mfn-label (subseq nodes 0 2)) (contains "A: bar" "A: value"))
    (is (eq :bars (seed.modulate2:axis-entry (seed.modulate2:mfn-is-axis (first nodes)) :counted)))))

(def-test a-submission-reads-back-into-the-figure ()
  "A submission's fields are read back into the figure: a time as a date or
   a date and time, a value at the precision, a choice by its text, ratios
   as percentages, and a note's text."
  (assert-that (edited-form (figure '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-08" 2))))
                            '(:a-time "2011-12-07T08:00Z" :b-value "2.25" :extend "Both"))
               (contains :trend-line :id "t1"
                         :anchors '(("2011-12-07T08:00:00Z" 1) ("2011-12-08" 2.25d0))
                         :extend :both))
  (assert-that (getf (rest (edited-form (figure +retracement+) '(:levels ("0" "50" "100" "161.8")))) :levels)
               (contains 0 50 100 161.8d0))
  (is (equal "Look again"
             (getf (rest (edited-form (figure '(:note :id "n1" :anchors (("2011-12-07" 390)) :text "Look"))
                                      '(:text "Look again")))
                   :text))))

(def-test a-blind-count-reads-back-to-its-time ()
  "In a blind view, a count is read back as the real time it counts among
   the bars: half way from the bar counted -2 to the next, past the
   weekend, is noon of 2011-12-08."
  (assert-that (getf (rest (edited-form (figure +retracement+) '(:a-time "-2" :b-time "-1.5")
                                        :blind t :bars *week*))
                     :anchors)
               (contains '("2011-12-07" 389.38d0) '("2011-12-08T12:00:00Z" 395.5d0))))

(def-test fields-presented-unedited-keep-the-figures-own ()
  "A field submitted with the value it was presented with keeps the
   figure's own, so that a count rounded to two places moves no anchor:
   the anchor a third of the way into the weekend stays where it was."
  (let* ((figure (figure +retracement+))
         (presented (loop :for field :in (form-fields figure :blind t)
                          :for value :in (field-values figure :blind t :bars *week*)
                          :append (list (getf field :name) value))))
    (is (equalp (seed.app.fin-chart:figure-anchors figure)
                (seed.app.fin-chart:figure-anchors
                 (submitted-figure figure presented :blind t :bars *week*))))
    (is (equalp (seed.app.fin-chart:figure-anchors figure)
                (seed.app.fin-chart:figure-anchors (submitted-figure figure nil))))))

(def-test a-family-may-have-no-ratios ()
  "A family's ratios may all be removed."
  (let ((edited (submitted-figure (figure +retracement+) '(:levels ()))))
    (is-true edited)
    (is (null (seed.app.fin-chart:figure-parameter edited :levels)))))

(def-test what-cannot-be-read-back-is-an-error-on-its-field ()
  "A field that cannot be read back is an error on it, and no figure is
   given: a time that is not a date, a value with more places than the
   precision, a choice that is not an option, a ratio that is not a number,
   and in a blind view a count that is not a number."
  (multiple-value-bind (edited errors)
      (submitted-figure (figure '(:channel :id "c1" :anchors (("2011-12-06" 1) ("2011-12-08" 2) ("2011-12-07" 3))))
                        '(:a-time "2011-13-06" :a-value "1.234" :extend "sideways" :lines ("0" "half")))
    (is (null edited))
    (assert-that (mapcar (lambda (error) (getf error :field)) errors)
                 (contains :a-time :a-value :extend :lines))
    (assert-that (third errors) (has-plist-entries :message "One of none, left, right, both is required.")))
  (multiple-value-bind (edited errors)
      (submitted-figure (figure +retracement+) '(:a-time "minus three") :blind t :bars *week*)
    (is (null edited))
    (assert-that errors (contains (has-plist-entries :field :a-time
                                                     :message "A count of bars, in decimal, is required.")))))

(def-test the-form-is-validated-by-what-it-declares ()
  "The form's fields declare what a submission is checked against: a time
   must be a date, or in a blind view a count must be a number, and a value
   is required."
  (let ((figure (figure +retracement+)))
    (assert-that (seed.modulate2:validate-submission (figure-collection figure) :figure
                                                     '(:a-time "tomorrow" :a-value "389.38"
                                                       :b-time "2011-12-08" :b-value ""))
                 (contains (has-plist-entries :field :a-time) (has-plist-entries :field :b-value)))
    (seed.modulate2:with-presentation-context (:bars *week*)
      (assert-that (seed.modulate2:validate-submission (figure-collection figure :blind t) :figure
                                                       '(:a-time "2011-12-06" :a-value "389.38"
                                                         :b-time "-1" :b-value "395.5"))
                   (contains (has-plist-entries :field :a-time))))))

(def-test a-figures-fields-and-title-are-named-from-its-definition ()
  "The names of a figure's fields are its anchors' times and values, then
   its parameters, in its definition's order; its title is its identifier
   and its definition's name."
  (assert-that (figure-field-names (seed.app.fin-chart:find-chart-figure :channel))
               (contains :a-time :a-value :b-time :b-value :c-time :c-value :extend :lines))
  (is (equal "r1, price retracement" (figure-title (figure +retracement+)))))

(def-test a-figure-drawn-is-read-from-what-the-chart-presents ()
  "A figure drawn on the chart is read from its anchors as the chart
   presents them, dates or, in a blind view, counts, and values at the
   precision, with its parameters' defaults."
  (let ((definition (seed.app.fin-chart:find-chart-figure :price-retracement)))
    (assert-that (seed.app.fin-chart:figure-form
                  (new-figure definition "f3" '(("2011-12-06" "389.38") ("2011-12-08" "395.50")) :precision 2))
                 (contains :price-retracement :id "f3"
                           :anchors '(("2011-12-06" 389.38d0) ("2011-12-08" 395.5d0))
                           :levels '(0 23.6d0 38.2d0 50 61.8d0 78.6d0 100)))
    (assert-that (getf (rest (seed.app.fin-chart:figure-form
                              (new-figure definition "f3" '(("-3" "389.38") ("-1.5" "395.50"))
                                          :precision 2 :blind t :bars *week*)))
                       :anchors)
                 (contains '("2011-12-06" 389.38d0) '("2011-12-08T12:00:00Z" 395.5d0)))))

(def-test a-figure-drawn-that-cannot-be-read-is-refused ()
  "A figure drawn with too few anchors, or an anchor that is not a time and
   a value at the precision, is refused, with a message why."
  (let ((definition (seed.app.fin-chart:find-chart-figure :trend-line)))
    (dolist (anchors '((("2011-12-06" "1.00"))
                       (("2011-12-06" "1.00") ("someday" "2.00"))
                       (("2011-12-06" "1.00") ("2011-12-08" "2.001"))
                       (("2011-12-06" "1.00") "2011-12-08")))
      (multiple-value-bind (figure errors) (new-figure definition "f3" anchors :precision 2)
        (is (null figure) "~s" anchors)
        (is (= 1 (length errors)))
        (is (plusp (length (getf (first errors) :message))))))))
