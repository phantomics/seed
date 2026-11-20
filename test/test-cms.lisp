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
      (is (= 2 (length rows)))
      (is (search "Third" (tree-text (first rows))))
      (is (eql 1 (row-edit-index (first rows))))
      (is (search "First" (tree-text (second rows))))
      (is (eql 3 (row-edit-index (second rows)))))))

;;; =======================================================================
;;; Actions and the edit index
;;; =======================================================================

(in-suite cms-actions)

(def-test unknown-action-rejected ()
  "An action the branch does not declare is answered with an error, not
   interned or ignored."
  (with-clean-blog
    (is (getf (call-cms (make-session) (envelope :action "explode")) :error))
    (is (null (find-symbol "EXPLODE" :keyword)))))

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
      (is (getf (call-cms session (envelope :action "edit" :args '(("index" . 9)))) :error))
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
      (let ((articles (classic.models.common:get-articles demo.access:*blog*)))
        (is (= 1 (length articles)))
        (is (equal "Written" (classic.schema.alpha:headline (first articles))))
        (is (equal "Its body" (classic.schema.alpha:body (first articles)))))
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
      (is (equal '(:title)
                 (mapcar (lambda (e) (getf e :field))
                         (getf (getf (session-value session :seed-reported) :cms) :errors))))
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
      (let ((errors (getf (getf (session-value session :seed-reported) :cms) :errors)))
        (is (= 1 (length errors)))
        (is (null (getf (first errors) :field)))
        (is (stringp (getf (first errors) :message))))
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
        (is (eql 2 (gethash "index" (com.inuoe.jzon:parse (tree-attr save :data-args)))))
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
      (is (equal "Revised" (classic.schema.alpha:headline (test-article 2))))
      (is (equal "Revised body" (classic.schema.alpha:body (test-article 2))))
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
      (is (equal "Kept" (classic.schema.alpha:headline (test-article 1))))
      (is (equal "Kept body" (classic.schema.alpha:body (test-article 1))))
      (is (equal '(:title) (mapcar (lambda (e) (getf e :field)) (session-errors session))))
      (is (equal "Changed body" (load-body session))))))

(def-test save-of-a-missing-article-rejected ()
  "A save whose index names no article is answered with an error."
  (with-clean-blog
    (write-test-article "Only")
    (let ((session (make-session)))
      (open-edit session 1)
      (is (getf (save session 9 "Title" "Body") :error)))))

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
      (is (= 1 (length (session-errors session))))
      (is (null (getf (first (session-errors session)) :field))))))

(def-test text-protocol-only-loads ()
  "The text protocol's save path is gone: a request to save through it is
   answered with an error, and the article is unchanged."
  (with-clean-blog
    (write-test-article "Kept" "Kept body")
    (let ((session (make-session)))
      (open-edit session 1)
      (is (getf (call-cms session "{\"text\":[\"Replaced\"]}") :error))
      (is (equal "Kept body" (classic.schema.alpha:body (test-article 1)))))))
