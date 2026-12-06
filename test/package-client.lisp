;;;; test/package-client.lisp
;;;;
;;;; Test package for Seed's browser client.

(defpackage #:seed.client.test
  (:use #:cl #:seed.modulate2)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:pla.browser.common #:retrieve-flat-source)
  (:export #:run-all-tests #:run-suite #:write-fixtures))
