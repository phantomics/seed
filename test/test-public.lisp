;;;; test/test-public.lisp
;;;;
;;;; Tests of a portal's public faces as its start controls declare them
;;;; (SEED-D77): each a URL prefix served by a system's branch, reached
;;;; through the portal's function that grows its systems' branches, with
;;;; no session and the input (:public path).

(in-package #:seed.client.test)

(in-suite client-public)

(defvar *grow-calls* nil
  "The arguments, and the package then current, of each call to the
   stand-in grow function, newest first.")

(defun stand-in-grow (system branch session input)
  "A portal's grow function for the tests: it records its call and answers
   with the branch's name and the path."
  (push (list system branch session input *package*) *grow-calls*)
  (format nil "~a ~a" branch (getf input :public)))

(defmacro with-clean-grow-calls (&body body)
  "Run BODY with the stand-in grow function's record of calls empty."
  `(let ((*grow-calls* nil)) ,@body))

(def-test a-public-fetch-grows-the-face-s-branch ()
  "The public fetch answers a path under a declared prefix with the answer
   of the face's system's branch, grown with no session and the input
   (:public path), in the portal's package."
  (with-clean-grow-calls
    (multiple-value-bind (prefixes fetch)
        (make-public-fetch '(("/wiki/" :demo.access :wiki-public)) 'stand-in-grow :pla.browser.maple)
      (assert-that prefixes (contains "/wiki/"))
      (is (string= "WIKI-PUBLIC seed" (let ((*package* (find-package :cl-user)))
                                        (funcall fetch "/wiki/" "seed"))))
      (assert-that (first *grow-calls*)
                   (contains :demo.access :wiki-public nil '(:public "seed")
                             (find-package :pla.browser.maple))))))

(def-test each-prefix-reaches-its-own-face ()
  "With two faces declared, each prefix reaches its own system's branch."
  (with-clean-grow-calls
    (multiple-value-bind (prefixes fetch)
        (make-public-fetch '(("/wiki/" :demo.access :wiki-public) ("/blog/" :demo.blog :public))
                           'stand-in-grow :seed.client.test)
      (assert-that prefixes (contains "/wiki/" "/blog/"))
      (is (string= "PUBLIC 2026" (funcall fetch "/blog/" "2026")))
      (is (string= "WIKI-PUBLIC " (funcall fetch "/wiki/" ""))))))

(def-test an-undeclared-prefix-grows-nothing ()
  "A prefix no face declares is answered with nothing, and grows no branch."
  (with-clean-grow-calls
    (let ((fetch (nth-value 1 (make-public-fetch '(("/wiki/" :demo.access :wiki-public))
                                                 'stand-in-grow :seed.client.test))))
      (is (null (funcall fetch "/blog/" "seed")))
      (is (null *grow-calls*)))))

(def-test no-faces-declare-no-prefixes ()
  "A portal that declares no public faces has no public prefixes, and no
   public fetch."
  (multiple-value-bind (prefixes fetch) (make-public-fetch nil 'stand-in-grow :seed.client.test)
    (is (null prefixes))
    (is (null fetch))))

(def-test start-controls-pass-their-faces-to-the-service ()
  "The start controls a portal implements make their public fetch from the
   faces it declares and its grow function, and start the service with
   that fetch and its prefixes; a portal that declares none, from no
   faces."
  (flet ((form-of (head form)
           (let ((found nil))
             (labels ((walk (x)
                        (cond ((and (consp x) (eq (first x) head)) (setf found x))
                              ((consp x) (walk (car x)) (walk (cdr x))))))
               (walk (macroexpand-1 form)))
             found)))
    (let* ((form '(implement-start-controls grow start restart stop
                   :public (("/wiki/" :demo.access :wiki-public))))
           (fetch (form-of 'make-public-fetch form))
           (service (form-of 'seed.contact.http:http-contact-service-start form)))
      (assert-that (subseq fetch 1 3)
                   (contains '(quote (("/wiki/" :demo.access :wiki-public))) '(quote grow)))
      (is (member :public-prefixes service))
      (is (member :public-fetch service)))
    (assert-that (second (form-of 'make-public-fetch '(implement-start-controls grow start restart stop)))
                 (contains 'quote nil))))
