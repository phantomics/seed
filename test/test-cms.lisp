;;;; test/test-cms.lisp
;;;;
;;;; Tests of the Classic CMS branch of demo.access (SEED-0015, steps 4–5):
;;;; the article list, the actions and the index by which they address
;;;; articles, and creating an article through the article form.  Each test
;;;; runs against a fresh in-memory blog and session.

(in-package #:seed.cms.test)

;;; =======================================================================
;;; The article list
;;; =======================================================================

(in-suite cms-list)

(def-test list-empty ()
  "With no articles, the list says so."
  (with-clean-blog
    (is (search "No articles yet" (tree-text (view-tree (seed.branch.demo.access::cms-list-view)))))))

(def-test list-rows-for-visible-articles ()
  "The list has a row for each article, newest first."
  (with-clean-blog
    (write-test-article "Older")
    (write-test-article "Newer")
    (let ((rows (list-rows (view-tree (seed.branch.demo.access::cms-list-view)))))
      (is (= 2 (length rows)))
      (is (search "Newer" (tree-text (first rows))))
      (is (search "Older" (tree-text (second rows)))))))

(def-test list-row-shows-headline-state-and-date ()
  "A row shows the article's headline, its state and the date it was
   written, as observed values."
  (with-clean-blog
    (write-test-article "A headline")
    (let* ((row (first (list-rows (view-tree (seed.branch.demo.access::cms-list-view)))))
           (observed (find-trees row (lambda (n) (search "observing" (or (tree-attr n :class) "")))))
           (texts (mapcar #'tree-text observed)))
      (is (member "A headline" texts :test #'search))
      (is (member "draft" texts :test #'search))
      (is (some (lambda (text) (and (= 16 (length (string-trim " " text)))
                                    (char= #\- (char (string-trim " " text) 4))))
                texts)))))

(def-test list-edit-index-counts-deleted-articles ()
  "Each row's edit control carries the article's index as edit-article
   counts it, over every article, deleted ones included — not its position
   among the rows."
  (with-clean-blog
    (write-test-article "First")            ; index 3
    (write-test-article "Second")           ; index 2, deleted below
    (write-test-article "Third")            ; index 1
    (delete-test-article 2)
    (let ((rows (list-rows (view-tree (seed.branch.demo.access::cms-list-view)))))
      (assert-that (mapcar #'row-edit-index rows) (contains 1 3))
      (is (search "Third" (tree-text (first rows))))
      (is (search "First" (tree-text (second rows)))))))

;;; =======================================================================
;;; Actions and the edit index
;;; =======================================================================

(in-suite cms-actions)

(def-test unknown-action-rejected ()
  "An action the branch does not declare is answered with an error, not
   interned or ignored."
  (with-clean-blog
    ;; A name nothing else in the image interns; checked first, so that the
    ;; last check shows the branch did not intern it.
    (is (null (find-symbol "SEED-TEST-UNDECLARED-ACTION" :keyword)))
    (assert-that (call-cms (make-session) (envelope :action "seed-test-undeclared-action"))
                 (has-plist-entries :error (has-type 'string)))
    (is (null (find-symbol "SEED-TEST-UNDECLARED-ACTION" :keyword)))))

(def-test new-opens-the-create-view ()
  "The new action opens the create view."
  (with-clean-blog
    (let ((session (make-session)))
      (call-cms session (envelope :action "new"))
      (is (eq :create (session-value session :cms-mode))))))

(def-test edit-opens-the-article-at-its-index ()
  "The edit action opens the article its index names, and the editor loads
   that article's body."
  (with-clean-blog
    (write-test-article "Older" "Older body")      ; index 2
    (write-test-article "Newer" "Newer body")      ; index 1
    (let ((session (make-session)))
      (call-cms session (envelope :action "edit" :args '(("index" . 2))))
      (is (eq :edit (session-value session :cms-mode)))
      (is (eql 2 (session-value session :cms-edit-index)))
      (is (equal "Older body" (load-body session))))))

(def-test edit-index-counts-deleted-articles ()
  "After a deletion, the edit action's index still names the article the
   list's control was rendered for."
  (with-clean-blog
    (write-test-article "First" "First body")      ; index 3
    (write-test-article "Second" "Second body")    ; index 2, deleted
    (write-test-article "Third" "Third body")      ; index 1
    (delete-test-article 2)
    (let ((session (make-session)))
      (call-cms session (envelope :action "edit" :args '(("index" . 3))))
      (is (equal "First body" (load-body session))))))

(def-test edit-rejects-a-missing-article ()
  "An edit of an index that names no article is answered with an error,
   and the view does not change."
  (with-clean-blog
    (write-test-article "Only")
    (let ((session (make-session)))
      (assert-that (call-cms session (envelope :action "edit" :args '(("index" . 9))))
                   (has-plist-entries :error (has-type 'string)))
      (is (null (session-value session :cms-mode))))))

(def-test back-returns-to-the-list-and-discards-drafts ()
  "Back returns to the list and discards the view's drafts."
  (with-clean-blog
    (let ((session (make-session)))
      (call-cms session (envelope :action "new"))
      (call-cms session (envelope :drafts '(("title" . "Abandoned"))))
      (is (not (null (session-drafts session))))
      (call-cms session (envelope :action "back"))
      (is (null (session-value session :cms-mode)))
      (is (null (session-drafts session))))))

;;; =======================================================================
;;; Creating an article
;;; =======================================================================

(in-suite cms-create)

(def-test create-writes-the-article ()
  "A valid submission of the create form writes the article, returns to
   the list and clears the form's drafts."
  (with-clean-blog
    (let ((session (make-session)))
      (call-cms session (envelope :action "new"))
      (call-cms session (envelope :drafts '(("body" . "Draft body"))))
      (call-cms session (envelope :action "create" :collection "article"
                                  :fields '(("title" . "Written") ("body" . "Its body"))))
      (assert-that (classic.models.common:get-articles demo.access:*blog*)
                   (contains (has-accessors 'classic.schema.alpha:headline "Written"
                                            'classic.schema.alpha:body "Its body")))
      (is (null (session-value session :cms-mode)))
      (is (null (session-drafts session))))))

(def-test create-blank-title-refused ()
  "A submission with a blank title writes nothing, stays on the create
   view, reports the error on the title, and keeps the submitted body for
   the editor."
  (with-clean-blog
    (let ((session (make-session)))
      (call-cms session (envelope :action "new"))
      (call-cms session (envelope :action "create" :collection "article"
                                  :fields '(("title" . "") ("body" . "Kept body"))))
      (is (null (classic.models.common:get-articles demo.access:*blog*)))
      (is (eq :create (session-value session :cms-mode)))
      (assert-that (session-errors session) (contains (has-plist-entries :field :title)))
      (is (equal "Kept body" (load-body session))))))

(def-test create-condition-reported-on-the-form ()
  "A condition Classic signals while writing, such as a refused write, is
   reported as an error of the whole form, and nothing is written."
  (with-clean-blog
    (let ((session (make-session))
          (demo.access:*default-account* nil))
      (call-cms session (envelope :action "new"))
      (call-cms session (envelope :action "create" :collection "article"
                                  :fields '(("title" . "Refused") ("body" . ""))))
      (assert-that (session-errors session)
                   (contains (has-plist-entries :field nil :message (has-type 'string))))
      (is (null (classic.models.common:get-articles demo.access:*blog*))))))

;;; =======================================================================
;;; Editing an article
;;; =======================================================================

(in-suite cms-edit)

(defun open-edit (session index)
  "Open the edit view for the article at INDEX."
  (call-cms session (envelope :action "edit" :args `(("index" . ,index)))))

(defun save (session index title body)
  "Submit the edit view's article form for the article at INDEX."
  (call-cms session (envelope :action "save" :collection "article"
                              :args `(("index" . ,index))
                              :fields `(("title" . ,title) ("body" . ,body)))))

(def-test edit-view-is-the-article-form-filled ()
  "The edit view is the article form, filled from the article, whose Save
   control submits it with the article's index; no script is in its markup."
  (with-clean-blog
    (write-test-article "Older" "Older body")      ; index 2
    (write-test-article "Newer" "Newer body")      ; index 1
    (let ((session (make-session)))
      (open-edit session 2)
      (let* ((tree (edit-view-tree session))
             (title (first (find-trees tree (lambda (n) (equal "title" (tree-attr n :data-seed-field))))))
             (save (first (find-trees tree (lambda (n) (equal "save" (tree-attr n :data-action)))))))
        (is (search "Editing: Older" (tree-text tree)))
        (is (equal "Older" (tree-attr title :value)))
        (is (equal "article" (tree-attr save :data-seed-submits)))
        (assert-that (com.inuoe.jzon:parse (tree-attr save :data-args)) (has-hash-entries "index" 2))
        (is (null (find-trees tree (lambda (n) (or (tree-attr n :|x-on:click|) (tree-attr n :x-init))))))))))

(def-test edit-view-of-a-missing-article ()
  "An edit view whose index no longer names an article says so, and offers
   Back."
  (with-clean-blog
    (let ((session (make-session)))
      (funcall session :demo.access :cms-mode :edit)
      (funcall session :demo.access :cms-edit-index 4)
      (let ((tree (edit-view-tree session)))
        (is (search "no longer exists" (tree-text tree)))
        (is (find-trees tree (lambda (n) (equal "back" (tree-attr n :data-action)))))))))

(def-test edit-body-loads-its-draft ()
  "The editor loads the body's draft for the article being edited, and the
   stored body for any other."
  (with-clean-blog
    (write-test-article "Older" "Older body")      ; index 2
    (write-test-article "Newer" "Newer body")      ; index 1
    (let ((session (make-session)))
      (open-edit session 2)
      (call-cms session (envelope :drafts '(("body" . "Unsaved body"))))
      (is (equal "Unsaved body" (load-body session)))
      (open-edit session 1)
      (is (equal "Newer body" (load-body session))))))

(def-test save-updates-the-article ()
  "A valid submission of the edit view's form saves the title and body to
   the article, stays in the edit view, and clears the form's drafts."
  (with-clean-blog
    (write-test-article "Older" "Older body")      ; index 2
    (write-test-article "Newer" "Newer body")      ; index 1
    (let ((session (make-session)))
      (open-edit session 2)
      (call-cms session (envelope :drafts '(("body" . "Unsaved body"))))
      (save session 2 "Revised" "Revised body")
      (assert-that (test-article 2) (has-accessors 'classic.schema.alpha:headline "Revised"
                                                   'classic.schema.alpha:body "Revised body"))
      (is (equal "Newer" (classic.schema.alpha:headline (test-article 1))))
      (is (eq :edit (session-value session :cms-mode)))
      (is (null (session-drafts session))))))

(def-test save-after-a-deletion-saves-the-right-article ()
  "After an article before it is deleted, a save addresses the article the
   form was opened for."
  (with-clean-blog
    (write-test-article "First" "First body")      ; index 3
    (write-test-article "Second" "Second body")    ; index 2, deleted
    (write-test-article "Third" "Third body")      ; index 1
    (delete-test-article 2)
    (let ((session (make-session)))
      (open-edit session 3)
      (save session 3 "First, revised" "First body, revised")
      (is (equal "First, revised" (classic.schema.alpha:headline (test-article 3))))
      (is (equal "Third" (classic.schema.alpha:headline (test-article 1)))))))

(def-test save-blank-title-refused ()
  "A save with a blank title changes nothing, reports the error on the
   title, and keeps the submitted body for the editor."
  (with-clean-blog
    (write-test-article "Kept" "Kept body")
    (let ((session (make-session)))
      (open-edit session 1)
      (save session 1 "" "Changed body")
      (assert-that (test-article 1) (has-accessors 'classic.schema.alpha:headline "Kept"
                                                   'classic.schema.alpha:body "Kept body"))
      (assert-that (session-errors session) (contains (has-plist-entries :field :title)))
      (is (equal "Changed body" (load-body session))))))

(def-test save-of-a-missing-article-rejected ()
  "A save whose index names no article is answered with an error."
  (with-clean-blog
    (write-test-article "Only")
    (let ((session (make-session)))
      (open-edit session 1)
      (assert-that (save session 9 "Title" "Body") (has-plist-entries :error (has-type 'string))))))

(def-test save-condition-reported-on-the-form ()
  "A condition Classic signals while saving is reported as an error of the
   whole form, and the article is unchanged."
  (with-clean-blog
    (write-test-article "Kept" "Kept body")
    (let ((session (make-session)))
      (open-edit session 1)
      (let ((demo.access:*default-account* nil))
        (save session 1 "Refused" "Refused body"))
      (is (equal "Kept" (classic.schema.alpha:headline (test-article 1))))
      (assert-that (session-errors session)
                   (contains (has-plist-entries :field nil :message (has-type 'string)))))))

(def-test text-protocol-only-loads ()
  "The text protocol only loads: a request to save through it is answered
   with an error, and the article is unchanged."
  (with-clean-blog
    (write-test-article "Kept" "Kept body")
    (let ((session (make-session)))
      (open-edit session 1)
      (assert-that (call-cms session "{\"text\":[\"Replaced\"]}")
                   (has-plist-entries :error (has-type 'string)))
      (is (equal "Kept body" (classic.schema.alpha:body (test-article 1)))))))

;;; =======================================================================
;;; The metadata panel
;;; =======================================================================

(in-suite cms-meta)

(defun field-element (tree name)
  "The element of TREE carrying the field NAME."
  (first (find-trees tree (lambda (n) (equal name (tree-attr n :data-seed-field))))))

(defun categories-element (tree)
  "The list field of TREE's metadata panel holding the categories."
  (field-element tree "keywords"))

(defun rendered-categories (tree)
  "The categories TREE's metadata panel shows."
  (mapcar (lambda (n) (tree-attr n :data-seed-item))
          (find-trees (categories-element tree) (lambda (n) (tree-attr n :data-seed-item)))))

(defun update-meta (session index categories)
  "Submit the metadata panel of the article at INDEX with CATEGORIES."
  (call-cms session (envelope :action "update-meta" :collection "meta"
                              :args `(("index" . ,index))
                              :fields `(("keywords" . ,(coerce categories 'vector))))))

(defun edit-categories (session &rest edit)
  "Edit the categories' list field, with EDIT as the envelope's list
   element, as (op item-or-index)."
  (destructuring-bind (op value) edit
    (call-cms session (envelope :list `(("field" . "keywords") ("op" . ,op)
                                        (,(if (equal op "extend") "item" "index") . ,value))))))

(def-test edit-view-has-the-panel ()
  "The edit view's article form holds the metadata panel: a nested :meta
   collection with the categories as a list field labelled Categories, the
   state, date and author observed, and an Update control submitting the
   panel with the article's index."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp"))
    (let ((session (make-session)))
      (open-edit session 1)
      (let* ((tree (edit-view-tree session))
             (meta (first (find-trees tree (lambda (n) (equal "meta" (tree-attr n :data-seed-collection))))))
             (categories (categories-element tree))
             (update (first (find-trees tree (lambda (n) (equal "update-meta" (tree-attr n :data-action)))))))
        (is (not (null meta)))
        (is (equal "meta article" (tree-attr categories :data-seed-in)))
        (assert-that (rendered-categories tree) (contains "news" "lisp"))
        (is (search "Categories" (tree-text categories)))
        (is (search "draft" (tree-text meta)))
        ;; The article's own date, not the clock's, which may have passed
        ;; midnight since the article was written.
        (is (search (local-time:format-timestring nil (classic.schema.alpha:date-created
                                                       (test-article 1))
                                                  :format '((:year 4) #\- (:month 2) #\- (:day 2)))
                    (tree-text meta)))
        (is (search "Author" (tree-text meta)))
        (is (null (field-element tree "currentState")))
        (is (null (field-element tree "author")))
        (is (equal "meta" (tree-attr update :data-seed-submits)))
        (assert-that (com.inuoe.jzon:parse (tree-attr update :data-args)) (has-hash-entries "index" 1))))))

(def-test create-view-has-the-writable-panel ()
  "The create view's panel holds only the categories, empty, and no Update
   control: Create submits them with the rest."
  (with-clean-blog
    (let* ((tree (create-view-tree))
           (meta (first (find-trees tree (lambda (n) (equal "meta" (tree-attr n :data-seed-collection)))))))
      (is (not (null (categories-element tree))))
      (is (null (rendered-categories tree)))
      (is (null (search "Author" (tree-text meta))))
      (is (null (find-trees tree (lambda (n) (equal "update-meta" (tree-attr n :data-action)))))))))

(def-test categories-edited-as-drafts ()
  "Adding and removing categories edits the panel's draft, which the view
   renders after a refresh, without changing the article."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (edit-categories session "extend" "lisp")
      (edit-categories session "reduce" 0)
      (is (search "data-seed-item=\"lisp\"" (rendered-view session)))
      (is (null (search "data-seed-item=\"news\"" (rendered-view session))))
      (assert-that (test-categories 1) (contains "news")))))

(defun session-categories (session)
  "The categories the CMS's current view shows for SESSION, with its
   drafts, in order, read from the HTML the branch renders."
  (let ((html (rendered-view session)) (found nil))
    (cl-ppcre:do-register-groups (item) ("data-seed-item=\"([^\"]*)\"" html)
      (push item found))
    (nreverse found)))

(defun move-category (session item before)
  "Move the category ITEM before BEFORE, or to the end, in the categories'
   list field."
  (call-cms session (envelope :list `(("field" . "keywords") ("op" . "reposition")
                                      ("item" . ,item) ("before" . ,(or before 'null))))))

(def-test categories-are-sortable ()
  "The categories can be reordered: their list is marked sortable, and each
   category is a group keyed by its value, holding its remove control."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp"))
    (let ((session (make-session)))
      (open-edit session 1)
      (let* ((categories (categories-element (edit-view-tree session)))
             (items (find-trees categories (lambda (n) (tree-attr n :data-seed-item)))))
        (is (equal "keywords" (tree-attr (first-tree categories (lambda (n) (eq :ul (tree-tag n))))
                                         :data-seed-sort)))
        (assert-that (mapcar (lambda (n) (tree-attr n :data-nav-key)) items)
                     (contains "item-news" "item-lisp"))
        (is (equal "remove" (tree-attr (first-tree (first items)
                                                   (lambda (n) (tree-attr n :data-seed-list-op)))
                                       :data-nav-key)))))))

(def-test categories-moved-as-drafts-and-saved-by-update ()
  "Moving a category reorders the panel's draft, which the view renders,
   without changing the article; Update saves the new order."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp" "code"))
    (let ((session (make-session)))
      (open-edit session 1)
      (assert-that (move-category session "code" "news") (has-plist-entries :ok t))
      (assert-that (session-categories session) (contains "code" "news" "lisp"))
      (assert-that (test-categories 1) (contains "news" "lisp" "code"))
      (update-meta session 1 (session-categories session))
      (assert-that (test-categories 1) (contains "code" "news" "lisp")))))

(def-test a-stale-category-move-is-shown ()
  "A move naming a category no longer in the list changes nothing, and the
   refreshed panel says the list has changed."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp"))
    (let ((session (make-session)))
      (open-edit session 1)
      (assert-that (move-category session "rust" "news") (has-plist-entries :ok t))
      (assert-that (session-categories session) (contains "news" "lisp"))
      (is (search "The list has changed" (rendered-view session))))))

(def-test update-meta-saves-the-categories-alone ()
  "Update saves the panel's categories to the article and clears the
   panel's drafts, leaving the title and its draft alone."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (call-cms session (envelope :drafts '(("title" . "Unsaved title"))))
      (edit-categories session "extend" "lisp")
      (update-meta session 1 '("news" "lisp"))
      (assert-that (test-article 1)
                   (has-accessors 'classic.schema.alpha:keywords (contains "news" "lisp")
                                  'classic.schema.alpha:headline "Tagged"))
      (assert-that (session-drafts session)
                   (contains (has-plist-entries :field :title :value "Unsaved title")))
      (is (null (session-errors session))))))

(def-test update-meta-removes-a-category ()
  "Update saves a list with a category removed, while one remains."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp"))
    (let ((session (make-session)))
      (open-edit session 1)
      (update-meta session 1 '("lisp"))
      (assert-that (test-categories 1) (contains "lisp")))))

(def-test update-refuses-removing-the-last-category ()
  "Removing an article's last category, which Classic's edit-article cannot
   do, is refused by Update with an error on the categories, and the
   article is unchanged."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (update-meta session 1 '())
      (assert-that (test-categories 1) (contains "news"))
      (assert-that (session-errors session)
                   (contains (has-plist-entries :field :keywords :collection :meta))))))

(def-test save-refuses-removing-the-last-category ()
  "Saving an article with no categories, which Classic's edit-article
   cannot write, is refused with an error on the categories, and the
   article, its title included, is unchanged."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (call-cms session (envelope :action "save" :collection "article"
                                  :args '(("index" . 1))
                                  :fields `(("title" . "Retitled") ("body" . "Body")
                                            ("keywords" . #()))))
      (assert-that (test-article 1)
                   (has-accessors 'classic.schema.alpha:keywords (contains "news")
                                  'classic.schema.alpha:headline "Tagged"))
      (assert-that (session-errors session)
                   (contains (has-plist-entries :field :keywords :collection :article))))))

(def-test empty-categories-of-an-article-without-any ()
  "An article without categories can be updated and saved with none."
  (with-clean-blog
    (write-test-article "Untagged")
    (let ((session (make-session)))
      (open-edit session 1)
      (update-meta session 1 '())
      (is (null (session-errors session)))
      (call-cms session (envelope :action "save" :collection "article"
                                  :args '(("index" . 1))
                                  :fields `(("title" . "Retitled") ("body" . "Body")
                                            ("keywords" . #()))))
      (is (null (session-errors session)))
      (is (equal "Retitled" (classic.schema.alpha:headline (test-article 1)))))))

(def-test save-saves-the-categories ()
  "Save sends the categories with the other fields, and saves them all."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (call-cms session (envelope :action "save" :collection "article"
                                  :args '(("index" . 1))
                                  :fields `(("title" . "Retitled") ("body" . "New body")
                                            ("keywords" . #("news" "lisp")))))
      (assert-that (test-article 1)
                   (has-accessors 'classic.schema.alpha:keywords (contains "news" "lisp")
                                  'classic.schema.alpha:headline "Retitled"))
      (is (null (session-drafts session))))))

(def-test save-without-the-categories-keeps-them ()
  "A save whose submission does not carry the categories leaves them as
   they are."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (save session 1 "Retitled" "Body")
      (is (null (session-errors session)))
      (assert-that (test-categories 1) (contains "news")))))

(def-test create-writes-the-categories ()
  "Create writes the categories with the article."
  (with-clean-blog
    (let ((session (make-session)))
      (call-cms session (envelope :action "new"))
      (call-cms session (envelope :action "create" :collection "article"
                                  :fields `(("title" . "Tagged") ("body" . "Body")
                                            ("keywords" . #("news")))))
      (assert-that (test-categories 1) (contains "news")))))

(def-test update-meta-of-a-missing-article-rejected ()
  "An update whose index names no article is answered with an error."
  (with-clean-blog
    (write-test-article "Only")
    (let ((session (make-session)))
      (open-edit session 1)
      (assert-that (update-meta session 9 '("news")) (has-plist-entries :error (has-type 'string))))))

;;; =======================================================================
;;; The navigation projection
;;; =======================================================================

(in-suite cms-navigation)

(defun nav-children (element)
  "The marked elements nearest below ELEMENT: its children in the
   navigation projection."
  (let ((found))
    (labels ((walk (node)
               (cond ((and (consp node) (keywordp (first node)))
                      (if (tree-attr node :data-nav)
                          (push node found)
                          (mapc #'walk (tree-children node))))
                     ((consp node) (mapc #'walk node)))))
      (mapc #'walk (tree-children element)))
    (nreverse found)))

(defun groups-have-distinct-keys-p (tree)
  "True if, within every group of TREE, the children's navigation keys are
   distinct."
  (every (lambda (group)
           (let ((keys (mapcar (lambda (n) (tree-attr n :data-nav-key)) (nav-children group))))
             (= (length keys) (length (remove-duplicates keys :test #'equal)))))
         (find-trees tree (lambda (n) (equal "group" (tree-attr n :data-nav))))))

(def-test list-rows-keyed-by-their-index ()
  "Each article's row in the list is reached at its edit control, keyed by
   the article's index, as edit-article counts it (SEED-D40)."
  (with-clean-blog
    (write-test-article "Older")                   ; index 2
    (write-test-article "Newer")                   ; index 1
    (let* ((tree (view-tree (seed.branch.demo.access::cms-list-view)))
           (stops (nav-children tree)))
      (is (equal "group" (tree-attr tree :data-nav)))
      (assert-that (mapcar (lambda (n) (tree-attr n :data-nav-key)) stops) (contains "1" "2"))
      (is (every (lambda (n) (equal "edit" (tree-attr n :data-action))) stops)))))

(def-test views-have-distinct-keys ()
  "In the list, create and edit views, every group's children have
   distinct keys, so that a key names one place."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news" "lisp"))
    (write-test-article "Plain")
    (let ((session (make-session)))
      (is-true (groups-have-distinct-keys-p (view-tree (seed.branch.demo.access::cms-list-view))))
      (is-true (groups-have-distinct-keys-p (create-view-tree)))
      (open-edit session 2)
      (is-true (groups-have-distinct-keys-p (edit-view-tree session))))))

(def-test edit-view-in-the-projection ()
  "The edit view's form is a group whose stops include the title, the body
   and the metadata panel's categories, and whose controls are a toolbar."
  (with-clean-blog
    (write-test-article "Tagged" "Body" '("news"))
    (let ((session (make-session)))
      (open-edit session 1)
      (let* ((tree (edit-view-tree session))
             (form (first (find-trees tree (lambda (n) (equal "article" (tree-attr n :data-nav-key))))))
             (keys (mapcar (lambda (n) (tree-attr n :data-nav-key)) (nav-children form))))
        (is (equal "group" (tree-attr form :data-nav)))
        (is (member "title" keys :test #'equal))
        (is (member "body" keys :test #'equal))
        (is (member "meta" keys :test #'equal))
        (is (find-trees tree (lambda (n) (and (equal "toolbar" (tree-attr n :role))
                                              (equal "group" (tree-attr n :data-nav))))))))))

(def-test place-kept-and-rendered ()
  "The place the client reports for the CMS — its focus, visited map and
   local modes — is kept, and rendered on the root of the CMS's view for a
   reload (SEED-D71)."
  (with-clean-blog
    (write-test-article "Only")
    (let ((session (make-session)))
      (open-edit session 1)
      (call-cms session (envelope :focus "@1/article/title"
                                  :visited '(("@1/article" . "title"))
                                  :modes #("field-editing")))
      (let ((html (rendered-view session)))
        (is (search "data-seed-place" html))
        (is (search "@1/article/title" html))
        (is (search "field-editing" html))))))

(def-test run-suite-rejects-unknown-names (:suite cms)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
