;;;; test/package-cms.lisp
;;;;
;;;; Test package for the Classic CMS branch.

(defpackage #:seed.cms.test
  (:use #:cl)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:export #:run-all-tests #:run-suite))
