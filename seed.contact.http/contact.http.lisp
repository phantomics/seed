;;;; seed.contact.http.lisp

(in-package #:seed.contact.http)

(defparameter *request-env* nil
  "*REQUEST-ENV* will be dynamically bound to the environment context of HTTP requests")

(defclass app (ningle:app)
  ()
  (:documentation "Custom application based on NINGLE:APP"))

;; http://dnaeon.github.io/common-lisp-web-dev-ningle-middleware/
(defmethod lack.component:call ((app app) env)
  ;; Dynamically bind *REQUEST-ENV* for each request, so that ningle
  ;; routes can access the environment.
  (let ((*request-env* env))
    (call-next-method)))

;; (defun auth (user pass)
;;   (when (and (string= user "bob")
;;              (string= pass "$ecret"))
;;     (values t "Bob The Admin")))

(defun match-static-path (path)
  (if (ppcre:scan "^(?:/contact/|/render/)" path)
      nil path))

;;; The public route (SEED-D77).  A portal declares URL prefixes, each
;;; served by the public face of one of its systems' branches: a GET under
;;; a declared prefix calls PUBLIC-FETCH with the prefix and the rest of the
;;; path, percent-decoded, with no session, and the face's answer becomes
;;; the response.  Only declared prefixes are served this way, and static
;;; serving passes them by, as it passes by the portal's own routes.

(defun public-prefix-of (path prefixes)
  "The declared prefix among PREFIXES that PATH begins with, or NIL."
  (find-if (lambda (prefix)
             (and (>= (length path) (length prefix))
                  (string= prefix path :end2 (length prefix))))
           prefixes))

(defun static-path-p (path prefixes)
  "Whether PATH is served as a static file: not one of the portal's routes,
   nor under one of the declared PREFIXES."
  (and (match-static-path path)
       (not (public-prefix-of path prefixes))))

(defun public-response (answer)
  "The response a face's ANSWER gives, as three values: its status, its
   headers, a plist, and its body.  A string is an HTML page; a plist names
   its :BODY, its :CONTENT-TYPE, HTML if not given, and its :STATUS, 200 if
   not given; NIL is not found."
  (flet ((html () "text/html; charset=utf-8"))
    (cond ((null answer)
           (values 404 (list :content-type (html))
                   "<!DOCTYPE html><html lang=en><head><meta charset=utf-8><title>Not found</title></head><body><p>Not found.</p></body></html>"))
          ((stringp answer)
           (values 200 (list :content-type (html)) answer))
          (t (destructuring-bind (&key body content-type (status 200)) answer
               (values status (list :content-type (or content-type (html))) (or body "")))))))

(defun raw-request-path (uri)
  "The path of a request's URI as it was sent, still percent-encoded:
   without its query, or the scheme and host of an absolute URI."
  (let ((path (subseq uri 0 (position #\? uri))))
    (ppcre:regex-replace "^https?://[^/]+" path "")))

(defun public-handler (prefixes public-fetch)
  "The route handler that serves a request under one of PREFIXES with the
   answer of PUBLIC-FETCH.  The rest of the path is decoded here, as UTF-8,
   from the URI as it was sent: the path the server gives has been decoded
   already, in the server's default encoding."
  (lambda (params)
    (declare (ignore params))
    (let* ((path (raw-request-path (lack.request:request-uri ningle:*request*)))
           (prefix (public-prefix-of path prefixes))
           (rest (quri:url-decode (subseq path (length prefix)) :lenient t)))
      (multiple-value-bind (status headers body)
          (public-response (funcall public-fetch prefix rest))
        (setf (lack.response:response-status ningle:*response*) status
              (lack.response:response-headers ningle:*response*)
              (append headers (lack.response:response-headers ningle:*response*)))
        body))))

;; (setf (symbol-function 'http-body.json:json-parse)
;;       (lambda (content-type content-length stream)
;;         (list (list (babel:octets-to-string (slurp-stream stream content-length)
;;                                             :encoding (detect-charset content-type :utf-8))))
;;         ;; (jonathan:parse (babel:octets-to-string (slurp-stream stream content-length)
;;         ;;                                         :encoding (detect-charset content-type :utf-8))
;;         ;;                 :as :alist)
;;         ))

;; notes: lack/src/request.lisp contains the code governing input, changing it from a string to
;; an alist by way of http-body:parse, and there is a check for each element being a cons to
;; pass it through; thus the (list (list ...)) above

(defun set-cookie (key val)
  (push val (lack.response:response-set-cookies ningle:*response*))
  (push key (lack.response:response-set-cookies ningle:*response*)))

(defun get-cookie (key)
  (rest (assoc key (lack.request:request-cookies ningle:*request*) :test #'equal)))

;; (defun of-session (session-id store)
;;   (let ((session-store (gethash session-id store)))
;;     (lambda (key &optional value)
;;       (if value (setf (getf session-store key) value
;;                       (gethash session-id store) session-store)
;;           (getf session-store key)))))

(defun of-session (session-id store)
  (let ((session-store (gethash session-id store)))
    (lambda (sys-key item-key &rest value-list)
      (setf sys-key (or sys-key :-root-))
      (if value-list (destructuring-bind (value) value-list
                       (if (getf session-store sys-key)
                           (setf (getf (getf session-store sys-key) item-key) value)
                           (setf (getf session-store sys-key) (list item-key value)))
                       (setf (gethash session-id store) session-store))
          (getf (getf session-store sys-key) item-key)))))

(defun http-contact-service-start (&key interactor-fetch renderer-fetch (port 8080)
                                     (package-name (intern (package-name *package*) "KEYWORD"))
                                     public-prefixes public-fetch)
  "Serve a portal on PORT: its static files from its system's ui-browser/
   directory, /render/ through RENDERER-FETCH and /contact/ through
   INTERACTOR-FETCH, each with a session; and, under each of
   PUBLIC-PREFIXES, the answers of PUBLIC-FETCH, a function of the prefix
   and the rest of the path, with no session (SEED-D77).  Return two
   functions: one that stops the service, and one that restarts it."
  ;; (print (list :int interactor-fetch renderer-fetch))
  (let* ((root-path (asdf:system-relative-pathname package-name "./ui-browser/"))
	 (service (make-instance 'app))
         (static-path (lambda (path) (and (static-path-p path public-prefixes) path)))
	 (handler (clack:clackup (lack.builder:builder :session (:static :path static-path
                                                                         :root root-path)
			                               service)
                                 :port port :server :hunchentoot :address "0.0.0.0")))
    ;; A route's wildcard matches the empty rest too, so that one route
    ;; serves the prefix itself and the paths below it.
    (dolist (prefix public-prefixes)
      (setf (ningle:route service (concatenate 'string prefix "*") :method :GET)
            (public-handler public-prefixes public-fetch)))
    (setf (ningle:route service "/render/" :method :POST)
          (lambda (value)
            (let ((sid (get-cookie "lack.session")))
              (unless sid (let ((new-id (gensym "SSID")))
                            (set-cookie "lack.session" (list :value (string new-id)
                                                             :httponly t :samesite :strict))
                            (setf sid new-id
                                  (gethash sid (getf *request-env* :lack.session)) nil)))
              (funcall renderer-fetch value (of-session sid (getf *request-env* :lack.session)))))
          (ningle:route service "/contact/" :method :POST)
          (lambda (value)
            (let ((sid (get-cookie "lack.session")))
              (unless sid (let ((new-id (gensym "SSID")))
                            (set-cookie "lack.session" (list :value (string new-id)
                                                             :httponly t :samesite :strict))
                            (setf sid new-id
                                  (gethash sid (getf *request-env* :lack.session)) nil)))
              (funcall interactor-fetch value (of-session sid (getf *request-env* :lack.session))))))
    (values (lambda () (clack:stop handler)) ;; to stop
	    (lambda () (clack:stop handler)  ;; to restart
	      (clack:clackup (lack.builder:builder :session (:static :path static-path
                                                                     :root root-path)
			                           service)
			     :port port :server :hunchentoot :address "0.0.0.0")))))


;; (setf (ningle:route service "/" :accept '("text/html" "text/xml"))
;;       #'present-main-interface)
;; (setf (ningle:route service "/login" :method :POST)
;;       (lambda (params)
;;         ))
;; (setf (ningle:route service "/logout" :method :GET)
;;   (lambda (params)
;;     (handler-case
;;         (logout (present-login-interface (cons '("message" . "You are now logged out.") params))
;;     	    (present-login-interface (cons '("message" . "You are not logged in.") params)))
;;       (error (c)
;;         (format t "Caught a condition: ~&")
;;         (values (jonathan:to-json '(:|error| t))
;;     	    c)))))
;; (lambda (params)
;;   (let ((portal-sym (intern (string-upcase (rest (assoc :portal params))) "KEYWORD")))
;;     (handler-case
;;         (let* ((original-params params)
;;                (username (cdr (assoc "portal" params :test #'string=)))
;;                (password (cdr (assoc "branch" params :test #'string=))))
;;           (login (list :|username| username :|password| password)
;;       	   (redirect-to "/")
;;       	   (present-login-interface (cons '("message" . "Wrong username or password.")
;;       					  original-params))
;;       	   (present-login-interface (cons '("message" . "Wrong username or password.")
;;       					  original-params))))
;;       (error (c)
;;         (format t "Caught a condition: ~&")
;;         (values "error"
;;       	  c)))))
;; (setf (ningle:route service "/profile/" :method :GET)
;;       (lambda (params)
;;         ;; (handler-case
;;         ;;     (auth (:user)
;;         ;;           (with-open-stream (html-out (make-string-output-stream))
;;         ;;     	(with-html-output (html-out)
;;         ;;     	  (:html (:head (:meta :charset "utf-8")
;;         ;;     			(:meta :name "viewport" :content "width=device-width,initial-scale=1.0")
;;         ;;     			(:title "Selector Sounds")
;;         ;;     			(:link :rel "stylesheet" :href "./static/app.css"))
;;         ;;     		 (:body (:div :class "profile-editor"
;;         ;;     			      (:h2 "Edit User Data")
;;         ;;     			      (:form :action "/userdata/" :method "post"
;;         ;;     				     (:h4 "Original Password")
;;         ;;     				     (:input :type "password" :name :|oldpass|) (:br)
;;         ;;     				     (:h4 "New Password:")
;;         ;;     				     (:input :type "password" :name :|newpass|) (:br)
;;         ;;     				     (:h4 "New Password Again")
;;         ;;     				     (:input :type "password" :name :|newpass2|) (:br)
;;         ;;     				     (:input :class "sbutton" :type "submit" :value "Submit"))
;;         ;;     			      (:a :href "./" (:h2 "Go Back")))))
;;         ;;     	  (get-output-stream-string html-out)))
;;         ;;           (present-login-interface params))
;;         ;;   (error (c)
;;         ;;     (format t "Caught a condition: ~&")
;;         ;;     (values (jonathan:to-json '(:|error| t))
;;         ;;     	c)))
;;         ))
;; (setf (ningle:route service "/list/" :method :GET :accept "application/json")
;;       (lambda (params)
;;         (declare (ignore params))
;;         (handler-case
;;     	(with-open-stream (cmd-out (make-string-output-stream))
;;     	  (uiop:run-program (format nil "ls ~a/sound-records/"
;;     				    (asdf:system-relative-pathname *this-package-name* ""))
;;     			    :output cmd-out :ignore-error-status t)
;;     	  (let ((each-record (ppcre:split "[\\n]" (get-output-stream-string cmd-out))))
;;     	    (jonathan:to-json
;;     	     (let ((records-out
;;     		    (mapcar (lambda (item)
;;     			      (funcall (lambda (record)
;;     					 (append (list :date (first record))
;;     						 (list :ratings (getf (second record) :ratings)
;;     						       :max-ratings (getf (second record) :max-ratings)
;;     						       :genre (getf (second record) :genre)
;;     						       :comment (getf (second record) :comment)
;;     						       :uploader (getf (second record) :uploader))))
;;     				       (load-form-from-file
;;     					(asdf:system-relative-pathname
;;     					 *this-package-name* (concatenate 'string "sound-records/" item)))))
;;     			    each-record))
;;     		   (user-genres (or (if (member :admin (getf (gethash (user-name) *users*) :roles)) :all)
;;     				    (getf (gethash (user-name) *users*) :genres))))
;;     	       (loop :for r :in records-out
;;     		  :when (and (> (getf r :max-ratings) (length (getf r :ratings)))
;;     			     (not (string= (user-name) (getf r :uploader)))
;;     			     (loop :for rating :in (getf r :ratings)
;;     				:never (string= (getf rating :user) (user-name)))
;;     			     (or (eq :all user-genres)
;;     				 (member (intern (string-upcase (getf r :genre)) "KEYWORD")
;;     					 user-genres)))
;;     		  :collect r)))))
;;           (error (c)
;;     	(format t "Caught a condition: ~&")
;;     	(values (jonathan:to-json '(:|error| t))
;;     		c)))))
