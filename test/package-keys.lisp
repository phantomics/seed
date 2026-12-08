;;;; test/package-keys.lisp
;;;;
;;;; Test package for the keys system.

(defpackage #:seed.keys.test
  (:use #:cl #:seed.keys)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-plist-entries
                #:has-hash-entries
                #:has-length
                #:has-type
                #:has-all
                #:has-item
                #:contains
                #:contains-in-any-order)
  (:export #:run-all-tests #:run-suite))
