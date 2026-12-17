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

(defun make-session ()
  "A stand-in for a session's state function, of (system key &rest value),
   holding a web medium as the portal's session does."
  (let ((store (make-hash-table :test #'equal)))
    (setf (gethash (list nil :medium) store)
          (make-instance 'seed.modulate::uim-web :portal :portal.demo1))
    (lambda (system key &rest value)
      (if value
          (setf (gethash (list system key) store) (first value))
          (gethash (list system key) store)))))

(defun call-chart (session input)
  "Call abcd's chart branch, as the portal does, with SESSION and INPUT."
  (seed.branch.abcd::grow :abcd :chart session input))

(defun choose-analysis (session name)
  "Choose the analysis in the directory NAME, as the list of analyses does."
  (funcall session :abcd :chart-point
           (position name (uiop:subdirectories *analyses-directory*)
                     :key (lambda (directory) (first (last (pathname-directory directory))))
                     :test #'string=)))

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
   the second prototype, with its bars and no figures."
  (let ((session (make-session)))
    (choose-analysis session "usdjpy-proto")
    (let ((reply (call-chart session "{\"chart\":[0]}")))
      (assert-that reply (has-plist-entries :name "USDJPY Proto" :figures nil))
      (is (= 48 (length (getf reply :bars)))))))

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
