;;;; test/test-client.lisp
;;;;
;;;; Tests of Seed's browser client: that the tracked build is the one the
;;;; current source builds, and that the client, so built, passes its jsdom
;;;; tests against views rendered by modulate2.  The first is pure and runs
;;;; in the image; the second writes fixtures and runs Node.

(in-package #:seed.client.test)

(in-suite client-build)

(def-test tracked-client-is-current ()
  "The portal's tracked int.js is the client the current source builds,
   apart from the names Parenscript generates for temporary variables: a
   change to the client's source has been followed by a rebuild."
  (is (string= (normalize-client (build-client))
               (normalize-client (uiop:read-file-string (tracked-client-path))))
      "~a differs from a fresh build of the client: rebuild it with the portal's
build expression, (portal.demo1::portal-browser-faculties :int-js)"
      (uiop:native-namestring (tracked-client-path))))

(in-suite client-dom-slow)

(def-test client-passes-jsdom-tests ()
  "The client built from the current source passes its jsdom tests, run in
   Node against views rendered by modulate2 within the CMS branch's context."
  (write-fixtures)
  (multiple-value-bind (passed report) (run-node-tests)
    (format t "~&~a~%" report)
    (is-true passed "The client's jsdom tests failed:~%~a" report)))
