;;;; compile.lisp
;;;;
;;;; The compilers of figure definitions for chart libraries (SEED-D132): a
;;;; generic function dispatched on the provider, whose method for
;;;; KLineChart emits, with Parenscript, an overlay template for each
;;;; definition.  A template works in two stages:
;;;;
;;;;  1. its shapes function derives the figure's shapes in data space —
;;;;     times and values — from its anchors and parameters, each form of
;;;;     the definition compiled to a call of a helper that derives what the
;;;;     evaluator in Lisp derives for it, so that the two agree;
;;;;  2. its createPointFigures turns the shapes into KLineChart's figures in
;;;;     pixels, through the chart's axes: a time is placed at a fractional
;;;;     bar index, interpolated between the bars about it, since the chart's
;;;;     own conversion of a time snaps to a whole bar; an extension becomes
;;;;     a ray to the pane's edge.
;;;;
;;;; In the browser, a point is a list of a time, in milliseconds since the
;;;; Unix epoch, and a value as the decimal it is, a double float: computing
;;;; there only draws, and nothing it computes is stored
;;;; (SEED-DRAFT-fin-chart-log-D2).  Parameters are an object keyed by their
;;;; names: a choice as the lowercase name of its keyword, ratios as an
;;;; array of percentages, text as a string.

