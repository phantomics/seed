;;;; test/package.lisp
;;;;
;;;; Test package for seed.app.fin-chart.

(defpackage #:seed.app.fin-chart.test
  (:use #:cl #:seed.app.fin-chart)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam #:assert-that)
  (:export #:run-all-tests #:run-suite))
