;;;; test/helpers-client.lisp
;;;;
;;;; Shared infrastructure for the client tests: the suite hierarchy, the
;;;; views the jsdom tests run against, building the client, running Node,
;;;; and the test runners.

(in-package #:seed.client.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite client :description "All tests of Seed's browser client")

(def-suite client-build :in client
  :description "The tracked client is the one the current source builds")

(def-suite client-dom-slow :in client
  :description "The client's jsdom tests, run in Node (a subprocess; slow)")

(def-suite client-sources :in client
  :description "Downloading the browser's libraries, pinned and checked")

(def-suite client-public :in client
  :description "A portal's public faces, declared to its start controls, and the function that reaches their branches")

;;; -----------------------------------------------------------------------
;;; Locations
;;; -----------------------------------------------------------------------

(defun client-directory ()
  "test/client/, where the jsdom tests live."
  (asdf:system-relative-pathname :seed.client.test "client/"))

(defun fixtures-directory ()
  "test/client/fixtures/, where the views and the client are generated."
  (merge-pathnames "fixtures/" (client-directory)))

(defun tracked-client-path ()
  "The portal's tracked build of the client."
  (asdf:system-relative-pathname :seed.client.test
                                 "../portals/portal.demo1/ui-browser/build/int.js"))

;;; -----------------------------------------------------------------------
;;; The views
;;; -----------------------------------------------------------------------

(defmacro dx (specs &rest form)
  "The dx macro, as branch code writes it."
  `(seed.modulate::dx ,specs ,@form))

(defmacro in-cms (&body body)
  "Run BODY as if within the demo.access system's :cms branch function."
  `(let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms))
         (seed.generate:*reported-state* nil))
     ,@body))

(defun article-form (&key (record 3) (title "Old title"))
  "The article form of SEED-0015's sketch: a title and a body editor in the
   :article collection, and a status in the nested :meta collection with its
   own update control."
  (dx (:as :article-form :by :collecting :name :article :record record)
      (dx (:as :editing)
          (dx (:by :entering :name :title) title)
          (dx (:as :markdown :by :provision-text :name :body) (list :demo.access :cms)))
      (dx (:as :properties :by :collecting :name :meta)
          (dx (:by :choosing :name :status) "draft")
          (make-control :update-meta "Update" :submitting t))
      (make-control :save "Save" :submitting t :args (list :index 3))
      (make-control :back "Back")))

(defun tag-form ()
  "A form whose nested :meta collection holds the list field :tags, which
   can gain and lose items, with its own update control."
  (dx (:as :article-form :by :collecting :name :article :record 3)
      (dx (:by :entering :name :title) "Old title")
      (dx (:as :properties :by :collecting :name :meta)
          (dx (:by :extending :reducing :name :tags :label "Tags") (list "news" "lisp"))
          (make-control :update-meta "Update" :submitting t))
      (make-control :save "Save" :submitting t :args (list :index 3))))

