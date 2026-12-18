;;;; client.lisp
;;;;
;;;; The chart in the browser's client (SEED-D138): KLineChart, pinned; the
;;;; component seedChart, which a :provision-chart node renders, loading its
;;;; bars and figures from the branch its parameters name, as the editor
;;;; loads its text; and the data a branch answers it with.  The add-on
;;;; declares these as its client assets, which a portal gathers when it
;;;; builds its client (SEED-O127).

(in-package #:seed.mod.fin-chart)

(defparameter +klinecharts-source+
  '(:klinecharts "https://unpkg.com/klinecharts@10.1.1/dist/umd/klinecharts.min.js"
    :sha256 "18fc369aa3ba17a9e190559e12c2c8b60270087817d3b06df78fd7dc77977ad3")
  "KLineChart's UMD build, pinned: the file at this address is the one in the
   npm package klinecharts 10.1.1, whose tarball matches the registry's
   sha512 integrity.  Apache-2.0.")

;;; -----------------------------------------------------------------------
;;; The data of a chart
;;; -----------------------------------------------------------------------

(defun series-period (bars)
  "The period of BARS, as KLineChart takes one, a plist of its :type and
   :span: the shortest interval between bars, in the largest unit — days,
   hours, minutes or seconds — that measures it; a day for fewer than two
   bars."
  (let ((interval (loop :for i :from 1 :below (length bars)
                        :for step := (- (bar-time (aref bars i)) (bar-time (aref bars (1- i))))
                        :when (plusp step) :minimize step)))
    (if (or (null interval) (zerop interval))
        (list :type "day" :span 1)
        (loop :for (unit milliseconds) :in '(("day" 86400000) ("hour" 3600000)
                                              ("minute" 60000) ("second" 1000))
              :when (and (>= interval milliseconds) (zerop (mod interval milliseconds)))
                :return (list :type unit :span (/ interval milliseconds))
              :finally (return (list :type "second" :span (max 1 (round interval 1000))))))))

(defun client-timestamp (time)
  "TIME, exact, as the chart takes a timestamp: an integer, or a decimal
   between whole milliseconds."
  (seed.app.fin-chart::decimal-number time))

