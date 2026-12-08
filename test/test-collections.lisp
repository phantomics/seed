;;;; test/test-collections.lisp
;;;;
;;;; Tests for collections (SEED-D35, SEED-D36): the :collecting, :submitting
;;;; and (:member …) grammar, the resolution of membership on the server, and
;;;; the attributes rendered from it; and for the envelope adapter
;;;; (SEED-D26, SEED-D34): submissions, drafts and focus.

(in-package #:seed.modulate2.test)

(defmacro dx (specs &rest form)
  "The dx macro, as branch code writes it."
  `(seed.modulate::dx ,specs ,@form))

(defun article-form (&key (record :new) (title ""))
  "The article form of SEED-0015's sketch, for RECORD: a title and a body in
   the :article collection, and a status in the nested :meta collection with
   its own update control."
  (dx (:as :article-form :by :collecting :name :article :record record)
      (dx (:as :editing)
          (dx (:by :entering :name :title) title)
          (dx (:as :markdown :by :provision-text :name :body) (list :demo.access :cms)))
      (dx (:as :properties :by :collecting :name :meta)
          (dx (:by :choosing :name :status) "draft")
          (make-control :update-meta "Update" :submitting t))
      (make-control :save "Save" :submitting t :args (list :index 3))
      (make-control :back "Back")))

(defun field-named (fields name)
  "The descriptor of the field named NAME among FIELDS, from view-fields."
  (find name fields :key (lambda (f) (getf f :name))))

(defun node-named (tree name)
  "The manifestation named NAME in TREE, depth-first."
  (labels ((walk (node)
             (when (typep node 'manifestation)
               (if (eq name (mfn-name node))
                   node
                   (and (typep node '(or mfn-sequence mfn-container))
                        (some #'walk (mfn-members node)))))))
    (walk tree)))

(defun control-labelled (tree label)
  "The control whose label is LABEL in TREE."
  (labels ((walk (node)
             (when (typep node 'manifestation)
               (if (and (member :activating (mfn-by node))
                        (equal label (getf (mfn-value node) :label)))
                   node
                   (and (typep node '(or mfn-sequence mfn-container))
                        (some #'walk (mfn-members node)))))))
    (walk tree)))

;;; =======================================================================
;;; The grammar
;;; =======================================================================

(in-suite m2-collections)

(def-test parse-as-member ()
  "(:member …) in an AS spec is a structured sub-form naming collections,
   returned as the third value."
  (multiple-value-bind (roles layout member) (parse-as-spec '(:workspace (:member :article :meta)))
    (is (equal '(:workspace) roles))
    (is (null layout))
    (is (equal '(:article :meta) member))))

(def-test parse-by-submitting-bare ()
  "A bare :submitting submits the nearest enclosing collection."
  (multiple-value-bind (modalities valence adapting submits) (parse-by-spec '(:submitting))
    (declare (ignore valence adapting))
    (is (member :submitting modalities))
    (is (eq :nearest (getf submits :collection)))))

(def-test parse-by-submitting-named ()
  "(:submitting :article :action :save) names the collection and the action."
  (multiple-value-bind (modalities valence adapting submits)
      (parse-by-spec '((:submitting :article :action :save)))
    (declare (ignore valence adapting))
    (is (member :submitting modalities))
    (is (eq :article (getf submits :collection)))
    (is (eq :save (getf submits :action)))))

(def-test parse-by-submitting-action-only ()
  "(:submitting :action :login) names only the action, and submits the
   nearest collection; the other modalities keep their order."
  (multiple-value-bind (modalities valence adapting submits)
      (parse-by-spec '(:entering (:submitting :action :login)))
    (declare (ignore valence adapting))
    (is (eq :entering (first modalities)))
    (is (member :submitting modalities))
    (is (eq :nearest (getf submits :collection)))
    (is (eq :login (getf submits :action)))))

(def-test dx-collection ()
  "A dx form with :collecting, a name and a record builds a collection that
   carries them."
  (let ((m (dx (:by :collecting :name :article :record 3)
               (dx (:by :entering :name :title) "")
               (dx (:by :entering :name :subtitle) ""))))
    (is (typep m 'mfn-sequence))
    (is (member :collecting (mfn-by m)))
    (is (eq :article (mfn-name m)))
    (is (eql 3 (mfn-record m)))))

(def-test dx-evaluates-identity-values ()
  "The values given after :record and :name in a dx form are evaluated, even
   when they are computed by a form; only AS, BY and IS sub-forms are
   literal."
  (let ((index nil))
    (let ((m (dx (:by :collecting :name (intern "ARTICLE" :keyword) :record (or index :new)
                  :as (:layout :horizontal))
                 (dx (:by :entering :name :title) ""))))
      (is (eq :new (mfn-record m)))
      (is (eq :article (mfn-name m)))
      (is (equal '(:horizontal) (mfn-layout m))))))

(def-test dx-member ()
  "A dx form with (:as (:member …)) carries the named memberships."
  (let ((m (dx (:as (:member :article) :by :entering :name :tag) "")))
    (is (equal '(:article) (mfn-member m)))))

(def-test express-member-and-record ()
  "A stored fx form may carry :record and (:as (:member …)), as a dx form may."
  (let ((m (express-new '(fx ((fx "" (:name . :title) (:by :entering)))
                          (:name . :article) (:record . 7) (:by :collecting)
                          (:as (:member :page))))))
    (is (eql 7 (mfn-record m)))
    (is (equal '(:page) (mfn-member m)))))

(def-test make-control-submitting ()
  "make-control with :submitting t builds a control that submits its nearest
   collection, posting its own action; with a name, the named collection."
  (let ((nearest (make-control :save "Save" :submitting t))
        (named (make-control :save "Save" :submitting :article)))
    (is (member :submitting (mfn-by nearest)))
    (is (member :activating (mfn-by nearest)))
    (is (eq :nearest (getf (mfn-submits nearest) :collection)))
    (is (eq :save (getf (mfn-submits nearest) :action)))
    (is (eq :article (getf (mfn-submits named) :collection)))))

(def-test construct-single-manifestation-child ()
  "A dx form whose only child is a manifestation builds a sequence of one,
   not an atom wrapping it."
  (let ((m (dx (:as :controls) (make-control :new "new"))))
    (is (typep m 'mfn-sequence))
    (is (= 1 (length (mfn-members m))))))

;;; =======================================================================
;;; Membership
;;; =======================================================================

(def-test membership-by-nesting ()
  "A field belongs to every collection that encloses it, innermost first."
  (let ((fields (view-fields (article-form))))
    (is (equal '(:article) (getf (field-named fields :title) :collections)))
    (is (equal '(:meta :article) (getf (field-named fields :status) :collections)))
    (is (eq :meta (getf (field-named fields :status) :collection)))))

(def-test membership-by-member ()
  "(:as (:member …)) adds a membership to a field outside the collection."
  (let ((fields (view-fields
                 (dx (:as :page)
                     (article-form)
                     (dx (:as (:member :article) :by :entering :name :tag) "")))))
    (is (equal '(:article) (getf (field-named fields :tag) :collections)))
    (is (eq :article (getf (field-named fields :tag) :collection)))))

(def-test membership-adds-to-nesting ()
  "An explicit membership adds to those nesting gives; it does not replace
   them."
  (let ((fields (view-fields
                 (dx (:as :page)
                     (dx (:by :collecting :name :search) "")
                     (dx (:by :collecting :name :article)
                         (dx (:as (:member :search) :by :entering :name :title) ""))))))
    (is (equal '(:article :search) (getf (field-named fields :title) :collections)))))

(def-test membership-by-inclusion ()
  "A collection that is a member of another brings its fields with it."
  (let ((fields (view-fields
                 (dx (:as :page)
                     (article-form)
                     (dx (:as (:member :article) :by :collecting :name :extra)
                         (dx (:by :entering :name :tag) ""))))))
    (is (equal '(:extra :article) (getf (field-named fields :tag) :collections)))))

(def-test membership-loose-field ()
  "A field outside every collection is a collection of one, named by its
   field name."
  (let ((fields (view-fields (dx (:as :page) (dx (:by :entering :name :key) "")))))
    (is (equal '(:key) (getf (field-named fields :key) :collections)))
    (is (eq :key (getf (field-named fields :key) :collection)))))

(def-test membership-fields-are-not-descended ()
  "A field is not searched for further fields: the body editor, whose value
   (system branch) is expressed as a sequence, is one field."
  (let ((form (article-form)))
    (is (typep (node-named form :body) 'mfn-sequence))
    (is (equal '(:title :body :status)
               (mapcar (lambda (f) (getf f :name)) (view-fields form))))))

(def-test membership-nil-member ()
  "A collection with a nil member resolves and renders."
  (let ((form (dx (:by :collecting :name :c)
                  (dx (:by :entering :name :a) "")
                  nil)))
    (is (equal '(:a) (mapcar (lambda (f) (getf f :name)) (view-fields form))))
    (finishes (generate (make-web-medium) form))))

(def-test membership-duplicate-collection ()
  "Two collections with one name are ambiguous, and signal a membership error."
  (signals membership-error
    (view-fields (dx (:as :page)
                     (dx (:by :collecting :name :a) (dx (:by :entering :name :x) ""))
                     (dx (:by :collecting :name :a) (dx (:by :entering :name :y) ""))))))

(def-test membership-duplicate-field ()
  "Two fields with one name in a view are ambiguous, even in different
   collections."
  (signals membership-error
    (view-fields (dx (:as :page)
                     (dx (:by :collecting :name :a) (dx (:by :entering :name :x) ""))
                     (dx (:by :collecting :name :b) (dx (:by :entering :name :x) ""))))))

(def-test membership-loose-field-name-clash ()
  "A field outside every collection may not share a collection's name, since
   it is submitted by that name."
  (signals membership-error
    (view-fields (dx (:as :page)
                     (dx (:by :entering :name :meta) "")
                     (dx (:by :collecting :name :meta) (dx (:by :entering :name :x) ""))))))

(def-test membership-unknown-member-target ()
  "A membership naming no collection in the view signals an error."
  (signals membership-error
    (view-fields (dx (:as (:member :nowhere) :by :entering :name :x) ""))))

(def-test membership-unnamed-collection ()
  "A collection must have a name."
  (signals membership-error
    (view-fields (dx (:by :collecting) (dx (:by :entering :name :x) "")))))

(def-test record-own-and-inherited ()
  "A field's record is its collection's, and a nested collection without its
   own record inherits its parent's."
  (let ((fields (view-fields (article-form :record 3))))
    (is (eql 3 (getf (field-named fields :title) :record)))
    (is (eql 3 (getf (field-named fields :status) :record)))))

(def-test record-absent ()
  "A collection with no record, and none above it, gives its fields none."
  (is (null (getf (first (view-fields (dx (:by :collecting :name :c)
                                          (dx (:by :entering :name :a) ""))))
                  :record))))

(def-test submitting-nearest ()
  "A bare :submitting control submits its nearest enclosing collection."
  (let ((form (article-form)))
    (resolve-membership form)
    (is (eq :meta (mfn-submits-to (control-labelled form "Update"))))
    (is (eq :article (mfn-submits-to (control-labelled form "Save"))))
    (is (null (mfn-submits-to (control-labelled form "Back"))))))

(def-test submitting-named ()
  "A control naming a collection submits it wherever the control sits."
  (let* ((save (make-control :save "Save" :submitting :article))
         (page (dx (:as :page) (article-form) (dx (:as :controls) save))))
    (resolve-membership page)
    (is (eq :article (mfn-submits-to save)))))

(def-test submitting-loose-field-itself ()
  "A field outside every collection that carries :submitting submits itself."
  (let* ((key (dx (:by :entering (:submitting :action :login) :name :key) ""))
         (page (dx (:as :page) key)))
    (resolve-membership page)
    (is (eq :key (mfn-submits-to key)))))

(def-test submitting-outside-any-collection ()
  "A control that submits its nearest collection, with none around it, signals
   an error."
  (signals membership-error
    (resolve-membership (dx (:as :controls) (make-control :save "Save" :submitting t)))))

;;; =======================================================================
;;; Rendering
;;; =======================================================================

(def-test render-collection-as-form ()
  "A collection renders with the ARIA role form, its name as the accessible
   name, and its name as data-seed-collection — not as an HTML form."
  (let* ((tree (generate (make-web-medium) (article-form)))
         (forms (find-trees tree (lambda (n) (equal "form" (tree-attr n :role))))))
    (is (equal "form" (tree-attr tree :role)))
    (is (equal "article" (tree-attr tree :aria-label)))
    (is (equal "article" (tree-attr tree :data-seed-collection)))
    (is (= 2 (length forms)))
    (is (null (find-trees tree (tagged :form))))))

(def-test render-field-attributes ()
  "Each field renders its name and every collection it belongs to on the
   element whose value is read."
  (let* ((tree (generate (make-web-medium) (article-form)))
         (input (find-tree tree (tagged :input)))
         (select (find-tree tree (tagged :select))))
    (is (equal "title" (tree-attr input :data-seed-field)))
    (is (equal "article" (tree-attr input :data-seed-in)))
    (is (equal "status" (tree-attr select :data-seed-field)))
    (is (equal "meta article" (tree-attr select :data-seed-in)))))

(def-test render-editor-component ()
  "The :provision-text editor renders as the registered seedEditor component,
   with its source as JSON parameters and its field attributes, and with no
   script in its markup."
  (let* ((tree (generate (make-web-medium) (article-form)))
         (editor (find-tree tree (lambda (n) (equal "seedEditor" (tree-attr n :x-data)))))
         (params (com.inuoe.jzon:parse (tree-attr editor :data-seed-params))))
    (is (equal "body" (tree-attr editor :data-seed-field)))
    (is (equal "article" (tree-attr editor :data-seed-in)))
    (is (equal "demo.access" (gethash "system" params)))
    (is (equal "cms" (gethash "branch" params)))
    (is (null (tree-attr editor :x-init)))))

(def-test render-submitting-controls ()
  "A submitting control renders the collection it submits; a plain control
   renders none."
  (let* ((tree (generate (make-web-medium) (article-form)))
         (buttons (find-trees tree (tagged :button))))
    (flet ((button (action) (find action buttons :key (lambda (b) (tree-attr b :data-action))
                                                 :test #'equal)))
      (is (equal "article" (tree-attr (button "save") :data-seed-submits)))
      (is (equal "meta" (tree-attr (button "update-meta") :data-seed-submits)))
      (is (null (tree-attr (button "back") :data-seed-submits))))))

(def-test render-self-submitting-field ()
  "A field that submits itself renders the collection it submits — itself —
   and its action."
  (let* ((tree (generate (make-web-medium)
                         (dx (:as :page) (dx (:by :entering (:submitting :action :login) :name :key) ""))))
         (input (find-tree tree (tagged :input))))
    (is (equal "key" (tree-attr input :data-seed-in)))
    (is (equal "key" (tree-attr input :data-seed-submits)))
    (is (equal "login" (tree-attr input :data-action)))))

(def-test render-ambiguous-view-signals ()
  "Rendering a view whose names are ambiguous signals rather than render an
   ambiguous form."
  (signals membership-error
    (generate (make-web-medium)
              (dx (:as :page)
                  (dx (:by :collecting :name :a) (dx (:by :entering :name :x) ""))
                  (dx (:by :collecting :name :a) (dx (:by :entering :name :y) ""))))))

;;; =======================================================================
;;; The envelope adapter: submissions, drafts and focus
;;; =======================================================================

(in-suite m2-envelope)

(defvar *current-record* 3
  "The record the test view's article form edits.")

(defun view-forms (state)
  "The test branch's current view forms."
  (declare (ignore state))
  (article-form :record *current-record*))

(defun adapt (session input)
  "Run the envelope adapter of the test branch on INPUT, as the branch's
   pipeline would, returning both its values."
  (funcall (adapt-envelope #'view-forms) session input))

(def-test envelope-passes-other-input ()
  "Input that is not an envelope passes through unchanged: an old-style
   contact payload, or a render request's parameters."
  (in-cms ()
    (let ((session (make-session)))
      (is (equal "{\"action\":\"edit\",\"index\":0}"
                 (adapt session "{\"action\":\"edit\",\"index\":0}")))
      (is (equal '(:system "DEMO.ACCESS") (adapt session '(:system "DEMO.ACCESS")))))))

(def-test envelope-draft-only-stored ()
  "A request that only sends drafts stores them, and ends the pipeline with
   a reply that refreshes nothing."
  (in-cms ()
    (let ((session (make-session)))
      (multiple-value-bind (output final)
          (adapt session (envelope :drafts '(("title" . "Hello"))))
        (is (equal '(:ok t) output))
        (is-true final))
      (is (equal "Hello" (field-draft :title 3))))))

(def-test envelope-drafts-persist-in-session ()
  "Drafts are kept in the session, and loaded on the next request."
  (let ((session (make-session)))
    (in-cms () (adapt session (envelope :drafts '(("title" . "Hello")))))
    (in-cms ()
      (adapt session '(:system "DEMO.ACCESS"))
      (is (equal "Hello" (field-draft :title 3))))))

(def-test envelope-undeclared-draft-rejected ()
  "A draft for a field the view does not declare is rejected, and nothing is
   stored."
  (in-cms ()
    (let ((session (make-session)))
      (multiple-value-bind (output final)
          (adapt session (envelope :drafts '(("title" . "Hello") ("bogus" . "x"))))
        (is (getf output :error))
        (is-true final))
      (is (null (field-draft :title 3))))))

(def-test envelope-drafts-keyed-by-record ()
  "Drafts for one form's two records are kept apart."
  (in-cms ()
    (let ((session (make-session)))
      (let ((*current-record* 3)) (adapt session (envelope :drafts '(("title" . "Three")))))
      (let ((*current-record* 5)) (adapt session (envelope :drafts '(("title" . "Five")))))
      (is (equal "Three" (field-draft :title 3)))
      (is (equal "Five" (field-draft :title 5))))))

(def-test envelope-drafts-keyed-by-branch ()
  "One branch's drafts are not another's."
  (let ((session (make-session)))
    (in-cms (:cms) (adapt session (envelope :drafts '(("title" . "Hello")))))
    (in-cms (:catalog)
      (adapt session '(:system "DEMO.ACCESS"))
      (is (null (field-draft :title 3))))))

(def-test envelope-unchanged-draft-dropped ()
  "A draft equal to the value the field is rendered with is not a draft."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :drafts '(("title" . "Hello"))))
      (adapt session (envelope :drafts '(("title" . ""))))
      (is (null (field-draft :title 3))))))

(def-test envelope-submission ()
  "A submission is passed to the branch as a plist: the action, the
   arguments, the target, the collection, and the fields keyed by their
   declared names."
  (in-cms ()
    (let ((session (make-session)))
      (multiple-value-bind (output final)
          (adapt session (envelope :action "save" :collection "article"
                                   :args '(("index" . 3))
                                   :fields '(("title" . "T") ("body" . "B")
                                             ("status" . "draft"))))
        (is-false final)
        (is (equal "save" (getf output :action)))
        (is (equal '(:index 3) (getf output :args)))
        (is (eq :article (getf output :collection)))
        (is (equal "T" (getf (getf output :fields) :title)))
        (is (equal "B" (getf (getf output :fields) :body)))
        (is (equal "draft" (getf (getf output :fields) :status)))))))

(def-test envelope-submission-drafts-stored ()
  "Drafts sent with a submission, for fields outside it, are stored."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :action "update-meta" :collection "meta"
                               :fields '(("status" . "published"))
                               :drafts '(("title" . "Unsaved"))))
      (is (equal "Unsaved" (field-draft :title 3))))))

(def-test envelope-field-outside-collection-rejected ()
  "A submitted field that is not in the submitted collection is rejected."
  (in-cms ()
    (multiple-value-bind (output final)
        (adapt (make-session) (envelope :action "update-meta" :collection "meta"
                                        :fields '(("title" . "T"))))
      (is (getf output :error))
      (is-true final))))

(def-test envelope-unknown-collection-rejected ()
  "A submission naming a collection the view does not declare is rejected."
  (in-cms ()
    (multiple-value-bind (output final)
        (adapt (make-session) (envelope :action "save" :collection "nowhere"))
      (is (getf output :error))
      (is-true final))))

(def-test envelope-args-not-interned ()
  "Argument names the image does not already know are dropped, not interned."
  (in-cms ()
    ;; Checked first, so that the last check shows the adapter did not
    ;; intern it; uninterned afterwards, so that a failure does not outlast
    ;; the run.
    (is (null (find-symbol "ZQX-NEVER-SEEN-KEY" :keyword)))
    (unwind-protect
         (let ((output (adapt (make-session)
                              (envelope :action "save" :args '(("zqxNeverSeenKey" . 1))))))
           (is (null (getf output :args)))
           (is (null (find-symbol "ZQX-NEVER-SEEN-KEY" :keyword))))
      (let ((symbol (find-symbol "ZQX-NEVER-SEEN-KEY" :keyword)))
        (when symbol (unintern symbol :keyword))))))

(def-test envelope-focus-stored ()
  "The focus a request reports is kept for the branch."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :drafts '(("title" . "Hello")) :focus "title"))
      (is (equal "title" (reported-focus))))))

(def-test envelope-place-stored ()
  "A request reports the pane's place — its focus, the path of navigation
   keys to the point; its visited map, from each group's path to the key of
   its child last visited; and its local modes — and the branch keeps it
   (SEED-D71, SEED-D69)."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :focus "@1/article/title"
                               :visited '(("@1/article" . "title") ("@1" . "article"))
                               :modes #("field-editing")))
      (let ((place (reported-place)))
        (is (equal "@1/article/title" (getf place :focus)))
        (is (equal "title" (rest (assoc "@1/article" (getf place :visited) :test #'equal))))
        (is (equal '("field-editing") (getf place :modes)))))))

(def-test envelope-place-persists ()
  "A pane's place is kept in the session, for the next request; a request
   that reports no visited map or modes leaves them as they were."
  (let ((session (make-session)))
    (in-cms ()
      (adapt session (envelope :focus "@1/article/title"
                               :visited '(("@1/article" . "title")) :modes #("field-editing"))))
    (in-cms ()
      (adapt session (envelope :focus "@1/article/body"))
      (let ((place (reported-place)))
        (is (equal "@1/article/body" (getf place :focus)))
        (is (equal '(("@1/article" . "title")) (getf place :visited)))
        (is (equal '("field-editing") (getf place :modes)))))))

(def-test envelope-empty-modes-clear ()
  "A request reporting an empty list of local modes clears those stored: the
   client has left them."
  (let ((session (make-session)))
    (in-cms ()
      (adapt session (envelope :focus "@1/article/title" :modes #("field-editing"))))
    (in-cms ()
      (adapt session (envelope :focus "@1/article/title" :modes #()))
      (is (null (getf (reported-place) :modes))))
    (in-cms ()
      (adapt session (envelope :focus "@1/article/title"))
      (let ((place (com.inuoe.jzon:parse
                    (tree-attr (generate (make-web-medium) (article-form)) :data-seed-place))))
        (is (equalp #() (gethash "modes" place)))))))

(def-test envelope-place-checked ()
  "A place whose visited map is not an object of strings, whose modes are
   not a list of names, or which is too large, is rejected, and nothing is
   stored."
  (in-cms ()
    (let ((session (make-session)))
      (flet ((rejected (&rest keys)
               (getf (adapt session (apply #'envelope :drafts '(("title" . "Unsaved")) keys)) :error)))
        (is-true (rejected :visited "everywhere"))
        (is-true (rejected :visited '(("@1" . 3))))
        (is-true (rejected :modes "field-editing"))
        (is-true (rejected :modes #(3)))
        (is-true (rejected :focus (make-string 600 :initial-element #\a)))
        (is-true (rejected :visited (loop :for n :below 300
                                          :collect (cons (format nil "g~d" n) "x")))))
      (is (null (field-draft :title 3))))))

(def-test place-rendered-on-the-view-root ()
  "The root of the branch's view carries the pane's stored place as JSON,
   for the client to restore after a reload or in a new session; a branch
   with no place stored renders none."
  (in-cms ()
    (let ((session (make-session)))
      (is (null (tree-attr (generate (make-web-medium) (article-form)) :data-seed-place)))
      (adapt session (envelope :focus "@1/article/title"
                               :visited '(("@1/article" . "title")) :modes #("field-editing")))
      (let* ((tree (generate (make-web-medium) (article-form)))
             (place (com.inuoe.jzon:parse (tree-attr tree :data-seed-place))))
        (is (equal "demo.access" (tree-attr tree :data-seed-system)))
        (is (equal "@1/article/title" (gethash "focus" place)))
        (is (equal "title" (gethash "@1/article" (gethash "visited" place))))
        (is (equalp #("field-editing") (gethash "modes" place)))))))

(def-test place-only-on-its-own-branch ()
  "A view built in another branch's context does not carry the running
   branch's place."
  (in-cms ()
    (adapt (make-session) (envelope :focus "@1/article/title"))
    (let ((other (let ((seed.generate:*branch-context* '(:system :demo.access :branch :catalog)))
                   (dx (:as :page) (dx (:by :entering :name :q) "")))))
      (is (equal "catalog" (tree-attr (generate (make-web-medium) other) :data-seed-branch)))
      (is (null (tree-attr (generate (make-web-medium) other) :data-seed-place))))))

(def-test clear-drafts-of-collection ()
  "Clearing a collection's drafts, after a successful submit, clears those of
   its fields, nested collections included, for its record only."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :drafts '(("title" . "T") ("status" . "published"))))
      (let ((*current-record* 5)) (adapt session (envelope :drafts '(("title" . "Five")))))
      (let ((*current-record* 3))
        (clear-drafts :meta)
        (is (null (field-draft :status 3)))
        (is (equal "T" (field-draft :title 3)))
        (clear-drafts :article)
        (is (null (field-draft :title 3))))
      (is (equal "Five" (field-draft :title 5))))))

(def-test clear-drafts-saved-to-session ()
  "Cleared drafts stay cleared on the next request."
  (let ((session (make-session)))
    (in-cms ()
      (adapt session (envelope :drafts '(("title" . "T"))))
      (clear-drafts :article))
    (in-cms ()
      (adapt session '(:system "DEMO.ACCESS"))
      (is (null (field-draft :title 3))))))

(def-test discard-drafts-of-view ()
  "Discarding a view's drafts, as leaving it does, clears them all."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :drafts '(("title" . "T") ("status" . "published"))))
      (discard-drafts)
      (is (null (field-draft :title 3)))
      (is (null (field-draft :status 3))))))

(def-test render-from-drafts ()
  "Fields render their drafts, for their own record only."
  (in-cms ()
    (adapt (make-session) (envelope :drafts '(("title" . "Unsaved"))))
    (flet ((title-value (record)
             (tree-attr (find-tree (generate (make-web-medium) (article-form :record record))
                                   (tagged :input))
                        :value)))
      (is (equal "Unsaved" (title-value 3)))
      (is (equal "" (title-value 5))))))

(def-test focus-not-marked-on-fields ()
  "No field is marked as holding the focus: the pane's place, rendered on
   the view's root, has replaced the mark (SEED-D71)."
  (in-cms ()
    (adapt (make-session) (envelope :drafts '(("title" . "T")) :focus "title"))
    (let ((tree (generate (make-web-medium) (article-form))))
      (is (null (find-tree tree (lambda (node) (tree-attr node :data-seed-focus))))))))

(def-test envelope-submitted-fields-kept-as-drafts ()
  "A submission's fields are kept as drafts, so that a form whose submission
   fails re-renders with the values submitted (SEED-D28); a successful
   submit clears them."
  (in-cms ()
    (let ((session (make-session)))
      (adapt session (envelope :action "save" :collection "article"
                               :fields '(("title" . "Submitted") ("status" . "published"))))
      (is (equal "Submitted" (field-draft :title 3)))
      (is (equal "published" (field-draft :status 3)))
      (clear-drafts :article)
      (is (null (field-draft :title 3))))))

;;; =======================================================================
;;; Validation and errors
;;; =======================================================================

(in-suite m2-validation)

(defun required-form (&key (record :new))
  "A form with a required title, an optional subtitle and a count, which
   holds a whole number."
  (dx (:by :collecting :name :article :record record)
      (dx (:by :entering :required :name :title) "")
      (dx (:by :entering :name :subtitle) "")
      (dx (:by :entering :name :count) 0)
      (make-control :create "Create" :submitting t)))

(def-test required-is-a-modality ()
  ":required is a BY keyword, kept among a field's modalities."
  (is (member :required +by-modalities+))
  (is (member :required (mfn-by (dx (:by :entering :required :name :title) "")))))

(def-test required-field-announced ()
  "A required field is marked aria-required, so that it is announced as
   required before it is submitted; an optional field is not."
  (let* ((tree (generate (make-web-medium) (required-form)))
         (inputs (find-trees tree (tagged :input))))
    (flet ((input (name) (find name inputs :key (lambda (i) (tree-attr i :data-seed-field))
                                           :test #'equal)))
      (is (equal "true" (tree-attr (input "title") :aria-required)))
      (is (null (tree-attr (input "subtitle") :aria-required))))))

(def-test validate-required-blank ()
  "A required field submitted blank, or with only whitespace, is an error."
  (is (equal '(:title) (mapcar (lambda (e) (getf e :field))
                               (validate-submission (required-form) :article
                                                    '(:title "" :subtitle "" :count "1")))))
  (is (equal '(:title) (mapcar (lambda (e) (getf e :field))
                               (validate-submission (required-form) :article
                                                    '(:title "   " :count "1"))))))

(def-test validate-required-missing ()
  "A required field missing from the submission is an error."
  (is (equal '(:title) (mapcar (lambda (e) (getf e :field))
                               (validate-submission (required-form) :article '(:count "1"))))))

(def-test validate-valid-submission ()
  "A submission meeting every field's declaration has no errors; an optional
   field may be blank."
  (is (null (validate-submission (required-form) :article
                                 '(:title "A title" :subtitle "" :count "3")))))

(def-test validate-integer-field ()
  "A field whose IS is :integer must hold a whole number."
  (let ((errors (validate-submission (required-form) :article
                                     '(:title "A title" :count "three"))))
    (is (equal '(:count) (mapcar (lambda (e) (getf e :field)) errors)))
    (is (stringp (getf (first errors) :message)))))

(def-test validate-only-the-collection ()
  "Only the submitted collection's fields are validated."
  (let ((form (dx (:as :page)
                  (dx (:by :collecting :name :a) (dx (:by :entering :required :name :x) ""))
                  (dx (:by :collecting :name :b) (dx (:by :entering :required :name :y) "")))))
    (is (equal '(:x) (mapcar (lambda (e) (getf e :field))
                             (validate-submission form :a '(:x "")))))))

(def-test errors-reported-and-rendered-on-fields ()
  "A field's error is rendered on it: the field is marked invalid, and its
   message, linked to it, follows it."
  (in-cms ()
    (adapt (make-session) '(:system "DEMO.ACCESS"))
    (report-errors :article (validate-submission (article-form) :article '(:title "")) 3)
    (report-errors :article (list (list :field :title :message "A title is needed.")) 3)
    (let* ((tree (generate (make-web-medium) (article-form :record 3)))
           (input (find-tree tree (tagged :input)))
           (message (find-tree tree (lambda (n) (equal (tree-attr input :aria-describedby)
                                                       (tree-attr n :id))))))
      (is (equal "true" (tree-attr input :aria-invalid)))
      (is (not (null message)))
      (is (equal '("A title is needed.") (tree-children message))))))

(def-test errors-keyed-by-record ()
  "A form's errors are its record's only."
  (in-cms ()
    (adapt (make-session) '(:system "DEMO.ACCESS"))
    (report-errors :article (list (list :field :title :message "A title is needed.")) 3)
    (is (null (tree-attr (find-tree (generate (make-web-medium) (article-form :record 5))
                                    (tagged :input))
                         :aria-invalid)))))

(def-test errors-replaced-by-an-enclosing-submission ()
  "Errors reported for a collection replace those reported before on its
   fields, including those of a nested collection's, whose fields its
   submission carried; a nested collection's report leaves the enclosing
   collection's other errors alone."
  (in-cms ()
    (adapt (make-session) '(:system "DEMO.ACCESS"))
    (report-errors :meta (list (list :field :status :message "Pick a status.")) 3)
    (report-errors :article (list (list :field :title :message "A title is needed.")) 3)
    (is (null (field-errors :status 3)))
    (report-errors :meta (list (list :field :status :message "Pick a status.")) 3)
    (is (equal '("A title is needed.") (field-errors :title 3)))
    (report-errors :article (list (list :field :status :message "Still no status.")) 3)
    (is (equal '("Still no status.") (field-errors :status 3)))))

(def-test errors-of-the-form-rendered-as-alert ()
  "An error of the whole form, such as a refused write, is rendered as an
   alert at the top of its collection."
  (in-cms ()
    (adapt (make-session) '(:system "DEMO.ACCESS"))
    (report-errors :article (list (list :message "Writing is not permitted.")) 3)
    (let* ((tree (generate (make-web-medium) (article-form :record 3)))
           (alert (find-tree tree (lambda (n) (equal "alert" (tree-attr n :role))))))
      (is (not (null alert)))
      (is (search "Writing is not permitted." (tree-text alert)))
      (is (eq alert (first (tree-children tree)))))))

(def-test errors-cleared-with-drafts ()
  "A successful submit, clearing a collection's drafts, clears its errors;
   leaving the view, discarding its drafts, clears them all."
  (in-cms ()
    (adapt (make-session) '(:system "DEMO.ACCESS"))
    (report-errors :article (list (list :field :title :message "A title is needed.")) 3)
    (clear-drafts :article)
    (is (null (tree-attr (find-tree (generate (make-web-medium) (article-form :record 3))
                                    (tagged :input))
                         :aria-invalid)))
    (report-errors :article (list (list :message "Refused.")) 3)
    (discard-drafts)
    (is (null (find-tree (generate (make-web-medium) (article-form :record 3))
                         (lambda (n) (equal "alert" (tree-attr n :role))))))))

(def-test errors-persist-in-session ()
  "Reported errors are kept in the session, for the refresh that shows them."
  (let ((session (make-session)))
    (in-cms ()
      (adapt session '(:system "DEMO.ACCESS"))
      (report-errors :article (list (list :field :title :message "A title is needed.")) 3))
    (in-cms ()
      (adapt session '(:system "DEMO.ACCESS"))
      (is (equal "true" (tree-attr (find-tree (generate (make-web-medium) (article-form :record 3))
                                              (tagged :input))
                                   :aria-invalid))))))

(def-test editor-language-from-format-role ()
  "The editor's language follows its field's AS format role: (:as :markdown)
   names Markdown; with no format role, none is named."
  (let* ((markdown (generate (make-web-medium) (article-form)))
         (editor (find-tree markdown (lambda (n) (equal "seedEditor" (tree-attr n :x-data)))))
         (plain (generate (make-web-medium)
                          (dx (:by :provision-text :name :notes) (list :demo.access :cms)))))
    (is (equal "markdown" (gethash "language" (com.inuoe.jzon:parse
                                               (tree-attr editor :data-seed-params)))))
    (is (null (nth-value 1 (gethash "language" (com.inuoe.jzon:parse
                                                (tree-attr plain :data-seed-params))))))))
