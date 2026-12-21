;;;; test/package.lisp
;;;;
;;;; Test package for seed.app.decimal.

(defpackage #:seed.app.decimal.test
  (:use #:cl #:seed.app.decimal)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam #:assert-that)
  (:import-from #:hamcrest/matchers #:contains)
  (:export #:run-all-tests #:run-suite))
