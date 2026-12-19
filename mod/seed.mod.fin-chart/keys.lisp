;;;; keys.lisp
;;;;
;;;; The chart's mode in the keymapping architecture (SEED-0017, SEED-D143):
;;;; KLineChart's own hotkeys are disabled, and a chart engaged from the
;;;; keyboard enters this mode, whose operations the chart registers in the
;;;; client's library of handlers (SEED-D69), so that they reach only the
;;;; chart that has the point.  The add-on declares it, with its client
;;;; assets, for the page's manifest of modes.

(in-package #:seed.mod.fin-chart)

(seed.keys:defkeymode chart
  "Moving about a chart and drawing on it (SEED-D143): Left and Right pan
   its bars, Up and Down zoom it in and out; :alpha with Left or Right
   chooses the previous or next preset to draw, and Enter draws it, its
   anchors placed with the pointer; :alpha with Space removes the selected
   figure; Escape cancels a drawing, or leaves the mode.  Opaque, local and
   not reported, as carrying an item is: entered by engaging the chart,
   left when the point leaves it, and ended by a reload."
  (:opaque t)
  (:local t)
  (:reported nil)
  (:operations
   (:pan     "Pan"         "Move the chart's bars left or right."
             :arguments ((:left :right)))
   (:zoom    "Zoom"        "Zoom the chart in or out."
             :arguments ((:in :out)))
   (:preset  "Preset"      "Choose the previous or next preset to draw."
             :arguments ((:previous :next)))
   (:draw    "Draw"        "Draw a figure of the chosen preset, placing its anchors with the pointer.")
   (:remove  "Remove"      "Remove the selected figure.")
   (:cancel  "Leave chart" "Cancel a drawing, or leave this mode."))
  (:layout 1
   (:directions
    (_         :left               :right          :up         :down)
    (()        (:pan :left)        (:pan :right)   (:zoom :in) (:zoom :out))
    ((:alpha)  (:preset :previous) (:preset :next) _           _))
   (:triggers
    (_         :primary  :secondary  :cross  :anti)
    (()        :draw     _           _       :cancel)
    ((:alpha)  _         :remove     _       _))))
