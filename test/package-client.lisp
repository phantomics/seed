;;;; test/package-client.lisp
;;;;
;;;; Test package for Seed's browser client.

(defpackage #:seed.client.test
  (:use #:cl #:seed.modulate2)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-hash-entries
                #:contains)
  (:import-from #:pla.browser.common #:retrieve-flat-source)
  (:import-from #:pla.browser.maple #:make-public-fetch #:implement-start-controls)
  (:export #:run-all-tests #:run-suite #:write-fixtures))
