;;;; test/test-client.lisp
;;;;
;;;; Tests of Seed's browser client: that the tracked build is the one the
;;;; current source builds, and that the client, so built, passes its jsdom
;;;; tests against views rendered by modulate2.  The first is pure and runs
;;;; in the image; the second writes fixtures and runs Node.

(in-package #:seed.client.test)

(in-suite client-build)

(def-test tracked-client-is-current ()
  "The portal's tracked int.js is the client the current source builds: a
   change to the client's source has been followed by a rebuild."
  (is (string= (build-client) (uiop:read-file-string (tracked-client-path)))
      "~a differs from a fresh build of the client: rebuild it with the portal's
build expression, (portal.demo1::portal-browser-faculties :int-js)"
      (uiop:native-namestring (tracked-client-path))))

(def-test tracked-editor-interface-is-current ()
  "The CodeMirror interface's tracked cm-app.js, from which its bundle is
   built, is the one the current source generates."
  (is (string= (build-editor-interface)
               (uiop:read-file-string (tracked-editor-interface-path)))
      "~a differs from a fresh build: regenerate it with the portal's build
expression, (portal.demo1::portal-browser-faculties :cmirror), then rebuild its
bundle with webpack and ext.js with (portal.demo1::portal-browser-faculties :ext-js)"
      (uiop:native-namestring (tracked-editor-interface-path))))

(def-test client-build-is-deterministic ()
  "The client builds the same in any image: Parenscript's numbering of the
   variables it renames does not depend on what it compiled before."
  (let ((first (build-client)))
    (parenscript:ps* '(let ((a 1)) (let ((a 2)) a)))
    (is (string= first (build-client)))))

(in-suite client-dom-slow)

(def-test client-passes-jsdom-tests ()
  "The client built from the current source passes its jsdom tests, run in
   Node against views rendered by modulate2 within the CMS branch's context."
  (write-fixtures)
  (multiple-value-bind (passed report) (run-node-tests)
    (format t "~&~a~%" report)
    (is-true passed "The client's jsdom tests failed:~%~a" report)))
