;;;; test/helpers-http.lisp
;;;;
;;;; Shared infrastructure for the HTTP contact's tests: the suite
;;;; hierarchy, a stand-in public face, the service started on a free port
;;;; for the loopback tests, and the test runners.

(in-package #:seed.contact.http.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite http :description "All tests of Seed's HTTP contact")

(def-suite http-public :in http
  :description "The public route as functions: which paths a declared prefix claims, and the response a face's answer gives")

(def-suite http-public-slow :in http
  :description "The public route through the running service, on a port of its own (starts a server; slow)")

;;; -----------------------------------------------------------------------
;;; A stand-in face
;;; -----------------------------------------------------------------------

(defvar *face-calls* nil
  "The (prefix path) of each call the stand-in face has answered, newest
   first.")

(defun stand-in-face (prefix path)
  "A public face for the tests: an index at the empty path, a page for
   \"seed\", a stylesheet for \"face.css\", and nothing else."
  (push (list prefix path) *face-calls*)
  (cond ((string= path "") "<p>The index</p>")
        ((string= path "seed") "<p>The page Seed</p>")
        ((string= path "ac/dc é") "<p>A decoded path</p>")
        ((string= path "face.css") (list :body "p { color: navy }" :content-type "text/css"))
        (t nil)))

;;; -----------------------------------------------------------------------
;;; The running service
;;; -----------------------------------------------------------------------

(defun free-port ()
  "A TCP port nothing listens on now, from the system's choice."
  (let ((socket (usocket:socket-listen "127.0.0.1" 0)))
    (unwind-protect (usocket:get-local-port socket)
      (usocket:socket-close socket))))

(defmacro with-running-service ((port) &body body)
  "Run BODY with the HTTP contact serving portal.demo1's static files on a
   free PORT, with the stand-in face under the public prefix /face/ and its
   record of calls emptied, and stop the service afterwards.  The record is
   emptied, not bound, since the server's threads see only its global
   value."
  (let ((stop (gensym "STOP")))
    `(let* ((,port (progn (setf *face-calls* nil) (free-port)))
            (,stop (http-contact-service-start
                    :package-name :portal.demo1 :port ,port
                    :interactor-fetch (lambda (params session) (declare (ignore params session)) "{}")
                    :renderer-fetch (lambda (params session) (declare (ignore params session)) "")
                    :public-prefixes '("/face/")
                    :public-fetch #'stand-in-face)))
       (unwind-protect (progn (sleep-until-listening ,port) ,@body)
         (funcall ,stop)))))

(defun sleep-until-listening (port &key (timeout 10))
  "Wait, polling, until something accepts connections on PORT, or signal an
   error after TIMEOUT seconds."
  (let ((deadline (+ (get-universal-time) timeout)))
    (loop
      (handler-case (progn (usocket:socket-close (usocket:socket-connect "127.0.0.1" port))
                           (return t))
        (error ()
          (when (> (get-universal-time) deadline)
            (error "Nothing listened on port ~d within ~d seconds." port timeout))
          (sleep 0.1))))))

(defun http-get (port path)
  "GET PATH from the service on PORT: the body, the status, and the
   headers, without signalling on an error status."
  (multiple-value-bind (body status headers)
      (dex:get (format nil "http://127.0.0.1:~d~a" port path) :force-string t :keep-alive nil)
    (values body status headers)))

(defun http-status (port path)
  "The status of a GET of PATH from the service on PORT, whatever it is."
  (handler-case (nth-value 1 (http-get port path))
    (dex:http-request-failed (condition) (dex:response-status condition))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests (&key skip-slow)
  "Run every HTTP contact test, or, with SKIP-SLOW, those that start no
   server.  Returns T if all pass."
  (let ((results (fiveam:run (if skip-slow 'http-public 'http))))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.contact.http.test))
                  (string (find-symbol (string-upcase name) :seed.contact.http.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.contact.http.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
