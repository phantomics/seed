;;;; test/package-http.lisp
;;;;
;;;; Test package for Seed's HTTP contact.

(defpackage #:seed.contact.http.test
  (:use #:cl)
  (:import-from #:seed.contact.http
                #:http-contact-service-start #:public-prefix-of #:public-response
                #:static-path-p)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test #:test
                #:is #:is-true #:is-false #:signals #:finishes #:run!)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-plist-entries #:contains)
  (:export #:run-all-tests #:run-suite))
