;;;; abcd.asd

;;; Seed template: template.charts
;;; a template for charts

(asdf:defsystem #:abcd
  :description "A Seed system of chart analyses of currency prices, each made from a
template, computed with April and charted with app.chart."
  :author "Andrew Sengul"
  :license "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("cl-csv" "april" "app.chart")
  :components ((:file "package")
               (:file "setup")
               (:file "sheet")))

