;;;; test/test-sources.lisp
;;;;
;;;; Tests of retrieve-flat-source, which downloads the browser libraries a
;;;; portal joins into ext.js and ext.css, each pinned to a version and
;;;; checked against its SHA-256 digest (SEED-D89).  The fetching function
;;;; is supplied, so that no test touches the network, and files are
;;;; written under a temporary directory of the test's own.

(in-package #:seed.client.test)

(in-suite client-sources)

(def-test source-fetched-when-digest-matches ()
  "A library not yet present is fetched and written, as octets, at its
   file's pathname under the portal's directory, and its path returned."
  (with-source-root (root)
    (let* ((fetches (fetch-counter (octets "alpha")))
           (path (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                                       :fetch fetches :root root)))
      (is (equal "./static/alpha.js" path))
      (is (= 1 (funcall fetches :count)))
      (is (equalp (octets "alpha") (read-octets (merge-pathnames "static/alpha.js" root)))))))

(def-test source-named-by-its-entry ()
  "An entry may name the file it is written to, apart from its address."
  (with-source-root (root)
    (is (equal "./static/beta-local.css"
               (retrieve-flat-source :beta *package* (test-sources) "./static/"
                                     :fetch (fetch-counter (octets "beta")) :root root)))
    (is (probe-file (merge-pathnames "static/beta-local.css" root)))))

(def-test source-rejected-when-digest-differs ()
  "Fetched octets whose digest is not the entry's signal an error, and
   nothing is written."
  (with-source-root (root)
    (signals pla.browser.common:flat-source-mismatch
      (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                            :fetch (fetch-counter (octets "tampered")) :root root))
    (is (null (probe-file (merge-pathnames "static/alpha.js" root))))))

(def-test source-present-is-not-fetched ()
  "A library already present with the entry's digest is used as it is,
   and nothing is fetched."
  (with-source-root (root)
    (write-octets (merge-pathnames "static/alpha.js" root) (octets "alpha"))
    (let ((fetches (fetch-counter (octets "alpha"))))
      (is (equal "./static/alpha.js"
                 (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                                       :fetch fetches :root root)))
      (is (zerop (funcall fetches :count))))))

(def-test source-found-where-it-is-written ()
  "A library is looked for at the pathname it is written to, under the
   portal's directory, whatever the current directory: a second retrieval,
   from another directory, fetches nothing."
  (with-source-root (root)
    (let ((fetches (fetch-counter (octets "alpha"))))
      (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                            :fetch fetches :root root)
      (let ((*default-pathname-defaults* (uiop:temporary-directory)))
        (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                              :fetch fetches :root root))
      (is (= 1 (funcall fetches :count))))))

(def-test source-present-with-wrong-digest-is-refused ()
  "A library present whose digest is not the entry's signals an error,
   with a restart that fetches it again, checked, and one that uses it as
   it is."
  (with-source-root (root)
    (let ((file (merge-pathnames "static/alpha.js" root))
          (fetches (fetch-counter (octets "alpha"))))
      (write-octets file (octets "stale"))
      (signals pla.browser.common:flat-source-mismatch
        (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                              :fetch fetches :root root))
      (handler-bind ((pla.browser.common:flat-source-mismatch
                       (lambda (condition)
                         (declare (ignore condition))
                         (invoke-restart 'pla.browser.common:fetch-again))))
        (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                              :fetch fetches :root root))
      (is (= 1 (funcall fetches :count)))
      (is (equalp (octets "alpha") (read-octets file)))
      (write-octets file (octets "stale"))
      (handler-bind ((pla.browser.common:flat-source-mismatch
                       (lambda (condition)
                         (declare (ignore condition))
                         (invoke-restart 'pla.browser.common:use-anyway))))
        (is (equal "./static/alpha.js"
                   (retrieve-flat-source :alpha *package* (test-sources) "./static/"
                                         :fetch fetches :root root))))
      (is (= 1 (funcall fetches :count)))
      (is (equalp (octets "stale") (read-octets file))))))

(def-test sources-retrieved-as-a-list ()
  "A list of keys retrieves each library, returning their paths in order."
  (with-source-root (root)
    (assert-that (retrieve-flat-source '(:alpha :beta) *package* (test-sources) "./static/"
                                       :fetch (lambda (address)
                                                (octets (if (search "alpha" address) "alpha" "beta")))
                                       :root root)
                 (contains "./static/alpha.js" "./static/beta-local.css"))))

(def-test source-entry-without-digest-is-refused ()
  "An entry that names no digest is an error: no library is used
   unchecked."
  (with-source-root (root)
    (signals error
      (retrieve-flat-source :gamma *package*
                            '((:gamma "https://example.org/gamma@1.0.0/gamma.js"))
                            "./static/" :fetch (fetch-counter (octets "gamma")) :root root))))

(def-test portal-sources-are-pinned ()
  "Each of the browser's libraries names an address with a version or a
   commit in it, and a SHA-256 digest of 64 hexadecimal digits."
  (dolist (entry pla.browser.maple:*flat-sources*)
    (destructuring-bind (key address &key sha256 &allow-other-keys) entry
      (is (stringp sha256) "~s names no digest" key)
      (is (and (stringp sha256) (= 64 (length sha256))
               (every (lambda (char) (digit-char-p char 16)) sha256))
          "~s's digest is not 64 hexadecimal digits" key)
      (is (cl-ppcre:scan "@[0-9]|/[0-9]+\\.[0-9]+\\.[0-9]+/|/[0-9a-f]{40}/" address)
          "~s's address names no version: ~a" key address))))

(def-test tracked-sources-match-their-digests ()
  "The libraries the repository tracks in the portal's static directory
   have the digests their entries name."
  (dolist (key '(:htmx :alpine :mousetrap :dygraph))
    (destructuring-bind (address &key file sha256 &allow-other-keys)
        (rest (assoc key pla.browser.maple:*flat-sources*))
      (let ((pathname (asdf:system-relative-pathname
                       :portal.demo1 (format nil "ui-browser/static/~a"
                                             (or file (subseq address (1+ (position #\/ address
                                                                                    :from-end t))))))))
        (is (string-equal sha256 (octets-sha256 (read-octets pathname)))
            "~a does not have ~s's digest" pathname key)))))

(def-test run-suite-rejects-unknown-names (:suite client)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
