;;;; test/package-cms.lisp
;;;;
;;;; Test package for the Classic CMS branch.

(defpackage #:seed.cms.test
  (:use #:cl)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-accessors
                #:has-plist-entries
                #:has-hash-entries
                #:has-type
                #:contains
                #:has-item
                #:has-items
                #:every-item)
  (:export #:run-all-tests #:run-suite))