(in-package #:seed.mod.fin-chart)

(defparameter +klinechart-helpers+
  '(;; Data space: the shapes of the forms of the language.

    (defun seed-fc-lerp (from to ratio)
      (+ from (* ratio (- to from))))

    (defun seed-fc-label (shapes parts at percent value time)
      (when parts
        (let ((label (create kind "label" at at)))
          (when (>= (chain parts (index-of "ratio")) 0) (setf (getprop label "ratio") percent))
          (when (>= (chain parts (index-of "value")) 0) (setf (getprop label "value") value))
          (when (>= (chain parts (index-of "time")) 0) (setf (getprop label "time") time))
          (chain shapes (push label)))))

    (defun seed-fc-segment (shapes a b extend)
      (chain shapes (push (create kind "segment" from a to b extend extend))))

    (defun seed-fc-level-value (shapes a b ratio percent extend parts)
      (let* ((value (seed-fc-lerp (aref a 1) (aref b 1) ratio))
             (start (list (chain -math (min (aref a 0) (aref b 0))) value)))
        (seed-fc-segment shapes start (list (chain -math (max (aref a 0) (aref b 0))) value) extend)
        (seed-fc-label shapes parts start percent value (aref start 0))))

    (defun seed-fc-level-time (shapes a b ratio percent parts)
      (let* ((time (seed-fc-lerp (aref a 0) (aref b 0) ratio))
             (top (list time (chain -math (max (aref a 1) (aref b 1))))))
        (seed-fc-segment shapes (list time (chain -math (min (aref a 1) (aref b 1)))) top "both")
        (seed-fc-label shapes parts top percent (aref top 1) time)))

    (defun seed-fc-parallel (shapes a b c ratio extend)
      (if (= (aref a 0) (aref b 0))
          ;; A base upright in time moves along the time axis.
          (let ((shift (* ratio (- (aref c 0) (aref a 0)))))
            (seed-fc-segment shapes (list (+ (aref a 0) shift) (aref a 1))
                             (list (+ (aref b 0) shift) (aref b 1)) extend))
          (let ((shift (* ratio (- (aref c 1)
                                   (seed-fc-lerp (aref a 1) (aref b 1)
                                                 (/ (- (aref c 0) (aref a 0))
                                                    (- (aref b 0) (aref a 0))))))))
            (seed-fc-segment shapes (list (aref a 0) (+ (aref a 1) shift))
                             (list (aref b 0) (+ (aref b 1) shift)) extend))))

    (defun seed-fc-circle (shapes centre rim ratio)
      (chain shapes (push (create kind "circle" centre centre
                                  through (list (seed-fc-lerp (aref centre 0) (aref rim 0) ratio)
                                                (seed-fc-lerp (aref centre 1) (aref rim 1) ratio))))))

    (defun seed-fc-rectangle (shapes a b ratio)
      (chain shapes (push (create kind "rectangle" from a
                                  to (list (seed-fc-lerp (aref a 0) (aref b 0) ratio)
                                           (seed-fc-lerp (aref a 1) (aref b 1) ratio))))))

    (defun seed-fc-text (shapes at text)
      (chain shapes (push (create kind "text" at at text text))))

    ;; Pixels: placing shapes on the chart.

    (defun seed-fc-time-index (bars time)
      "The fractional index of TIME among BARS, interpolated between the bars
       about it, and extrapolated by the nearest interval beyond them."
      (let ((count (length bars)))
        (cond ((< count 2) 0)
              ((< time (@ (aref bars 0) timestamp))
               (let ((first (@ (aref bars 0) timestamp)))
                 (/ (- time first) (- (@ (aref bars 1) timestamp) first))))
              ((>= time (@ (aref bars (- count 1)) timestamp))
               (let ((last (@ (aref bars (- count 1)) timestamp)))
                 (+ (- count 1) (/ (- time last) (- last (@ (aref bars (- count 2)) timestamp))))))
              (t (let ((low 0) (high (- count 1)))
                   (loop while (> (- high low) 1)
                         do (let ((middle (chain -math (floor (/ (+ low high) 2)))))
                              (if (<= (@ (aref bars middle) timestamp) time)
                                  (setf low middle)
                                  (setf high middle))))
                   (let ((start (@ (aref bars low) timestamp)))
                     (+ low (/ (- time start) (- (@ (aref bars high) timestamp) start)))))))))

    (defun seed-fc-pixel (chart x-axis y-axis point)
      (create x (chain x-axis (convert-to-pixel (seed-fc-time-index (chain chart (get-data-list))
                                                                    (aref point 0))))
              y (chain y-axis (convert-to-pixel (aref point 1)))))

    (defun seed-fc-ray (from through bounding)
      "The point where the ray from FROM through THROUGH leaves the pane of
       BOUNDING, or THROUGH if it leaves no further."
      (let ((dx (- (@ through x) (@ from x)))
            (dy (- (@ through y) (@ from y)))
            (reach nil))
        (flet ((consider (delta start low high)
                 (unless (= delta 0)
                   (let ((distance (/ (- (if (> delta 0) high low) start) delta)))
                     (when (or (null reach) (< distance reach))
                       (setf reach distance))))))
          (consider dx (@ from x) 0 (@ bounding width))
          (consider dy (@ from y) 0 (@ bounding height)))
        (if (and (not (null reach)) (> reach 1))
            (create x (+ (@ from x) (* reach dx)) y (+ (@ from y) (* reach dy)))
            through)))

    (defun seed-fc-extend (p q extend bounding)
      "The ends of the segment from P to Q, in pixels, extended as EXTEND says:
       left past the end further left, right past the end further right, both,
       or neither; for a segment upright in time, left past P and right past Q."
      (let* ((swap (> (@ p x) (@ q x)))
             (left (if swap q p))
             (right (if swap p q)))
        (when (or (= extend "left") (= extend "both"))
          (setf left (seed-fc-ray right left bounding)))
        (when (or (= extend "right") (= extend "both"))
          (setf right (seed-fc-ray left right bounding)))
        (list left right)))

    (defun seed-fc-label-text (label precision)
      (let ((parts (list)))
        (when (not (undefined (getprop label "value")))
          (chain parts (push (chain (getprop label "value") (to-fixed precision)))))
        (when (not (undefined (getprop label "ratio")))
          (let ((ratio (+ (chain (getprop label "ratio") (to-fixed 1)) "%")))
            (chain parts (push (if (length parts) (+ "(" ratio ")") ratio)))))
        (when (not (undefined (getprop label "time")))
          (chain parts (push (chain (new (-date (getprop label "time"))) (to-i-s-o-string) (slice 0 10)))))
        (chain parts (join " "))))

    (defun seed-fc-figures (shapes chart x-axis y-axis bounding)
      "KLineChart's figures of SHAPES, in pixels."
      (let ((figures (list))
            (symbol (and (@ chart get-symbol) (chain chart (get-symbol))))
            (precision 2))
        (when (and symbol (not (undefined (@ symbol price-precision))))
          (setf precision (@ symbol price-precision)))
        (flet ((pixel (point) (seed-fc-pixel chart x-axis y-axis point)))
          (dolist (shape shapes)
            (let ((kind (@ shape kind)))
              (cond ((= kind "segment")
                     (chain figures (push (create type "line"
                                                  attrs (create coordinates
                                                                (seed-fc-extend (pixel (@ shape from))
                                                                                (pixel (@ shape to))
                                                                                (@ shape extend)
                                                                                bounding))))))
                    ((= kind "circle")
                     (let ((centre (pixel (@ shape centre)))
                           (through (pixel (@ shape through))))
                       (chain figures (push (create type "circle"
                                                    attrs (create x (@ centre x) y (@ centre y)
                                                                  r (chain -math (hypot (- (@ through x) (@ centre x))
                                                                                        (- (@ through y) (@ centre y))))))))))
                    ((= kind "rectangle")
                     (let ((from (pixel (@ shape from)))
                           (to (pixel (@ shape to))))
                       (chain figures (push (create type "rect"
                                                    attrs (create x (chain -math (min (@ from x) (@ to x)))
                                                                  y (chain -math (min (@ from y) (@ to y)))
                                                                  width (chain -math (abs (- (@ to x) (@ from x))))
                                                                  height (chain -math (abs (- (@ to y) (@ from y))))))))))
                    ((= kind "text")
                     (let ((at (pixel (@ shape at))))
                       (chain figures (push (create type "text"
                                                    attrs (create x (@ at x) y (@ at y) text (@ shape text)
                                                                  baseline "bottom"))))))
                    ((= kind "label")
                     (let ((at (pixel (@ shape at))))
                       (chain figures (push (create type "text" ignore-event t
                                                    attrs (create x (@ at x) y (@ at y)
                                                                  text (seed-fc-label-text shape precision)
                                                                  baseline "bottom"))))))))))
        figures))

    (defun seed-fc-parameters (defaults given)
      (let ((parameters (create)))
        (for-in (key defaults) (setf (getprop parameters key) (getprop defaults key)))
        (when given
          (for-in (key given) (setf (getprop parameters key) (getprop given key))))
        parameters))

    (defun seed-fc-point-figures (shapes anchors defaults args)
      "The figures of an overlay: its shapes, once it has all its anchors; a
       line through the points it has while it is drawn."
      (let* ((overlay (@ args overlay))
             (points (or (@ overlay points) (list)))
             (complete (and (>= (length points) anchors)
                            (chain points (slice 0 anchors)
                                   (every (lambda (point)
                                            (and point
                                                 (not (undefined (@ point timestamp)))
                                                 (not (undefined (@ point value))))))))))
        (if complete
            (seed-fc-figures (shapes (chain points (slice 0 anchors)
                                            (map (lambda (point) (list (@ point timestamp) (@ point value)))))
                                     (seed-fc-parameters defaults (@ overlay extend-data)))
                             (@ args chart) (@ args x-axis) (@ args y-axis) (@ args bounding))
            (if (>= (length (@ args coordinates)) 2)
                (list (create type "line" attrs (create coordinates (@ args coordinates))))
                (list)))))

    (defun seed-fc-template (name anchors magnet defaults shapes)
      (create name name
              total-step (+ anchors 1)
              need-default-point-figure t
              need-default-x-axis-figure t
              need-default-y-axis-figure t
              mode magnet
              seed-anchors anchors
              seed-defaults defaults
              seed-shapes shapes
              create-point-figures (lambda (args) (seed-fc-point-figures shapes anchors defaults args)))))
  "The helpers the compiled templates share, in Parenscript.")

