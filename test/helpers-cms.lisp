;;;; test/helpers-cms.lisp
;;;;
;;;; Shared infrastructure for the CMS tests: the suite hierarchy, a fresh
;;;; blog per test, a stand-in session, calling the branch, envelopes, the
;;;; rendered trees, and the test runners.

(in-package #:seed.cms.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite cms :description "All tests of the Classic CMS branch")

(def-suite cms-list    :in cms :description "The article list")
(def-suite cms-actions :in cms :description "The branch's actions and the edit index")
(def-suite cms-create  :in cms :description "Creating an article through the article form")
(def-suite cms-edit    :in cms :description "Editing an article through the article form")
(def-suite cms-meta    :in cms :description "The metadata panel: an article's categories and properties")
(def-suite cms-navigation :in cms :description "The CMS's views in the navigation projection")
(def-suite cms-wiki :in cms
  :description "The wiki demo's store: pages written, published and listed through one access layer, their addresses, and the sample pages")
(def-suite cms-wiki-authoring :in cms
  :description "The wiki demo's authoring branch: its list of pages, and pages created and edited through one form, by anchor")
(def-suite cms-wiki-publishing :in cms
  :description "Publishing the wiki demo's pages, and the links to pages not yet written shown to their authors")
(def-suite cms-catalog :in cms
  :description "The Philo catalog's demonstrations, and its sortable tools, moved in a copy of the catalog file")
(def-suite cms-wiki-links :in cms
  :description "Links from the wiki demo's authoring branch to its public pages")
(def-suite cms-wiki-public :in cms
  :description "The wiki demo's public face, as a function: its pages, links, backlinks, index, frame and stylesheet")

;;; -----------------------------------------------------------------------
;;; Fixtures
;;; -----------------------------------------------------------------------

(defvar *editor* nil
  "An editor account on the test blog, which may delete articles.")

(defmacro with-clean-blog (&body body)
  "Run BODY against a fresh, in-memory blog with a writer as the CMS's
   default account and an editor in *EDITOR*.  Classic's reports to standard
   output are discarded."
  `(let* ((*standard-output* (make-broadcast-stream))
          (demo.access:*blog* (classic.models.common:make-blog
                               :name "Test Blog" :authority "seed-test.local"))
          (demo.access:*default-account* (classic.models.common:create-account
                                          demo.access:*blog*
                                          :name "Test Writer" :role :writer))
          (*editor* (classic.models.common:create-account
                     demo.access:*blog* :name "Test Editor" :role :editor)))
     ,@body))

(defmacro with-clean-wiki (&body body)
  "Run BODY against a fresh, empty, in-memory wiki, with an editor as the
   wiki's account.  Classic's reports to standard output are not discarded:
   the access layer is to silence them itself."
  `(let* ((demo.access:*wiki* (classic.models.common:make-wiki
                               :name "Test Wiki" :authority "seed-test.local"))
          (demo.access:*wiki-account* (let ((*standard-output* (make-broadcast-stream)))
                                        (classic.models.common:create-account
                                         demo.access:*wiki* :name "Test Editor"
                                                            :role :editor))))
     ,@body))

(defun call-wiki (session input)
  "Call the wiki's branch, as the portal does, with SESSION and INPUT."
  (seed.branch.demo.access::grow :demo.access :wiki session input))

(defun wiki-reported (session key)
  "The wiki branch's reported KEY — :drafts or :errors — in SESSION."
  (getf (getf (session-value session :seed-reported) :wiki) key))

(defun write-test-page (title &optional (body "Body"))
  "Write a draft to the test wiki, as its account."
  (demo.access:write-wiki-page title body))

(defun publish-test-page (title &optional (body "Body"))
  "Write a page to the test wiki and publish it, as its account."
  (write-test-page title body)
  (demo.access:publish-wiki-page title))

(defun public-document (path)
  "The public face's document for PATH, the rest of a /wiki/ address, as a
   Spinneret tree, or NIL."
  (demo.access:wiki-public-document path))

(defun public-answer (path)
  "The public face's answer for PATH, as the HTTP contact receives it."
  (demo.access:wiki-public-answer path))

(defun tagged (tag)
  "A predicate of a Spinneret node: whether it is a TAG element."
  (lambda (node) (eq tag (tree-tag node))))

(defun classed (class)
  "A predicate of a Spinneret node: whether its class is CLASS."
  (lambda (node) (equal class (tree-attr node :class))))

(defun link-pairs (tree)
  "The (text href) of each link in TREE, in order."
  (mapcar (lambda (a) (list (tree-text a) (tree-attr a :href)))
          (find-trees tree (tagged :a))))

(defun open-page-edit (session anchor)
  "Open the wiki's edit view for the page ANCHOR names."
  (call-wiki session (envelope :action "edit" :args `(("anchor" . ,anchor)))))

(defun submit-page (session action fields &optional anchor)
  "Submit the page form with ACTION, \"create\" or \"save\", and FIELDS, an
   alist, for the page ANCHOR names when saving."
  (call-wiki session (envelope :action action :collection "page"
                               :args (and anchor `(("anchor" . ,anchor)))
                               :fields fields)))

