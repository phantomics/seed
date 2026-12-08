;;;; test/package-bridge.lisp
;;;;
;;;; Test package for the Classic→fx bridge.

(defpackage #:seed.bridge.classic.test
  (:use #:cl #:seed.bridge.classic)
  (:import-from #:seed.modulate2
                #:mfn-atom #:mfn-sequence #:mfn-name #:mfn-label #:mfn-value
                #:mfn-as #:mfn-by #:mfn-members #:view-fields #:construct)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-accessors
                #:has-plist-entries
                #:instance-of
                #:contains
                #:has-item
                #:has-items
                #:every-item)
  (:export #:run-all-tests #:run-suite))
