;;;; test/test-client.lisp
;;;;
;;;; Tests of the chart in the browser's client (SEED-D138): KLineChart
;;;; pinned, the add-on's client assets declared for portals to gather
;;;; (SEED-O127), the period of a series, and the data a branch answers its
;;;; chart with.  The component itself is tested in Node, in the slow suite.
;;;;
;;;; Pure: the tests read the add-on's declarations and build data from
;;;; figures and bars made for them.

(in-package #:seed.mod.fin-chart.test)

(in-suite fc-client)

(defun day (n)
  "The time N days after 2011-12-05, in milliseconds."
  (+ (seed.app.fin-chart:parse-time "2011-12-05") (* n 86400000)))

(defun bars-at (&rest times)
  "A vector of bars at TIMES, each priced at its place, in units."
  (coerce (loop :for time :in times :for price :from 100
                :collect (seed.app.fin-chart::make-bar time price (+ price 5) (- price 5) (1+ price)))
          'vector))

(def-test klinecharts-is-pinned ()
  "The add-on's KLineChart is pinned: its address names version 10.1.1, and
   its entry gives the SHA-256 digest of the file there."
  (destructuring-bind (key address &key sha256 &allow-other-keys) seed.mod.fin-chart::+klinecharts-source+
    (is (eq :klinecharts key))
    (is-true (search "klinecharts@10.1.1/dist/umd/klinecharts.min.js" address))
    (is (= 64 (length sha256)))
    (is (every (lambda (char) (digit-char-p char 16)) sha256))))

(def-test the-chart-declares-its-client-assets ()
  "The add-on declares its client assets for portals to gather: KLineChart,
   the scripts of its templates and of its component, and the chart's mode,
   for the page's manifest of modes (SEED-D143)."
  (destructuring-bind (name flat-sources scripts keymodes)
      (assoc :seed.mod.fin-chart pla.browser.common:*client-assets*)
    (declare (ignore name))
    (assert-that (mapcar #'first flat-sources) (contains :klinecharts))
    (let ((texts (mapcar #'funcall scripts)))
      (is-true (search "seedFinChartTemplates" (first texts)))
      (is-true (search "Alpine.data('seedChart'" (second texts))))
    (assert-that keymodes (contains 'seed.mod.fin-chart::chart)))
  (assert-that (mapcar #'first (pla.browser.common:client-asset-sources)) (has-items :klinecharts))
  (is-true (search "seedChartShow" (pla.browser.common:client-asset-scripts)))
  (assert-that (pla.browser.common:client-asset-keymodes) (has-items 'seed.mod.fin-chart::chart)))

(def-test the-component-script-is-the-same-in-any-image ()
  "The script of the component is the same each time it is made, so that a
   built client does not change for no reason."
  (is (string= (chart-component-script) (chart-component-script))))

(def-test a-series-period-is-its-shortest-interval ()
  "A series' period is its shortest interval between bars, in the largest
   unit that measures it — so daily bars with weekends between them are
   daily — and a day for a series of fewer than two bars."
  (assert-that (series-period (bars-at (day 0) (day 1) (day 4) (day 5)))
               (contains :type "day" :span 1))
  (assert-that (series-period (bars-at 0 (* 4 3600000) (* 8 3600000)))
               (contains :type "hour" :span 4))
  (assert-that (series-period (bars-at 0 (* 15 60000) (* 45 60000)))
               (contains :type "minute" :span 15))
  (assert-that (series-period (bars-at 0 30000)) (contains :type "second" :span 30))
  (assert-that (series-period (bars-at 0)) (contains :type "day" :span 1)))

(def-test a-chart-is-sent-decimals-and-its-figures ()
  "A chart is sent the name and precision of its series, its period, its
   bars with their prices as decimals, and each figure's identifier,
   template, points as decimals, and parameters, keyed as its template's
   defaults are."
  (let* ((bars (vector (seed.app.fin-chart::make-bar (day 1) 39254 39463 38938 39095 1200)))
         (figure (seed.app.fin-chart:read-figure
                  '(:channel :id "c1" :anchors (("2011-12-06" 392.54) ("2011-12-08" 395.5)
                                                ("2011-12-07" 390))
                    :lines (0 61.8 100))
                  :precision 2))
         (data (chart-data :name "Test" :precision 2 :bars bars :figures (list figure))))
    (assert-that data (has-plist-entries :name "Test" :precision 2))
    (assert-that (getf data :period) (contains :type "day" :span 1))
    (assert-that (first (getf data :bars))
                 (has-plist-entries :timestamp (day 1) :open 392.54d0 :high 394.63d0
                                    :low 389.38d0 :close 390.95d0 :volume 1200))
    (let ((sent (first (getf data :figures))))
      (assert-that sent (has-plist-entries :id "c1" :template "seed-channel"))
      (assert-that (first (getf sent :points))
                   (has-plist-entries :timestamp (seed.app.fin-chart:parse-time "2011-12-06")
                                      :value 392.54d0))
      (assert-that (getf sent :parameters) (has-hash-entries "extend" "none"))
      (assert-that (gethash "lines" (getf sent :parameters)) (contains 0 61.8d0 100)))))

(def-test a-charts-data-is-written-as-the-client-reads-it ()
  "The data of a chart, written as JSON by the branch's reply, reads back as
   objects and arrays with the keys the component reads."
  (let* ((figure (seed.app.fin-chart:read-figure
                  '(:trend-line :id "t1" :anchors (("2011-12-06" 1.5) ("2011-12-08" 2)) :extend :right)
                  :precision 1))
         (json (com.inuoe.jzon:parse
                (seed.generate::json-convert-to
                 (chart-data :name "Test" :precision 1 :bars (bars-at (day 1) (day 2))
                             :figures (list figure))))))
    (assert-that json (has-hash-entries "name" "Test" "precision" 1))
    (assert-that (gethash "period" json) (has-hash-entries "type" "day" "span" 1))
    (is (= 2 (length (gethash "bars" json))))
    (assert-that (aref (gethash "bars" json) 0) (has-hash-entries "timestamp" (day 1) "open" 10))
    (let ((sent (aref (gethash "figures" json) 0)))
      (assert-that sent (has-hash-entries "id" "t1" "template" "seed-trend-line"))
      (assert-that (aref (gethash "points" sent) 0) (has-hash-entries "value" 1.5d0))
      (assert-that (gethash "parameters" sent) (has-hash-entries "extend" "right"))))
  (assert-that (com.inuoe.jzon:parse (seed.generate::json-convert-to (chart-data)))
               (has-hash-entries "precision" 0)))

(def-test a-blind-chart-is-sent-counts-and-no-name ()
  "A blind chart is sent no name, its bars a day apart as the synthetic
   timestamps of their counts, ending at the origin, a daily period, its
   figures' points at the synthetic timestamps of their counts, and the
   origin and unit to write counts by (SEED-D140); prices as they are."
  (let* ((bars (vector (seed.app.fin-chart::make-bar (day 1) 100 100 100 100)
                       (seed.app.fin-chart::make-bar (day 2) 110 110 110 110)
                       (seed.app.fin-chart::make-bar (day 5) 120 120 120 120)))
         (figure (seed.app.fin-chart:read-figure
                  '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-08" 1.2)))
                  :precision 1))
         (data (chart-data :name "Secret" :precision 1 :bars bars :figures (list figure) :blind t))
         (origin seed.app.fin-chart:+blind-origin+)
         (unit 86400000))
    (assert-that data (has-plist-entries :name ""))
    (assert-that (getf data :period) (contains :type "day" :span 1))
    (assert-that (mapcar (lambda (bar) (getf bar :timestamp)) (getf data :bars))
                 (contains (- origin (* 2 unit)) (- origin unit) origin))
    (assert-that (mapcar (lambda (bar) (getf bar :open)) (getf data :bars)) (contains 10 11 12))
    (assert-that (mapcar (lambda (point) (getf point :timestamp))
                         (getf (first (getf data :figures)) :points))
                 ;; 2011-12-06 is the first bar, two back; 2011-12-08 a third of
                 ;; the way from the second bar to the third, one day of three.
                 (contains (- origin (* 2 unit)) (+ (- origin unit) (* 1/3 unit))))
    (assert-that (getf data :blind)
                 (contains :origin origin :unit seed.app.fin-chart:+blind-unit+))))

(def-test a-sighted-chart-is-sent-no-blind ()
  "A chart not viewed blind is sent its name and real times, and nothing
   under :blind, so that the component writes dates."
  (let ((data (chart-data :name "Open" :precision 0 :bars (bars-at (day 1) (day 2)))))
    (assert-that data (has-plist-entries :name "Open"))
    (is (null (member :blind data)))
    (is (= (day 1) (getf (first (getf data :bars)) :timestamp)))))

(def-test a-figure-is-sent-with-its-fields ()
  "A figure is sent with the fields of its form for each point, the names
   of its time's and its value's, which a drag on the chart drafts
   (SEED-D136)."
  (let ((figure (seed.app.fin-chart:read-figure
                 '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-08" 2))) :precision 0)))
    (assert-that (getf (client-figure figure) :fields)
                 (contains '("aTime" "aValue") '("bTime" "bValue")))))

(def-test a-chart-is-editable-only-if-its-reply-names-an-editing-view ()
  "A chart's data names the view editing its figures, and the figure it
   has selected, when the branch gives them, and nothing else does."
  (let ((editing (list :system "abcd" :branch "chentity" :selected "f1")))
    (assert-that (getf (chart-data :editing editing) :editing)
                 (has-plist-entries :system "abcd" :branch "chentity" :selected "f1"))
    (is (null (member :editing (chart-data))))))

(def-test a-control-runs-the-charts-drawing-of-each-preset ()
  "A chart's control bank has a control for each figure definition,
   labelled in words, which runs the chart's operation drawing it in the
   client rather than posting an action."
  (let ((controls (chart-preset-controls)))
    (assert-that (mapcar (lambda (control) (getf (seed.modulate2:mfn-value control) :label)) controls)
                 (contains "Channel" "Note" "Price retracement" "Time retracement" "Trend line"))
    (assert-that (seed.modulate2:axis-entry (seed.modulate2:mfn-by-axis (first (last controls))) :operation)
                 (contains :chart :draw "seed-trend-line"))))

(def-test the-charts-mode-binds-its-operations ()
  "The chart's mode is opaque, local and not reported, as carrying an item
   is: Left and Right pan, Up and Down zoom in and out; :alpha with Left or
   Right chooses the previous or next preset, Enter draws it, :alpha with
   Space removes the selected figure, and Escape cancels or leaves; on the
   keyboard, :alpha is Shift (SEED-D143)."
  (let ((mode (seed.keys:find-keymode 'seed.mod.fin-chart::chart)))
    (assert-that (mapcar (lambda (form) (seed.keys:mode-operation mode form))
                         '(:left :right :up :down (:alpha :left) (:alpha :right)
                           :primary (:alpha :secondary) :anti))
                 (contains '(:pan :left) '(:pan :right) '(:zoom :in) '(:zoom :out)
                           '(:preset :previous) '(:preset :next)
                           '(:draw) '(:remove) '(:cancel)))
    (is (null (seed.keys:mode-operation mode :secondary)))
    (is (null (seed.keys:mode-operation mode :cross)))
    (is-true (seed.keys:keymode-opaque-p mode))
    (is-true (seed.keys:keymode-local-p mode))
    (is-false (seed.keys:keymode-reported-p mode))
    (assert-that (seed.keys:operation-presses mode '(:remove) (seed.keys:find-vocabulary 'seed.keys:keyboard))
                 (contains '(:shift :space)))))

(def-test an-editable-chart-is-sent-the-presets-it-may-draw ()
  "An editable chart is sent the presets it may draw, each its template's
   name and its label, in the order of its control bank, for its mode to
   choose among; a chart not editable is sent none."
  (assert-that (getf (chart-data :editing (list :system "abcd" :branch "chentity")) :presets)
               (contains (has-plist-entries :template "seed-channel" :label "Channel")
                         (has-plist-entries :template "seed-note")
                         (has-plist-entries :template "seed-price-retracement")
                         (has-plist-entries :template "seed-time-retracement")
                         (has-plist-entries :template "seed-trend-line" :label "Trend line")))
  (is (null (member :presets (chart-data)))))

(def-test the-add-on-renders-the-charts-node ()
  "The add-on registers the chart's renderer with modulate2's table: a
   :provision-chart node with a (system branch) value renders the
   registered seedChart component, which loads its bars and figures from
   that branch, with a height to draw in and its label as its name; its
   markup carries no script (SEED-D138)."
  (let* ((node (make-instance 'seed.modulate2:mfn-atom :value '(:abcd :chart)
                                                      :by '(:provision-chart) :label "Chart"))
         (tree (seed.modulate2:generate (make-instance 'seed.modulate::uim-web) node))
         (attributes (loop :for (key value) :on (rest tree) :by #'cddr
                           :while (keywordp key) :append (list key value))))
    (is (eq :provision-chart (seed.modulate2:renderer-name
                              (seed.modulate2:select-renderer (make-instance 'seed.modulate::uim-web) node))))
    (is (eq :div (first tree)))
    (assert-that attributes (has-plist-entries :class "mfn-provision provision-chart"
                                               :x-data "seedChart" :aria-label "Chart"
                                               :style "height: 32rem"))
    (assert-that (com.inuoe.jzon:parse (getf attributes :data-seed-params))
                 (has-hash-entries "system" "abcd" "branch" "chart"))
    (is (= (length (rest tree)) (length attributes)) "no children")))
