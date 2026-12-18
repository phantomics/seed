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

(defun point-from-template (form &optional index)
  (let ((x-start (second (nth 3 (second form))))
        (y-start (second (nth 4 (second form))))
        (x-end   (second (nth 5 (second form))))
        (y-end   (second (nth 6 (second form)))))
    (list :type "line" :points (list (list x-start y-start) (list x-end y-end))
          :name (format nil "obj-~a" (or index 0))
          :points-in-flux nil :in-flux nil :ratios nil)))

(branch :create
  (adapt-from-json :point)
  (lambda (state input)
    (destructuring-bind (&key uimod &allow-other-keys) input
      (cond (uimod (values nil t))
            (t "This is a financial chart analysis tool.")))))

(defun old-chart-file (chart-path)
  "The old-grammar chart file of the analysis at CHART-PATH, if it has one.
   Analyses are now data (SEED-D135), and have none: the old chart and its
   figure editor find nothing until KLineChart replaces them (SEED-0029)."
  (probe-file (format nil "~a/chart.lisp" chart-path)))

(defun init-chart-entities (state &optional refresh)
  (when (and state (of-state :- :chart-point))
    (when (and (or refresh (not (of-state :- :chart-entities)))
               (nth (of-state :- :chart-point)
                    (of-state :- :chart-paths)))
      (let ((chart-path (namestring (nth (of-state :- :chart-point)
                                         (of-state :- :chart-paths)))))
        (when (old-chart-file chart-path)
          (instantiate-priority-macro-reader (load (format nil "~a/chart.lisp" chart-path)))
          (of-state :- :chart-entities (from-system-file *system* (format nil "~a/chart.lisp" chart-path)
                                                         :chart-entities)))))))

