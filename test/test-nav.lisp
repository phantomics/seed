;;;; test/test-nav.lisp
;;;;
;;;; Tests of abcd's list of analyses (SEED-0029, step 7; SEED-D139): a row
;;;; for each analysis, keyed by its record, by its name or, viewed blind,
;;;; by its place (SEED-D140); choosing an analysis by its record; and the
;;;; form creating one, in modulate2.
;;;;
;;;; Isolated: each test calls the branch with a stand-in session of its
;;;; own; the prototypes are only read, and analyses are created in a
;;;; directory of the test's own.

(in-package #:seed.fin-chart.test)

(in-suite fc-nav)

(defun submit-analysis (session &rest fields)
  "Submit the form creating an analysis with FIELDS, alternating the names
   the client sends and their values."
  (call-nav session (envelope :action "create" :collection "analysis" :record "new"
                              :fields (loop :for (name value) :on fields :by #'cddr
                                            :collect (cons name value)))))

(def-test the-analyses-are-listed-by-name-and-blind-ones-by-place ()
  "The list shows each analysis by its name and description, and one
   viewed blind as Analysis and its place, with nothing of its name, its
   description or its directory's name on the page; its control showing it
   carries its analysis's record."
  (let ((view (nav-view (make-session)))
        (usdjpy (analysis-record (analysis-directory-named "usdjpy-proto"))))
    (is-true (search "EURCAD Proto" view))
    (is-true (search "Analysis 2" view))
    (is-false (search "USDJPY" view))
    (is-false (search "usdjpy" view))
    (is-true (search (format nil "{&quot;analysis&quot;:&quot;~a&quot;}" usdjpy) view))))

(def-test the-rows-are-keyed-by-their-analyses-records ()
  "Rows holding controls are keyed in the navigation projection by their
   analyses' records, never by their places (SEED-D40)."
  (with-clean-analyses (+analysis-lines+ +analysis-lines+ +analysis-lines+)
    (let ((view (nav-view (make-session))))
      (dolist (name '("analysis-2" "analysis-3"))
        (is-true (search (format nil "data-nav-key=\"~a\"" (analysis-record (analysis-directory-named name)))
                         view)
                 "~a" name)))))

(def-test the-analysis-shown-is-marked-and-the-first-by-default ()
  "The analysis shown is marked as showing, in place of its control: the
   first, until another is chosen."
  (let ((session (make-session)))
    (let ((view (nav-view session)))
      (is (< (search "EURCAD Proto" view) (search "showing" view) (search "Analysis 2" view))))
    (choose-analysis session "usdjpy-proto")
    (let ((view (nav-view session)))
      (is (< (search "Analysis 2" view) (search "showing" view))))))

(def-test an-analysis-is-chosen-by-its-record ()
  "An analysis is chosen by its record, and the chart then shows it; a
   record no analysis has is refused."
  (let ((session (make-session))
        (usdjpy (analysis-record (analysis-directory-named "usdjpy-proto"))))
    (assert-that (call-nav session (envelope :action "choose" :args (list (cons "analysis" usdjpy))))
                 (has-plist-entries :ok t))
    (is (= +blind-origin+ (getf (first (last (getf (call-chart session "{\"chart\":[0]}") :bars)))
                                :timestamp)))
    (assert-that (call-nav session (envelope :action "choose" :args '(("analysis" . "0000000000"))))
                 (has-plist-entries :error (has-type 'string)))))

(def-test the-form-creating-an-analysis-opens-and-closes ()
  "New analysis opens the form creating one, its name required, and Cancel
   closes it."
  (let ((session (make-session)))
    (is-false (search "data-seed-collection=\"analysis\"" (nav-view session)))
    (call-nav session (envelope :action "new"))
    (let ((view (nav-view session)))
      (is-true (search "data-seed-collection=\"analysis\"" view))
      (is-true (search "Viewed blind" view)))
    (call-nav session (envelope :action "cancel"))
    (is-false (search "data-seed-collection=\"analysis\"" (nav-view session)))))

(def-test an-analysis-created-is-written-and-shown ()
  "An analysis created from the form is written as data, in a directory
   named from its name, shown, and the form closed; one viewed blind is
   listed by its place."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (call-nav session (envelope :action "new"))
      (assert-that (submit-analysis session "analysisName" "Gold \"spot\"" "description" "A test."
                                    "blind" "yes")
                   (has-plist-entries :ok t))
      (let ((directory (analysis-directory-named "gold-spot")))
        (assert-that (read-analysis directory)
                     (has-accessors 'analysis-name "Gold \"spot\"" 'analysis-description "A test."
                                    'analysis-blind t))
        (is (string= (analysis-record directory) (funcall session :abcd :analysis))))
      (let ((view (nav-view session)))
        (is-false (search "data-seed-collection=\"analysis\"" view))
        (is-false (search "Gold" view))
        (is (< (search "Analysis 2" view) (search "showing" view)))))))

(def-test an-analysis-without-a-name-is-not-created ()
  "The form submitted without a name creates nothing, and marks the field,
   keeping the form open."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (call-nav session (envelope :action "new"))
      (submit-analysis session "analysisName" "  " "description" "" "blind" "no")
      (is (= 1 (length (analysis-directories))))
      (let ((view (nav-view session)))
        (is-true (search "data-seed-collection=\"analysis\"" view))
        (is-true (search "aria-invalid=\"true\"" view))))))

(def-test the-lists-pane-report-of-its-size-is-answered ()
  "The size the pane reports when it starts, JSON that is not an envelope,
   is read and answered with the list, not refused or signalled."
  (let ((reply (call-nav (make-session) "{\"height\":600,\"width\":400}")))
    (is (stringp reply))
    (is-true (search "EURCAD Proto" reply))))
