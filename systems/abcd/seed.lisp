(defpackage #:seed.branch.abcd
  (:use #:cl)
  (:shadowing-import-from #:seed.generate #:seed #:fx #:branch
                          #:interface-format-form #:load-seed-system
                          #:syspath #:file-to-string
                          #:system-file-to-string #:adapt-from-alist #:adapt-from-json
                          #:from-system-file #:at-path #:at-fx-path #:build-templater #:get-template-metadata
                          #:astr #:setf-value #:abind #:cbind #:text-wrap #:of-array-spec)
  (:shadowing-import-from #:seed.modulate #:dx #:render #:uim-web #:uim-web-stream
                          #:uic-anchor #:uic-page #:uic-frame #:uic-series #:uic-grid
                          #:uicc-button #:uicc-field #:uicc-select #:uich-candle #:spec-graph-interface
                          #:role-cast
                          #:uir-call #:uir-call-refreshing ;; #:uir-call-b
                          #:uir-form #:uir-call-form
                          #:uir-exec
                          #:uir-patching #:uir-form ;; #:uir-contact
                          #:uir-contact-refreshing
                          #:uir-actuatable #:uir-sortable #:uir-reducable #:uir-toggle

                          #:aspect #:amake #:uia-name #:uia-based-pane-series #:uia-primal-dual-bank-pane

                          #:xfurnish
                          #:uir-pro-form #:uir-pro-chart)
  (:shadowing-import-from #:pla.browser.maple #:*flat-sources* #:retrieve-flat-source
                          #:implement-start-controls #:write-to-file
                          #:build-static-page #:concat-files #:build-styles #:build-script-pdnd
                          #:build-script-cmirror #:build-script-pmirror #:build-script-misc)
  (:shadowing-import-from #:seed.sublimate #:instantiate-priority-macro-reader)
  (:shadowing-import-from #:app.chart #:list-entities #:eset #:essource #:span #:espan-weight)
  (:shadowing-import-from #:seed.access #:authorize)
  (:shadowing-import-from #:cl-csv #:read-csv))

(in-package :seed.branch.abcd)

(defparameter *system* :abcd)

(seed :seed.branch.abcd
  (:linking . :abcd)
  (:access :systems systems :to-grow grow :staccess (state of-state state-accessor)))

(defun buttonize (item index)
  (declare (ignore index))
  (make-instance 'uicc-button :base item :type '(:local)))

;; (defun buttonize-calling (item index)
;;   (declare (ignore index))
;;   (make-instance 'uicc-button :base item :type '(:local)
;;                               :role (list (make-instance 'uir-contact :base-key :action))))

(defun buttonize-calling (item index)
  (declare (ignore index))
  (make-instance 'uicc-button :base item :type '(:local)
                              :role (list (make-instance 'uir-call-refreshing :n :action))))

(branch :summary
  (lambda (state input)
    (declare (ignore state input))
    (symbol-macrolet ((cbank-primary (grow *system* name nil (list :uimod :cbank-primary)))
                      (cbank-secondary (grow *system* name nil (list :uimod :cbank-secondary))))
      (list (aspect pane-series (:name :start :role (patching))
              ;; (let ((name :create)   (title :welcome))
              (dx (uic-page :type (:column))
                  '(:div :class "column-inner" (:h2 "Welcome")
                    (:p "This is a financial analysis chart tool.")))
              ;; (aspect dual-bank-pane :name name :title title
              ;;   :system *system* :controls (list cbank-primary cbank-secondary))
              ;; )
              (let ((name :nav)      (title :browse))
                (aspect dual-bank-pane :name name :title title :role (pro-form)
                  :system *system* :controls (list cbank-primary cbank-secondary))))
            (aspect pane-series (:name :chart :role (patching))
              (let ((name :chart)    (title :chart-candle))
                (aspect dual-bank-pane :name name :title title :role (pro-chart)
                  :system *system* :controls (list cbank-primary cbank-secondary)))
              (let ((name :chentity) (title :entities-view))
                (aspect dual-bank-pane :name name :title title :role (pro-form)
                  :system *system* :controls (list cbank-primary cbank-secondary))))))))

(branch :view
  (adapt-from-json :path :session)
  (lambda (state input)
    (destructuring-bind (&key session &allow-other-keys) input
      (let ((summary (grow *system* :summary))
            (branch-point (or (of-state :- :view-point) 0)))
        (amake (nth branch-point summary))))))

(branch :create
  (adapt-from-json :point)
  (lambda (state input)
    (destructuring-bind (&key uimod &allow-other-keys) input
      (cond (uimod (values nil t))
            (t "This is a financial chart analysis tool.")))))

;;; The list of analyses (SEED-0029, step 7; SEED-D139): a row for each
;;; analysis, by its name, or, viewed blind, by its place (SEED-D140), with
;;; a control showing it in the chart and the figures' pane; and the form
;;; creating one, a collection of its name, its description and whether it
;;; is viewed blind.  An analysis is named to the page by its record, a
;;; digest of its directory's name, never by its place, which a new
;;; analysis may shift, nor by its directory's name, which may name a blind
;;; analysis's asset.

(defun chart-analysis-directory (state)
  "The directory of the analysis the list of analyses has chosen, by its
   record, or else the first analysis."
  (or (abcd.analysis:find-analysis-directory (of-state :- :analysis))
      (first (abcd.analysis:analysis-directories))))

(defun analysis-row (directory place chosen)
  "A row of the list of analyses: the analysis in DIRECTORY, at PLACE,
   counted from 1, by its name and description, or, viewed blind, as
   Analysis PLACE alone; marked if it is the one CHOSEN, and otherwise with
   a control showing it.  Its record is the analysis's, which keys it in
   the navigation projection (SEED-D40)."
  (let ((record (abcd.analysis:analysis-record directory)))
    (multiple-value-bind (title description)
        (handler-case
            (destructuring-bind (&key (name "") (description "") blind &allow-other-keys)
                (abcd.analysis:read-analysis-properties directory)
              (if blind
                  (values (format nil "Analysis ~d" place) "")
                  (values name description)))
          (abcd.analysis:analysis-error ()
            (values (format nil "Analysis ~d, which cannot be read" place) "")))
      (dx (:as :analysis-row (:layout :horizontal :even) :record record)
          (remove nil (list (dx (:as :title :by :observing) title)
                            (and (stringp description) (plusp (length description))
                                 (dx (:as :description :by :observing) description))
                            (if chosen
                                (dx (:as :chosen :by :observing) "showing")
                                (seed.modulate2:make-control :choose "show"
                                                             :args (list :analysis record)))))))))

(defun analysis-list (state)
  "The list of analyses, in the order of their directories, or a note that
   there are none."
  (let ((chosen (chart-analysis-directory state))
        (directories (abcd.analysis:analysis-directories)))
    (if directories
        (dx (:as :analysis-list)
            (loop :for directory :in directories
                  :for place :from 1
                  :collect (analysis-row directory place (equal directory chosen))))
        (dx (:as :analysis-list :by :observing) "No analyses yet. Choose New analysis to create one."))))

(defun analysis-form ()
  "The form creating an analysis: its required name, its description, and
   whether it is viewed blind, in the :analysis collection, whose record is
   :new, with Create, which submits it, and Cancel."
  (dx (:as :analysis-form :by :collecting :name :analysis :record :new)
      (dx (:by :entering :required :name :analysis-name :label "Name") "")
      (dx (:by :entering :name :description :label "Description") "")
      (dx (:by :choosing (:options "no" "yes") :name :blind :label "Viewed blind") "no")
      (dx (:as :controls)
          (seed.modulate2:make-control :create "Create" :submitting t)
          (seed.modulate2:make-control :cancel "Cancel"))))

(defun nav-view-forms (state)
  "The forms of the list's current view, against which the envelope adapter
   accepts drafts and submissions: the form creating an analysis, while it
   is open."
  (and (of-state :- :analysis-creating) (analysis-form)))

(defun nav-view (state)
  "The list's view: the form creating an analysis, while it is open, and the
   list of analyses."
  (if (of-state :- :analysis-creating)
      (dx (:as :analyses-view)
          (dx (:as :analysis-create) "New analysis" (analysis-form))
          (analysis-list state))
      (dx (:as :analyses-view) (analysis-list state))))

(defparameter +nav-actions+ '(:new :create :cancel :choose)
  "The actions the list of analyses declares.")

(defun nav-action (name)
  "The declared action NAME names, or NIL; never interned."
  (and (stringp name) (find name +nav-actions+ :test #'string-equal)))

(defun nav-choose (state args)
  "Show the analysis whose record the control's arguments carry."
  (let ((directory (abcd.analysis:find-analysis-directory (getf args :analysis))))
    (cond (directory (of-state :- :analysis (abcd.analysis:analysis-record directory))
                     (list :ok t))
          (t (list :error (format nil "There is no analysis ~s." (getf args :analysis)))))))

(defun nav-create (state fields)
  "Create an analysis from the submitted form (SEED-D28): check the fields
   against the form; if they pass, create it, show it, and close the form,
   clearing its drafts; and otherwise report why, keeping the submitted
   values."
  (let ((errors (seed.modulate2:validate-submission (analysis-form) :analysis fields)))
    (if errors
        (seed.modulate2:report-errors :analysis errors)
        (handler-case
            (let ((directory (abcd.analysis:create-analysis
                              (getf fields :analysis-name)
                              :description (or (getf fields :description) "")
                              :blind (equal "yes" (getf fields :blind)))))
              (seed.modulate2:clear-drafts :analysis)
              (of-state :- :analysis-creating nil)
              (of-state :- :analysis (abcd.analysis:analysis-record directory)))
          (abcd.analysis:analysis-error (condition)
            (seed.modulate2:report-errors
             :analysis (list (list :message (abcd.analysis:analysis-error-message condition)))))))
    (list :ok t)))

;;; The :nav branch: actions, through the envelope, and the default render
;;; of the list's view; JSON that is not an envelope, such as the size the
;;; pane reports when it starts, is read as a plist.
(branch :nav
  (adapt-from-alist :system :branch :face)
  (seed.modulate2:adapt-envelope #'nav-view-forms)
  (adapt-from-json :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod action args fields &allow-other-keys) input
      (cond (identity (values nil))
            ((eq uimod :cbank-primary)
             (dx (:as :controls) (list (seed.modulate2:make-control :new "New analysis"))))
            ((eq uimod :cbank-secondary)
             (dx (uic-series :type (:ui :controls) :map #'buttonize) (list)))
            ((null state) nil)
            (action
             (case (nav-action action)
               (:new    (of-state :- :analysis-creating t) (list :ok t))
               (:cancel (seed.modulate2:discard-drafts) (of-state :- :analysis-creating nil) (list :ok t))
               (:create (nav-create state fields))
               (:choose (nav-choose state args))
               (t (list :error (format nil "The list of analyses has no action ~s." action)))))
            (t (render (funcall state nil :medium)
                       (dx (uic-frame :type (:meta-code)) (nav-view state))))))))

(defun drafted-figures (state analysis bars)
  "ANALYSIS's figures as their drafts in the figures' form leave them
   (SEED-D136), so that a figure dragged and left for another is drawn
   where it was left (SEED-D141): each read back from its drafts, if it has
   any that can be read, and else as it is stored.  Drafts are those of the
   figures' branch, for this analysis alone; BARS are its bars, which a
   blind analysis's counts are read among."
  (let ((drafts (and (equal (analysis-key analysis) (of-state :- :figure-analysis))
                     (seed.modulate2:branch-drafts state *system* :chentity))))
    (mapcar (lambda (figure)
              (let ((fields (loop :for draft :in drafts
                                  :when (equal (seed.app.fin-chart:figure-id figure) (getf draft :record))
                                    :append (list (getf draft :field) (getf draft :value)))))
                (or (and fields
                         (seed.mod.fin-chart:submitted-figure figure fields
                                                              :blind (abcd.analysis:analysis-blind analysis)
                                                              :bars bars))
                    figure)))
            (abcd.analysis:analysis-figures analysis))))

(defun chart-reply (state)
  "What the chart is answered with when it asks for its data (SEED-D138):
   the chosen analysis's name, precision, bars and figures, read as data,
   the figures as their drafts leave them, and, for a blind analysis,
   presented as counts of bars (SEED-D140); and the view editing its
   figures, the figures' branch, with the figure it has selected, to which
   the chart reports what is done to them (SEED-D136, SEED-D142)."
  (let ((directory (chart-analysis-directory state)))
    (if (and directory (probe-file (abcd.analysis:analysis-file directory)))
        (let* ((analysis (abcd.analysis:read-analysis directory))
               (bars (abcd.analysis:analysis-bars analysis))
               (selected (selected-figure state analysis)))
          (seed.mod.fin-chart:chart-data :name (abcd.analysis:analysis-name analysis)
                                         :precision (abcd.analysis:analysis-precision analysis)
                                         :bars bars
                                         :figures (drafted-figures state analysis bars)
                                         :blind (abcd.analysis:analysis-blind analysis)
                                         :editing (list* :system "abcd" :branch "chentity"
                                                         (and selected
                                                              (list :selected (seed.app.fin-chart:figure-id selected))))))
        (seed.mod.fin-chart:chart-data))))

(defun analysis-chart-view ()
  "The chart, in modulate2's forms: a node the client's chart component
   fills from this branch."
  (dx (:as :analysis-chart :by :provision-chart :label "Chart") (list :abcd :chart)))

;;; The chart (SEED-0029, steps 4 and 6a): its pane holds a :provision-chart
;;; node, which the client's component seedChart fills, asking this branch
;;; for its data with (:chart (0)), as the editor asks for its text, and
;;; reporting what is done to its figures to the figures' branch.  Its
;;; primary control bank holds a control for each preset, which draws a
;;; figure of it on the chart, in the client.
(branch :chart
  (adapt-from-json :chart)
  (adapt-from-alist :system :branch :face)
  (lambda (state input)
    (destructuring-bind (&key identity uimod chart &allow-other-keys) input
      (cond (identity :chart)
            ((eq uimod :cbank-primary)
             (dx (:as :controls) (seed.mod.fin-chart:chart-preset-controls)))
            ((eq uimod :cbank-secondary)
             (dx (uic-series :type (:ui :controls) :map #'buttonize) (list)))
            (chart (chart-reply state))
            (state (render (funcall state nil :medium)
                           (dx (uic-frame :type (:meta-code)) (analysis-chart-view))))))))

;;; The figures (SEED-0029, step 5; SEED-D136, SEED-D137, SEED-D141): the
;;; :chentity pane lists the chosen analysis's figures, each selecting
;;; itself, and holds the selected figure's form, derived from its
;;; definition.  The envelope keeps the form's drafts, by field and by
;;; figure, so that a figure left for another keeps its drafts until its own
;;; Save writes them or they are discarded; Save writes the selected figure
;;; alone, into the analysis's file through Philo.  A blind analysis's form
;;; presents its times as counts of bars (SEED-D140).  Leaving an analysis
;;; discards its figures' drafts and selection, since another analysis's
;;; figures may share their identifiers.

(defun chosen-analysis (state)
  "The analysis the list of analyses has chosen, read as data, or NIL if
   there is none; and, if it cannot be read, why, as a second value."
  (let ((directory (chart-analysis-directory state)))
    (and directory (probe-file (abcd.analysis:analysis-file directory))
         (handler-case (abcd.analysis:read-analysis directory)
           (abcd.analysis:analysis-error (condition)
             (values nil (abcd.analysis:analysis-error-message condition)))))))

(defun analysis-key (analysis)
  "What names ANALYSIS among the analyses: its directory, as text."
  (and analysis (namestring (abcd.analysis:analysis-directory analysis))))

(defun selected-figure (state analysis)
  "The figure of ANALYSIS selected for its form, or NIL: the selection holds
   only for the analysis it was made in."
  (and analysis
       (equal (analysis-key analysis) (of-state :- :figure-analysis))
       (of-state :- :figure-selection)
       (abcd.analysis:find-figure analysis (of-state :- :figure-selection))))

(defun forget-other-analysis (state analysis)
  "If ANALYSIS is not the one the figures' drafts and selection were made
   in, discard them, and make it the one."
  (unless (equal (analysis-key analysis) (of-state :- :figure-analysis))
    (seed.modulate2:discard-drafts)
    (of-state :- :figure-selection nil)
    (of-state :- :figure-analysis (analysis-key analysis))))

(defun figure-form-view (analysis figure)
  "FIGURE's form, derived from its definition (SEED-D137), presenting the
   times of a blind ANALYSIS as counts of its bars, with Save, which submits
   it, Discard changes, and Remove figure."
  (let ((blind (abcd.analysis:analysis-blind analysis))
        (id (seed.app.fin-chart:figure-id figure)))
    (seed.mod.fin-chart:figure-collection
     figure :blind blind
            :bars (and blind (abcd.analysis:analysis-bars analysis))
            :controls (list (dx (:as :controls)
                                (seed.modulate2:make-control :save "Save" :submitting t
                                                             :args (list :id id))
                                (seed.modulate2:make-control :discard "Discard changes"
                                                             :args (list :id id))
                                (seed.modulate2:make-control :remove "Remove figure"
                                                             :args (list :id id)))))))

(defun figures-view-forms (state)
  "The forms of the figures' current view, against which the envelope
   adapter accepts drafts and submissions: the selected figure's form."
  (let* ((analysis (chosen-analysis state))
         (figure (selected-figure state analysis)))
    (and figure (figure-form-view analysis figure))))

(defun figure-drafted-p (figure)
  "True if any of FIGURE's fields has a draft."
  (loop :with id := (seed.app.fin-chart:figure-id figure)
        :for name :in (seed.mod.fin-chart:figure-field-names (seed.app.fin-chart:figure-definition figure))
          :thereis (nth-value 1 (seed.modulate2:field-draft name id))))

(defun figure-row (figure selected)
  "A row of the list of figures: FIGURE's identifier and type, a mark if it
   has unsaved changes, and, unless it is the SELECTED figure, which is
   marked as edited, a control selecting it.  The row's record is the
   figure's identifier, which keys it in the navigation projection
   (SEED-D40)."
  (let ((id (seed.app.fin-chart:figure-id figure)))
    (dx (:as :figure-row (:layout :horizontal :even) :record id)
        (remove nil (list (dx (:as :title :by :observing) (seed.mod.fin-chart:figure-title figure))
                          (and (figure-drafted-p figure)
                               (dx (:as :drafted :by :observing) "unsaved changes"))
                          (if selected
                              (dx (:as :selected :by :observing) "editing")
                              (seed.modulate2:make-control :select "select" :args (list :id id))))))))

(defun figures-view (state)
  "The figures' view: the list of the chosen analysis's figures, and the
   selected figure's form, or a note of why there is neither."
  (multiple-value-bind (analysis problem) (chosen-analysis state)
    (cond (problem (dx (:as :figures-view :by :observing) problem))
          ((null analysis) (dx (:as :figures-view :by :observing) "No analysis is chosen."))
          ((null (abcd.analysis:analysis-figures analysis))
           (dx (:as :figures-view :by :observing) "This analysis has no figures yet."))
          (t (let ((figure (selected-figure state analysis)))
               (dx (:as :figures-view)
                   (dx (:as :figure-list)
                       (mapcar (lambda (each) (figure-row each (eq each figure)))
                               (abcd.analysis:analysis-figures analysis)))
                   (if figure
                       (dx (:as :figure-edit)
                           (format nil "Editing ~a" (seed.mod.fin-chart:figure-title figure))
                           (figure-form-view analysis figure))
                       (dx (:as :figure-edit :by :observing)
                           "Select a figure to edit its properties."))))))))

(defparameter +figure-actions+ '(:select :save :discard :create :remove)
  "The actions the figures' branch declares.")

(defun figure-action (name)
  "The declared action NAME names, or NIL; never interned."
  (and (stringp name) (find name +figure-actions+ :test #'string-equal)))

(defun figures-select (state analysis args)
  "Select for the form the figure of ANALYSIS whose identifier the control's
   arguments carry, keeping the drafts of the one selected before
   (SEED-D141)."
  (let ((figure (and analysis (abcd.analysis:find-figure analysis (getf args :id)))))
    (cond (figure (of-state :- :figure-selection (seed.app.fin-chart:figure-id figure))
                  (list :ok t))
          (t (list :error (format nil "There is no figure ~s." (getf args :id)))))))

(defun figures-save (state analysis args fields)
  "Save the submitted form to the selected figure, whose identifier the Save
   control's arguments carry, and to it alone (SEED-D141): check the fields
   against the form, then read them back into a figure, checked against its
   definition; if they pass, write it into the analysis's file through Philo
   and clear its drafts, and otherwise report why, keeping the submitted
   values."
  (let ((figure (selected-figure state analysis))
        (id (getf args :id)))
    (unless (and figure (equal id (seed.app.fin-chart:figure-id figure)))
      (return-from figures-save (list :error (format nil "The figure ~s is not the one selected." id))))
    (let ((errors (seed.modulate2:validate-submission (figure-form-view analysis figure) :figure fields)))
      (unless errors
        (let ((blind (abcd.analysis:analysis-blind analysis)))
          (multiple-value-bind (edited figure-errors)
              (seed.mod.fin-chart:submitted-figure figure fields
                                                   :blind blind
                                                   :bars (and blind (abcd.analysis:analysis-bars analysis)))
            (setf errors figure-errors)
            (when edited
              (handler-case (progn (abcd.analysis:write-figure analysis edited)
                                   (seed.modulate2:clear-drafts :figure id))
                (abcd.analysis:analysis-error (condition)
                  (setf errors (list (list :message (abcd.analysis:analysis-error-message condition))))))))))
      (when errors
        (seed.modulate2:report-errors :figure errors id)))
    (list :ok t)))

(defun figures-discard (state analysis args)
  "Discard the drafts and errors of the selected figure, whose identifier the
   control's arguments carry."
  (let ((figure (selected-figure state analysis)))
    (cond ((and figure (equal (getf args :id) (seed.app.fin-chart:figure-id figure)))
           (seed.modulate2:clear-drafts :figure (getf args :id))
           (list :ok t))
          (t (list :error (format nil "The figure ~s is not the one selected." (getf args :id)))))))

(defun next-figure-id (analysis)
  "An identifier for a new figure of ANALYSIS: f followed by one more than
   the highest number among its identifiers of that form, as f3 after f1
   and f2."
  (format nil "f~d"
          (1+ (loop :for figure :in (abcd.analysis:analysis-figures analysis)
                    :for id := (seed.app.fin-chart:figure-id figure)
                    :maximize (or (and (< 1 (length id)) (char= #\f (char id 0))
                                       (every #'digit-char-p (subseq id 1))
                                       (parse-integer id :start 1))
                                  0)))))

(defun figures-create (state analysis args)
  "Create the figure drawn on the chart (SEED-D136): of the preset whose
   template the arguments name, its anchors as the chart presents them;
   give it the next identifier, write it into the analysis's file at once,
   and select it for its form.  Answer its identifier, or why it was
   refused."
  (let ((definition (find (getf args :template) (seed.app.fin-chart:chart-figures)
                          :key #'seed.mod.fin-chart:template-name :test #'equal)))
    (cond ((null analysis) (list :error "No analysis is chosen."))
          ((null definition) (list :error (format nil "There is no preset ~s." (getf args :template))))
          (t (let ((id (next-figure-id analysis))
                   (blind (abcd.analysis:analysis-blind analysis)))
               (multiple-value-bind (figure errors)
                   (seed.mod.fin-chart:new-figure definition id (getf args :anchors)
                                                  :precision (abcd.analysis:analysis-precision analysis)
                                                  :blind blind
                                                  :bars (and blind (abcd.analysis:analysis-bars analysis)))
                 (if errors
                     (list :error (getf (first errors) :message))
                     (handler-case
                         (progn (abcd.analysis:write-figure analysis figure)
                                (of-state :- :figure-selection id)
                                (list :ok t :id id))
                       (abcd.analysis:analysis-error (condition)
                         (list :error (abcd.analysis:analysis-error-message condition)))))))))))

(defun figures-remove (state analysis args)
  "Remove the selected figure, whose identifier the control's arguments
   carry, from the analysis's file at once, with its drafts and errors, and
   select none."
  (let ((figure (selected-figure state analysis))
        (id (getf args :id)))
    (cond ((and figure (equal id (seed.app.fin-chart:figure-id figure)))
           ;; The drafts are cleared while the view still declares the figure's fields.
           (seed.modulate2:clear-drafts :figure id)
           (handler-case (progn (abcd.analysis:remove-figure analysis id)
                                (of-state :- :figure-selection nil)
                                (list :ok t))
             (abcd.analysis:analysis-error (condition)
               (list :error (abcd.analysis:analysis-error-message condition)))))
          (t (list :error (format nil "The figure ~s is not the one selected." id))))))

;;; The :chentity branch: actions, through the envelope, and the default
;;; render of the figures' view.  Requests that only send drafts, or edit
;;; the ratios' list, the envelope adapter answers itself; any other JSON,
;;; such as the size the pane reports when it starts, is read as a plist.
(branch :chentity
  (adapt-from-alist :system :branch :face)
  (seed.modulate2:adapt-envelope #'figures-view-forms)
  (adapt-from-json :height :width)
  (lambda (state input)
    (destructuring-bind (&key identity uimod action args fields &allow-other-keys) input
      (cond (identity :meta-code-form)
            ((member uimod '(:cbank-primary :cbank-secondary))
             (dx (uic-series :type (:ui :controls) :map #'buttonize) (list)))
            ((null state) nil)
            (t (let ((analysis (chosen-analysis state)))
                 (forget-other-analysis state analysis)
                 (if action
                     (case (figure-action action)
                       (:select  (figures-select state analysis args))
                       (:save    (figures-save state analysis args fields))
                       (:discard (figures-discard state analysis args))
                       (:create  (figures-create state analysis args))
                       (:remove  (figures-remove state analysis args))
                       (t (list :error (format nil "The figures have no action ~s." action))))
                     (render (funcall state nil :medium)
                             (dx (uic-frame :type (:meta-code)) (figures-view state))))))))))
