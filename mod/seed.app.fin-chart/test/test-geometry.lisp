;;;; test/test-geometry.lisp
;;;;
;;;; Tests of the evaluator (SEED-D132): the geometry each preset derives
;;;; from its anchors and parameters, in data space, computed here by hand
;;;; from the presets' documented meaning.
;;;;
;;;; Pure: the tests evaluate figures read from forms; the definition of a
;;;; figure of circles is made within WITH-CLEAN-FIGURES.

(in-package #:seed.app.fin-chart.test)

(in-suite fc-geometry)

(defun shapes (form)
  "The shapes the figure FORM states derives."
  (evaluate-figure (read-figure form)))

(def-test a-trend-line-is-a-segment-between-its-anchors ()
  "A trend line derives one segment from its first anchor to its second,
   extended as it states, and not at all by default."
  (let ((shapes (shapes '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-16" 2))
                          :extend :right))))
    (assert-that (mapcar #'first shapes) (contains :segment))
    (assert-that (mapcar #'rest shapes)
                 (contains (has-plist-entries :from (list (float (ms "2011-12-06") 1d0) 1d0)
                                              :to (list (float (ms "2011-12-16") 1d0) 2d0)
                                              :extend :right))))
  (assert-that (mapcar #'rest (shapes '(:trend-line :id "t1" :anchors (("2011-12-06" 1) ("2011-12-16" 2)))))
               (contains (has-plist-entries :extend :none))))

(def-test a-price-retracements-levels-measure-back-from-the-moves-end ()
  "A price retracement derives the segment of its move, then, at each
   level, a segment at the value that ratio back from the second anchor
   toward the first — 0% at the second's value, 100% at the first's — from
   the first anchor's time to the second's, extended to the right, and a
   label at its start showing its ratio and value."
  (let* ((shapes (shapes '(:price-retracement :id "r1"
                           :anchors (("2011-12-06" 100) ("2011-12-16" 200))
                           :levels (0 50 61.8d0 100))))
         (segments (shapes-of :segment shapes))
         (levels (rest segments))
         (start (float (ms "2011-12-06") 1d0))
         (end (float (ms "2011-12-16") 1d0)))
    (assert-that (rest (first segments))
                 (has-plist-entries :from (list start 100d0) :to (list end 200d0) :extend :none))
    (assert-that levels (has-length 4))
    (loop :for level :in levels
          :for value :in '(200d0 150d0 138.2d0 100d0)
          :do (is-true (point-near (list start value) (getf (rest level) :from)))
              (is-true (point-near (list end value) (getf (rest level) :to)))
              (is (eq :right (getf (rest level) :extend))))
    (assert-that (mapcar (lambda (label) (getf (rest label) :ratio)) (shapes-of :label shapes))
                 (contains 0d0 50d0 61.8d0 100d0))
    (is-true (point-near (list start 150d0) (getf (rest (second (shapes-of :label shapes))) :at)))
    (is-true (near 150d0 (getf (rest (second (shapes-of :label shapes))) :value)))))

(def-test a-price-retracements-levels-start-at-the-earlier-anchor ()
  "A price retracement whose second anchor is the earlier starts its levels
   at the second anchor's time."
  (let ((levels (rest (shapes-of :segment (shapes '(:price-retracement :id "r1"
                                                   :anchors (("2011-12-16" 100) ("2011-12-06" 200))))))))
    (assert-that (mapcar (lambda (level) (first (getf (rest level) :from))) levels)
                 (every-item (float (ms "2011-12-06") 1d0)))))

(def-test a-time-retracements-levels-measure-from-the-first-anchor ()
  "A time retracement derives, at each level, a segment upright in time at
   that ratio of the span from the first anchor's time to the second's —
   0% at the first's — from the lower anchor's value to the higher's,
   extended both ways, and a label at its top showing its ratio."
  (let* ((shapes (shapes '(:time-retracement :id "x1"
                           :anchors (("2011-12-06" 200) ("2011-12-16" 100))
                           :levels (0 50 100))))
         (levels (rest (shapes-of :segment shapes)))
         (start (float (ms "2011-12-06") 1d0))
         (end (float (ms "2011-12-16") 1d0)))
    (loop :for level :in levels
          :for time :in (list start (/ (+ start end) 2) end)
          :do (is-true (point-near (list time 100d0) (getf (rest level) :from)))
              (is-true (point-near (list time 200d0) (getf (rest level) :to)))
              (is (eq :both (getf (rest level) :extend))))
    (assert-that (mapcar #'rest (shapes-of :label shapes))
                 (contains (has-plist-entries :ratio 0d0) (has-plist-entries :ratio 50d0)
                           (has-plist-entries :ratio 100d0)))
    (is (null (getf (rest (first (shapes-of :label shapes))) :value)))))

(def-test a-channels-lines-move-toward-its-third-anchor ()
  "A channel derives, at each ratio, the line through its first two
   anchors moved toward the third by that ratio of the third's offset from
   it in value: the line itself at 0%, through the third anchor at 100%."
  (let* ((lines (shapes '(:channel :id "c1"
                          :anchors (("2011-12-06" 100) ("2011-12-16" 110) ("2011-12-11" 125))
                          :lines (0 50 100) :extend :right)))
         (start (float (ms "2011-12-06") 1d0))
         (end (float (ms "2011-12-16") 1d0)))
    (loop :for line :in lines
          :for shift :in '(0d0 10d0 20d0)
          :do (is-true (point-near (list start (+ 100d0 shift)) (getf (rest line) :from)))
              (is-true (point-near (list end (+ 110d0 shift)) (getf (rest line) :to)))
              (is (eq :right (getf (rest line) :extend))))))

(def-test a-channel-upright-in-time-moves-along-time ()
  "A channel whose first two anchors share a time moves its lines along the
   time axis toward the third anchor."
  (let ((lines (shapes '(:channel :id "c1"
                         :anchors (("2011-12-06" 100) ("2011-12-06" 110) ("2011-12-16" 125))))))
    (is-true (point-near (list (float (ms "2011-12-16") 1d0) 100d0) (getf (rest (second lines)) :from)))
    (is-true (point-near (list (float (ms "2011-12-16") 1d0) 110d0) (getf (rest (second lines)) :to)))))

