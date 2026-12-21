;;;; test/package-m2.lisp
;;;;
;;;; Test package for seed.modulate2.

(defpackage #:seed.modulate2.test
  (:use #:cl #:seed.modulate2)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam #:assert-that)
  (:import-from #:hamcrest/matchers
                #:instance-of #:has-accessors #:has-type
                #:has-plist-entries #:hasnt-plist-keys #:has-hash-entries
                #:has-length #:contains #:contains-in-any-order
                #:has-item #:has-items #:every-item #:has-all)
  (:import-from #:seed.app.time #:parse-time)
  (:export #:run-all-tests #:run-suite))