(defun client-bars (bars precision &optional (presented #'identity))
  "BARS, at PRECISION, as KLineChart takes them: each a plist of its
   :timestamp, its time as PRESENTED gives it, and its prices as decimals,
   and its :volume if it has one."
  (flet ((price (units) (seed.app.fin-chart::from-units units precision)))
    (map 'list (lambda (bar)
                 (list* :timestamp (client-timestamp (funcall presented (bar-time bar)))
                        :open (price (bar-open bar)) :high (price (bar-high bar))
                        :low (price (bar-low bar)) :close (price (bar-close bar))
                        (and (bar-volume bar)
                             (list :volume (seed.app.fin-chart::decimal-number (bar-volume bar))))))
         bars)))

(defun client-figure (figure &optional (presented #'identity))
  "FIGURE as the chart takes it: its identifier, the name of its template,
   its points, each a plist of a :timestamp, its time as PRESENTED gives it,
   and a :value as a decimal, and its parameters, an object keyed as its
   template's defaults are."
  (let ((definition (figure-definition figure))
        (parameters (make-hash-table :test #'equal)))
    (dolist (parameter (definition-parameters definition))
      (setf (gethash (client-key (parameter-key parameter)) parameters)
            (client-parameter-value parameter (figure-parameter figure (parameter-key parameter)))))
    (list :id (figure-id figure)
          :template (template-name definition)
          :points (loop :for (time value) :in (figure-anchors figure)
                        :collect (list :timestamp (client-timestamp (funcall presented time))
                                       :value (seed.app.fin-chart::from-units
                                               value (figure-precision figure))))
          :parameters parameters)))

(defun chart-data (&key (name "") precision (bars (vector)) figures blind)
  "What a branch answers its chart with: the NAME of what it shows, the
   PRECISION of its prices, the period of its BARS, its bars, and its
   FIGURES, as JSON-CONVERT-TO writes a plist.  If BLIND, the chart is
   presented counts of bars, back from the last (SEED-D140): it is sent no
   name, every time as the synthetic timestamp of its count, a period of a
   day, and, under :blind, the origin and unit of the synthetic timestamps,
   for it to write counts in place of dates."
  (let ((presented (if blind
                       (lambda (time) (count-timestamp (time-count bars time)))
                       #'identity)))
    (append (list :name (if blind "" name)
                  :precision (or precision 0)
                  :period (if blind (list :type "day" :span 1) (series-period bars))
                  :bars (client-bars bars (or precision 0) presented)
                  :figures (mapcar (lambda (figure) (client-figure figure presented)) figures))
            (and blind (list :blind (list :origin +blind-origin+ :unit +blind-unit+))))))

;;; -----------------------------------------------------------------------
;;; The component
;;; -----------------------------------------------------------------------

(defparameter +chart-component+
  '((defvar seed-chart-overlays-registered false)

    ;; Register the compiled templates with KLineChart, once.
    (defun seed-chart-register-overlays ()
      (unless seed-chart-overlays-registered
        (for-in (name seed-fin-chart-templates)
          (chain klinecharts (register-overlay (getprop seed-fin-chart-templates name))))
        (setf seed-chart-overlays-registered t)))

    ;; An overlay for each of a chart's figures, locked until figures are
    ;; edited on the chart (SEED-0029, step 5).
    (defun seed-chart-figures (chart figures)
      (dolist (figure figures)
        (chain chart (create-overlay (create name (@ figure template)
                                             id (@ figure id)
                                             points (@ figure points)
                                             extend-data (@ figure parameters)
                                             lock t)))))

    ;; The count a blind chart writes for a synthetic TIMESTAMP, whole, with a
    ;; true minus sign before a count back from the last bar (SEED-D140).
    (defun seed-chart-count-text (timestamp blind)
      (let ((count (chain -math (round (/ (- timestamp (@ blind origin)) (@ blind unit))))))
        (if (< count 0)
            (+ (chain -string (from-char-code 8722)) (- count))
            (+ "" count))))

    ;; Show on CHART the reply of its branch: for a blind view, counts in
    ;; place of dates; its symbol and precision, its period, its bars,
    ;; loaded once, and its figures, once the bars are in.
    (defun seed-chart-show (chart data)
      (when (@ data blind)
        (let ((blind (@ data blind)))
          (chain chart (set-formatter
                        (create format-date (lambda (params)
                                              (seed-chart-count-text (@ params timestamp) blind)))))))
      (chain chart (set-symbol (create ticker (or (@ data name) "")
                                       price-precision (@ data precision)
                                       volume-precision 0)))
      (chain chart (set-period (@ data period)))
      (chain chart (set-data-loader
                    (create get-bars
                            (lambda (request)
                              (if (= (@ request type) "init")
                                  (progn (chain request (callback (@ data bars) false))
                                         (seed-chart-figures chart (@ data figures)))
                                  (chain request (callback (list) false))))))))

    ;; The chart a :provision-chart node renders (SEED-D138): it loads its
    ;; bars and figures from the branch its parameters name, with the
    ;; request (:chart (0)), as the editor loads its text, and is disposed of
    ;; when its element leaves the page.
    (chain -alpine
           (data "seedChart"
                 (lambda ()
                   (let ((chart nil))
                     (create
                      init (lambda ()
                             (let* ((element (@ this $el))
                                    (params (seed-params element)))
                               (seed-chart-register-overlays)
                               (setf chart (chain klinecharts (init element)))
                               (when (@ params branch)
                                 (fetch-contact element params (create chart (list 0))
                                                (lambda (data) (seed-chart-show chart data))))))
                      destroy (lambda ()
                                (when chart
                                  (chain klinecharts (dispose chart))
                                  (setf chart nil)))))))))
  "The chart component, in Parenscript, and the functions it uses.")

(defun chart-component-script ()
  "The script, in JavaScript, of the chart component, the same in any image."
  (let ((ps:*ps-gensym-counter* 0))
    (ps:ps* `(progn ,@+chart-component+))))

(pla.browser.common:declare-client-assets
 :seed.mod.fin-chart
 :flat-sources (list +klinecharts-source+)
 :scripts (list (lambda () (figure-templates-script :klinechart))
                #'chart-component-script))
