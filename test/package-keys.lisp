;;;; test/package-keys.lisp
;;;;
;;;; Test package for the keys system.

(defpackage #:seed.keys.test
  (:use #:cl #:seed.keys)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:export #:run-all-tests #:run-suite))