(defgeneric compile-figure (provider definition)
  (:documentation "The template of DEFINITION, a chart figure, for the chart library
                   PROVIDER, as a form of Parenscript."))

(defun template-name (definition)
  "The name of DEFINITION's template in a chart library."
  (format nil "seed-~(~a~)" (definition-name definition)))

(defun client-key (key)
  "The name of the parameter KEY, a keyword, in a figure's parameters on the client."
  (string-downcase (symbol-name key)))

(defun client-parameter-value (parameter value)
  "VALUE, of PARAMETER, as the client takes it: a choice as the lowercase
   name of its keyword, ratios as decimals, text as it is."
  (ecase (parameter-type parameter)
    (:choice (string-downcase (symbol-name value)))
    (:ratios (mapcar (lambda (ratio) (seed.app.fin-chart::decimal-number ratio)) value))
    (:text value)))

(defun compile-form (form definition in-family)
  "The call of a helper deriving FORM's shapes, for DEFINITION, at the
   family's ratio if IN-FAMILY is true, else at 100%."
  (let ((ratio (if in-family 'ratio 1))
        (percent (if in-family 'percent 100)))
    (labels ((anchor (symbol)
               `(aref points ,(position symbol (definition-anchors definition))))
             (parameter (symbol)
               (let ((parameter (find symbol (definition-parameters definition) :key #'parameter-name)))
                 `(getprop params ,(client-key (parameter-key parameter)))))
             (extension (value default)
               (cond ((null value) default)
                     ((keywordp value) (string-downcase (symbol-name value)))
                     (t (parameter value))))
             (label (parts)
               (and parts `(list ,@(mapcar (lambda (part) (string-downcase (symbol-name part))) parts)))))
      (let ((operator (symbol-name (first form))))
        (cond
          ((string= operator "SEGMENT")
           (destructuring-bind (a b &key extend) (rest form)
             `(seed-fc-segment shapes ,(anchor a) ,(anchor b) ,(extension extend "none"))))
          ((string= operator "LEVEL")
           (destructuring-bind (axis a b &key extend label) (rest form)
             (ecase axis
               (:value `(seed-fc-level-value shapes ,(anchor a) ,(anchor b) ,ratio ,percent
                                             ,(extension extend "right") ,(label label)))
               (:time `(seed-fc-level-time shapes ,(anchor a) ,(anchor b) ,ratio ,percent
                                           ,(label label))))))
          ((string= operator "PARALLEL")
           (destructuring-bind ((segment a b) &key through extend) (rest form)
             (declare (ignore segment))
             `(seed-fc-parallel shapes ,(anchor a) ,(anchor b) ,(anchor through) ,ratio
                                ,(extension extend "none"))))
          ((string= operator "CIRCLE")
           (destructuring-bind (centre &key through) (rest form)
             `(seed-fc-circle shapes ,(anchor centre) ,(anchor through) ,ratio)))
          ((string= operator "RECTANGLE")
           (destructuring-bind (a b) (rest form)
             `(seed-fc-rectangle shapes ,(anchor a) ,(anchor b) ,ratio)))
          ((string= operator "TEXT")
           (destructuring-bind (at text) (rest form)
             `(seed-fc-text shapes ,(anchor at) ,(if (stringp text) text (parameter text))))))))))

(defmethod compile-figure ((provider (eql :klinechart)) definition)
  "The overlay template of DEFINITION for KLineChart: its name, its steps —
   one for each anchor, and one to finish — its magnet, its parameters'
   defaults, its shapes function, and its createPointFigures."
  `(seed-fc-template
    ,(template-name definition)
    ,(length (definition-anchors definition))
    ,(ecase (definition-magnet definition)
       (:none "normal") (:weak "weak_magnet") (:strong "strong_magnet"))
    (create ,@(loop :for parameter :in (definition-parameters definition)
                    :append (list (client-key (parameter-key parameter))
                                  (let ((value (client-parameter-value parameter
                                                                       (parameter-default parameter))))
                                    (if (listp value) `(list ,@value) value)))))
    (lambda (points params)
      (let ((shapes (list)))
        ,@(loop :for form :in (definition-figures definition)
                :collect (compile-form form definition nil))
        ,@(loop :for (ratios . forms) :in (definition-families definition)
                :collect `(dolist (percent (getprop params ,(client-key (parameter-key
                                                                         (find ratios (definition-parameters definition)
                                                                               :key #'parameter-name)))))
                            (let ((ratio (/ percent 100)))
                              ,@(loop :for form :in forms :collect (compile-form form definition t)))))
        shapes))))

(defun figure-templates-script (provider &optional (definitions (chart-figures)))
  "The script, in JavaScript, of the helpers and the templates of
   DEFINITIONS for PROVIDER, the templates kept by their names in the
   variable seedFinChartTemplates.  The script is the same in any image."
  (let ((ps:*ps-gensym-counter* 0))
    (ps:ps* `(progn ,@+klinechart-helpers+
                    (var seed-fin-chart-templates
                         (create ,@(loop :for definition :in definitions
                                         :append (list (template-name definition)
                                                       (compile-figure provider definition)))))))))
