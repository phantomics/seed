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

(defun client-field (name)
  "The field NAME, a keyword, as the client names it: aTime."
  (symbol-munger:lisp->camel-case name))

(defun client-figure (figure &optional (presented #'identity))
  "FIGURE as the chart takes it: its identifier, the name of its template,
   its points, each a plist of a :timestamp, its time as PRESENTED gives it,
   and a :value as a decimal, its parameters, an object keyed as its
   template's defaults are, and the fields of its form for each point, the
   names of its time's and its value's, which a drag drafts (SEED-D136)."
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
          :parameters parameters
          :fields (loop :for anchor :in (definition-anchors definition)
                        :collect (list (client-field (anchor-field anchor :time))
                                       (client-field (anchor-field anchor :value)))))))

(defun chart-data (&key (name "") precision (bars (vector)) figures blind editing)
  "What a branch answers its chart with: the NAME of what it shows, the
   PRECISION of its prices, the period of its BARS, its bars, and its
   FIGURES, as JSON-CONVERT-TO writes a plist.  If BLIND, the chart is
   presented counts of bars, back from the last (SEED-D140): it is sent no
   name, every time as the synthetic timestamp of its count, a period of a
   day, and, under :blind, the origin and unit of the synthetic timestamps,
   for it to write counts in place of dates.  EDITING, if given, makes the
   figures editable on the chart: a plist naming the :system and :branch of
   the view whose form declares their fields, to which the chart reports
   its selections, drafts and figures drawn, and the figure it has
   :selected, if any (SEED-D136, SEED-D142); the presets it may draw are
   then sent too, under :presets, each its template's name and its label,
   for the chart's mode to choose among (SEED-D143)."
  (let ((presented (if blind
                       (lambda (time) (count-timestamp (time-count bars time)))
                       #'identity)))
    (append (list :name (if blind "" name)
                  :precision (or precision 0)
                  :period (if blind (list :type "day" :span 1) (series-period bars))
                  :bars (client-bars bars (or precision 0) presented)
                  :figures (mapcar (lambda (figure) (client-figure figure presented)) figures))
            (and blind (list :blind (list :origin +blind-origin+ :unit +blind-unit+)))
            (and editing (list :editing editing :presets (chart-presets))))))

;;; The chart's renderer, registered with modulate2's table (SEED-0028,
;;; step B4), which knows nothing of the component it names.

(seed.modulate2:define-renderer :provision-chart ((medium seed.modulate::uim-web) m)
  "The chart, the registered component seedChart (SEED-D138): its value is
   (system branch), the branch it loads its bars and figures from."
  :rank 20
  :test (eq :provision-chart (seed.modulate2:provisioning-modality (seed.modulate2:mfn-by m)))
  (let* ((value (seed.modulate2:mfn-value m))
         (name (seed.modulate2:mfn-name m))
         (sys-branch (and (listp value) (= 2 (length value)) value)))
    `(:div :class "mfn-provision provision-chart"
           :x-data "seedChart"
           :style "height: 32rem"
           ,@(when name (list :id (string-downcase (string name))))
           ,@(and sys-branch
                  (list :data-seed-params
                        (seed.generate::json-convert-to
                         (list :system (string-downcase (string (first sys-branch)))
                               :branch (string-downcase (string (second sys-branch)))))))
           ,@(and (seed.modulate2:mfn-label m) (list :aria-label (seed.modulate2:mfn-label m))))))

(defun chart-presets ()
  "The presets a chart may draw, each a plist of its :template's name and
   its :label, in the order of the chart's control bank."
  (loop :for definition :in (chart-figures)
        :collect (list :template (template-name definition) :label (preset-label definition))))

(defun chart-preset-controls ()
  "A control for each figure definition, which runs the chart's operation
   drawing a figure of it, in the client, rather than posting an action:
   for a chart's control bank, reached as any control is (SEED-D69)."
  (loop :for definition :in (chart-figures)
        :collect (make-control :draw (preset-label definition)
                               :operation (list :chart :draw (template-name definition)))))

;;; -----------------------------------------------------------------------
;;; The component
;;; -----------------------------------------------------------------------

;;; A chart whose reply names the view editing its figures (SEED-D136) is
;;; editable: a figure pressed is selected there, before anything else is
;;; sent of it (SEED-D142); a drag's end sends drafts of the anchors it
;;; moved, as the form presents them (SEED-D154); a
;;; figure drawn from a preset is sent to be created, at once; and each
;;; reloads the editing view alone, so that the chart keeps its scroll and
;;; zoom.  KLineChart's hotkeys are disabled (SEED-D143), and its removal of
;;; a figure on a right-click prevented, since the file would keep it.
;;; Engaged from the keyboard, the chart enters its mode (keys.lisp), whose
;;; operations pan, zoom, choose a preset, draw, and remove the selected
;;; figure.

(defparameter +chart-component+
  '((defvar seed-chart-overlays-registered false)

    ;; Register the compiled templates with KLineChart, once.
    (defun seed-chart-register-overlays ()
      (unless seed-chart-overlays-registered
        (for-in (name seed-fin-chart-templates)
          (chain klinecharts (register-overlay (getprop seed-fin-chart-templates name))))
        (setf seed-chart-overlays-registered t)))

    ;; The chart a press or a control acts on: the one at the point, or the
    ;; one in the pane of the control that runs the operation; its
    ;; component's data, or null.
    (defun seed-chart-at (context)
      (let* ((point (@ context point))
             (element (if (and point (@ point matches) (chain point (matches "[x-data=\"seedChart\"]")))
                          point
                          (and (@ context pane)
                               (chain (@ context pane) (query-selector "[x-data=\"seedChart\"]"))))))
        (and element (chain -alpine ($data element)))))

    ;; Register the chart's operations in the client's library of handlers
    ;; (SEED-D69), as its mode names them, once, when the first chart
    ;; starts, after the client has loaded: each acts on the chart at the
    ;; point, or in the pane of the control that runs it (SEED-D143).
    (defvar seed-chart-operations-registered false)

    (defun seed-chart-register-operations ()
      (unless seed-chart-operations-registered
        (flet ((operation (name act)
                 (setf (getprop seed-nav-operations (+ "chart:" name))
                       (lambda (context args)
                         (let ((chart (seed-chart-at context)))
                           (if chart (funcall act chart args context) false))))))
          (operation "draw" (lambda (chart args) (chain chart (draw (aref args 0)))))
          (operation "pan" (lambda (chart args) (chain chart (pan (aref args 0)))))
          (operation "zoom" (lambda (chart args) (chain chart (zoom (aref args 0)))))
          (operation "preset" (lambda (chart args) (chain chart (preset (aref args 0)))))
          (operation "remove" (lambda (chart) (chain chart (remove))))
          (operation "cancel" (lambda (chart args context)
                                (chain chart (cancel (seed-pane-path (@ context pane)))))))
        (setf seed-chart-operations-registered t)))

    ;; A time the chart reports, as the form presents it: in a blind view,
    ;; the count of its synthetic TIMESTAMP, to two places; else ISO 8601, a
    ;; date at midnight, and a date and time otherwise.
    (defun seed-chart-time-text (timestamp blind)
      (if blind
          (+ "" (/ (chain -math (round (/ (* (- timestamp (@ blind origin)) 100) (@ blind unit))))
                   100))
          (let ((text (chain (new (-date (chain -math (round timestamp)))) (to-i-s-o-string))))
            (cond ((chain text (ends-with "T00:00:00.000Z")) (chain text (slice 0 10)))
                  ((chain text (ends-with ".000Z")) (+ (chain text (slice 0 19)) "Z"))
                  (t text)))))

    ;; A value the chart reports, as the form presents it: rounded to the
    ;; series' PRECISION, with all its places.
    (defun seed-chart-value-text (value precision)
      (chain value (to-fixed precision)))

    ;; The times and values of OVERLAY's points.
    (defun seed-chart-points (overlay)
      (chain (@ overlay points)
             (map (lambda (point) (create timestamp (@ point timestamp) value (@ point value))))))

    ;; The drafts of FIGURE's fields its POINTS give after a drag: the time
    ;; and value of each anchor the drag moved from where it was BEFORE.
    (defun seed-chart-drafts (view figure before points)
      (let ((drafts (create)))
        (dotimes (index (length points))
          (let ((point (aref points index))
                (was (and before (aref before index)))
                (names (aref (@ figure fields) index)))
            (when (and names
                       (or (not was)
                           (not (= (@ point timestamp) (@ was timestamp)))
                           (not (= (@ point value) (@ was value)))))
              (setf (getprop drafts (aref names 0))
                    (seed-chart-time-text (@ point timestamp) (@ view data blind))
                    (getprop drafts (aref names 1))
                    (seed-chart-value-text (@ point value) (@ view data precision))))))
        drafts))

    ;; Send ENVELOPE to the view editing VIEW's figures, through the client's
    ;; queue, then reload that view alone; and give AFTER the reply, if given.
    (defun seed-chart-send (view envelope after)
      (let ((editing (@ view data editing)))
        (seed-post (@ view element) editing envelope
                   (lambda (data)
                     (if (and data (@ data error))
                         (chain console (error "Seed:" (@ data error)))
                         (seed-reload-view (@ editing system) (@ editing branch)))
                     (when after (funcall after data))))))

    ;; Select the figure ID for its form, unless it is selected already.
    (defun seed-chart-select (view id)
      (let ((editing (@ view data editing)))
        (unless (= id (@ editing selected))
          (setf (@ editing selected) id)
          (seed-chart-send view (seed-make-envelope editing "select" (create id id) nil nil nil nil)
                           nil))))

    ;; Send the drafts of the anchors a drag of FIGURE's OVERLAY moved, the
    ;; figure selected first, naming the figure as their record.
    (defun seed-chart-moved (view figure overlay)
      (seed-chart-select view (@ figure id))
      (let ((drafts (seed-chart-drafts view figure (@ view pressed) (seed-chart-points overlay)))
            (envelope (seed-make-envelope (@ view data editing) nil nil nil nil nil (@ figure id))))
        (setf (@ view pressed) nil)
        (when (> (@ (chain -object (keys drafts)) length) 0)
          (chain -object (assign (@ envelope drafts) drafts))
          (seed-chart-send view envelope nil))))

    ;; Send the figure drawn as OVERLAY to be created, its anchors as the
    ;; form presents them; then show the chart's figures again, the new one
    ;; with the identifier it was given, or, if it was refused, without it.
    (defun seed-chart-create (view overlay)
      (let ((envelope (seed-make-envelope
                       (@ view data editing) "create"
                       (create template (@ overlay name)
                               anchors (chain (seed-chart-points overlay)
                                              (map (lambda (point)
                                                     (list (seed-chart-time-text (@ point timestamp)
                                                                                 (@ view data blind))
                                                           (seed-chart-value-text (@ point value)
                                                                                  (@ view data precision)))))))
                       nil nil nil nil)))
        (seed-chart-send view envelope (lambda () (seed-chart-reload view)))))

    ;; A right-click on a figure removes it from the chart alone, which the
    ;; file would keep: prevented.
    (defun seed-chart-keep (event)
      (when (@ event prevent-default)
        (chain event (prevent-default))))

    ;; The overlay of FIGURE: locked, unless VIEW's figures are editable.
    (defun seed-chart-overlay (view figure)
      (let ((overlay (create name (@ figure template)
                             id (@ figure id)
                             points (@ figure points)
                             extend-data (@ figure parameters)
                             lock (not (@ view data editing)))))
        (when (@ view data editing)
          (setf (@ overlay on-selected) (lambda () (seed-chart-select view (@ figure id)))
                (@ overlay on-pressed-move-start)
                (lambda (event) (setf (@ view pressed) (seed-chart-points (@ event overlay))))
                (@ overlay on-pressed-move-end) (lambda (event) (seed-chart-moved view figure (@ event overlay)))
                (@ overlay on-right-click) seed-chart-keep))
        overlay))

    ;; An overlay for each of VIEW's figures.
    (defun seed-chart-figures (view)
      (dolist (figure (@ view data figures))
        (chain (@ view chart) (create-overlay (seed-chart-overlay view figure)))))

    ;; The preset of VIEW whose template is TEMPLATE, chosen, or, without a
    ;; TEMPLATE, its chosen one.  A TEMPLATE not among its presets is drawn
    ;; as it is named.
    (defun seed-chart-preset (view template)
      (let* ((presets (or (@ view data presets) (list)))
             (index (chain presets (find-index (lambda (preset) (= (@ preset template) template))))))
        (cond ((>= index 0) (setf (@ view preset) index) (aref presets index))
              (template (create template template label template))
              (t (aref presets (@ view preset))))))

    ;; Put VIEW's chart into drawing a figure from the preset TEMPLATE, or
    ;; its chosen preset, if its figures are editable; when the drawing
    ;; ends, it is sent to be created.  True if it was.
    (defun seed-chart-draw (view template)
      (let ((preset (and view (@ view data) (@ view data editing) (seed-chart-preset view template))))
        (if preset
            (progn (setf (@ view drawing)
                         (chain (@ view chart)
                                (create-overlay (create name (@ preset template)
                                                        on-draw-end (lambda (event)
                                                                      (setf (@ view drawing) nil)
                                                                      (seed-chart-create view (@ event overlay)))))))
                   (seed-announce (+ "Drawing a " (chain (@ preset label) (to-lower-case))
                                     ": place its anchors on the chart."))
                   t)
            false)))

    ;; Pan VIEW's chart three bars to the left or the right, as KLineChart's
    ;; hotkeys did.
    (defun seed-chart-pan (view direction)
      (let ((chart (@ view chart)))
        (chain chart (scroll-by-distance (* (if (= direction "left") -3 3)
                                            (@ (chain chart (get-bar-space)) bar))))
        t))

    ;; Zoom VIEW's chart in or out, as KLineChart's hotkeys did.
    (defun seed-chart-zoom (view direction)
      (chain (@ view chart) (zoom-at-coordinate (if (= direction "in") 1.05 0.95)))
      t)

    ;; Choose VIEW's previous or next preset to draw, and announce it.
    (defun seed-chart-choose (view direction)
      (let* ((presets (or (and (@ view data) (@ view data presets)) (list)))
             (count (length presets)))
        (if (> count 0)
            (progn (setf (@ view preset) (mod (+ (@ view preset) (if (= direction "previous") -1 1) count)
                                              count))
                   (seed-announce (@ (aref presets (@ view preset)) label))
                   t)
            false)))

    ;; Remove VIEW's selected figure, at once, and show its figures afresh.
    (defun seed-chart-remove (view)
      (let* ((editing (and (@ view data) (@ view data editing)))
             (id (and editing (@ editing selected))))
        (cond ((not editing) false)
              ((not id) (seed-announce "No figure is selected.") t)
              (t (seed-chart-send view (seed-make-envelope editing "remove" (create id id) nil nil nil id)
                                  (lambda (data)
                                    (unless (and data (@ data error))
                                      (setf (@ editing selected) nil)
                                      (seed-announce (+ "Removed " id "."))
                                      (seed-chart-reload view))))
                 t))))

    ;; Cancel VIEW's drawing, if one is under way; else leave the chart's
    ;; mode, for the pane at PATH.
    (defun seed-chart-cancel (view path)
      (if (@ view drawing)
          (progn (chain (@ view chart) (remove-overlay (create id (@ view drawing))))
                 (setf (@ view drawing) nil)
                 (seed-announce "Drawing cancelled."))
          (progn (seed-nav-leave-widget-mode path)
                 (seed-announce "Left the chart.")))
      t)

    ;; Ask VIEW's branch for its data again, and show its figures afresh,
    ;; leaving its bars, scroll and zoom as they are.
    (defun seed-chart-reload (view)
      (fetch-contact (@ view element) (@ view params) (create chart (list 0))
                     (lambda (data)
                       (setf (@ view data) data)
                       (chain (@ view chart) (remove-overlay))
                       (seed-chart-figures view))))

    ;; The count a blind chart writes for a synthetic TIMESTAMP, whole, with a
    ;; true minus sign before a count back from the last bar (SEED-D140).
    (defun seed-chart-count-text (timestamp blind)
      (let ((count (chain -math (round (/ (- timestamp (@ blind origin)) (@ blind unit))))))
        (if (< count 0)
            (+ (chain -string (from-char-code 8722)) (- count))
            (+ "" count))))

    ;; Show on VIEW's chart the reply DATA of its branch: for a blind view,
    ;; counts in place of dates; its symbol and precision, its period, its
    ;; bars, loaded once, and its figures, once the bars are in.
    (defun seed-chart-show (view data)
      (let ((chart (@ view chart)))
        (setf (@ view data) data)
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
                                           (seed-chart-figures view))
                                    (chain request (callback (list) false)))))))))

    ;; The chart a :provision-chart node renders (SEED-D138): it loads its
    ;; bars and figures from the branch its parameters name, with the
    ;; request (:chart (0)), as the editor loads its text, draws a figure
    ;; from a preset when asked, and is disposed of when its element leaves
    ;; the page.  Its state is kept apart from Alpine's reactive data.
    (chain -alpine
           (data "seedChart"
                 (lambda ()
                   (let ((view nil))
                     (create
                      init (lambda ()
                             (let* ((element (@ this $el))
                                    (params (seed-params element)))
                               (seed-chart-register-overlays)
                               (seed-chart-register-operations)
                               (setf view (create element element
                                                  params params
                                                  data nil
                                                  pressed nil
                                                  preset 0
                                                  drawing nil
                                                  chart (chain klinecharts
                                                               (init element
                                                                     (create hotkey (create enabled false))))))
                               (when (@ params branch)
                                 (fetch-contact element params (create chart (list 0))
                                                (lambda (data) (seed-chart-show view data))))))
                      ;; The chart's mode, which engaging it enters (SEED-D143).
                      keymode "chart"
                      enter-mode (lambda ()
                                   (seed-announce "Chart: the arrows pan and zoom; Escape leaves."))
                      draw (lambda (template) (seed-chart-draw view template))
                      pan (lambda (direction) (and view (seed-chart-pan view direction)))
                      zoom (lambda (direction) (and view (seed-chart-zoom view direction)))
                      preset (lambda (direction) (and view (seed-chart-choose view direction)))
                      remove (lambda () (and view (seed-chart-remove view)))
                      cancel (lambda (path) (and view (seed-chart-cancel view path)))
                      destroy (lambda ()
                                (when view
                                  (chain klinecharts (dispose (@ view chart)))
                                  (setf view nil)))))))))
  "The chart component, in Parenscript, and the functions it uses.")

(defun chart-component-script ()
  "The script, in JavaScript, of the chart component, the same in any image."
  (let ((ps:*ps-gensym-counter* 0))
    (ps:ps* `(progn ,@+chart-component+))))

(pla.browser.common:declare-client-assets
 :seed.mod.fin-chart
 :flat-sources (list +klinecharts-source+)
 :scripts (list (lambda () (figure-templates-script :klinechart))
                #'chart-component-script)
 :keymodes '(chart))
