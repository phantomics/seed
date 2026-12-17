;;;; test/package.lisp
;;;;
;;;; Test package for seed.mod.fin-chart.

(defpackage #:seed.mod.fin-chart.test
  (:use #:cl #:seed.mod.fin-chart)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam #:assert-that)
  (:import-from #:hamcrest/matchers #:has-items #:contains #:has-length)
  (:export #:run-all-tests #:run-suite))