(defun publish-page-control (tree)
  "The Publish control of a rendered TREE, or NIL."
  (first-tree tree (lambda (n) (equal "publish" (tree-attr n :data-action)))))

(defun page-titles (pages)
  "The titles of PAGES, in their order."
  (mapcar #'classic.schema.alpha:headline pages))

(defun make-session ()
  "A stand-in for a session's state function, of (system key &rest value),
   holding a web medium as the portal's session does."
  (let ((store (make-hash-table :test #'equal)))
    (setf (gethash (list nil :medium) store)
          (make-instance 'seed.modulate::uim-web :portal :portal.demo1))
    (lambda (system key &rest value)
      (if value
          (setf (gethash (list system key) store) (first value))
          (gethash (list system key) store)))))

(defun session-value (session key)
  "The CMS's session value under KEY."
  (funcall session :demo.access key))

(defun session-drafts (session)
  "The CMS branch's drafts in SESSION."
  (getf (getf (session-value session :seed-reported) :cms) :drafts))

(defun write-test-article (title &optional (text "Body") categories)
  "Write an article, with CATEGORIES, to the test blog as its default
   account."
  (classic.models.common:write-article demo.access:*blog*
                                       :account demo.access:*default-account*
                                       :title title :text text :categories categories))

(defun delete-test-article (index)
  "Delete the article at edit-article's INDEX, as the test blog's editor."
  (classic.models.common:delete-article demo.access:*blog* index :account *editor*))

;;; -----------------------------------------------------------------------
;;; Calling the branch
;;; -----------------------------------------------------------------------

(defun call-cms (session input)
  "Call the CMS branch, as the portal does, with SESSION and INPUT: a JSON
   string as /contact/ posts it, or a plist."
  (seed.branch.demo.access::grow :demo.access :cms session input))

(defun envelope (&key action args collection fields drafts ((:list list-edit))
                      focus visited modes)
  "The JSON text of an envelope, as the client's dispatcher posts it.  ARGS,
   FIELDS and DRAFTS are alists of (name . value), a list value written as a
   vector; LIST, when given, is an alist for the envelope's list element.
   FOCUS, VISITED and MODES report the pane's place: a path, an alist and a
   vector."
  (flet ((object (alist)
           (let ((table (make-hash-table :test #'equal)))
             (loop :for (k . v) :in alist :do (setf (gethash k table) v))
             table)))
    (let ((table (make-hash-table :test #'equal)))
      (setf (gethash "action" table)     (or action 'null)
            (gethash "args" table)       (object args)
            (gethash "target" table)     'null
            (gethash "collection" table) (or collection 'null)
            (gethash "fields" table)     (object fields)
            (gethash "drafts" table)     (object drafts)
            (gethash "focus" table)      (or focus 'null)
            (gethash "state" table)      (object nil))
      (when list-edit
        (setf (gethash "list" table) (object list-edit)))
      (when visited
        (setf (gethash "visited" table) (object visited)))
      (when modes
        (setf (gethash "modes" table) modes))
      (com.inuoe.jzon:stringify table))))

(defun test-article (index)
  "The test blog's article at edit-article's INDEX."
  (nth (1- index) (classic.models.common:get-articles demo.access:*blog* :include-deleted t)))

(defun session-errors (session)
  "The CMS branch's reported errors in SESSION."
  (getf (getf (session-value session :seed-reported) :cms) :errors))

(defun edit-view-tree (session)
  "The CMS's edit view for SESSION, generated for the web."
  (view-tree (seed.branch.demo.access::cms-edit-view session)))

(defun create-view-tree ()
  "The CMS's create view, generated for the web."
  (view-tree (seed.branch.demo.access::cms-create-view)))

(defun rendered-view (session)
  "The CMS's current view for SESSION, as the branch renders it for the
   portal: HTML, with the session's drafts and errors."
  (call-cms session '(:system "DEMO.ACCESS")))

(defun test-categories (index)
  "The categories of the test blog's article at edit-article's INDEX."
  (classic.schema.alpha:keywords (test-article index)))

(defun load-body (session)
  "The body the editor loads through the CMS's text protocol."
  (getf (call-cms session "{\"text\":[0]}") :text))

;;; -----------------------------------------------------------------------
;;; Rendered trees
;;; -----------------------------------------------------------------------

(defun view-tree (manifestation)
  "MANIFESTATION generated for the web, as a Spinneret tree."
  (seed.modulate2:generate (make-instance 'seed.modulate::uim-web) manifestation))

(defun tree-tag (tree) (and (consp tree) (first tree)))

(defun tree-attr (tree attr)
  "The value of ATTR in a Spinneret tree's attribute plist."
  (loop :for (k v) :on (rest tree) :by #'cddr
        :when (and (keywordp k) (eql k attr)) :return v))

(defun tree-attrs (tree)
  "The attribute plist of a Spinneret tree."
  (loop :for (k v) :on (rest tree) :by #'cddr
        :while (keywordp k) :append (list k v)))

(defun tree-children (tree)
  "The non-attribute children of a Spinneret tree."
  (let ((rest (rest tree)) (children))
    (loop :while rest
          :do (if (keywordp (first rest))
                  (setf rest (cddr rest))
                  (progn (push (first rest) children) (setf rest (cdr rest)))))
    (nreverse children)))

(defun find-trees (tree predicate)
  "Every element of a Spinneret TREE, depth-first, that satisfies PREDICATE."
  (let ((found))
    (labels ((walk (node)
               (cond ((and (consp node) (keywordp (first node)))
                      (when (funcall predicate node) (push node found))
                      (mapc #'walk (tree-children node)))
                     ((consp node) (mapc #'walk node)))))
      (walk tree))
    (nreverse found)))

(defun first-tree (tree predicate)
  "The first node of TREE, depth first, that satisfies PREDICATE, or NIL."
  (first (find-trees tree predicate)))

(defun tree-text (tree)
  "The text of a Spinneret TREE: its strings, in order, concatenated."
  (with-output-to-string (out)
    (labels ((walk (node)
               (cond ((stringp node) (write-string node out))
                     ((and (consp node) (keywordp (first node)))
                      (mapc #'walk (tree-children node)))
                     ((consp node) (mapc #'walk node)))))
      (walk tree))))

(defun list-rows (tree)
  "The rows of a rendered article list."
  (find-trees tree (lambda (n) (search "article-row" (or (tree-attr n :class) "")))))

(defun row-edit-index (row)
  "The index the edit control of a rendered list ROW carries."
  (let ((button (first (find-trees row (lambda (n) (equal "edit" (tree-attr n :data-action)))))))
    (gethash "index" (com.inuoe.jzon:parse (tree-attr button :data-args)))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every CMS test.  Returns T if all pass."
  (let ((results (fiveam:run 'cms)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.cms.test))
                  (string (find-symbol (string-upcase name) :seed.cms.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.cms.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
