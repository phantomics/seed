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
  :depends-on ("cl-csv" "april" "app.chart" "abcd/analysis")
  :components ((:file "package")
               (:file "setup")
               (:file "sheet")))

;;; abcd's analyses as data (SEED-D135), a system of their own: abcd itself
;;; is loaded only under the priority macro reader, which its sheet needs,
;;; while its analyses are read by the portal that loads its branches, and by
;;; its tests.
(asdf:defsystem #:abcd/analysis
  :description "abcd's analyses as data: properties, series and figures, read and written through Philo."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :version "0.0.1"
  :depends-on ("seed.generate" "seed.app.fin-chart" "ironclad" "babel")
  :components ((:file "analysis")))

