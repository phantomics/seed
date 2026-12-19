;;;; test/test-chart.lisp
;;;;
;;;; Tests of abcd's chart (SEED-0029, step 4; SEED-D138): its branch
;;;; renders a :provision-chart node naming itself, and answers the chart's
;;;; request with the chosen analysis's bars and figures, read as data; and
;;;; the portal's client holds the chart's assets, which the add-on declares
;;;; (SEED-O127).
;;;;
;;;; Isolated: each test calls the branch with a stand-in session of its own;
;;;; the analyses and the portal's client are only read.

(in-package #:seed.fin-chart.test)

(in-suite fc-chart)

(defun call-chart (session input)
  "Call abcd's chart branch, as the portal does, with SESSION and INPUT."
  (seed.branch.abcd::grow :abcd :chart session input))

(defun portal-file (path)
  "The file PATH under the portal's directory."
  (asdf:system-relative-pathname :portal.demo1 path))

(def-test the-charts-pane-holds-the-chart-component ()
  "The chart's pane holds a :provision-chart node, rendered as the chart
   component, which loads its data from abcd's chart branch."
  (let ((view (call-chart (make-session) nil)))
    (is-true (search "x-data=\"seedChart\"" view))
    (is-true (search "provision-chart" view))
    (is-true (search "{&quot;system&quot;:&quot;abcd&quot;,&quot;branch&quot;:&quot;chart&quot;}" view))))

(def-test the-chart-is-answered-with-its-analysis ()
  "The chart's request is answered with the chosen analysis's name,
   precision and daily period, its 48 bars as decimals, and its figures
   with their templates, points and parameters."
  (let ((session (make-session)))
    (choose-analysis session "eurcad-proto")
    (let ((reply (call-chart session "{\"chart\":[0]}")))
      (assert-that reply (has-plist-entries :name "EURCAD Proto" :precision 2))
      (assert-that (getf reply :period) (contains :type "day" :span 1))
      (is (= 48 (length (getf reply :bars))))
      (assert-that (first (getf reply :bars))
                   (has-plist-entries :timestamp (parse-time "2011-12-06") :open 392.54d0))
      (assert-that (mapcar (lambda (figure) (getf figure :template)) (getf reply :figures))
                   (contains "seed-trend-line" "seed-price-retracement"))
      (assert-that (first (getf (first (getf reply :figures)) :points))
                   (has-plist-entries :timestamp (parse-time "2011-12-14") :value 377.68d0)))))

(def-test the-chart-follows-the-analysis-chosen ()
  "The chart is answered with the analysis the list of analyses has chosen:
   the second prototype, viewed blind, with no name, its 48 bars counted
   back to the last at the origin, and its trend line."
  (let ((session (make-session)))
    (choose-analysis session "usdjpy-proto")
    (let ((reply (call-chart session "{\"chart\":[0]}")))
      (assert-that reply (has-plist-entries :name ""))
      (is (= 48 (length (getf reply :bars))))
      (is (= +blind-origin+ (getf (first (last (getf reply :bars))) :timestamp)))
      (assert-that (getf reply :blind) (has-plist-entries :origin +blind-origin+ :unit +blind-unit+))
      (assert-that (mapcar (lambda (figure) (getf figure :id)) (getf reply :figures)) (contains "f1")))))

(def-test a-blind-charts-times-convert-back-to-the-analysiss ()
  "A synthetic timestamp a blind chart reports converts back to the real
   time it counts: each figure's points, sent as counts, return as the
   anchors' own times; and a sighted analysis's timestamps are its times."
  (with-analysis (directory ":properties" "(:name \"Blind\" :precision 2 :blind t)"
                            ":series" "\"price.csv\""
                            ":figures"
                            "(:trend-line :id \"f1\" :anchors ((\"2011-12-06\" 389.38) (\"2011-12-10\" 395.5)))")
    (let* ((analysis (read-analysis directory))
           (data (seed.mod.fin-chart:chart-data :precision 2 :bars (analysis-bars analysis)
                                                :figures (analysis-figures analysis) :blind t))
           (points (getf (first (getf data :figures)) :points)))
      (assert-that (mapcar (lambda (point) (analysis-time analysis (getf point :timestamp))) points)
                   (contains (parse-time "2011-12-06") (parse-time "2011-12-10")))))
  (let ((sighted (read-analysis (merge-pathnames "eurcad-proto/" *analyses-directory*))))
    (is (= (parse-time "2011-12-06") (analysis-time sighted (parse-time "2011-12-06"))))))

(def-test the-portals-client-holds-the-charts-assets ()
  "The portal's client holds the chart's assets: KLineChart, as pinned, and
   the scripts of the templates and the component, joined into its ext.js."
  (destructuring-bind (key address &key sha256 &allow-other-keys)
      (assoc :klinecharts (pla.browser.common:client-asset-sources))
    (declare (ignore key))
    (let ((tracked (portal-file (format nil "ui-browser/static/~a" (first (last (uiop:split-string address :separator "/")))))))
      (is (string-equal sha256 (pla.browser.common::octets-sha256
                                (pla.browser.common::file-octets tracked))))))
  (let ((ext (uiop:read-file-string (portal-file "ui-browser/build/ext.js"))))
    (is-true (search "KLineChart v10.1.1" ext))
    (is-true (search "seedFinChartTemplates" ext))
    (is-true (search "Alpine.data('seedChart'" ext))))

(def-test the-portals-client-holds-the-add-ons-current-scripts ()
  "The portal's tracked ext.js ends with the scripts the add-ons now
   declare, so that a change to an add-on's client is not left unbuilt:
   rebuild it with (portal.demo1::portal-browser-faculties :ext-js), with
   *package* the portal's."
  (let ((ext (uiop:read-file-string (portal-file "ui-browser/build/ext.js")))
        (scripts (pla.browser.common:client-asset-scripts)))
    (is (and (>= (length ext) (length scripts))
             (string= scripts ext :start2 (- (length ext) (length scripts)))))))

(def-test the-charts-bank-holds-a-control-for-each-preset ()
  "The chart's primary control bank holds a control for each preset, which
   runs the chart's drawing of it in the client and posts no action."
  (let ((bank (seed.modulate::render (make-instance 'seed.modulate::uim-web)
                                     (call-chart (make-session) '(:uimod :cbank-primary)))))
    (is (= 5 (count-matches "data-seed-operation=\"chart:draw\"" bank)))
    (is-true (search "seed-price-retracement" bank))
    (is-false (search "data-action" bank))))

(defun count-matches (text in)
  "How many times TEXT occurs in IN."
  (loop :for start := 0 :then (+ position (length text))
        :for position := (search text in :start2 start)
        :while position :count t))

(def-test the-chart-names-the-view-editing-its-figures ()
  "The chart's reply names the figures' branch as the view editing its
   figures, and the figure it has selected once one is (SEED-D136,
   SEED-D142)."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (let ((editing (getf (call-chart session "{\"chart\":[0]}") :editing)))
        (assert-that editing (has-plist-entries :system "abcd" :branch "chentity"))
        (is (null (member :selected editing))))
      (select-figure session "f1")
      (assert-that (getf (call-chart session "{\"chart\":[0]}") :editing)
                   (has-plist-entries :selected "f1")))))

