;;;; test/test-figures.lisp
;;;;
;;;; Tests of abcd's figures (SEED-0029, step 5): the :chentity pane lists
;;;; the chosen analysis's figures and holds the selected figure's form,
;;;; derived from its definition (SEED-D137); its drafts are kept by figure,
;;;; and refused for a figure the view does not edit (SEED-D136); Save
;;;; writes the selected figure alone (SEED-D141), and a blind analysis's
;;;; counts of bars are converted back to its times (SEED-D140).
;;;;
;;;; Isolated: each test calls the branch with a stand-in session of its own,
;;;; over analyses in a directory of its own.

(in-package #:seed.fin-chart.test)

(in-suite fc-figures)

(defun save-figure (session id fields)
  "Submit the form of the figure ID with FIELDS, an alist of field names and
   values, as its Save control does, naming its record."
  (call-figures session (envelope :action "save" :args (list (cons "id" id)) :collection "figure"
                                  :fields fields :record id)))

(defparameter +f1-fields+
  '(("aTime" . "2011-12-06") ("aValue" . "389.38") ("bTime" . "2011-12-08") ("bValue" . "395.50")
    ("extend" . "none"))
  "The fields of the form of the test analysis's trend line, f1, as it
   presents them.")

(defun fields-with (fields &rest changes)
  "FIELDS, an alist of the names the client sends and values, with CHANGES,
   alternating such names and values, in place."
  (loop :for (name . value) :in fields
        :collect (cons name (let ((change (member name changes :test #'equal)))
                              (if change (second change) value)))))

(def-test the-figures-are-listed-and-none-is-edited-until-selected ()
  "The pane lists the chosen analysis's figures by their identifiers and
   types, each with a control selecting it, and holds no form until one is
   selected."
  (with-clean-analyses (+analysis-lines+)
    (let ((view (figures-view (make-session))))
      (is-true (search "f1, trend line" view))
      (is-true (search "n1, note" view))
      (is-true (search "data-action=\"select\"" view))
      (is-true (search "Select a figure to edit its properties." view))
      (is-false (search "data-seed-collection" view)))))

(def-test the-panes-report-of-its-size-is-answered ()
  "The size the pane reports when it starts, JSON that is not an envelope,
   is read and answered with the figures' view, not refused or signalled."
  (with-clean-analyses (+analysis-lines+)
    (let ((reply (call-figures (make-session) "{\"height\":1096,\"width\":519}")))
      (is (stringp reply))
      (is-true (search "f1, trend line" reply)))))

(def-test selecting-a-figure-shows-its-form ()
  "Selecting a figure shows its form, whose record is its identifier, filled
   from its anchors and parameters, and marks it as edited in the list; a
   figure the analysis does not have cannot be selected."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (assert-that (select-figure session "f1") (has-plist-entries :ok t))
      (let ((view (figures-view session)))
        (is-true (search "Editing f1, trend line" view))
        (is-true (search "data-seed-record=\"f1\"" view))
        (is-true (search "value=\"2011-12-06\"" view))
        (is-true (search "value=\"395.50\"" view))
        (is-true (search "editing" view)))
      (assert-that (select-figure session "f9") (has-plist-entries :error (has-type 'string))))))

(def-test drafts-are-kept-for-the-selected-figure ()
  "A draft of the selected figure's field is kept for it, and its form shows
   the draft."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (assert-that (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
                   (has-plist-entries :ok t))
      (assert-that (figure-drafts session)
                   (contains (has-plist-entries :field :b-value :record "f1" :value "396.00")))
      (is-true (search "value=\"396.00\"" (figures-view session))))))

(def-test a-draft-for-a-figure-not-edited-is-refused ()
  "A draft naming another figure than the selected one is refused, never
   attributed to the selected figure, and so is a draft when no figure is
   selected (SEED-D136)."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (assert-that (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
                   (has-plist-entries :error (has-type 'string)))
      (select-figure session "f1")
      (assert-that (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "n1"))
                   (has-plist-entries :error (has-type 'string)))
      (is (null (figure-drafts session))))))

(def-test a-figure-left-for-another-keeps-its-drafts ()
  "A figure left for another keeps its drafts, marked in the list as unsaved
   changes, and shows them in its form when it is selected again
   (SEED-D141)."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
      (select-figure session "n1")
      (let ((view (figures-view session)))
        (is-true (search "unsaved changes" view))
        (is-true (search "Editing n1, note" view)))
      (select-figure session "f1")
      (is-true (search "value=\"396.00\"" (figures-view session))))))

(def-test save-writes-the-selected-figure-alone ()
  "Save writes the selected figure, from its submitted fields, into the
   analysis's file, and clears its drafts; another figure, and its drafts,
   are left as they were (SEED-D141), as are the file's comments."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "n1")
      (call-figures session (envelope :drafts '(("text" . "Look again")) :record "n1"))
      (select-figure session "f1")
      (assert-that (save-figure session "f1" (fields-with +f1-fields+ "bValue" "396.25" "extend" "right"))
                   (has-plist-entries :ok t))
      (assert-that (stored-figure "f1")
                   (contains :trend-line :id "f1"
                             :anchors '(("2011-12-06" 389.38d0) ("2011-12-08" 396.25d0))
                             :extend :right))
      (assert-that (rest (stored-figure "n1")) (has-plist-entries :text "Look"))
      (assert-that (figure-drafts session)
                   (contains (has-plist-entries :field :text :record "n1" :value "Look again")))
      (is-true (search ";; The second figure."
                       (file-text (analysis-file (first (uiop:subdirectories *analyses-directory*)))))))))

(def-test a-save-that-cannot-be-read-writes-nothing ()
  "A Save whose fields cannot be read back writes nothing, reports its
   errors on their fields, every one at once, as their presentations read
   them — a date the calendar lacks, a value with more places than the
   analysis's precision — which the form marks, and keeps the submitted
   values as drafts."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (save-figure session "f1" (fields-with +f1-fields+ "aTime" "2011-13-06" "bValue" "396.255"))
      (assert-that (rest (stored-figure "f1")) (has-plist-entries :anchors '(("2011-12-06" 389.38d0)
                                                                      ("2011-12-08" 395.5d0))))
      (assert-that (mapcar (lambda (error) (getf error :field)) (figure-errors session))
                   (contains :a-time :b-value))
      (let ((view (figures-view session)))
        (is-true (search "aria-invalid=\"true\"" view))
        (is-true (search "value=\"2011-13-06\"" view))
        (is-true (search "value=\"396.255\"" view)))
      ;; With the date put right, the value alone is refused.
      (save-figure session "f1" (fields-with +f1-fields+ "bValue" "396.255"))
      (assert-that (figure-errors session) (contains (has-plist-entries :field :b-value)))
      (assert-that (rest (stored-figure "f1")) (has-plist-entries :anchors '(("2011-12-06" 389.38d0)
                                                                      ("2011-12-08" 395.5d0)))))))

(def-test a-save-of-a-figure-not-selected-is-refused ()
  "A Save naming a figure other than the selected one is refused, and
   writes nothing."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (assert-that (call-figures session (envelope :action "save" :args '(("id" . "n1"))
                                                   :collection "figure" :fields +f1-fields+))
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (rest (stored-figure "f1")) (has-plist-entries :extend :none)))))

