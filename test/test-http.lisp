;;;; test/test-http.lisp
;;;;
;;;; Tests of the HTTP contact's public route (SEED-D77): the portal declares
;;;; URL prefixes, each served by a system's branch with no session; a
;;;; declared prefix is not served as static files; a face's answer — HTML,
;;;; or a body with its content type — becomes the response, and no answer a
;;;; 404.  The first suite is pure; the second starts the service on a free
;;;; port, makes requests over loopback, and stops it.

(in-package #:seed.contact.http.test)

(in-suite http-public)

(def-test a-declared-prefix-claims-its-paths ()
  "A path is claimed by the declared prefix it begins with, and by no other."
  (let ((prefixes '("/wiki/" "/blog/")))
    (is (string= "/wiki/" (public-prefix-of "/wiki/seed" prefixes)))
    (is (string= "/wiki/" (public-prefix-of "/wiki/" prefixes)))
    (is (string= "/blog/" (public-prefix-of "/blog/2026/news" prefixes)))
    (is (null (public-prefix-of "/wiki" prefixes)))
    (is (null (public-prefix-of "/wikis/x" prefixes)))
    (is (null (public-prefix-of "/index.html" prefixes)))))

(def-test declared-prefixes-are-not-static ()
  "Static serving passes by the paths a declared prefix claims, as it
   passes by the portal's own routes, and serves the rest."
  (let ((prefixes '("/wiki/")))
    (is-false (static-path-p "/wiki/seed" prefixes))
    (is-false (static-path-p "/wiki/" prefixes))
    (is-false (static-path-p "/render/" prefixes))
    (is-false (static-path-p "/contact/" prefixes))
    (is-true (static-path-p "/index.html" prefixes))
    (is-true (static-path-p "/build/int.js" prefixes))))

(def-test html-answers-are-pages ()
  "A face's answer given as a string is an HTML page, with status 200."
  (multiple-value-bind (status headers body) (public-response "<p>Hi</p>")
    (is (= 200 status))
    (assert-that headers (has-plist-entries :content-type "text/html; charset=utf-8"))
    (is (string= "<p>Hi</p>" body))))

(def-test answers-may-give-their-content-type-and-status ()
  "A face's answer given as a plist names its body, its content type, and,
   if not 200, its status."
  (multiple-value-bind (status headers body)
      (public-response '(:body "p {}" :content-type "text/css"))
    (is (= 200 status))
    (assert-that headers (has-plist-entries :content-type "text/css"))
    (is (string= "p {}" body)))
  (is (= 410 (public-response '(:body "Gone" :status 410)))))

(def-test no-answer-is-not-found ()
  "A face that answers nothing gives a 404, with a short page saying so."
  (multiple-value-bind (status headers body) (public-response nil)
    (is (= 404 status))
    (assert-that headers (has-plist-entries :content-type "text/html; charset=utf-8"))
    (is (search "not found" (string-downcase body)))))

(def-test run-suite-rejects-unknown-names (:suite http)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))

(in-suite http-public-slow)

(def-test the-face-answers-its-prefix ()
  "Under a declared prefix, the face's answers are served: the index at
   the prefix itself, a page below it, and a stylesheet with its content
   type; each call names the prefix and the path after it."
  (with-running-service (port)
    (multiple-value-bind (body status headers) (http-get port "/face/")
      (is (= 200 status))
      (is (search "The index" body))
      (is (search "text/html" (gethash "content-type" headers))))
    (is (search "The page Seed" (http-get port "/face/seed")))
    (multiple-value-bind (body status headers) (http-get port "/face/face.css")
      (is (= 200 status))
      (is (search "navy" body))
      (is (search "text/css" (gethash "content-type" headers))))
    (assert-that (reverse *face-calls*)
                 (contains '("/face/" "") '("/face/" "seed") '("/face/" "face.css")))))

(def-test the-path-is-decoded-for-the-face ()
  "The path after the prefix reaches the face percent-decoded, as UTF-8,
   and without the request's query."
  (with-running-service (port)
    (is (search "A decoded path" (http-get port "/face/ac%2Fdc%20%C3%A9")))
    (is (search "The page Seed" (http-get port "/face/seed?from=index")))))

(def-test an-unanswered-path-is-not-found ()
  "A path under the prefix the face does not answer gives a 404."
  (with-running-service (port)
    (is (= 404 (http-status port "/face/nowhere")))))

(def-test other-paths-are-served-as-before ()
  "Paths outside the declared prefixes are served as before: the portal's
   static files, and not the face."
  (with-running-service (port)
    (multiple-value-bind (body status) (http-get port "/index.html")
      (is (= 200 status))
      (is (search "data-seed-keys" body)))
    (is (= 404 (http-status port "/elsewhere/seed")))
    (is (null *face-calls*))))
