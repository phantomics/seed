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

(def-test tracked-page-is-current ()
  "The portal's tracked index.html is the page the current source builds."
  (is (string= (build-page) (uiop:read-file-string (tracked-page-path)))
      "~a differs from a fresh build: rebuild it with the portal's build
expression, (portal.demo1::portal-browser-faculties :index)"
      (uiop:native-namestring (tracked-page-path))))

(def-test page-carries-the-keyboard-manifest ()
  "The page's #main carries the keyboard's manifest for the client to bind:
   the keyboard's vocabulary and the form-tree, edit and carrying modes
   (SEED-D69, SEED-D116), carrying marked as not reported."
  (let* ((carried (page-attribute (build-page) "data-seed-keys"))
         (manifest (and carried (com.inuoe.jzon:parse carried))))
    (is-true carried)
    (is (string= (pla.browser.maple::browser-keys-json) carried))
    (is (equal "keyboard" (gethash "name" (gethash "vocabulary" manifest))))
    (assert-that (map 'list (lambda (m) (gethash "name" m)) (gethash "modes" manifest))
                 (contains "form-tree" "field-editing" "carrying"))
    (assert-that (map 'list (lambda (m) (gethash "reported" m)) (gethash "modes" manifest))
                 (contains t t nil))))

(def-test page-keeps-places-on-main ()
  "The page's #main carries the Alpine data in which the client keeps each
   pane's place, which a refresh, replacing #main's contents, does not lose
   (SEED-D71)."
  (let ((data (page-attribute (build-page) "x-data")))
    (is-true data)
    (is (search "nav :" data))
    (is (search "places :" data))))

(def-test keys-rendered-for-mousetrap ()
  "The manifest's combos are Mousetrap's key strings, each with the term
   and slots it gives: the vocabulary's controls alone, and with the
   modifiers of every slot set a mode's cells use for their term
   (SEED-D59).  The keypad, which Mousetrap cannot tell from the arrows,
   the Menu key, which the client catches itself, Hyper, which browsers do
   not report, and alias sets that are off are left out."
  (let* ((combos (gethash "combos" (com.inuoe.jzon:parse (pla.browser.maple::browser-keys-json))))
         (table (make-hash-table :test #'equal)))
    (loop :for combo :across combos
          :do (setf (gethash (gethash "combo" combo) table)
                    (coerce (gethash "term" combo) 'list)))
    (assert-that table
                 (has-hash-entries "up" '("up")
                                   "left" '("left")
                                   "ctrl+up" '("beta" "up")
                                   "ctrl+down" '("beta" "down")
                                   "enter" '("primary")
                                   "space" '("secondary")
                                   "tab" '("cross")
                                   "esc" '("anti")
                                   "shift+f10" '("menu")
                                   "a" '("exit-mode")))
    (is (null (gethash "k" table)))
    (is (null (gethash "contextmenu" table)))
    (is (notany (lambda (combo) (search "kp" combo))
                (loop :for c :being :the :hash-keys :of table :collect c)))
    ;; Hyper has no Mousetrap name, so no combo can hold it.
    (is (null (pla.browser.maple::mousetrap-combo '("hyper") "up")))))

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