(def-test a-note-is-text-at-its-anchor ()
  "A note derives its text at its anchor."
  (let ((shapes (shapes '(:note :id "n1" :anchors (("2011-12-06" 100)) :text "Breakout"))))
    (assert-that (mapcar #'first shapes) (contains :text))
    (assert-that (mapcar #'rest shapes)
                 (contains (has-plist-entries :at (list (float (ms "2011-12-06") 1d0) 100d0)
                                              :text "Breakout")))))

(def-test a-circles-radius-is-scaled-by-its-ratio ()
  "A circle in a family keeps its centre and passes through the point that
   ratio of the way from its centre to the anchor it passes through."
  (with-clean-figures ()
    (define-chart-figure circles
      (:anchors centre rim)
      (:parameters (radii :ratios :default (50 100 200)))
      (:family radii (circle centre :through rim)))
    (let ((circles (shapes '(:circles :id "o1" :anchors (("2011-12-06" 100) ("2011-12-16" 120)))))
          (centre (float (ms "2011-12-06") 1d0))
          (day (* 86400000d0 10)))
      (assert-that (mapcar #'first circles) (contains :circle :circle :circle))
      (assert-that (mapcar #'rest circles) (every-item (has-plist-entries :centre (list centre 100d0))))
      (loop :for circle :in circles
            :for scale :in '(0.5d0 1d0 2d0)
            :do (is-true (point-near (list (+ centre (* scale day)) (+ 100d0 (* scale 20)))
                                     (getf (rest circle) :through)))))))

(def-test every-number-derived-is-a-double-float ()
  "Every time and value the evaluator derives is a double float, whatever
   the anchors and ratios were written as."
  (dolist (shape (shapes '(:price-retracement :id "r1"
                           :anchors (("2011-12-06" 1) ("2011-12-16" 2)) :levels (0 1/2 61.8d0))))
    (loop :for (key value) :on (rest shape) :by #'cddr
          :do (cond ((consp value)
                     (is (every (lambda (n) (typep n 'double-float)) value) "~s ~s" key value))
                    ((numberp value)
                     (is (typep value 'double-float) "~s ~s" key value))))))