(def-test a-blind-figures-counts-are-saved-as-its-times ()
  "A blind analysis's form presents its times as counts of bars back from
   the last, and a Save converts an edited count back to the real time it
   counts, leaving the times not edited as they were (SEED-D140)."
  (with-clean-analyses ((blind-lines +analysis-lines+))
    (let ((session (make-session)))
      (select-figure session "f1")
      (let ((view (figures-view session)))
        (is-true (search "value=\"-2\"" view))
        (is-true (search "value=\"0\"" view))
        (is-false (search "2011-12" view)))
      (assert-that (save-figure session "f1" (fields-with +f1-fields+ "aTime" "-1.5" "bTime" "0"))
                   (has-plist-entries :ok t))
      (assert-that (rest (stored-figure "f1"))
                   (has-plist-entries :anchors '(("2011-12-06T12:00:00Z" 389.38d0)
                                                 ("2011-12-08" 395.5d0)))))))

(def-test discarding-clears-the-selected-figures-drafts ()
  "Discarding changes clears the selected figure's drafts, and its form
   shows its stored values again."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
      (assert-that (call-figures session (envelope :action "discard" :args '(("id" . "f1")) :record "f1"))
                   (has-plist-entries :ok t))
      (is (null (figure-drafts session)))
      (is-true (search "value=\"395.50\"" (figures-view session))))))

