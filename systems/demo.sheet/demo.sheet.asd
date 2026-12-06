;;;; demo.sheet.asd

(asdf:defsystem #:demo.sheet
  :description "A demonstration of spreadsheet cells, graphs and charts in Seed, computed
with April over price data and charted with app.chart."
  :author "Andrew Sengul"
  :license  "Specify license here"
  :version "0.0.1"
  :serial t
  :depends-on ("april" "app.chart")
  :components ((:file "package")
               (:file "setup")
               (:file "lib")
               (:file "sheet")))
