;;;; pla.browser.common.lisp

(in-package #:pla.browser.common)

(defmacro write-to-file (stream package path &body clauses)
  `(with-open-file (,stream (print (asdf:system-relative-pathname (intern (package-name ,package) "KEYWORD")
                                                           ,path))
			    :direction :output :if-exists :supersede :if-does-not-exist :create)
     ,@clauses))

(defun concat-files (out-stream package &rest in-paths)
  (print (list :out out-stream in-paths))
  (loop :for path :in in-paths
        :do (with-open-file (input (asdf:system-relative-pathname (intern (string (package-name package))
                                                                          "KEYWORD")
                                                                  path)
                                   :direction :input)
              (loop :for char := (read-char input nil :eof) :until (eq :eof char)
                    :do (write-char char out-stream))
              (princ #\Newline out-stream)))
    :complete)

(defmacro gen-provision (name &body forms)
  (proclaim (list 'special name))
  `(setf (symbol-function ',name)
         (lambda (&rest keys)
           ,(cons 'progn (loop :for form :in forms :collect (destructuring-bind (key &rest action) form
                                                              `(when (or (not keys) (member ,key keys))
                                                                 ,@action)))))))

;;; The browser's libraries, which a portal joins into its ext.js and
;;; ext.css, are downloaded once, each pinned to a version and checked
;;; against its SHA-256 digest (SEED-D89).  An entry of a list of sources is
;;; (KEY ADDRESS &key FILE SHA256): the address names a version, FILE the
;;; name the library is written under, if not its address's, and SHA256 the
;;; digest of its octets.

(define-condition flat-source-mismatch (error)
  ((key :initarg :key :reader flat-source-mismatch-key)
   (place :initarg :place :reader flat-source-mismatch-place)
   (expected :initarg :expected :reader flat-source-mismatch-expected)
   (actual :initarg :actual :reader flat-source-mismatch-actual))
  (:report (lambda (condition stream)
             (format stream "The library ~s at ~a has the SHA-256 digest ~a, not ~a."
                     (flat-source-mismatch-key condition) (flat-source-mismatch-place condition)
                     (flat-source-mismatch-actual condition)
                     (flat-source-mismatch-expected condition))))
  (:documentation "A library, fetched or found, whose digest is not its entry's."))

(defun fetch-octets (address)
  "The octets ADDRESS serves, undecoded."
  (coerce (dex:get address :force-binary t) '(vector (unsigned-byte 8))))

(defun octets-sha256 (octets)
  "The SHA-256 digest of OCTETS, in lowercase hexadecimal."
  (ironclad:byte-array-to-hex-string
   (ironclad:digest-sequence :sha256 (coerce octets '(simple-array (unsigned-byte 8) (*))))))

(defun file-octets (pathname)
  (with-open-file (in pathname :element-type '(unsigned-byte 8))
    (let ((octets (make-array (file-length in) :element-type '(unsigned-byte 8))))
      (read-sequence octets in)
      octets)))

(defun retrieve-flat-source (symbol package sources path &key (fetch #'fetch-octets) root)
  "Make the library SOURCES names by SYMBOL, a key, present under PATH, a
   directory relative to the portal's, and return its file's path relative
   to the portal, as a string; or, for a list of keys, their paths.  The
   portal's directory is ROOT, or else that of the system PACKAGE is named
   for, and the library is looked for where it is written, whatever the
   current directory.  A library present with its entry's digest is used as
   it is; one absent is fetched with FETCH, a function of an address
   returning octets, and written once its digest is checked.  A digest that
   is not the entry's signals FLAT-SOURCE-MISMATCH, with the restarts
   FETCH-AGAIN, to fetch the library again and check it, and USE-ANYWAY, to
   use it as it is."
  (if (listp symbol)
      (loop :for item :in symbol
            :collect (retrieve-flat-source item package sources path :fetch fetch :root root))
      (destructuring-bind (address &key file sha256 &allow-other-keys)
          (or (rest (assoc symbol sources))
              (error "No library is named ~s." symbol))
        (unless sha256
          (error "The library ~s names no SHA-256 digest to check it against." symbol))
        (let* ((relative (format nil "~a~:[/~;~]~a" path
                                 (and (plusp (length path)) (char= #\/ (char path (1- (length path)))))
                                 (or file (first (last (cl-ppcre:split "/" address))))))
               (pathname (uiop:subpathname (or root (asdf:system-relative-pathname
                                                     (intern (package-name package) "KEYWORD") ""))
                                           relative)))
          (labels ((digest-of (octets)
                     (octets-sha256 octets))
                   (refuse (octets place)
                     (error 'flat-source-mismatch :key symbol :place place
                                                  :expected sha256 :actual (digest-of octets)))
                   (write-file (octets)
                     (ensure-directories-exist pathname)
                     (with-open-file (out pathname :direction :output :element-type '(unsigned-byte 8)
                                                   :if-exists :supersede :if-does-not-exist :create)
                       (write-sequence octets out)))
                   (fetch-and-write ()
                     (let ((octets (funcall fetch address)))
                       (if (string-equal sha256 (digest-of octets))
                           (write-file octets)
                           (restart-case (refuse octets address)
                             (fetch-again ()
                               :report "Fetch the library again, and check it."
                               (fetch-and-write))
                             (use-anyway ()
                               :report "Write and use the library as it was fetched."
                               (write-file octets))))))
                   (check-present ()
                     (let ((octets (file-octets pathname)))
                       (unless (string-equal sha256 (digest-of octets))
                         (restart-case (refuse octets pathname)
                           (fetch-again ()
                             :report "Fetch the library again, and check it."
                             (fetch-and-write))
                           (use-anyway ()
                             :report "Use the library present as it is."
                             nil))))))
            (if (probe-file pathname)
                (check-present)
                (fetch-and-write))
            relative)))))

(defmacro create-js-collection (name)
  `(progn (proclaim '(special ,name))
          (setf ,name nil)))

(defmacro enter-js-element (collection key &body value)
  `(setf (getf ,collection ,key) (quote ,(first value))))

(defpsmacro log (&rest items)
  (list 'chain 'console (cons 'log items)))

;;; Add-ons' client assets (SEED-O127).  An add-on declares what its part of
;;; the browser's client needs: libraries, as entries of a list of sources
;;; pinned as above, and scripts, as functions writing their JavaScript.  A
;;; portal gathers the assets of the add-ons it has loaded when it builds its
;;; client, joining the libraries and the scripts into its ext.js.

(defvar *client-assets* nil
  "The client assets add-ons declare, in the order they were declared: each
   a list of the add-on's name, the libraries it needs, as entries of a list
   of sources, its scripts, as functions of no arguments each returning a
   script as text, and the names of its modes of the keymapping
   architecture.")

(defun declare-client-assets (name &key flat-sources scripts keymodes)
  "Declare the client assets of the add-on NAME, a keyword: FLAT-SOURCES,
   entries of a list of sources (KEY ADDRESS &key FILE SHA256), each pinned
   by its digest; SCRIPTS, functions of no arguments each returning a
   script as text; and KEYMODES, the names of the modes it defines in the
   keymapping architecture (SEED-0017), for the page's manifest of modes
   to carry (SEED-D143).  Declaring NAME again replaces its assets."
  (setf *client-assets*
        (append (remove name *client-assets* :key #'first)
                (list (list name flat-sources scripts keymodes))))
  name)

(defun client-asset-sources ()
  "The entries of the libraries every add-on declares, in order."
  (loop :for (nil flat-sources) :in *client-assets* :append flat-sources))

(defun client-asset-keymodes ()
  "The names of the modes every add-on declares, in order."
  (loop :for (nil nil nil keymodes) :in *client-assets* :append keymodes))

(defun client-asset-scripts ()
  "The scripts every add-on declares, joined in order, each on lines of its
   own."
  (with-output-to-string (out)
    (loop :for (nil nil scripts) :in *client-assets*
          :do (dolist (script scripts)
                (write-string (funcall script) out)
                (terpri out)))))
