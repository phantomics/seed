;;;; test/test-geometry.lisp
;;;;
;;;; Tests of the evaluator (SEED-D132): the geometry each preset derives
;;;; from its anchors and parameters, in data space, exactly, computed here
;;;; by hand from the presets' documented meaning.  Times are milliseconds
;;;; since the Unix epoch, and values are in units of the figure's precision.
;;;;
;;;; Pure: the tests evaluate figures read from forms; the definitions of
;;;; figures of circles and rectangles are made within WITH-CLEAN-FIGURES.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-geometry)

(defun shapes (form &optional (precision 0))
  "The shapes the figure FORM states, at PRECISION, derives."
  (evaluate-figure (read-figure form :precision precision)))

(defun ends (segment)
  "The ends of SEGMENT, a shape, as a list of its two points."
  (list (getf (rest segment) :from) (getf (rest segment) :to)))

(def-test a-trend-line-is-a-segment-between-its-anchors ()
  "A trend line derives one segment from its first anchor to its second,
   extended as it states, and not at all by default."
  (let ((shapes (shapes '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-16" 2))
                          :extend :right))))
    (assert-that (mapcar #'first shapes) (contains :segment))
    (assert-that (mapcar #'rest shapes)
                 (contains (has-plist-entries :from (list (ms "2011-12-06") 1)
                                              :to (list (ms "2011-12-16") 2)
                                              :extend :right))))
  (assert-that (mapcar #'rest (shapes '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-16" 2)))))
               (contains (has-plist-entries :extend :none))))

(def-test values-are-in-units-of-the-figures-precision ()
  "A figure's values are derived in units of its precision: at five
   places, 1.23456 is 123456."
  (assert-that (ends (first (shapes '(:trend-line :id "t1"
                                      :anchors (("2011-12-06" 1.23456) ("2011-12-16" 1.3)))
                                    5)))
               (contains (list (ms "2011-12-06") 123456) (list (ms "2011-12-16") 130000))))

(def-test a-price-retracements-levels-measure-back-from-the-moves-end ()
  "A price retracement derives the segment of its move, then, at each
   level, a segment at the value that ratio back from the second anchor
   toward the first — 0% at the second's value, 100% at the first's — from
   the first anchor's time to the second's, extended to the right, and a
   label at its start showing its ratio and value, exactly."
  (let* ((shapes (shapes '(:price-retracement :id "r1"
                           :anchors (("2011-12-06" 100) ("2011-12-16" 200))
                           :levels (0 50 61.8 100))))
         (segments (shapes-of :segment shapes))
         (start (ms "2011-12-06"))
         (end (ms "2011-12-16")))
    (assert-that (rest (first segments))
                 (has-plist-entries :from (list start 100) :to (list end 200) :extend :none))
    (assert-that (mapcar #'ends (rest segments))
                 (contains (list (list start 200) (list end 200))
                           (list (list start 150) (list end 150))
                           (list (list start 691/5) (list end 691/5))
                           (list (list start 100) (list end 100))))
    (assert-that (mapcar #'rest (rest segments)) (every-item (has-plist-entries :extend :right)))
    (assert-that (mapcar #'rest (shapes-of :label shapes))
                 (contains (has-plist-entries :at (list start 200) :ratio 0 :value 200)
                           (has-plist-entries :at (list start 150) :ratio 50 :value 150)
                           (has-plist-entries :at (list start 691/5) :ratio 309/5 :value 691/5)
                           (has-plist-entries :at (list start 100) :ratio 100 :value 100)))))

(def-test a-price-retracements-levels-start-at-the-earlier-anchor ()
  "A price retracement whose second anchor is the earlier starts its levels
   at the second anchor's time."
  (let ((levels (rest (shapes-of :segment (shapes '(:price-retracement :id "r1"
                                                   :anchors (("2011-12-16" 100) ("2011-12-06" 200))))))))
    (assert-that (mapcar (lambda (level) (first (getf (rest level) :from))) levels)
                 (every-item (ms "2011-12-06")))))

(def-test a-time-retracements-levels-measure-from-the-first-anchor ()
  "A time retracement derives, at each level, a segment upright in time at
   that ratio of the span from the first anchor's time to the second's —
   0% at the first's — from the lower anchor's value to the higher's,
   extended both ways, and a label at its top showing its ratio."
  (let* ((shapes (shapes '(:time-retracement :id "x1"
                           :anchors (("2011-12-06" 200) ("2011-12-16" 100))
                           :levels (0 50 100))))
         (start (ms "2011-12-06"))
         (end (ms "2011-12-16"))
         (middle (/ (+ start end) 2)))
    (assert-that (mapcar #'ends (rest (shapes-of :segment shapes)))
                 (contains (list (list start 100) (list start 200))
                           (list (list middle 100) (list middle 200))
                           (list (list end 100) (list end 200))))
    (assert-that (mapcar #'rest (rest (shapes-of :segment shapes)))
                 (every-item (has-plist-entries :extend :both)))
    (assert-that (mapcar #'rest (shapes-of :label shapes))
                 (contains (has-plist-entries :at (list start 200) :ratio 0)
                           (has-plist-entries :at (list middle 200) :ratio 50)
                           (has-plist-entries :at (list end 200) :ratio 100)))
    (is (null (getf (rest (first (shapes-of :label shapes))) :value)))))

(def-test a-channels-lines-move-toward-its-third-anchor ()
  "A channel derives, at each ratio, the line through its first two
   anchors moved toward the third by that ratio of the third's offset from
   it in value: the line itself at 0%, through the third anchor at 100%."
  (let ((lines (shapes '(:channel :id "c1"
                         :anchors (("2011-12-06" 100) ("2011-12-16" 110) ("2011-12-11" 125))
                         :lines (0 50 100) :extend :right)))
        (start (ms "2011-12-06"))
        (end (ms "2011-12-16")))
    (assert-that (mapcar #'ends lines)
                 (contains (list (list start 100) (list end 110))
                           (list (list start 110) (list end 120))
                           (list (list start 120) (list end 130))))
    (assert-that (mapcar #'rest lines) (every-item (has-plist-entries :extend :right)))))

(def-test a-channel-upright-in-time-moves-along-time ()
  "A channel whose first two anchors share a time moves its lines along the
   time axis toward the third anchor."
  (assert-that (ends (second (shapes '(:channel :id "c1"
                                       :anchors (("2011-12-06" 100) ("2011-12-06" 110)
                                                 ("2011-12-16" 125))))))
               (contains (list (ms "2011-12-16") 100) (list (ms "2011-12-16") 110))))

(def-test a-note-is-text-at-its-anchor ()
  "A note derives its text at its anchor."
  (let ((shapes (shapes '(:note :id "n1" :anchors (("2011-12-06" 100)) :text "Breakout"))))
    (assert-that (mapcar #'first shapes) (contains :text))
    (assert-that (mapcar #'rest shapes)
                 (contains (has-plist-entries :at (list (ms "2011-12-06") 100) :text "Breakout")))))

(def-test a-circles-radius-is-scaled-by-its-ratio ()
  "A circle in a family keeps its centre and passes through the point that
   ratio of the way from its centre to the anchor it passes through."
  (with-clean-figures ()
    (define-chart-figure circles
      (:anchors centre rim)
      (:parameters (radii :ratios :default (50 100 200)))
      (:family radii (circle centre :through rim)))
    (let ((circles (shapes '(:circles :id "o1" :anchors (("2011-12-06" 100) ("2011-12-16" 120)))))
          (centre (ms "2011-12-06"))
          (span (- (ms "2011-12-16") (ms "2011-12-06"))))
      (assert-that (mapcar #'first circles) (contains :circle :circle :circle))
      (assert-that (mapcar (lambda (circle) (getf (rest circle) :through)) circles)
                   (contains (list (+ centre (/ span 2)) 110)
                             (list (+ centre span) 120)
                             (list (+ centre (* span 2)) 140)))
      (assert-that (mapcar #'rest circles) (every-item (has-plist-entries :centre (list centre 100)))))))

(def-test a-rectangles-far-corner-is-scaled-by-its-ratio ()
  "A rectangle in a family keeps its first corner and moves its far corner
   that ratio of the way from the first, so that its copies nest."
  (with-clean-figures ()
    (define-chart-figure boxes
      (:anchors a b)
      (:parameters (sizes :ratios :default (50 100)))
      (:family sizes (rectangle a b)))
    (let ((boxes (shapes '(:boxes :id "b1" :anchors (("2011-12-06" 100) ("2011-12-16" 120)))))
          (start (ms "2011-12-06"))
          (end (ms "2011-12-16")))
      (assert-that (mapcar #'first boxes) (contains :rectangle :rectangle))
      (assert-that (mapcar #'ends boxes)
                   (contains (list (list start 100) (list (/ (+ start end) 2) 110))
                             (list (list start 100) (list end 120)))))))

(def-test every-number-derived-is-exact ()
  "Every time, value and ratio the evaluator derives is an exact rational,
   whatever the anchors and ratios were written as, floats among them."
  (dolist (shape (shapes '(:price-retracement :id "r1"
                           :anchors (("2011-12-06" 1.5) ("2011-12-16" 2.25)) :levels (0 1/3 61.8))
                         2))
    (loop :for (key value) :on (rest shape) :by #'cddr
          :do (cond ((consp value)
                     (is (every #'rationalp value) "~s ~s" key value))
                    ((numberp value)
                     (is (rationalp value) "~s ~s" key value))))))
