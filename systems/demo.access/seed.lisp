(defpackage #:seed.branch.demo.access
  (:use #:cl)
  ;; Philo replaces from-system-file for reading the catalog data file.
  (:shadowing-import-from #:seed.generate #:seed #:branch
                          #:adapt-from-alist #:adapt-from-json
                          #:philo)
  (:shadowing-import-from #:seed.modulate #:dx #:express #:render
                          #:uic-series #:uic-frame
                          #:uicc-button #:uicc-field
                          #:aspect #:amake
                          #:uia-based-pane-series #:uia-primal-dual-bank-pane
                          #:uir-patching #:uir-pro-form
                          #:uir-call-refreshing #:uir-contact-refreshing)
  (:shadowing-import-from #:seed.modulate2 #:make-control
                          #:adapt-envelope #:field-draft #:clear-drafts #:discard-drafts
                          #:validate-submission #:report-errors)
  ;; Classic CMS API — the portal depends on classic.models.common so these
  ;; packages exist by the time load-system-directory processes this file.
  (:shadowing-import-from #:classic.models.common
                          #:write-article #:get-articles #:edit-article)
  (:shadowing-import-from #:classic.schema.alpha
                          #:headline #:body #:current-state #:date-created)
  (:import-from #:demo.access #:*blog* #:*default-account*))

(in-package :seed.branch.demo.access)

(defparameter *system* :demo.access)

;; Philo is pathname-first: resolve the catalog file's location ourselves,
;; rather than passing an ASDF system designator.
(defvar *catalog-path*
  (asdf:system-relative-pathname :demo.access "catalog.lisp"))

;; CodeMirror token for the CMS text editor.  Must match the token that
;; uicc-field :type (:code) generates from (list *system* :cms).
(defvar *cms-cm-token* "cm-texteditor-demo.access-cms")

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
(branch :catalog
  (adapt-from-alist :system :branch :face)
  (adapt-from-json :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod height width &allow-other-keys) input
      (when (or height width)
        (print (list :hh height width)))
      (cond
        (identity :meta-code-form)
        ((eq uimod :cbank-primary) (dx (uic-series :type (:ui :controls)) (list :one)))
        ((eq uimod :cbank-secondary) (dx (uic-series :type (:ui :controls)) (list :one)))
        (t (let* ((path *catalog-path*)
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
             (render (funcall state nil :medium)
                     (dx (uic-frame :type (:meta-code))
                         (express (list 'fx members '(:by :observing)))))))))))

;;; ---------------------------------------------------------------------------
;;; :cms — Classic CMS integration
;;; ---------------------------------------------------------------------------

;;; Helper: render the article list view.

(defun render-cms-list (state)
  "Build the article list view with edit buttons and a 'no articles' fallback."
  (let* ((medium (funcall state nil :medium))
         (articles (get-articles *blog*))
         (items
           (loop :for article :in articles
                 :for ix :from 0
                 :collect (dx (uic-series :type (:series))
                              (list (or (headline article) "(untitled)")
                                    (or (current-state article) "draft")
                                    (make-instance
                                     'uicc-button :base "edit"
                                     :role (list (make-instance
                                                  'uir-contact-refreshing
                                                  :a (list :action "edit"
                                                           :index ix)))))))))
    (render medium
            (dx (uic-frame :type (:meta-code))
                (if items
                    (dx (uic-series :type (:ui :list)) items)
                    "No articles yet. Click 'new' to create one.")))))

;;; The article form (SEED-D30): create and edit are one form, a collection
;;; of the article's fields, whose record is the article's index, or :new
;;; for an article not yet created.

(defun cms-article-form (&key article index)
  "The article form, for ARTICLE at INDEX, or for a new article when ARTICLE
   is nil: a required title and a Markdown body, in the :article collection,
   with the control that submits it and Back."
  (dx (:as :article-form :by :collecting :name :article :record (or index :new))
      (dx (:by :entering :required :name :title) (or (and article (headline article)) ""))
      (dx (:as :markdown :by :provision-text :name :body) (list *system* :cms))
      (dx (:as :controls)
          (if article
              (make-control :save "Save" :submitting t :args (list :index index))
              (make-control :create "Create" :submitting t))
          (make-control :back "Back"))))

(defun cms-view-forms (state)
  "The forms of the CMS's current view, against which the envelope adapter
   accepts drafts and submissions."
  (case (of-state :- :cms-mode)
    (:create (cms-article-form))))

(defun cms-record (state)
  "The record the current view's article form edits."
  (case (of-state :- :cms-mode)
    (:create :new)
    (:edit (of-state :- :cms-edit-index))))

;;; Helper: render the create view.

(defun render-cms-create (state)
  "Build the create view: the article form, empty."
  (render (funcall state nil :medium)
          (dx (uic-frame :type (:meta-code))
              (dx (:as :create-view) "New Article" (cms-article-form)))))

;;; Helper: render the edit view with CodeMirror.

(defun render-cms-edit (state)
  "Build the edit view: article title as a heading, body in a CodeMirror editor,
   and save/back buttons."
  (let* ((medium   (funcall state nil :medium))
         (idx      (of-state :- :cms-edit-index))
         (articles (get-articles *blog*))
         (article  (and idx (nth idx articles)))
         (title    (if article (or (headline article) "(untitled)") "(no article)"))
         ;; Inline JS for the save button: read CodeMirror content from
         ;; window.seedData and send it via fetchContact.
         (save-js
           (format nil "~@{~a~}"
                   "let t='" *cms-cm-token* "';"
                   "if(seedData[t]){"
                   "fetchContact($event.target,mode,"
                   "{text:[seedData[t].state.doc.toString()]},"
                   "{next:'refresh'})}")))
    (render medium
            (dx (uic-frame :type (:meta-code))
                (dx (uic-series :type (:series))
                    (list (format nil "Editing: ~a" title)
                          ;; CodeMirror editor — fetches body text via the text
                          ;; protocol: sends {text:[0]} to this branch on init.
                          (dx (uicc-field :name :text :type (:code))
                              (list *system* :cms))
                          `(:button :class "button" :|x-on:click| ,save-js "Save")
                          ;; A new-grammar control, handled by the client's
                          ;; delegated listener (SEED-0015, step 2).
                          (make-control :back "back")))))))

;;; Actions are keywords from a closed set (SEED-D29), each handled by one
;;; function.

(defparameter +cms-actions+ '(:new :create :edit :back)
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
                                  :title (getf fields :title) :text (or (getf fields :body) ""))
                   (clear-drafts :article)
                   (of-state :- :cms-mode nil))
          ;; A condition from Classic, such as a refused write, is an error
          ;; of the whole form.
          (error (condition)
            (report-errors :article (list (list :message (princ-to-string condition)))))))
    (list :ok t)))

(defun cms-edit (state index)
  "Show the edit view for the article at INDEX."
  (let ((idx (etypecase index
               (integer index)
               (string  (parse-integer index :junk-allowed t))
               (null    0))))
    (of-state :- :cms-edit-index idx)
    (of-state :- :cms-mode :edit))
  (list :ok t))

(defun cms-back (state)
  "Return to the list, discarding the view's drafts."
  (discard-drafts)
  (of-state :- :cms-mode nil)
  (of-state :- :cms-edit-index nil)
  (list :ok t))

;;; The :cms branch.
;;;
;;; Handles three kinds of requests:
;;;   1. /contact/ with text protocol — CodeMirror load ({text:[0]}) and
;;;      save ({text:["content"]}).
;;;   2. /contact/ with an action — the envelope of a new-grammar control or
;;;      form (SEED-D26), read by adapt-envelope, or an old-style payload from
;;;      the list's edit buttons, read by adapt-from-json; the client then
;;;      refreshes the page.  Drafts are kept by adapt-envelope, which answers
;;;      requests that only send drafts itself.
;;;   3. /render/ with no action/text — renders the current view (list, create,
;;;      or edit) based on session state.

(branch :cms
  (adapt-from-alist :system :branch :face)
  (adapt-envelope #'cms-view-forms)
  (adapt-from-json :action :text :index :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod action fields text index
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

        ;; ----- CodeMirror text protocol (via /contact/) -----
        (text
         (let ((edit-idx (of-state :- :cms-edit-index)))
           (cond
             ;; Load: text = (0).  The body's draft, when there is one, so
             ;; that a refresh does not replace unsaved text (SEED-D34).
             ((and (listp text) (numberp (first text)) (zerop (first text)))
              (let* ((articles (get-articles *blog*))
                     (article  (and edit-idx (nth edit-idx articles))))
                (list :text (or (field-draft :body (cms-record state))
                                (and article (body article))
                                ""))))
             ;; Save: text = ("content-line" ...)
             (t
              (when edit-idx
                (let ((content (if (listp text)
                                   (apply #'concatenate 'string text)
                                   (princ-to-string text))))
                  (edit-article *blog* (1+ edit-idx)
                                 :account *default-account*
                                 :text content)))
              (list :text "saved")))))

        ;; ----- Actions (via /contact/, followed by refresh) -----
        (action
         (case (cms-action action)
           (:new    (cms-new state))
           (:create (cms-create state fields))
           (:edit   (cms-edit state index))
           (:back   (cms-back state))
           (t (list :error (format nil "The CMS has no action ~s." action)))))

        ;; ----- Default render (via /render/) -----
        (t (case (of-state :- :cms-mode)
             (:create (render-cms-create state))
             (:edit   (render-cms-edit state))
             (t       (render-cms-list state))))))))