(defun render-view (tree)
  "TREE rendered for the web, as an HTML string."
  (seed.modulate:render (make-instance 'seed.modulate::uim-web) tree))

(defun view-after (form-fn envelope)
  "The form FORM-FN builds, as rendered after its client sent ENVELOPE:
   through the envelope adapter, with a session of its own."
  (let ((store (make-hash-table :test #'equal)))
    (funcall (adapt-envelope (lambda (state) (declare (ignore state)) (funcall form-fn)))
             (lambda (system key &rest value)
               (if value
                   (setf (gethash (list system key) store) (first value))
                   (gethash (list system key) store)))
             envelope)
    (render-view (funcall form-fn))))

(defun sortable-page (&key layout)
  "A page holding a sortable sequence of three tools, named tools, with
   LAYOUT, and a control."
  (dx (:as :page)
      (construct (append (and layout (list :as layout)) '(:by :sorting :name :tools))
                 (list (dx (:name :hammer) "Hammer")
                       (dx (:name :screwdriver) "Screwdriver")
                       (dx (:name :wrench) "Wrench")))
      (make-control :back "Back")))

(defun sortable-tag-form ()
  "The tag form with a sortable list field of three tags."
  (dx (:as :article-form :by :collecting :name :article :record 3)
      (dx (:by :entering :name :title) "Old title")
      (dx (:as :properties :by :collecting :name :meta)
          (dx (:by :sorting :extending :reducing :name :tags :label "Tags")
              (list "news" "lisp" "code"))
          (make-control :update-meta "Update" :submitting t))))

(defun client-views ()
  "The views the jsdom tests run against, rendered by modulate2 within the
   CMS branch's context, each in a context of its own, as a hash table of
   name to HTML: \"placed\" carries the place a session stored, its point in
   the title field's edit mode; \"tagsAdded\" is the tag form after an
   item was added, with no place stored; \"linked\" holds a link; and
   \"sortable\", \"sortableRow\" and \"sortableTags\" hold sortable
   sequences, vertical, horizontal and a list field; \"operation\" holds a
   control running an operation in the client; and \"chart\" holds a
   chart's widget, beside a field."
  (let ((views (make-hash-table :test #'equal)))
    (flet ((view (name fn)
             (setf (gethash name views) (in-cms (funcall fn)))))
      (view "form" (lambda () (render-view (article-form))))
      (view "login" (lambda ()
                      (render-view (dx (:as :page)
                                       (dx (:by :entering (:submitting :action :login) :name :key) "")))))
      (view "bank" (lambda ()
                     (render-view (dx (:as :controls) (make-control :save "Save" :submitting :article)))))
      (view "emptyBank" (lambda ()
                          (render-view (dx (:as :controls)
                                           (make-control :save "Save" :submitting :nowhere)))))
      (view "placed" (lambda ()
                       (view-after #'article-form
                                   "{\"action\":null,\"args\":{},\"target\":null,\"collection\":null,
                                     \"fields\":{},\"drafts\":{\"title\":\"Unsaved\"},
                                     \"focus\":\"@0/#0/title\",\"visited\":{\"@0\":\"#0\",\"@0/#0\":\"title\"},
                                     \"modes\":[\"field-editing\"],\"state\":{}}")))
      (view "tags" (lambda () (render-view (tag-form))))
      ;; The chart's renderer is its add-on's, which the client's tests do
      ;; not load; a stand-in renders the element its component fills.
      (view "chart" (lambda ()
                      (let ((seed.modulate2::*renderers* (copy-list seed.modulate2::*renderers*)))
                        (define-renderer :provision-chart ((medium seed.modulate::uim-web) m)
                          :rank 20
                          :test (eq :provision-chart (provisioning-modality (mfn-by m)))
                          `(:div :class "mfn-provision provision-chart" :x-data "seedChart"
                                 :aria-label ,(mfn-label m)))
                        (render-view (dx (:as :page)
                                         (dx (:as :chart :by :provision-chart :label "Chart")
                                             (list :demo.access :cms))
                                         (dx (:by :entering :name :key) ""))))))
      (view "operation" (lambda ()
                          (render-view (dx (:as :controls)
                                           (make-control :run "Run" :operation '(:test :run "x" :next))))))
      (view "slashed" (lambda ()
                        (render-view (dx (:as :page)
                                         (dx (:as :row :record "AC/DC") (make-control :edit "edit"))
                                         (dx (:as :row :record "100%") (make-control :edit "edit"))
                                         (dx (:as :row :record "B") (make-control :edit "edit"))))))
      (view "sortable" (lambda () (render-view (sortable-page))))
      (view "sortableRow" (lambda () (render-view (sortable-page :layout '(:layout :horizontal :even)))))
      (view "sortableTags" (lambda () (render-view (sortable-tag-form))))
      (view "linked" (lambda ()
                       (render-view (dx (:as :page)
                                        (dx (:by :linking :name :public :label "The public page")
                                            "/wiki/seed")
                                        (make-control :back "Back")))))
      (view "tagsAdded" (lambda ()
                          (view-after #'tag-form
                                      "{\"action\":null,\"args\":{},\"target\":null,\"collection\":null,
                                        \"fields\":{},\"drafts\":{},\"focus\":null,\"state\":{},
                                        \"list\":{\"field\":\"tags\",\"op\":\"extend\",\"item\":\"rust\"}}"))))
    views))

;;; -----------------------------------------------------------------------
;;; The client
;;; -----------------------------------------------------------------------

(defun build-client ()
  "The client, int.js, as the current source builds it."
  (with-output-to-string (stream)
    (pla.browser.maple::build-script-misc stream)))

(defun tracked-editor-interface-path ()
  "The CodeMirror interface's tracked cm-app.js, from which its bundle is
   built."
  (asdf:system-relative-pathname
   :seed.client.test "../portals/portal.demo1/ui-browser/npm-interfaces/codemirror/cm-app.js"))

(defun build-editor-interface ()
  "The CodeMirror interface's cm-app.js, as the current source builds it."
  (with-output-to-string (stream)
    (pla.browser.maple::build-script-cmirror stream)))

(defun build-page ()
  "The portal's index.html, as the current source builds it."
  (with-output-to-string (stream)
    (pla.browser.maple::build-static-page stream :portal.demo1)))

(defun page-attribute (page name)
  "The value of the first attribute NAME in PAGE, an HTML string as
   Spinneret writes it, with its character references decoded; or NIL."
  (let* ((key (format nil " ~a=\"" name))
         (start (search key page))
         (end (and start (position #\" page :start (+ start (length key))))))
    (when end
      (let ((value (subseq page (+ start (length key)) end)))
        (loop :for (reference . char) :in '(("&quot;" . "\"") ("&#39;" . "'") ("&lt;" . "<")
                                            ("&gt;" . ">") ("&amp;" . "&"))
              :do (setf value (cl-ppcre:regex-replace-all reference value char)))
        value))))

(defun write-fixtures ()
  "Render the views, build the client and write the keyboard's manifest, as
   the page carries it on #main, into test/client/fixtures/, for the jsdom
   tests."
  (let ((directory (fixtures-directory)))
    (ensure-directories-exist directory)
    (with-open-file (out (merge-pathnames "views.json" directory)
                         :direction :output :if-exists :supersede)
      (com.inuoe.jzon:stringify (client-views) :stream out))
    (with-open-file (out (merge-pathnames "int.js" directory)
                         :direction :output :if-exists :supersede)
      (write-string (build-client) out))
    (with-open-file (out (merge-pathnames "keys.json" directory)
                         :direction :output :if-exists :supersede)
      (write-string (pla.browser.maple::browser-keys-json) out))
    directory))

(defparameter *node-timeout* 300
  "How many seconds the jsdom tests may run before they are stopped.")

(defun run-node-tests ()
  "Run the jsdom tests in Node, stopping them if they run longer than
   *NODE-TIMEOUT* seconds.  Return two values: true if they pass, and Node's
   report, or an explanation when Node or jsdom is missing or the tests
   overran."
  (cond ((not (probe-file (merge-pathnames "node_modules/jsdom/package.json"
                                           (client-directory))))
         (values nil (format nil "jsdom is not installed: run `npm install` in ~a"
                             (uiop:native-namestring (client-directory)))))
        (t
         (uiop:with-temporary-file (:pathname report :keep nil)
           (handler-case
               (let ((process (uiop:launch-program (list "node" "--test" "client.test.js")
                                                   :directory (client-directory)
                                                   :output report :if-output-exists :supersede
                                                   :error-output :output))
                     (deadline (+ (get-universal-time) *node-timeout*)))
                 (unwind-protect
                      (progn
                        (loop :while (and (uiop:process-alive-p process)
                                          (< (get-universal-time) deadline))
                              :do (sleep 0.2))
                        (if (uiop:process-alive-p process)
                            (values nil (format nil "The jsdom tests ran longer than ~d seconds, and ~
                                                     were stopped.~%~a"
                                                *node-timeout* (uiop:read-file-string report)))
                            (values (zerop (uiop:wait-process process))
                                    (uiop:read-file-string report))))
                   (when (uiop:process-alive-p process)
                     (uiop:terminate-process process :urgent t)
                     (uiop:wait-process process))))
             (error (condition)
               (values nil (format nil "Node could not be run (is node on the PATH?): ~a"
                                   condition))))))))

;;; -----------------------------------------------------------------------
;;; The browser's libraries
;;; -----------------------------------------------------------------------

(defun octets (string)
  "STRING's characters as octets, standing for a library's content."
  (map '(vector (unsigned-byte 8)) #'char-code string))

(defun octets-sha256 (octets)
  "The SHA-256 digest of OCTETS, in lowercase hexadecimal."
  (ironclad:byte-array-to-hex-string (ironclad:digest-sequence :sha256 octets)))

(defun read-octets (pathname)
  "The content of the file at PATHNAME, as octets."
  (with-open-file (in pathname :element-type '(unsigned-byte 8))
    (let ((octets (make-array (file-length in) :element-type '(unsigned-byte 8))))
      (read-sequence octets in)
      octets)))

(defun write-octets (pathname octets)
  "Write OCTETS to the file at PATHNAME, creating its directory."
  (ensure-directories-exist pathname)
  (with-open-file (out pathname :element-type '(unsigned-byte 8) :direction :output
                                :if-exists :supersede)
    (write-sequence octets out)))

(defun test-sources ()
  "Two entries in the form of the browser's libraries: one written under
   its address's file name, one under a name of its own."
  `((:alpha "https://example.org/alpha@1.0.0/alpha.js" :sha256 ,(octets-sha256 (octets "alpha")))
    (:beta "https://example.org/beta@2.0.0/beta.css" :file "beta-local.css"
           :sha256 ,(octets-sha256 (octets "beta")))))

(defun fetch-counter (octets)
  "A fetching function that returns OCTETS for any address, and counts its
   calls; called with :COUNT, it returns the count."
  (let ((count 0))
    (lambda (address)
      (if (eq address :count)
          count
          (progn (incf count) (copy-seq octets))))))

(defmacro with-source-root ((root) &body body)
  "Run BODY with ROOT bound to a fresh temporary directory, standing for a
   portal's directory, which is emptied before BODY and deleted afterwards.
   Its name is drawn from a random state seeded afresh, so that runs in
   fresh images, or at once, do not share a directory."
  `(let ((,root (uiop:ensure-directory-pathname
                 (merge-pathnames (format nil "seed-sources-~36r/"
                                          (random (expt 36 8) (make-random-state t)))
                                  (uiop:temporary-directory)))))
     (uiop:delete-directory-tree ,root :validate t :if-does-not-exist :ignore)
     (ensure-directories-exist ,root)
     (unwind-protect (progn ,@body)
       (uiop:delete-directory-tree ,root :validate t :if-does-not-exist :ignore))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests (&key skip-slow)
  "Run every client test, or, with SKIP-SLOW, those that do not run Node.
   Returns T if all pass."
  (let ((results (if skip-slow
                     (append (fiveam:run 'client-build) (fiveam:run 'client-sources))
                     (fiveam:run 'client))))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.client.test))
                  (string (find-symbol (string-upcase name) :seed.client.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.client.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
