(defpackage #:seed.branch.demo.access
  (:use #:cl)
  ;; Philo replaces from-system-file for reading the catalog data file.
  (:shadowing-import-from #:seed.generate #:seed #:branch
                          #:adapt-from-alist #:adapt-from-json
                          #:philo)
  (:shadowing-import-from #:seed.modulate #:dx #:express #:render
                          #:uic-series #:uic-frame
                          #:aspect #:amake
                          #:uia-based-pane-series #:uia-primal-dual-bank-pane
                          #:uir-patching #:uir-pro-form)
  (:shadowing-import-from #:seed.modulate2 #:make-control
                          #:adapt-envelope #:field-draft #:clear-drafts #:discard-drafts
                          #:validate-submission #:report-errors
                          #:construct #:express-new #:reposition #:sort-member-key
                          #:report-sequence-error #:clear-sequence-errors
                          #:+unresolved-move-message+)
  ;; Classic CMS API — the portal depends on classic.models.common so these
  ;; packages exist by the time load-system-directory processes this file.
  (:shadowing-import-from #:classic.models.common
                          #:write-article #:get-articles #:edit-article #:page-anchor)
  (:shadowing-import-from #:classic.schema.alpha
                          #:headline #:body #:current-state #:date-created #:keywords
                          #:entity-visible-p)
  (:shadowing-import-from #:seed.bridge.classic #:panel-lens #:lens-fields)
  (:import-from #:demo.access #:*blog* #:*default-account*
                #:wiki-page #:wiki-pages #:wiki-title-problem #:wiki-body-problem
                #:write-wiki-page #:revise-wiki-page #:wiki-error #:wiki-error-message
                #:publish-wiki-page #:wiki-missing-links #:wiki-public-answer
                #:*wiki-public-prefix* #:wiki-page-href #:wiki-published-p))

(in-package :seed.branch.demo.access)

(defparameter *system* :demo.access)

;; Philo is pathname-first: resolve the catalog file's location ourselves,
;; rather than passing an ASDF system designator.
(defparameter *catalog-source*
  (asdf:system-relative-pathname :demo.access "catalog.lisp")
  "The tracked catalog, from which the branch's working copy is made.")

(defparameter *catalog-path* nil
  "The catalog file the :catalog branch reads and writes: by default a
   working copy of the tracked catalog, made when first needed, so that its
   moves never change the tracked file (SEED-0022); or another file, as a
   test binds it.")

(defun catalog-working-path ()
  "Where the working copy of the catalog is kept: under the user's data
   directory, apart from the source tree."
  (uiop:xdg-data-home "seed/demo.access/catalog.lisp"))

(defun ensure-catalog-copy (&optional (source *catalog-source*) (target (catalog-working-path)))
  "TARGET, made a copy of SOURCE if it does not exist; one that exists is
   kept, with the moves made in it."
  (unless (probe-file target)
    (ensure-directories-exist target)
    (uiop:copy-file source target))
  target)

(defun catalog-path ()
  "The catalog file the branch reads and writes, its working copy made if
   need be."
  (or *catalog-path* (setf *catalog-path* (ensure-catalog-copy))))

(seed :seed.branch.demo.access
  (:linking . :demo.access)
  (:access :systems systems :to-grow grow :staccess (state of-state state-accessor)))

;;; ---------------------------------------------------------------------------
;;; :summary — portal navigation tabs
;;; ---------------------------------------------------------------------------

(branch :summary
  (lambda (state input)
    (declare (ignore state input))
    (symbol-macrolet ((cbank-primary (grow *system* name nil (list :uimod :cbank-primary)))
                      (cbank-secondary (grow *system* name nil (list :uimod :cbank-secondary))))
      (list
       ;; Tab 1 — existing Philo catalog demo (unchanged)
       (aspect pane-series (:name :catalog :role (patching))
         (let ((name :catalog) (title :catalog-view))
           (list (aspect dual-bank-pane :name name :title title :role (pro-form)
                   :system *system* :controls (list cbank-primary cbank-secondary)))))
       ;; Tab 2 — Classic CMS
       (aspect pane-series (:name :cms :role (patching))
         (let ((name :cms) (title :classic-cms))
           (list (aspect dual-bank-pane :name name :title title :role (pro-form)
                   :system *system* :controls (list cbank-primary cbank-secondary)))))
       ;; Tab 3 — the wiki demo (SEED-0018)
       (aspect pane-series (:name :wiki :role (patching))
         (let ((name :wiki) (title :wiki))
           (list (aspect dual-bank-pane :name name :title title :role (pro-form)
                   :system *system* :controls (list cbank-primary cbank-secondary)))))))))

;;; ---------------------------------------------------------------------------
;;; :view — route to the active tab (unchanged)
;;; ---------------------------------------------------------------------------

(branch :view
  (adapt-from-json :path :session)
  (lambda (state input)
    (declare (ignore input))
    (let ((summary (grow *system* :summary))
          (branch-point (or (of-state :- :view-point) 0)))
      (amake (nth branch-point summary)))))

;;; ---------------------------------------------------------------------------
;;; :catalog — Philo file-access demo (unchanged)
;;; ---------------------------------------------------------------------------

;; The :catalog branch is the demonstration. On a normal render it reads the
;; catalog file through Philo four different ways, builds one new-grammar fx
;; sequence from the results, and expresses it. Because the wrapper fx form
;; carries :by (and no :fx), seed.modulate:express detects the new grammar and
;; delegates to seed.modulate2, producing a manifestation tree. The legacy
;; uic-frame container wrapping that manifestation exercises the modulate/
;; modulate2 bridge.
;;
;; Beside the four readings, the :tools region is a sortable sequence
;; (SEED-0022, SEED-D111): a move reorders the region's forms in the catalog
;; file, each keeping its text as written (SEED-D119).

(defun catalog-tool-forms (&optional (path (catalog-path)))
  "The forms of the catalog's :tools region, in the file's order."
  (philo path :tools :region t))

(defun catalog-tools-view (&optional (path (catalog-path)))
  "The :tools region as a sortable sequence named tools, each tool keyed by
   its name (SEED-D113)."
  (construct '(:by :sorting :name :tools :label "Tools")
             (mapcar #'express-new (catalog-tool-forms path))))

(defun move-catalog-tool (item before &optional (path (catalog-path)))
  "Move the tool whose key is ITEM before the one whose key is BEFORE, or to
   the end, in the catalog at PATH, and return true; return NIL, changing
   nothing, if the keys do not resolve (SEED-D113).  The region is read as
   data to resolve the keys, against the keys its view gives its members;
   each form's text is read by itself, and the texts, reordered, are
   written back as one string over the range of the region's forms, so that
   each keeps its text as written (SEED-D119).  A move that leaves the order
   as it is writes nothing."
  (let* ((forms (catalog-tool-forms path))
         (keys (mapcar (lambda (form) (sort-member-key (express-new form))) forms))
         (indices (loop :for index :below (length forms) :collect index))
         (order (reposition indices item before :key (lambda (index) (nth index keys)))))
    (cond ((null order) nil)
          ((equal order indices) t)
          (t (let ((texts (loop :for index :in order
                                :collect (philo path :tools :offset index :as-string t))))
               (setf (philo path :tools :range (list 0 (length forms)) :as-string t)
                     (format nil "~{~a~^~%~}" texts))
               t)))))

(defparameter +catalog-actions+ '(:reposition)
  "The catalog's actions (SEED-D29): moving a tool.")

(defun catalog-action (name)
  "The declared action NAME names, or NIL.  Names from the client are
   matched against the declared set, never interned."
  (and (stringp name) (find name +catalog-actions+ :test #'string-equal)))

(defun catalog-view-forms (state)
  "The forms of the catalog's view, against which the envelope adapter
   reads its requests: the sortable tools, which hold no fields."
  (declare (ignore state))
  (catalog-tools-view))

(defun catalog-reposition (args)
  "Move a tool as the reposition action's ARGS say — its sequence, item and
   place — reporting a move that does not resolve on the sequence, for the
   refreshed view to show (SEED-D113); refuse a move of another sequence,
   or one whose keys are not strings."
  (destructuring-bind (&key sequence item before &allow-other-keys) args
    (cond ((not (equal sequence "tools"))
           (list :error (format nil "The catalog has no sortable sequence ~s." sequence)))
          ((not (and (stringp item) (or (null before) (stringp before))))
           (list :error "A move names its item and its place by their keys."))
          (t (if (move-catalog-tool item before)
                 (clear-sequence-errors :tools)
                 (report-sequence-error :tools +unresolved-move-message+))
             (list :ok t)))))

(defun catalog-view (state)
  "The catalog's view: Philo's four readings of the catalog file, and its
   sortable tools."
  (let* ((path (catalog-path))
         (members
           (append
            ;; 1. Single read: the first form after :tools.
            (list "Single  (philo path :tools):"
                  (philo path :tools))
            ;; 2. Offset read: the third form after :tools.
            (list "Offset  (philo path :tools :offset 2):"
                  (philo path :tools :offset 2))
            ;; 3. Range read: forms [0,3) after :quantities (a list).
            (list "Range   (philo path :quantities :range '(0 3)):")
            (philo path :quantities :range '(0 3))
            ;; 4. Region read: every form in the :colors region (a list).
            (list "Region  (philo path :colors :region t):")
            (philo path :colors :region t))))
    (render-branch-view state
                        (dx (:as :catalog-view)
                            (express (list 'fx members '(:by :observing)))
                            "Sortable (philo path :tools :region t), moved with (setf philo):"
                            (catalog-tools-view path)))))

(branch :catalog
  (adapt-from-alist :system :branch :face)
  (adapt-envelope #'catalog-view-forms)
  (adapt-from-json :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod height width action args &allow-other-keys) input
      (when (or height width)
        (print (list :hh height width)))
      (cond
        (identity :meta-code-form)
        ((eq uimod :cbank-primary) (dx (uic-series :type (:ui :controls)) (list :one)))
        ((eq uimod :cbank-secondary) (dx (uic-series :type (:ui :controls)) (list :one)))
        (action
         (case (catalog-action action)
           (:reposition (catalog-reposition args))
           (t (list :error (format nil "The catalog has no action ~s." action)))))
        (t (catalog-view state))))))

;;; ---------------------------------------------------------------------------
;;; :cms — Classic CMS integration
;;; ---------------------------------------------------------------------------

;;; Articles are addressed by their index as Classic's edit-article counts
;;; it: 1-based, over every article, deleted and archived ones included.  A
;;; position in the list of visible articles would name a different article
;;; once one is deleted.

(defun cms-articles ()
  "Every article, deleted and archived ones included, in the order of
   edit-article's index."
  (get-articles *blog* :include-deleted t))

(defun cms-article (index)
  "The article at edit-article's 1-based INDEX, or NIL."
  (and (integerp index) (plusp index) (nth (1- index) (cms-articles))))

(defun cms-date (timestamp)
  "TIMESTAMP, a local-time timestamp, as the list shows it, or an empty string."
  (if timestamp
      (local-time:format-timestring nil timestamp
                                    :format '(:year #\- (:month 2) #\- (:day 2) #\Space
                                              (:hour 2) #\: (:min 2)))
      ""))

(defun cms-article-row (article index)
  "A row of the article list: ARTICLE's headline, state and date, and a
   control to edit it, carrying its INDEX.  The row's record is the index,
   which keys it in the navigation projection (SEED-D40)."
  (dx (:as :article-row (:layout :horizontal :even) :record index)
      (dx (:as :headline :by :observing) (or (headline article) "(untitled)"))
      (dx (:as :state :by :observing) (or (current-state article) "draft"))
      (dx (:as :date :by :observing) (cms-date (date-created article)))
      (make-control :edit "edit" :args (list :index index))))

(defun cms-list-view ()
  "The article list (Survey A1): a row for each visible article, newest
   first, or a note that there are none."
  (let ((rows (loop :for article :in (cms-articles)
                    :for index :from 1
                    :when (entity-visible-p article)
                      :collect (cms-article-row article index))))
    (if rows
        (dx (:as :article-list) rows)
        (dx (:as :article-list :by :observing)
            "No articles yet. Click 'new' to create one."))))

;;; The metadata panel (Survey A3) is generated by the Classic→fx bridge
;;; from a lens (SEED-DRAFT-classiccms-D19).  The blog has no theme, so the
;;; CMS holds the lens, in Classic's format; it names Classic's slot symbols.
;;; Of the slots it shows, the CMS can write only the categories, through
;;; edit-article (SEED-DRAFT-classiccms-D20).

(defparameter +cms-metadata-lens+
  '(:class classic.models.common:publication-article :purpose :metadata
    ;; The categories can be reordered, besides gaining and losing members
    ;; (SEED-0022).
    :properties ((classic.schema.alpha:keywords :display :list :sorting t)
                 classic.schema.alpha:current-state
                 (classic.schema.alpha:date-created :display :date)
                 classic.schema.alpha:author))
  "The metadata panel's lens, until the blog has a theme to hold it.")

(defun cms-meta-panel (&key article index)
  "The metadata panel, for ARTICLE at INDEX, or for a new article when
   ARTICLE is nil: the nested :meta collection of the fields the bridge
   generates — the categories writable, the rest observed, or for a new
   article only the categories — with, for an article, its own Update
   control."
  (dx (:as :properties :by :collecting :name :meta)
      (append (lens-fields (panel-lens 'classic.models.common:publication-article :metadata
                                       :default +cms-metadata-lens+)
                           article
                           :writable '(keywords)
                           :labels '((keywords . "Categories")))
              (and article
                   (list (make-control :update-meta "Update" :submitting t
                                       :args (list :index index)))))))

;;; The article form (SEED-D30): create and edit are one form, a collection
;;; of the article's fields, whose record is the article's index, or :new
;;; for an article not yet created.

(defun cms-article-form (&key article index)
  "The article form, for ARTICLE at INDEX, or for a new article when ARTICLE
   is nil: a required title, a Markdown body and the metadata panel, in the
   :article collection, with the control that submits it and Back."
  (dx (:as :article-form :by :collecting :name :article :record (or index :new))
      (dx (:by :entering :required :name :title :label "Title")
          (or (and article (headline article)) ""))
      (dx (:as :markdown :by :provision-text :name :body) (list *system* :cms))
      (cms-meta-panel :article article :index index)
      (dx (:as :controls)
          (if article
              (make-control :save "Save" :submitting t :args (list :index index))
              (make-control :create "Create" :submitting t))
          (make-control :back "Back"))))

(defun cms-view-forms (state)
  "The forms of the CMS's current view, against which the envelope adapter
   accepts drafts and submissions."
  (case (of-state :- :cms-mode)
    (:create (cms-article-form))
    (:edit (let* ((index (of-state :- :cms-edit-index))
                  (article (cms-article index)))
             (and article (cms-article-form :article article :index index))))))

(defun cms-record (state)
  "The record the current view's article form edits."
  (case (of-state :- :cms-mode)
    (:create :new)
    (:edit (of-state :- :cms-edit-index))))

(defun render-branch-view (state view)
  "Render VIEW, a manifestation, in the frame of the branch's pane: the
   CMS's and the wiki's."
  (render (funcall state nil :medium)
          (dx (uic-frame :type (:meta-code)) view)))

(defun cms-create-view ()
  "The create view: the article form, empty."
  (dx (:as :create-view) "New Article" (cms-article-form)))

;;; Helper: render the edit view with CodeMirror.

(defun cms-edit-view (state)
  "The edit view (Survey A2): the article form, filled from the article
   being edited, in save mode; or, if its index no longer names an article,
   a note and Back."
  (let* ((index (of-state :- :cms-edit-index))
         (article (cms-article index)))
    (if article
        (dx (:as :edit-view)
            (format nil "Editing: ~a" (or (headline article) "(untitled)"))
            (cms-article-form :article article :index index))
        (dx (:as :edit-view)
            "This article no longer exists."
            (dx (:as :controls) (make-control :back "Back"))))))

;;; Actions are keywords from a closed set (SEED-D29), each handled by one
;;; function.

(defparameter +cms-actions+ '(:new :create :edit :save :update-meta :back)
  "The actions the CMS branch declares.")

(defun cms-action (name)
  "The declared action NAME names, or NIL.  Names from the client are
   matched against the declared set, never interned."
  (and (stringp name) (find name +cms-actions+ :test #'string-equal)))

(defun cms-new (state)
  "Show the create view."
  (of-state :- :cms-mode :create)
  (of-state :- :cms-edit-index nil)
  (list :ok t))

(defun cms-create (state fields)
  "Create an article from the submitted article form (SEED-D28): check the
   fields against the form; if they pass, write the article and clear the
   form's drafts, and otherwise report why, keeping the submitted values."
  (let ((errors (validate-submission (cms-article-form) :article fields)))
    (if errors
        (report-errors :article errors)
        (handler-case
            (progn (write-article *blog* :account *default-account*
                                  :title (getf fields :title) :text (or (getf fields :body) "")
                                  :categories (getf fields :keywords))
                   (clear-drafts :article)
                   (of-state :- :cms-mode nil))
          ;; A condition from Classic, such as a refused write, is an error
          ;; of the whole form.
          (error (condition)
            (report-errors :article (list (list :message (princ-to-string condition)))))))
    (list :ok t)))

(defun cms-edit (state args)
  "Show the edit view for the article whose index, as edit-article counts
   it, the control's arguments carry."
  (let ((index (getf args :index)))
    (cond ((cms-article index)
           (of-state :- :cms-edit-index index)
           (of-state :- :cms-mode :edit)
           (list :ok t))
          (t (list :error (format nil "There is no article ~s." index))))))

(defun cms-categories-errors (article fields)
  "The errors in the categories FIELDS would give ARTICLE: Classic's
   edit-article applies only arguments that are not nil, so it cannot clear
   an article's categories, and removing the last one is refused rather
   than reported as saved (SEED-0015, \"Tensions and Risks\").  Categories
   FIELDS does not carry are left as they are."
  (let ((categories (getf fields :keywords :absent)))
    (when (and (null categories) (keywords article))
      (list (list :field :keywords
                  :message "Classic cannot yet remove an article's last category.")))))

(defun cms-save (state args fields)
  "Save the submitted edit form to the article whose index the Save
   control's arguments carry (SEED-D28, SEED-D30): check the fields against
   the form and the categories' rule; if they pass, save the title, body
   and categories with edit-article and clear the form's drafts, staying in
   the edit view, and otherwise report why, keeping the submitted values."
  (let* ((index (getf args :index))
         (article (cms-article index)))
    (unless article
      (return-from cms-save (list :error (format nil "There is no article ~s." index))))
    (let ((errors (append (validate-submission (cms-article-form :article article :index index)
                                               :article fields)
                          (cms-categories-errors article fields))))
      (if errors
          (report-errors :article errors index)
          (handler-case
              (if (edit-article *blog* index :account *default-account*
                                             :title (getf fields :title)
                                             :text (or (getf fields :body) "")
                                             :categories (getf fields :keywords))
                  (clear-drafts :article index)
                  (report-errors :article (list (list :message "The article could not be saved."))
                                 index))
            ;; A condition from Classic, such as a refused write, is an error
            ;; of the whole form.
            (error (condition)
              (report-errors :article (list (list :message (princ-to-string condition)))
                             index)))))
    (list :ok t)))

(defun cms-update-meta (state args fields)
  "Save the submitted metadata panel — the categories alone — to the article
   whose index the Update control's arguments carry, leaving the drafts of
   the rest of the form for Save: check the fields against the panel; if
   they pass, save the categories with edit-article and clear the panel's
   drafts, and otherwise report why, keeping the submitted values."
  (declare (ignore state))
  (let* ((index (getf args :index))
         (article (cms-article index)))
    (unless article
      (return-from cms-update-meta (list :error (format nil "There is no article ~s." index))))
    (let ((errors (append (validate-submission (cms-meta-panel :article article :index index)
                                               :meta fields)
                          (cms-categories-errors article fields))))
      (if errors
          (report-errors :meta errors index)
          (handler-case
              (if (edit-article *blog* index :account *default-account*
                                             :categories (getf fields :keywords))
                  (clear-drafts :meta index)
                  (report-errors :meta (list (list :message "The categories could not be saved."))
                                 index))
            (error (condition)
              (report-errors :meta (list (list :message (princ-to-string condition)))
                             index)))))
    (list :ok t)))

(defun cms-back (state)
  "Return to the list, discarding the view's drafts."
  (discard-drafts)
  (of-state :- :cms-mode nil)
  (of-state :- :cms-edit-index nil)
  (list :ok t))

;;; The :cms branch.
;;;
;;; Handles three kinds of requests:
;;;   1. /contact/ with the text protocol — the editor's load ({text:[0]}).
;;;   2. /contact/ with an action — the envelope of a new-grammar control or
;;;      form (SEED-D26), read by adapt-envelope; the client then refreshes
;;;      the page.  Drafts are kept by adapt-envelope, which answers requests
;;;      that only send drafts itself.
;;;   3. /render/ with no action/text — renders the current view (list, create,
;;;      or edit) based on session state.

(branch :cms
  (adapt-from-alist :system :branch :face)
  (adapt-envelope #'cms-view-forms)
  (adapt-from-json :text :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod action args fields text
                         &allow-other-keys)
        input
      (cond
        ;; ----- Standard system metadata -----
        (identity :meta-code-form)

        ;; The primary control bank: new-grammar controls, built here so that
        ;; they record this branch's context, though the pane renders them.
        ((eq uimod :cbank-primary)
         (dx (:as :controls) (list (make-control :new "new"))))

        ((eq uimod :cbank-secondary)
         (dx (uic-series :type (:ui :controls)) (list :one)))

        ;; ----- The editor's text protocol (via /contact/) -----
        ;; Load: text = (0).  The body's draft, when there is one, so that a
        ;; refresh does not replace unsaved text (SEED-D34); else the stored
        ;; body.  The body is saved with the article form, not through here.
        (text
         (if (and (listp text) (eql 0 (first text)))
             (let ((article (and (eq :edit (of-state :- :cms-mode))
                                 (cms-article (of-state :- :cms-edit-index)))))
               (list :text (or (field-draft :body (cms-record state))
                               (and article (body article))
                               "")))
             (list :error "The text protocol only loads; the body is saved with the form.")))

        ;; ----- Actions (via /contact/, followed by refresh) -----
        (action
         (case (cms-action action)
           (:new    (cms-new state))
           (:create (cms-create state fields))
           (:edit   (cms-edit state args))
           (:save   (cms-save state args fields))
           (:update-meta (cms-update-meta state args fields))
           (:back   (cms-back state))
           (t (list :error (format nil "The CMS has no action ~s." action)))))

        ;; ----- Default render (via /render/) -----
        (t (case (of-state :- :cms-mode)
             (:create (render-branch-view state (cms-create-view)))
             (:edit   (render-branch-view state (cms-edit-view state)))
             (t       (render-branch-view state (cms-list-view)))))))))

;;; ---------------------------------------------------------------------------
;;; :wiki — the wiki demo's authoring branch (SEED-0018)
;;; ---------------------------------------------------------------------------

;;; The CMS's shape for the wiki's pages (SEED-D75): a list, and one form
;;; for create and edit.  Pages are addressed by their anchors, never by
;;; position, and a page's anchor is its title when it is written, kept
;;; when the title changes, since Classic does not rename pages and links
;;; name them by it.  The branch reaches Classic's wiki only through
;;; demo.access's access layer.

(defun wiki-missing-links-mark (page)
  "How many of PAGE's links name pages not yet written, as the list marks
   it, or NIL when none do (SEED-D80)."
  (let ((count (length (wiki-missing-links page))))
    (and (plusp count)
         (format nil "~d link~:p to pages not yet written" count))))

(defun wiki-page-row (page)
  "A row of the list of pages: PAGE's title and state, a mark if it links
   to pages not yet written, and a control to edit it, carrying its anchor.
   The row's record is the anchor, which keys it in the navigation
   projection (SEED-D40)."
  (let ((anchor (page-anchor page))
        (mark (wiki-missing-links-mark page)))
    (dx (:as :page-row (:layout :horizontal :even) :record anchor)
        (remove nil (list (dx (:as :headline :by :observing) (headline page))
                          (dx (:as :state :by :observing) (or (current-state page) "draft"))
                          (and mark (dx (:as :missing-links :by :observing) mark))
                          (make-control :edit "edit" :args (list :anchor anchor)))))))

(defun wiki-list-view ()
  "The list of pages: a row for each page not deleted, by title, or a note
   that there are none."
  (let ((rows (mapcar #'wiki-page-row (wiki-pages))))
    (if rows
        (dx (:as :page-list) rows)
        (dx (:as :page-list :by :observing) "No pages yet. Click 'new' to write one."))))

(defun wiki-page-form (&key page)
  "The page form, for PAGE, or for a new page when PAGE is nil: a required
   title and a Markdown body, in the :page collection, whose record is the
   page's anchor, or :new; with the control that submits it, and Back."
  (let ((anchor (and page (page-anchor page))))
    (dx (:as :page-form :by :collecting :name :page :record (or anchor :new))
        (dx (:by :entering :required :name :title :label "Title")
            (or (and page (headline page)) ""))
        (dx (:as :markdown :by :provision-text :name :body) (list *system* :wiki))
        (dx (:as :controls)
            (remove nil (list (if page
                                  (make-control :save "Save" :submitting t :args (list :anchor anchor))
                                  (make-control :create "Create" :submitting t))
                              ;; A draft is published as it is stored, apart
                              ;; from the form's unsaved changes (SEED-D79).
                              (and page (equal "draft" (current-state page))
                                   (make-control :publish "Publish" :args (list :anchor anchor)))
                              (make-control :back "Back")))))))

(defun wiki-edit-page (state)
  "The page the edit view edits, or NIL."
  (let ((anchor (of-state :- :wiki-edit-anchor)))
    (and anchor (wiki-page anchor))))

(defun wiki-view-forms (state)
  "The forms of the wiki's current view, against which the envelope adapter
   accepts drafts and submissions."
  (case (of-state :- :wiki-mode)
    (:create (wiki-page-form))
    (:edit (let ((page (wiki-edit-page state)))
             (and page (wiki-page-form :page page))))))

(defun wiki-record (state)
  "The record the current view's page form edits."
  (case (of-state :- :wiki-mode)
    (:create :new)
    (:edit (of-state :- :wiki-edit-anchor))))

(defun wiki-create-view ()
  "The create view: the page form, empty."
  (dx (:as :create-view) "New Page" (wiki-page-form)))

(defun wiki-edit-view (state)
  "The edit view: the page form, filled from the page, with its anchor
   shown, which does not change; or, if the page no longer exists, a note
   and Back."
  (let ((page (wiki-edit-page state)))
    (if page
        (let ((missing (wiki-missing-links page)))
          (dx (:as :edit-view)
              (remove nil
                      (list (format nil "Editing: ~a" (headline page))
                            (dx (:as :page-anchor :by :observing)
                                (format nil "Anchor: ~a" (page-anchor page)))
                            (dx (:as :page-state :by :observing)
                                (format nil "State: ~a" (or (current-state page) "draft")))
                            ;; The links to pages not yet written, from
                            ;; Classic's records (SEED-D80).
                            (and missing
                                 (dx (:as :page-missing-links :by :observing)
                                     (format nil "Links to pages not yet written: ~{~a~^, ~}"
                                             missing)))
                            (wiki-page-form :page page)
                            ;; A published page's public address, which
                            ;; visitors see (SEED-D81), after the form, so
                            ;; that the view opens on its first field.
                            (and (wiki-published-p page)
                                 (dx (:by :linking :name :public-page :label "View the public page")
                                     (wiki-page-href page)))))))
        (dx (:as :edit-view)
            "This page no longer exists."
            (dx (:as :controls) (make-control :back "Back"))))))

(defparameter +wiki-actions+ '(:new :create :edit :save :publish :back)
  "The actions the wiki's branch declares.")

(defun wiki-action (name)
  "The declared action NAME names, or NIL; never interned."
  (and (stringp name) (find name +wiki-actions+ :test #'string-equal)))

(defun wiki-field-errors (form fields &key new)
  "The errors in FIELDS, submitted from FORM: those the form's description
   finds, or else those of the access layer's rules — a title that cannot
   name a NEW page, and a body too long."
  (or (validate-submission form :page fields)
      (append (let ((problem (and new (wiki-title-problem (getf fields :title)))))
                (and problem (list (list :field :title :message problem))))
              (let ((problem (wiki-body-problem (or (getf fields :body) ""))))
                (and problem (list (list :field :body :message problem)))))))

(defun wiki-new (state)
  "Show the create view."
  (of-state :- :wiki-mode :create)
  (of-state :- :wiki-edit-anchor nil)
  (list :ok t))

(defun wiki-create (state fields)
  "Write a draft from the submitted page form (SEED-D28): check the fields;
   if they pass, write the page, clear the form's drafts and return to the
   list, and otherwise report why, keeping the submitted values."
  (let ((errors (wiki-field-errors (wiki-page-form) fields :new t)))
    (if errors
        (report-errors :page errors)
        (handler-case
            (progn (write-wiki-page (getf fields :title) (or (getf fields :body) ""))
                   (clear-drafts :page)
                   (of-state :- :wiki-mode nil))
          ;; A refusal from the access layer is an error of the whole form.
          (wiki-error (condition)
            (report-errors :page (list (list :message (wiki-error-message condition)))))))
    (list :ok t)))

(defun wiki-edit (state args)
  "Show the edit view of the page whose anchor the control's arguments
   carry."
  (let ((page (wiki-page (or (getf args :anchor) ""))))
    (cond (page
           (of-state :- :wiki-edit-anchor (page-anchor page))
           (of-state :- :wiki-mode :edit)
           (list :ok t))
          (t (list :error (format nil "There is no page ~s." (getf args :anchor)))))))

(defun wiki-save (state args fields)
  "Save the submitted page form to the page whose anchor the Save control's
   arguments carry: check the fields; if they pass, save the title and body,
   keeping the anchor, and clear the form's drafts, staying in the edit
   view, and otherwise report why, keeping the submitted values."
  (declare (ignore state))
  (let* ((anchor (getf args :anchor))
         (page (and anchor (wiki-page anchor))))
    (unless page
      (return-from wiki-save (list :error (format nil "There is no page ~s." anchor))))
    (let ((errors (wiki-field-errors (wiki-page-form :page page) fields)))
      (if errors
          (report-errors :page errors anchor)
          (handler-case
              (progn (revise-wiki-page anchor :title (getf fields :title) :body (getf fields :body))
                     (clear-drafts :page anchor))
            (wiki-error (condition)
              (report-errors :page (list (list :message (wiki-error-message condition)))
                             anchor)))))
    (list :ok t)))

(defun wiki-publish (state args)
  "Publish the page whose anchor the Publish control's arguments carry, as
   it is stored (SEED-D79), staying in the edit view; answer the access
   layer's refusal as an error."
  (declare (ignore state))
  (handler-case (progn (publish-wiki-page (or (getf args :anchor) ""))
                       (list :ok t))
    (wiki-error (condition)
      (list :error (wiki-error-message condition)))))

(defun wiki-back (state)
  "Return to the list, discarding the view's drafts."
  (discard-drafts)
  (of-state :- :wiki-mode nil)
  (of-state :- :wiki-edit-anchor nil)
  (list :ok t))

;;; The :wiki branch, answering as the CMS's does: the editor's text
;;; protocol, actions, and the default render of the current view.

(branch :wiki
  (adapt-from-alist :system :branch :face)
  (adapt-envelope #'wiki-view-forms)
  (adapt-from-json :text :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod action args fields text &allow-other-keys)
        input
      (cond
        (identity :meta-code-form)

        ;; The primary control bank, built here so that it records this
        ;; branch's context.
        ((eq uimod :cbank-primary)
         (dx (:as :controls)
             (list (make-control :new "new")
                   (dx (:by :linking :name :public-index :label "The public pages")
                       *wiki-public-prefix*))))

        ((eq uimod :cbank-secondary)
         (dx (uic-series :type (:ui :controls)) (list :one)))

        ;; The editor's text protocol: load the body's draft, or the stored
        ;; body.  The body is saved with the page form.
        (text
         (if (and (listp text) (eql 0 (first text)))
             (let ((page (and (eq :edit (of-state :- :wiki-mode)) (wiki-edit-page state))))
               (list :text (or (field-draft :body (wiki-record state))
                               (and page (body page))
                               "")))
             (list :error "The text protocol only loads; the body is saved with the form.")))

        (action
         (case (wiki-action action)
           (:new    (wiki-new state))
           (:create (wiki-create state fields))
           (:edit   (wiki-edit state args))
           (:save   (wiki-save state args fields))
           (:publish (wiki-publish state args))
           (:back   (wiki-back state))
           (t (list :error (format nil "The wiki has no action ~s." action)))))

        (t (case (of-state :- :wiki-mode)
             (:create (render-branch-view state (wiki-create-view)))
             (:edit   (render-branch-view state (wiki-edit-view state)))
             (t       (render-branch-view state (wiki-list-view)))))))))

;;; ---------------------------------------------------------------------------
;;; :wiki-public — the wiki's public face (SEED-0018, W3)
;;; ---------------------------------------------------------------------------

;;; The portal serves it under /wiki/ (SEED-D77), growing it with no session
;;; and the input (:public path); it only reads.

(branch :wiki-public
  (lambda (state input)
    (declare (ignore state))
    (let ((path (getf input :public)))
      (and (stringp path) (wiki-public-answer path)))))