(def-test another-analysis-chosen-discards-drafts-and-selection ()
  "Choosing another analysis discards the figures' drafts and selection,
   since its figures may share their identifiers: the second analysis's f1
   is not edited, nor shown with the first's draft."
  (with-clean-analyses (+analysis-lines+ +analysis-lines+)
    (let ((session (make-session)))
      (choose-analysis session "analysis-1")
      (figures-view session)
      (select-figure session "f1")
      (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
      (choose-analysis session "analysis-2")
      (let ((view (figures-view session)))
        (is-true (search "Select a figure to edit its properties." view))
        (is-false (search "unsaved changes" view)))
      (is (null (figure-drafts session))))))

(defun create-figure (session template &rest anchors)
  "Create a figure of TEMPLATE with ANCHORS, each a list of its time and
   value as the chart presents them, as the chart does when a drawing ends."
  (call-figures session (envelope :action "create"
                                  :args (list (cons "template" template)
                                              (cons "anchors" (map 'vector (lambda (anchor) (coerce anchor 'vector))
                                                                   anchors))))))

(def-test a-figure-drawn-is-created-at-once-and-selected ()
  "A figure drawn on the chart is created at once, with the next
   identifier, written into the analysis's file with its preset's defaults,
   and selected for its form (SEED-D136)."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (assert-that (create-figure session "seed-price-retracement"
                                  '("2011-12-06" "389.38") '("2011-12-08" "395.50"))
                   (has-plist-entries :ok t :id "f2"))
      (assert-that (stored-figure "f2")
                   (contains :price-retracement :id "f2"
                             :anchors '(("2011-12-06" 389.38d0) ("2011-12-08" 395.5d0))
                             :levels '(0 23.6d0 38.2d0 50 61.8d0 78.6d0 100)))
      (is-true (search "Editing f2, price retracement" (figures-view session))))))

(def-test a-figure-drawn-in-a-blind-view-is-created-at-its-times ()
  "A figure drawn on a blind analysis's chart is created at the real times
   its counts of bars count (SEED-D140)."
  (with-clean-analyses ((blind-lines +analysis-lines+))
    (let ((session (make-session)))
      (create-figure session "seed-trend-line" '("-2" "389.38") '("-0.5" "395.50"))
      (assert-that (rest (stored-figure "f2"))
                   (has-plist-entries :anchors '(("2011-12-06" 389.38d0) ("2011-12-07T12:00:00Z" 395.5d0)))))))

(def-test a-figure-drawn-that-cannot-be-read-is-not-created ()
  "A figure drawn of a preset that does not exist, or with anchors that
   cannot be read, is refused, and nothing is written."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (assert-that (create-figure session "seed-ruler" '("2011-12-06" "1.00") '("2011-12-08" "2.00"))
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (create-figure session "seed-trend-line" '("2011-12-06" "1.00") '("2011-12-08" "2.001"))
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (create-figure session "seed-trend-line" '("2011-12-06" "1.00"))
                   (has-plist-entries :error (has-type 'string)))
      (is (null (find-figure (read-analysis (first (uiop:subdirectories *analyses-directory*))) "f2"))))))

(def-test removing-the-selected-figure-removes-it-at-once ()
  "Removing the selected figure removes it from the analysis's file at once,
   with its drafts, and selects none; a figure not selected is not removed."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (select-figure session "f1")
      (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
      (assert-that (call-figures session (envelope :action "remove" :args '(("id" . "n1")) :record "f1"))
                   (has-plist-entries :error (has-type 'string)))
      (is-true (search "Remove figure" (figures-view session)))
      (assert-that (call-figures session (envelope :action "remove" :args '(("id" . "f1")) :record "f1"))
                   (has-plist-entries :ok t))
      (let ((analysis (read-analysis (first (uiop:subdirectories *analyses-directory*)))))
        (is (null (find-figure analysis "f1")))
        (is-true (find-figure analysis "n1")))
      (is (null (figure-drafts session)))
      (is-true (search "Select a figure to edit its properties." (figures-view session))))))