(def-test the-chart-draws-figures-as-their-drafts-leave-them ()
  "The chart draws a figure from its drafts in the figures' form, so that a
   figure dragged and left for another is drawn where it was left; a figure
   whose drafts cannot be read is drawn as it is stored (SEED-D136,
   SEED-D141)."
  (with-clean-analyses (+analysis-lines+)
    (let ((session (make-session)))
      (flet ((f1-values ()
               (mapcar (lambda (point) (getf point :value))
                       (getf (first (getf (call-chart session "{\"chart\":[0]}") :figures)) :points))))
        (select-figure session "f1")
        (call-figures session (envelope :drafts '(("bValue" . "396.00")) :record "f1"))
        (select-figure session "n1")
        (assert-that (f1-values) (contains 389.38d0 396))
        (select-figure session "f1")
        (call-figures session (envelope :drafts '(("bValue" . "396.005")) :record "f1"))
        (assert-that (f1-values) (contains 389.38d0 395.5d0))))))

(def-test the-portals-page-carries-the-current-manifest-of-modes ()
  "The portal's tracked page is the page the current sources build, its
   manifest of modes holding the modes the add-ons declare, the chart's
   among them, so that a change to a mode is not left unbuilt: rebuild it
   with (portal.demo1::portal-browser-faculties :index), with *package* the
   portal's (SEED-D143)."
  (let ((page (uiop:read-file-string (portal-file "ui-browser/index.html"))))
    (is (string= (with-output-to-string (stream)
                   (pla.browser.maple:build-static-page stream :portal.demo1))
                 page))
    (is-true (search "&quot;name&quot;:&quot;chart&quot;" page))))

(def-test abcd-no-longer-depends-on-app-chart ()
  "abcd depends on neither app.chart nor cl-csv, and neither of its packages
   takes a symbol from app.chart (SEED-D139): its chart is KLineChart's,
   through seed.mod.fin-chart, and its series are read by
   seed.app.fin-chart."
  (let ((dependencies (asdf:system-depends-on (asdf:find-system :abcd))))
    (is-false (member "app.chart" dependencies :test #'equal))
    (is-false (member "cl-csv" dependencies :test #'equal)))
  (let ((app.chart (find-package :app.chart)))
    (dolist (name '(:abcd :seed.branch.abcd))
      (is (null (loop :for symbol :being :the :symbols :of (find-package name)
                      :when (eq app.chart (symbol-package symbol)) :collect symbol))
          "~a takes symbols from app.chart" name))))

(def-test the-charts-pane-carries-no-dygraphs-wiring ()
  "The chart's pane is a form's, as the figures' and the list's are, with
   none of the dygraphs wiring the role pro-chart furnished."
  (let ((panes (seed.modulate::render (make-instance 'seed.modulate::uim-web :portal :portal.demo1)
                                      (seed.modulate::amake (second (seed.branch.abcd::grow :abcd :summary nil nil))))))
    (is-true (search "data-seed-branch=\"chart\"" panes))
    (is-false (search "linkedBranchId" panes))
    (is-false (search "retraceX" panes))))
