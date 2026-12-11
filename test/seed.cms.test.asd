;;;; seed.cms.test.asd
;;;;
;;;; Tests of the Classic CMS branch of demo.access, using FiveAM.  The branch
;;;; is loaded by the portal, so the tests load portal.demo1 and call the
;;;; branch in the image, each against a fresh, in-memory blog.

(asdf:defsystem #:seed.cms.test
  :description "Tests of the Classic CMS branch: its views, actions and forms."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("portal.demo1" "fiveam" "hamcrest/fiveam" "com.inuoe.jzon" "cl-ppcre")
  :components ((:file "package-cms")
               (:file "helpers-cms")
               (:file "test-cms")
               (:file "test-wiki")
               (:file "test-wiki-public")
               (:file "test-catalog"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.cms.test :run-all-tests)))
