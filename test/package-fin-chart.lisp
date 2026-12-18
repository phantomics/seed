;;;; test/package-fin-chart.lisp
;;;;
;;;; Test package for abcd, Seed's financial chart tool.

(defpackage #:seed.fin-chart.test
  (:use #:cl #:abcd.analysis #:seed.app.fin-chart)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-accessors #:has-plist-entries #:has-length #:contains #:has-type
                #:has-item #:has-items #:every-item)
  (:export #:run-all-tests #:run-suite))