(defun manifest-file-listing (is-creating path)
  (append (and is-creating
               (list (dx (uic-series :layout (:groups :rows '(2 2))
                                     :type (:series :table-interstitial)
                                     :role ((form)(call)))
                         (dx (uicc-field :name :system-name :type (:string)) "")
                         (dx (uicc-button :role ((call :n :form-input)))
                             "create")
                         "Testing."
                         (dx (uicc-button :role ((call :n :form-input)))
                             "cancel"))))
          ;; Each analysis's properties, read from its file as data (SEED-D135).
          (loop :for ix :from 0 :for dir :in (uiop:subdirectories path)
                :append (let ((props (and (probe-file (abcd.analysis:analysis-file dir))
                                          (abcd.analysis:read-analysis-properties dir))))
                          ;; A blind analysis is shown by its place, not its name (SEED-D140).
                          (destructuring-bind (&key (name "") (description "") blind &allow-other-keys) props
                            (when blind
                              (setf name (format nil "Analysis ~d" (1+ ix)) description ""))
                            (and props (list (dx (uic-series :type (:series))
                                                 (list (dx (uicc-button :role ((contact-refreshing
                                                                                :a (list :point ix))))
                                                           name)
                                                       description)))))))))


(let ((sys-name))
  (branch :nav
    (adapt-from-json :point :action :system-name :data :form-input)
    (adapt-from-alist :system :branch :face)
    (lambda (state input)
      (destructuring-bind (&key identity action data system-name uimod point form-input &allow-other-keys)
          input
        (when data (setf sys-name data))
        (cond (identity (values nil))
              ((eq uimod :cbank-primary)
               (dx (uic-series :type (:ui :controls) :map #'buttonize-calling)
                   (list :create)))
              (form-input
               (case (intern (string-upcase form-input) "KEYWORD")
                 (:create
                  (let* ((tdir-path (asdf:system-relative-pathname *system* "./template/"))
                         (index (length (uiop:subdirectories (asdf:system-relative-pathname
                                                              *system* "./analyses/"))))
                         (apath (asdf:system-relative-pathname
                                 *system* (format nil "./analyses/~4,'0d/" index))))
                    (ensure-directories-exist apath)
                    (quickproject::rewrite-templates tdir-path apath (list :name sys-name :index index))
                    (of-state :- :chart-paths (uiop:subdirectories
                                               (asdf:system-relative-pathname *system* "./analyses/")))))
                 (:cancel (of-state :- :creation-in-progress nil))))
              (action
               (case (intern (string-upcase action) "KEYWORD")
                 (:create (of-state :- :creation-in-progress (not (of-state :- :creation-in-progress))))))
              (state (when point
                       (of-state :- :chart-point point)
                       (init-chart-entities state t))
                     (let ((template-point (of-state :- :template-point)))
                       (destructuring-bind (&key system-name &allow-other-keys) input
                         (render (of-state nil :medium)
                                 (dx (uic-series :type (:ui :list-table))
                                     (manifest-file-listing (of-state :- :creation-in-progress)
                                                            (asdf:system-relative-pathname
                                                             *system* "./analyses/"))))))))))))

(defun chart-analysis-directory (state)
  "The directory of the analysis the list of analyses has chosen, the first
   by default."
  (nth (or (of-state :- :chart-point) 0)
       (uiop:subdirectories (asdf:system-relative-pathname *system* "./analyses/"))))

(defun chart-reply (state)
  "What the chart is answered with when it asks for its data (SEED-D138):
   the chosen analysis's name, precision, bars and figures, read as data,
   and, for a blind analysis, presented as counts of bars (SEED-D140)."
  (let ((directory (chart-analysis-directory state)))
    (if (and directory (probe-file (abcd.analysis:analysis-file directory)))
        (let ((analysis (abcd.analysis:read-analysis directory)))
          (seed.mod.fin-chart:chart-data :name (abcd.analysis:analysis-name analysis)
                                         :precision (abcd.analysis:analysis-precision analysis)
                                         :bars (abcd.analysis:analysis-bars analysis)
                                         :figures (abcd.analysis:analysis-figures analysis)
                                         :blind (abcd.analysis:analysis-blind analysis)))
        (seed.mod.fin-chart:chart-data))))

(defun analysis-chart-view ()
  "The chart, in modulate2's forms: a node the client's chart component
   fills from this branch."
  (dx (:as :analysis-chart :by :provision-chart :label "Chart") (list :abcd :chart)))

;;; The chart (SEED-0029, step 4): its pane holds a :provision-chart node,
;;; which the client's component seedChart fills, asking this branch for its
;;; data with (:chart (0)), as the editor asks for its text.  Its banks are
;;; empty until figures are drawn and edited on it (step 5).
(branch :chart
  (adapt-from-json :chart)
  (adapt-from-alist :system :branch :face)
  (lambda (state input)
    (destructuring-bind (&key identity uimod chart &allow-other-keys) input
      (cond (identity :chart)
            ((member uimod '(:cbank-primary :cbank-secondary))
             (dx (uic-series :type (:ui :controls) :map #'buttonize) (list)))
            (chart (chart-reply state))
            (state (render (funcall state nil :medium)
                           (dx (uic-frame :type (:meta-code)) (analysis-chart-view))))))))

(defmacro fx-path-access (state input accessor)
  (let ((form (gensym)) (dtype-spec (gensym)))
    `(lambda (,state ,input)
       ;; (print (list :ac ,accessor ,input ,state))
       (destructuring-bind (&key data path &allow-other-keys) ,input
         ;; (print (list :db data path))
         (when (and ,state data path)
           (at-fx-path (rest path)
                       (lambda (,form)
                         (let ((,dtype-spec (rest (assoc :type (cddr ,form)))))
                           (setf (second ,form)
                                 (case (first ,dtype-spec)
                                   (:numeric (read-from-string data))
                                   (t data)))))
                       ,accessor))
         ,input))))

(defmacro form-remove (state input accessor)
  `(lambda (,state ,input)
     (destructuring-bind (&key data path &allow-other-keys) ,input
       (when (and ,state data path)
         (at-fx-path (rest path)
                     (lambda (,form)
                       (let ((,dtype-spec (rest (assoc :type (cddr ,form)))))
                         (setf (second ,form)
                               (case (first ,dtype-spec)
                                 (:numeric (read-from-string data))
                                 (t data)))))
                     ,accessor))
       ,input)))

(defmacro form-sort (state input accessor)
  (let ((index (gensym)) (move-to (gensym)) (elist (gensym)))
    `(lambda (,state ,input)
       (destructuring-bind (&key data path sort remove &allow-other-keys) ,input
         (or (and ,state (let ((,elist (second ,accessor)))
                           (and path (cond (sort (destructuring-bind (,index ,move-to) sort
                                                   (let ((moved (nth (1+ ,index) ,elist)))
                                                     (if (zerop ,index) (pop ,elist)
                                                         (rplacd (nthcdr index ,elist)
                                                                 (rest (nthcdr (1+ ,index) ,elist))))
                                                     (if (zerop ,move-to) (setf ,elist (cons moved ,elist))
                                                         (rplacd (nthcdr ,move-to ,elist)
                                                                 (cons moved (nthcdr (1+ ,move-to)
                                                                                     ,elist))))))
                                                 ,accessor
                                                 (list :complete 0))
                                           (remove (if (zerop remove) (pop ,elist)
                                                       (rplacd (nthcdr (1- remove) ,elist)
                                                               (rest (nthcdr remove ,elist))))
                                                   ,accessor
                                                   (values (list :complete 0)
                                                           t))))))
             ,input)))))

(branch :chentity
  (adapt-from-json :data :path :sort :remove :action :mode)
  (adapt-from-alist :system :branch :face)
  (fx-path-access state input (of-state :- :chart-entities))
  (lambda (state input)
    ;; (and state (print (list :en (of-state :- :chart-entities))))
    (destructuring-bind (&key action path &allow-other-keys) input
      ;; (print (list :ccc action path))
      (let ((asym (intern (string-upcase (symbol-munger::camel-case->lisp-name action)) "KEYWORD")))
        (flet ((exprs-to-linespecs (path data-assigner)
                 (loop :for ix :from 0 :for line :in (read-csv path)
                       :collect (destructuring-bind (x-start y-start x-end y-end weight)
                                    (mapcar #'read-from-string line)
                                  (when (gethash x-start (of-state :- :line-map))
                                    (let ((orig-start x-start))
                                      (setf x-start (gethash x-start (of-state :- :line-map))
                                            x-end   (- x-end (- orig-start x-start)))
                                      (funcall data-assigner x-start y-start x-end y-end weight)
                                      ;; (print (list :llx x-start y-start x-end y-end))
                                      ))
                                  ;; (when (gethash x-end (of-state :- :line-map))
                                  ;;   (setf x-end (gethash x-end (of-state :- :line-map))))
                                  ;; (gethash x-start (of-state :- :line-map))
                                  (funcall (of-state :- :line-templater)
                                           :x-start x-start :x-end x-end :weight weight
                                           :y-start y-start :y-end y-end :type "line")))))
          ;; (print (list :aa action asym path (and (find-package "ABCD")
          ;;                                        (find-symbol "CHART-TEST-USDJPY" "ABCD")
          ;;                                        (boundp (find-symbol "CHART-TEST-USDJPY" "ABCD"))
          ;;                                        (list-entities (symbol-value (find-symbol "CHART-TEST-USDJPY"
          ;;                                                                                  "ABCD"))))))
          (case asym
            (:populate
             (let ((edata))
               ;; (at-fx-path (rest path)
               ;;             (lambda (form)
               ;;               (print (list :sc form (second form) (rest path)))
               ;;               ;; (setf form
               ;;               ;;       (append form
               ;;               (setf (rest (second form))
               ;;                     (cons (second (second form))
               ;;                           (print  (exprs-to-linespecs
               ;;                            ;; (pathname (second (third (second (second form)))))
               ;;                            (pathname (second (third (second (cadadr form)))))
               ;;                            (lambda (x-start y-start x-end y-end weight)
               ;;                              (push (list :type "line"
               ;;                                          :points (list (list x-start y-start)
               ;;                                                        (list x-end   y-end))
               ;;                                          :name (format nil "obs-~a" x-start)
               ;;                                          :points-in-flux nil
               ;;                                          :in-flux :nil :ratios nil)
               ;;                                    edata)))))))
               ;;             (of-state :- :chart-entities))
               (let ((form (of-state :- :chart-entities)))
                 ;; (print (list :ff form (setf portal.demo1::aae (cadr form))))
                 (second (third (second (cadadr (fourth (cadr form))))))
                 (setf (second (of-state :- :chart-entities))
                       (append (second (of-state :- :chart-entities))
                               (exprs-to-linespecs
                                ;; (pathname (second (third (second (second form)))))
                                ;; (pathname (second (first (first (cadadr form)))))
                                (pathname (second (third (second (cadadr (fourth (cadr form)))))))
                                (lambda (x-start y-start x-end y-end weight)
                                  (push (list :type "line"
                                              :points (list (list x-start y-start)
                                                            (list x-end   y-end))
                                              :name (format nil "obs-~a" x-start)
                                              :points-in-flux nil
                                              :in-flux :nil :ratios nil)
                                        edata))))
                       (cdddr (second (of-state :- :chart-entities)))
                       (cddddr (second (of-state :- :chart-entities)))))
               ;; (print (list :eee edata))
               (of-state :- :entity-data (append (of-state :- :entity-data) edata)))))))
      input))
  
  (lambda (state input)
    (destructuring-bind (&key data path sort remove action &allow-other-keys) input
      (or (and state (let ((entities (of-state :- :chart-entities)))
                       (let ((elist (second entities)))
                         (and path (cond (sort (destructuring-bind (index move-to) sort
                                                 (let ((moved (nth (1+ index) elist)))
                                                   (if (zerop index) (pop elist)
                                                       (rplacd (nthcdr index elist)
                                                               (rest (nthcdr (1+ index) elist))))
                                                   (if (zerop move-to) (setf elist (cons moved elist))
                                                       (rplacd (nthcdr move-to elist)
                                                               (cons moved (nthcdr (1+ move-to)
                                                                                   elist))))))
                                               (of-state :- :chart-entities entities)
                                               (list :complete 0))
                                         (action
                                          (case (intern (string-upcase action) "KEYWORD")
                                            (:remove (let ((rindex (first (last path))))
                                                       (at-fx-path (butlast (rest path))
                                                                   (lambda (form)
                                                                     (if (zerop rindex) (pop form)
                                                                         (setf (rest (nthcdr (1- rindex) form))
                                                                               (rest (nthcdr     rindex
                                                                                                 form)))))
                                                                   elist)))))
                                         (remove (if (zerop remove) (pop elist)
                                                     (rplacd (nthcdr (1- remove) elist)
                                                             (rest (nthcdr remove elist))))
                                                 (of-state :- :chart-entities entities)
                                                 (values (list :complete 0)
                                                         t)))))))
          input)))
  
  (lambda (state input)
    (destructuring-bind (&key identity uimod action &allow-other-keys) input
      (cond (identity :meta-code-form)
            ((eq uimod :cbank-primary) (dx (uic-series :type (:ui :controls)
                                                         :map #'buttonize-calling)
                                             (list :add-span :add-set :save)))
            ((eq uimod :cbank-secondary) (dx (uic-series :type (:ui :controls)
                                                         :map #'buttonize-calling)
                                             (list :save)))
            (action (let ((chart-path (namestring (nth (of-state :- :chart-point)
                                                       (of-state :- :chart-paths)))))
                      (case (intern (string-upcase action) "KEYWORD")
                        (:save (let ((output))
                                 ;; (setf output (format nil "(progn~%~{~a~%~})" chart-entities))
                                 (when (old-chart-file chart-path)
                                   (setf output (and state (of-state :- :chart-entities))
                                         (from-system-file *system* (format nil "~a/chart.lisp" chart-path)
                                                           :chart-entities)
                                         (of-state :- :chart-entities))
                                   (instantiate-priority-macro-reader
                                     (load (format nil "~a/chart.lisp" chart-path))))
                                 output))
                        (:add-span
                         ;; (of-state :- :line-templater
                         ;;           (funcall (build-templater (from-system-file *system* "sheet.lisp"
                         ;;                                                       :chart-entity-template-line)
                         ;;                                     :type :format)))
                         (setf (cdddr (second (of-state :- :chart-entities)))
                               (cons (apply (of-state :- :line-templater)
                                            (list :type "line" :x-start 0 :y-start 0
                                                  :x-end 0 :y-end 0 :weight 1))
                                     (cdddr (second (of-state :- :chart-entities))))))
                         ;; (print (list :ce (of-state :- :chart-entities))))
                        (:add-set
                         (of-state :- :set-templater
                                   (funcall (build-templater (from-system-file *system* "sheet.lisp"
                                                                               :chart-entity-template-set)
                                                             :type :format)))
                         (setf (cdddr (second (of-state :- :chart-entities)))
                               (cons (of-state :- :set-templater)
                                     (cdddr (second (of-state :- :chart-entities)))))))))
            (t (init-chart-entities state)
               (when state
                 (render (funcall state nil :medium)
                         (dx (uic-frame :type (:meta-code))
                             (seed.modulate::express (of-state :- :chart-entities))))))))))

