;;;; evaluate.lisp
;;;;
;;;; The evaluator in Lisp (SEED-D132): the geometry a figure derives from its
;;;; anchors and parameters, in data space, for the server's own use and for
;;;; the agreement tests of the compilers for chart libraries.  It derives
;;;; four kinds of shape, each its kind and then a plist of plain data, a
;;;; point being a list of a time, in milliseconds since the Unix epoch, and
;;;; a value, in units of the figure's precision:
;;;;
;;;;   (:segment :from POINT :to POINT :extend EXTENSION)
;;;;   (:circle :centre POINT :through POINT)
;;;;   (:rectangle :from POINT :to POINT)
;;;;   (:text :at POINT :text STRING)
;;;;
;;;; and labels, (:label :at POINT …), with the :ratio, :value and :time
;;;; their form asks for.  Levels are segments: one in value runs from the
;;;; earlier anchor's time to the later's; one in time runs from the lower
;;;; anchor's value to the higher's, extended both ways.  Every number is
;;;; exact: an integer, or a rational where a ratio falls between units,
;;;; rounded only where it is shown or drawn (SEED-DRAFT-fin-chart-log-D2).

(in-package #:seed.app.fin-chart)

(defun interpolate (from to ratio)
  "The number at RATIO of the way from FROM to TO."
  (+ from (* ratio (- to from))))

(defun point (time value)
  (list time value))

(defun evaluate-form (form environment ratio percent)
  "The shapes FORM derives, ENVIRONMENT binding the definition's anchors to
   points and its parameters to their values, at RATIO, written as PERCENT."
  (labels ((value-of (symbol) (cdr (assoc symbol environment)))
           (extension (value default)
             (cond ((null value) default)
                   ((keywordp value) value)
                   (t (value-of value))))
           (label (parts at &key value time)
             (when parts
               (list (append (list :label :at at)
                             (and (member :ratio parts) (list :ratio percent))
                             (and (member :value parts) value (list :value value))
                             (and (member :time parts) time (list :time time)))))))
    (cond
      ((operator-p form "SEGMENT")
       (destructuring-bind (a b &key extend) (rest form)
         (list (list :segment :from (value-of a) :to (value-of b)
                     :extend (extension extend :none)))))
      ((operator-p form "LEVEL")
       (destructuring-bind (axis a b &key extend label) (rest form)
         (destructuring-bind ((time-a value-a) (time-b value-b)) (list (value-of a) (value-of b))
           (ecase axis
             (:value
              (let* ((value (interpolate value-a value-b ratio))
                     (start (point (min time-a time-b) value)))
                (cons (list :segment :from start :to (point (max time-a time-b) value)
                            :extend (extension extend :right))
                      (label label start :value value :time (first start)))))
             (:time
              (let* ((time (interpolate time-a time-b ratio))
                     (top (point time (max value-a value-b))))
                (cons (list :segment :from (point time (min value-a value-b)) :to top
                            :extend :both)
                      (label label top :value (second top) :time time))))))))
      ((operator-p form "PARALLEL")
       (destructuring-bind ((operator a b) &key through extend) (rest form)
         (declare (ignore operator))
         (destructuring-bind ((time-a value-a) (time-b value-b) (time-c value-c))
             (list (value-of a) (value-of b) (value-of through))
           (let ((extend (extension extend :none)))
             (if (= time-a time-b)
                 ;; A base upright in time moves along the time axis.
                 (let ((shift (* ratio (- time-c time-a))))
                   (list (list :segment :from (point (+ time-a shift) value-a)
                               :to (point (+ time-b shift) value-b) :extend extend)))
                 (let ((shift (* ratio (- value-c (interpolate value-a value-b
                                                               (/ (- time-c time-a)
                                                                  (- time-b time-a)))))))
                   (list (list :segment :from (point time-a (+ value-a shift))
                               :to (point time-b (+ value-b shift)) :extend extend))))))))
      ((operator-p form "CIRCLE")
       (destructuring-bind (centre &key through) (rest form)
         (destructuring-bind ((time-c value-c) (time-r value-r)) (list (value-of centre) (value-of through))
           (list (list :circle :centre (point time-c value-c)
                       :through (point (interpolate time-c time-r ratio)
                                       (interpolate value-c value-r ratio)))))))
      ((operator-p form "RECTANGLE")
       (destructuring-bind (a b) (rest form)
         (destructuring-bind ((time-a value-a) (time-b value-b)) (list (value-of a) (value-of b))
           (list (list :rectangle :from (point time-a value-a)
                       :to (point (interpolate time-a time-b ratio)
                                  (interpolate value-a value-b ratio)))))))
      ((operator-p form "TEXT")
       (destructuring-bind (at text) (rest form)
         (list (list :text :at (value-of at)
                     :text (if (stringp text) text (value-of text)))))))))

(defun evaluate-figure (figure)
  "The shapes FIGURE derives: its definition's forms, then each family's
   forms at each of its ratios, in order."
  (let* ((definition (figure-definition figure))
         (environment
           (append (loop :for name :in (definition-anchors definition)
                         :for (time value) :in (figure-anchors figure)
                         :collect (cons name (point time value)))
                   (loop :for parameter :in (definition-parameters definition)
                         :collect (cons (parameter-name parameter)
                                        (figure-parameter figure (parameter-key parameter)))))))
    (append
     (loop :for form :in (definition-figures definition)
           :append (evaluate-form form environment 1 100))
     (loop :for (ratios . forms) :in (definition-families definition)
           :append (loop :for percent :in (cdr (assoc ratios environment))
                         :append (loop :for form :in forms
                                       :append (evaluate-form form environment
                                                              (/ percent 100)
                                                              percent)))))))
