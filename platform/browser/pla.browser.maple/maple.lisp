;;;; maple.lisp

(in-package #:pla.browser.maple)

(defvar *flat-sources*)

;; The browser's libraries, which portals join into ext.js and ext.css: each
;; a versioned address, the file it is written to if not its address's, and
;; the SHA-256 digest of its octets, which retrieve-flat-source checks
;; (SEED-D89).  Each digest was taken from the library's npm package,
;; checked against the registry's integrity digest, and agrees with the
;; file at the address; Bulmaswatch's theme, whose build Seed uses was never
;; published on npm, is pinned to a commit of the theme's site instead.

(setf *flat-sources*
      '((:htmx "https://unpkg.com/htmx.org@1.9.12/dist/htmx.min.js"
         :sha256 "449317ade7881e949510db614991e195c3a099c4c791c24dacec55f9f4a2a452")
        (:alpine "https://unpkg.com/alpinejs@3.14.8/dist/cdn.js" :file "alpine.js"
         :sha256 "075a34ef4c810d0d31a5721e1a121858b684c57c7e3fb1daeba349fb00477db9")
        (:mousetrap "https://unpkg.com/mousetrap@1.6.5/mousetrap.min.js"
         :sha256 "dac68f8e452bde0e1f12742d3e9742a412d29d877d2fea82e525d0506410bfc1")
        (:dygraph "https://dygraphs.com/2.2.1/dist/dygraph.min.js"
         :sha256 "79022073ab2d4276b204339c19131a686c7176c075c68317a46d6073225a6510")
        (:bulma "https://unpkg.com/bulma@1.0.4/css/bulma.min.css"
         :sha256 "67fa26df1ca9e95d8f2adc7c04fa1b15fa3d24257470ebc10cc68b9aab914bee")
        (:bulma-theme-yeti
         "https://raw.githubusercontent.com/jenil/bulmaswatch/9f392634ff8d6c1fda1fcbabcea28b9f4dd115f4/yeti/bulmaswatch.min.css"
         :sha256 "53c8aee4824edb27b059afa33ba705cd9a403de266271a5ef47233cb2c0787b1")))
 
(defun stream->string (stream &key (initial-size 1024))
  (do* ((buffer (make-array initial-size :adjustable t :fill-pointer t :element-type '(unsigned-byte 8)))
        (buffer-size initial-size)
        (next (read-sequence buffer stream)))
       ((< next buffer-size)
        (setf (fill-pointer buffer) next)
        (return (babel:octets-to-string buffer)))
    (setf buffer-size (* 2 buffer-size))
    (adjust-array buffer buffer-size :fill-pointer t)
    (setf next (read-sequence buffer stream :start next))))

(defun decompose-path (string)
  (let ((split-at (position #\* string)))
    (values (intern (subseq string 0             split-at)        "KEYWORD")
            (intern (subseq string (1+ split-at) (length string)) "KEYWORD"))))

(defun make-public-fetch (faces grow package-name)
  "The public prefixes and public fetch of a portal's FACES, each a list of
   a URL prefix, a system and a branch (SEED-D77), as two values.  The fetch
   answers a path under a prefix with the answer of the face's branch, grown
   by GROW, the portal's function of a system, a branch, a session and an
   input, with no session and the input (:PUBLIC path), in the package
   named PACKAGE-NAME; a prefix no face declares is answered with NIL.  With
   no faces, both values are NIL."
  (values (mapcar #'first faces)
          (and faces
               (lambda (prefix path)
                 (let ((face (assoc prefix faces :test #'string=)))
                   (and face
                        (let ((*package* (find-package package-name)))
                          (funcall grow (second face) (third face) nil (list :public path)))))))))

(defmacro implement-start-controls (to-grow to-start to-restart to-stop &key public)
  "Define TO-START, TO-RESTART and TO-STOP, the controls of a portal's HTTP
   service, whose views and posts reach its systems' branches through
   TO-GROW.  PUBLIC lists the portal's public faces, each a URL prefix, a
   system and a branch, served without a session (SEED-D77)."
  (let ((pkg-name (gensym)) (key (gensym)) (params (gensym)) (session-api (gensym))
        (input (gensym)) (port (gensym)) (value (gensym)) (stopper (gensym)) (in-string (gensym))
        (restarter (gensym)) (system-name (gensym)) (branch-name (gensym)) (p (gensym))
        (public-prefixes (gensym)) (public-fetch (gensym)))
    `(let ((,pkg-name (intern (package-name (symbol-package ',to-start)) "KEYWORD")))
       (proclaim '(special ,to-start ,to-restart ,to-stop))
       (flet ((get-name (,key ,params)
                (let ((,value (rest (assoc ,key ,params :test #'string=))))
                  (and ,value (intern (string-upcase ,value) "KEYWORD")))))
         (setf (symbol-function ',to-start)
               (lambda (&optional (,port 9090))
                 (multiple-value-bind (,public-prefixes ,public-fetch)
                     (make-public-fetch ',public ',to-grow ,pkg-name)
                   (multiple-value-bind (,stopper ,restarter)
                       (http-contact-service-start
                        :package-name ,pkg-name :port ,port
                        :public-prefixes ,public-prefixes :public-fetch ,public-fetch
                        :interactor-fetch (lambda (,params ,session-api)
                                            (let ((*package* (find-package ,pkg-name))
                                                  (,input (second (assoc "input" ,params :test #'string=))))
                                              (multiple-value-bind (,system-name ,branch-name)
                                                  (decompose-path (rest (assoc "path" ,params :test #'string=)))
                                                ;; (print (list :par ,params ,session-api ;; ,in-string
                                                ;;              ,pkg-name (package-name *package*)))
                                                (json-convert-to (,to-grow ,system-name ,branch-name ,session-api
                                                                           (stream->string ,input))))))
                        :renderer-fetch (lambda (,params ,session-api)
                                          ;; (print (list :par2 ,params ,session-api))
                                          (let ((*package* (find-package ,pkg-name))
                                                (,system-name (get-name "system" ,params))
                                                (,branch-name (get-name "branch" ,params)))
                                            (,to-grow ,system-name ,branch-name ,session-api ,params))))
                     (setf (symbol-function ',to-stop)    ,stopper
                           (symbol-function ',to-restart) ,restarter)))))))))

;; (defmacro implement-start-controls (to-grow to-start to-restart to-stop)
;;   (let ((pkg-name (gensym)) (key (gensym)) (params (gensym)) (session-api (gensym))
;;         (input (gensym)) (port (gensym)) (value (gensym)) (stopper (gensym))
;;         (restarter (gensym)) (system-name (gensym)) (branch-name (gensym)) (p (gensym)))
;;     `(let ((,pkg-name (intern (package-name (symbol-package ',to-start)) "KEYWORD")))
;;        (proclaim '(special ,to-start ,to-restart ,to-stop))
;;        (flet ((get-name (,key ,params)
;;                 (let ((,value (rest (assoc ,key ,params :test #'string=))))
;;                   (and ,value (intern (string-upcase ,value) "KEYWORD")))))
;;          (setf (symbol-function ',to-start)
;;                (lambda (&optional (,port 9090))
;;                  (multiple-value-bind (,stopper ,restarter)
;;                      (http-contact-service-start
;;                       :package-name ,pkg-name :port ,port
;;                       :interactor-fetch (lambda (,params ,session-api)
;;                                           (let ((,system-name (get-name "system" ,params))
;;                                                 (,branch-name (get-name "branch" ,params))
;;                                                 (,input (rest (assoc "input" ,params :test #'string=))))
;;                                             ;; (print (list :aa ,params
;;                                             ;;              (loop :for ,p :in ,input
;;                                             ;;                    :collect (cons (camel-case->keyword (first ,p))
;;                                             ;;                                   (rest ,p)))))
;;                                             ;; (print (list :aa system-form branch-form))
;;                                             (json-convert-to
;;                                              (,to-grow ,system-name ,branch-name ,session-api
;;                                                        ;; (loop :for ,p :in ,input
;;                                                        ;;       :collect (cons (camel-case->keyword (first ,p))
;;                                                        ;;               (rest ,p)))
;;                                                        ,input
;;                                                        ))))
;;                       :renderer-fetch (lambda (,params ,session-api)
;;                                         ;; (print (list :par ,params ,session-api))
;;                                         (let ((,system-name (get-name "system" ,params))
;;                                               (,branch-name (get-name "branch" ,params)))
;;                                           (,to-grow ,system-name ,branch-name ,session-api
;;                                                     (loop :for ,p :in ,params
;;                                                           :collect (cons (camel-case->keyword (first ,p))
;;                                                                          (rest ,p)))))))
;;                    (setf (symbol-function ',to-stop)    ,stopper
;;                          (symbol-function ',to-restart) ,restarter))))))))

;;; The browser's rendering of the keys system's tables (SEED-D59): the
;;; keyboard's manifest (SEED-D69), with each binding rendered as Mousetrap's
;;; key string.  The keypad's keys arrive with the arrows' codes, so Mousetrap
;;; cannot tell them apart and they are left out, as the arrows already serve;
;;; Mousetrap reads the Menu key's code as meta, so the client catches that key
;;; itself; and browsers do not report Hyper.

(defparameter +mousetrap-keys+
  (append '(("left" . "left") ("right" . "right") ("up" . "up") ("down" . "down")
            ("enter" . "enter") ("escape" . "esc") ("tab" . "tab") ("space" . "space")
            ("backspace" . "backspace") ("delete" . "del") ("insert" . "ins")
            ("home" . "home") ("end" . "end") ("page-up" . "pageup") ("page-down" . "pagedown"))
          (loop :for n :from 1 :to 19 :collect (cons (format nil "f~d" n) (format nil "f~d" n))))
  "Mousetrap's names for the notation's named keys, by their names in a
   manifest.")

(defparameter +mousetrap-modifiers+
  '(("shift" . "shift") ("control" . "ctrl") ("meta" . "alt") ("super" . "meta") ("mod" . "mod"))
  "Mousetrap's names for the keyboard's modifiers (SEED-D46, SEED-D67).")

(defun mousetrap-combo (modifiers key)
  "Mousetrap's string for KEY, a manifest's key name, held with MODIFIERS,
   the keyboard's modifier names; or NIL if Mousetrap cannot bind it."
  (let ((key-name (if (= 1 (length key))
                      (let ((char (char key 0)))
                        (cond ((char= char #\+) "plus")
                              ((upper-case-p char)
                               (push "shift" modifiers)
                               (string (char-downcase char)))
                              (t key)))
                      (rest (assoc key +mousetrap-keys+ :test #'string=))))
        (names (mapcar (lambda (m) (rest (assoc m +mousetrap-modifiers+ :test #'string=)))
                       (remove-duplicates modifiers :test #'string=))))
    (when (and key-name (notany #'null names))
      (format nil "~{~a+~}~a"
              (sort names #'< :key (lambda (name)
                                     (position name (mapcar #'rest +mousetrap-modifiers+)
                                               :test #'string=)))
              key-name))))

(defun browser-keys (manifest)
  "MANIFEST, a keys manifest, with its combos: each binding's Mousetrap
   string, alone and with the modifiers of each slot set the modes' cells
   use for its term, with the term and slots it gives."
  (let* ((vocabulary (gethash "vocabulary" manifest))
         (slot-modifiers (loop :for slot :across (gethash "slots" vocabulary)
                               :collect (cons (gethash "slot" slot) (gethash "control" slot))))
         (slot-sets (make-hash-table :test #'equal))
         (combos nil) (seen (make-hash-table :test #'equal)))
    (loop :for mode :across (gethash "modes" manifest)
          :do (loop :for cell :across (gethash "cells" mode)
                    :for slots := (coerce (gethash "slots" cell) 'list)
                    :when slots
                      :do (pushnew slots (gethash (gethash "term" cell) slot-sets) :test #'equal)))
    (loop :for binding :across (gethash "bindings" vocabulary)
          :for term := (gethash "term" binding)
          :for control := (gethash "control" binding)
          :for key := (gethash "key" control)
          :for modifiers := (coerce (gethash "modifiers" control) 'list)
          :do (dolist (slots (cons nil (reverse (gethash term slot-sets))))
                (let* ((extra (mapcar (lambda (slot) (rest (assoc slot slot-modifiers :test #'string=)))
                                      slots))
                       (combo (and (notany #'null extra)
                                   (mousetrap-combo (append extra modifiers) key))))
                  (when (and combo (not (gethash combo seen)))
                    (setf (gethash combo seen) t)
                    (let ((entry (make-hash-table :test #'equal)))
                      (setf (gethash "combo" entry) combo
                            (gethash "term" entry) (coerce (append slots (list term)) 'vector))
                      (push entry combos))))))
    (setf (gethash "combos" manifest) (coerce (nreverse combos) 'vector))
    manifest))

(defun browser-keys-json ()
  "The keyboard's manifest for the browser: the keyboard's vocabulary and
   the modes of keyboard navigation, the form's tree, a field's edit mode
   (SEED-0015, step 8) and carrying an item to sort (SEED-0022), then the
   modes the add-ons loaded declare, such as the chart's (SEED-D143), with
   their Mousetrap combos, as JSON."
  (seed.keys:manifest-json
   (browser-keys (seed.keys:mode-manifest 'seed.keys:keyboard
                                          (append '(seed.keys:form-tree seed.keys:field-editing
                                                    seed.keys:carrying)
                                                  (pla.browser.common:client-asset-keymodes))))))

(defun build-static-page (stream portal-sym)
  (let ((spinneret:*html* stream))
    (spinneret:with-html
      (:html (:head (:script (paren6::ps (defvar |*__PS_MV_REG*|)
                               (setf (@ window seed-data) (create))))
                    (:link :rel "stylesheet" :href "./build/ext.css")
                    (:link :rel "stylesheet" :href "./build/int.css"))
             (:body (:div :id "main" :class "ui" :hx-post "/render/"
                          ;; The keyboard's manifest, which the client binds (SEED-D69).
                          :data-seed-keys (browser-keys-json)
                          :hx-trigger "load, submit, refresh, navigate"
                          :hx-vals (format nil "js:{...ejoin(~a,event)}"
                                           (seed.generate::psl (create system (lisp (string portal-sym))
                                                                       branch :view
                                                                       ;; of-local (lambda (a b c))
                                                                       )))
                          :x-data (ps (create ;; domain (create system (lisp (string portal-sym))
                                              ;;                branch "VIEW")
                                              mode   (create system (lisp (string portal-sym))
                                                             branch "VIEW")
                                              ;; Each pane's place, kept by the client
                                              ;; across refreshes (SEED-D71).
                                              nav    (create places (create) active nil))))
                    (:script :src "./build/ext.js")
                    (:script :src "./build/int.js"))))))

(defun render-html-palette (palette)
  (let ((output) (index 0))
    (loop :while (< index (array-total-size palette))
          :do (push (format nil "#~2,'0X~2,'0X~2,'0X" (row-major-aref palette index)
                            (row-major-aref palette (+ 1 index)) (row-major-aref palette (+ 2 index)))
                    output)
              (incf index 3))
    (reverse output)))

(defun build-styles (stream)
  (destructuring-bind (color-margin-sh0 color-margin-sh1 color-margin-sh2
                       color-margin-sh3 color-margin-sh4 color-margin-sh5
                       color-margin-sh6 color-margin-sh7 color-margin-sh8 color-margin-sh9
                       
                       color-focal-fg0 color-focal-fg1 color-focal-fg3
                       color-focal-fg35 color-focal-fg45 color-focal-fg5
                       
                       color-focal-sh0 color-focal-sh05 color-focal-sh1
                       color-focal-bg0 color-focal-bg1)
      (append (render-html-palette #2A((28 33 49) (40 44 61) (59 63 81) (84 88 107)
                                       (114 118 138) (145 149 170) (174 178 199)
                                       (197 201 224) (213 217 239) (218 222 245)))
              ;; (render-html-palette #2A((18 28 56) (29 38 66) (45 54 84)
              ;;                          (67 75 106) (92 99 132) (118 125 159)
              ;;                          (142 148 184) (161 168 204) (174 181 217) (179 185 222)))
              (list "#002b36" "#073642" "#727f7f" "#93a1a1" "#c8cdcd" "#d6dbdb")
              (list "#eac8a6" "#f2ecd5" "#fbf5de")
              (list "#eee8d5" "#fdf6e6"))
    ;; ash-blue: c3c7d2
    (format
     stream
     (lass:compile-and-write
      `(body :background ,color-margin-sh2)

      `(.list :background transparent)

      `(.button :border-width 0 0 2px 0 :padding 0 0.5rem :line-height 0.6rem
                :padding "calc(.15em - 1px) calc(.75em - 1px);")

      `(.input :border-width 2px 0)

      ;; The point of keyboard navigation, and the group whose children Left
      ;; and Right move among (SEED-D38).
      `(.seed-point :outline "2px solid #268bd2" :outline-offset 2px)

      `(.seed-point-group :outline "1px dashed #93a1a1" :outline-offset 4px)

      ;; Sorting (SEED-D115): the carried item, highlighted, and the drop
      ;; cursor in the gap where it would go, the line with a circular end
      ;; that Seed's old indicator and Pragmatic's draw, across a vertical
      ;; sequence or down a horizontal one.  Nothing in the page moves.
      `(.seed-carried :background-color "rgba(38, 139, 210, 0.12)"
                      :outline "2px dashed #268bd2" :outline-offset 2px)
      `(".seed-drop-before, .seed-drop-after" :position relative)
      `(".seed-drop-before::before, .seed-drop-after::before"
        :content "''" :position absolute :left 8px :right 0 :height 2px
        :background "#268bd2" :pointer-events none)
      `(".seed-drop-before::after, .seed-drop-after::after"
        :content "''" :position absolute :left 0 :width 8px :height 8px
        :box-sizing border-box :border "2px solid #268bd2" :border-radius "50%"
        :pointer-events none)
      `(".seed-drop-before::before" :top -5px)
      `(".seed-drop-before::after" :top -8px)
      `(".seed-drop-after::before" :bottom -5px)
      `(".seed-drop-after::after" :bottom -8px)
      `("[data-seed-sort-axis=horizontal] .seed-drop-before::before, [data-seed-sort-axis=horizontal] .seed-drop-after::before"
        :left auto :right auto :top 8px :bottom 0 :width 2px :height auto)
      `("[data-seed-sort-axis=horizontal] .seed-drop-before::after, [data-seed-sort-axis=horizontal] .seed-drop-after::after"
        :top 0 :bottom auto)
      `("[data-seed-sort-axis=horizontal] .seed-drop-before::before" :left -5px)
      `("[data-seed-sort-axis=horizontal] .seed-drop-before::after" :left -8px)
      `("[data-seed-sort-axis=horizontal] .seed-drop-after::before" :right -5px :left auto)
      `("[data-seed-sort-axis=horizontal] .seed-drop-after::after" :right -8px :left auto)
      `(.mfn-drag-handle :cursor grab :user-select none :margin-right 0.4em :color "#93a1a1")

      `(.select (select :border-width 0 0 2px 0))

      `(.workspace
        (.input :color ,color-focal-fg1 :background-color ,color-focal-bg1 :border-color ,color-focal-fg5
                :box-sizing border-box)
        (.button :color ,color-focal-fg0 :background ,color-focal-fg5 :border-color ,color-focal-fg35)
        (.select :background "#d6dbdb" :border-color "#93a1a1")

        ((:and (.has-addons .control) (:nth-child even))
         (.button
          :background ,color-focal-fg45 :border-color ,color-focal-fg3)))
      
      `(|#root| :width "100%")

      `(|:root|
        :--bulma-control-height 1.4em    ;; comment to even 
        :--bulma-control-line-height 1
        :--bulma-control-padding-horizontal "calc(0.4em - 1px)"
        :--bulma-control-padding-vertical "calc(0.15em - 1px)")
      
      `((|#main| > .stack)
        :margin "0 auto;" :width 24rem :height "100%"
        (.heading :text-align center)
        (form :text-align center
              (.input :margin "0 auto")))
      
      `(.sidebar
        (.heading :font-size "160%" :font-weight "bold"
                  :padding 8px :margin-bottom 6px)
        (.form :font-size "120%" :font-weight "bold" :padding 3px 12px))
      
      `((:and (.sidebar.series > .item) (:nth-child odd))
        :color ,color-margin-sh8
        :background ,color-margin-sh5 :border-color ,color-margin-sh4)
      `((:and (.sidebar.series > .item) (:nth-child even))
        :color ,color-margin-sh1
        :background ,color-margin-sh7 :border-color ,color-margin-sh6)

      `(.ui.column.portal-summary
        :padding 0
        :height 100vh
        :grid-template-rows "[start] 12.5% [middle] 65.0% [end] 22.5%"
        (.symbol :font-weight "bold")
        (.navigation
         ;; :margin "1rem 0"
         (.symbol :font-weight "normal")
         (.divider :margin "0.5rem 0"))
        ;; (.item :padding "0.75rem")
        )

      `((.ui.column.portal-summary > .item)
        :padding "0.75rem" :border-width "0 4px 0 0" :border-style solid)
      
      `((:and (.ui.column.portal-summary > .item)
              (:nth-child 1))
        :grid-row-start 1 :grid-row-end 2)

      `((:and (.ui.column.portal-summary > .item)
              (:nth-child 2))
        :grid-row-start 2 :grid-row-end 3)

      `((:and (.ui.column.portal-summary > .item)
              (:nth-child 3))
        :grid-row-start 3 :grid-row-end 4)

      `(.ui.series.placard
        (label :display none)
        (.item :margin-bottom 1rem)
        (.button :width 100%)
        (.column :padding-top 60%)
        :background "#e6e6e6"
        :height 100%
        :text-align center
        :margin "0 36%")
      
      `(.ui.grid :height "100%" (.group :height "100%"))

      `(.ui.series.column
        :display grid :grid-template-rows min-content auto min-content)
      
      `(.ui.grid-layout
        :display "grid" :height "100%"
        ((:and (.ui.column > .item) (:nth-child 2))
         :overflow auto)

        (.page-container.column ;; provisional -- delete after column refactor
         (.column-inner :padding 1em))

        (.column
         ;; :display grid ;; :overflow auto
         ;; :grid-template-rows min-content auto min-content
         (.container :position "relative" :height "100%") ;;  :display grid)
         (.column-inner
          :padding 0 :overflow auto
          (.access.body
           (.table.list-table
            (td :border-width 0 0 1px 0 :border-color ,color-focal-fg5)
            ((:and tr (:nth-child even)) :background ,color-focal-bg0)
            ((:and tr (:nth-child odd))  :background ,color-focal-bg1))
           :height "100%" :background ,color-focal-sh1 :overflow auto
           :border-width 0 ;; "0 2px"
           :border-style solid :border-color ,color-focal-fg35)
          ((.access.body > .meta-code)
           :height 100% :background-color ,color-focal-sh05
           :border-width 2px 0 :border-color ,color-focal-sh1
           (form ;; (.item :margin-bottom 0.5rem)
                 ))
          
          (".access.body:has(>.table.list-table)"
           :background ,(format nil "repeating-linear-gradient(135deg, ~a, ~a 4px, ~a 4px, ~a 8px)"
                                color-focal-bg0 color-focal-bg0 color-focal-bg1 color-focal-bg1)))
         (.list-table :width "100%"
                      (.columns :margin-top 0
                                (button :width "100%"))))
        (.workspace (.column-inner :background ,color-focal-sh1 :height 100% :overflow hidden)
                    ;; ((:and .item (:nth-child 1))
                    ;;  ((:and .column-inner :after)
                    ;;   :content "" :display block :width 100% :background red :height 2px))
                    (".column-inner:has(>.ui.header):after"
                     ;; :content ""
                     :display block :width 100% :background "#dc3c22" :height 2px
                     :border-width 0 2px :border-color "#c80000" :border-style solid
                     :position relative :bottom 2px)
                    (".column-inner:has(>.ui.footer):before"
                     ;; :content ""
                     :display block :width 100% :background "#dc3c22" :height 2px
                     :border-width 0 2px :border-color "#a20000" :border-style solid)
                    )

        ;; ((:and (.workspace .grid-layout.column > .item) (:nth-child 0))
        ;;  :background green)
        
        ;; ((:and (.workspace .grid-layout.column > .item) (:nth-child 0))
        ;;  ((:and .column-inner :after)
        ;;   :content "" :display block :width 100% :background red :height 2px)
        ;;  )
        )

      `((.ui.grid-layout > .column)  :grid-template-rows 1fr)

      `(.ui.grid-layout.main
        :grid-template-rows "100%"
        :grid-template-columns "[start] 12% [start-end] 88%")

      `((.ui.grid-layout.main > sidebar)
        :grid-column-start 1)

      `((.ui.grid-layout.main > main)
        :grid-column-start 2)

      `(.ui.grid-layout.workspace.even
        :grid-template-columns "8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333% 8.333%"
        (.ui.series.grid-layout :height 100vh))
      
      `((:and (.ui.grid-layout.workspace.even > .column)
              (:nth-child 1))
        :grid-column-start 1 :grid-column-end 7)
      
      `((:and (.ui.grid-layout.workspace.even > .column)
              (:nth-child 2))
        :grid-column-start 7 :grid-column-end 13)

      `(.ui.grid-layout.workspace
        (.column :padding 0 2px))
      
      `((:or .ui.header .ui.footer)
        :width "100%" :height "100%" :padding 8px :margin 0 :background ,color-focal-sh05
        :border-width 0 ;; 0 2px
        :border-style solid :border-color ,color-focal-fg35
        :display grid :grid-template-rows 100%
        (.controls :grid-column-end 3 (.item :display inline) (.mfn-item :display inline))
        (.button :background ,color-focal-sh1 :border-color ,color-focal-sh0)
        ((.item > .symbol) :font-size 1.4em :font-weight ))

      `(.ui.header
        :grid-template-columns "20% 80%"
        (h2.branch-name :margin 0 :grid-column-start 1)
        (.controls :text-align right))

      ;; `((:and (.grid-layout.column .item .column-inner) (:nth-child 0) :after)
      ;;   :content "" :display block :width 100% :background red)
      
      `(.ui.footer
        :bottom 0
        (.controls :text-align left)
        (.button :border-width 2px 0 0 0))

      `(.form.text (.cm-editor :height 100%))

      `(form (.input.fluid :margin-bottom 0.32em)
             (.ui.selection.dropdown :min-height 3em :margin-bottom 0.32em))

      ;; meta-code UIFX styles

      `(.ui.series
        (.columns
         (button :height 100%)))
      
      `(.meta-code
        (form :margin-block-end 0)
        (.columns
         :margin 0 0 0.25rem 0)
        (.ui.series
         (.series-heading
          :margin 0
          (.control
           :font-family "PragmataPro, iosevka, Mono"))
         (.following :padding-left 0.5rem)
         :padding 0.25rem 0.5rem)

        ;; (.item ;; comment to make even
        ;;  ((:or .input .textarea .select)
        ;;   :margin-bottom 0.5rem))

        ;; (.item :padding-bottom 0.5rem)
        
        (.drop-marker ;; put this inside a deeper context
         ;; line-thickness: 2px;
         ;; terminal-size: 8px;
         ;; terminal-radius: 4px;
         ;; negative-terminal-size: -8px;
         ;; offset-terminal: -3px;
         :background-color black
         :height 2px))

      ;; chart view styles

      `(.chart-holder
        (.dygraph-legend :background "#fff" :padding 0.2rem)
        :height "calc(100% - 2rem)")
      
      ;; d3 graph view styles
      
      `((:or .d3view-graph-foldout .svg-visualizer)
        :width 100%
        (.handle (.main :fill "#fff")
                 (.center :fill "#ccc")
                 (.arrow :fill none :stroke "#999" :stroke-width 2)
                 (.outer-arrow :fill none :stroke "#bbb" :stroke-width 4))
        (.link :fill none :stroke "#bbb" :stroke-width 1.5)
        (.node-group
         (.title-frame :cursor "pointer"
                       (rect :opacity 0 :fill "#efefef" :stroke "#ccc" :stroke-width 0)
                       (.description :pointer-events none)
                       (.handle :opacity 0 (.outer-arrow :opacity 0))
                       ((:and .handle :hover)
                        (.outer-arrow :opacity 1))                       
                       (.linker :opacity 0
                                (.main :fill "#fff")
                                (.center :fill "#ccc")
                                (.arrow :fill "#999")
                                (.outer-arrow :opacity 0 :fill none :stroke "#bbb" :stroke-width 4)))
         (.expand-control :cursor "pointer"
                          (.button-backing :fill "#fff")
                          (.button-circle  :fill "#bbb")
                          (rect :fill "#fff"))
         (.circle-glyph :cursor "pointer"
                        (.outer-circle :fill "#ccc")
                        (.inner-circle :fill "#fff")
                        (.icon :font-weight "bold"
                               :font-family "PragmataPro, iosevka, Mono"
                               :font-size 22px)))
        (.node-group.selected
         (.title-frame (rect :opacity 1 :stroke-width 1)))
        ((:and .node-group :hover)
         (.title-frame (rect :opacity 1))
         (.handle :opacity 1)
         (.linker :opacity 1))
        (.drag-indicator :opacity 0 :fill "#000")
        (.mouse-transparent :pointer-events none))

      `(.page-container
        (h1 :font-size 2em :font-weight bold)
        (h2 :font-size 1.65em :font-weight bold))

      `(.svg-visualizer.for-node.drag
        ((:and .node-group :|not(.dragging)| :hover)
         (.handle :opacity 0)
         (.title-frame (rect :opacity 0))
         ;; title frame doesn't show in drag-over mode
         (.drag-indicator.for-node :opacity 0.2)))

      `(.svg-visualizer.for-link.drag
        ((:and .node-group.link-group :|not(.dragging)| :hover)
         (.handle :opacity 0)
         (.title-frame (rect :opacity 0))
         ;; title frame doesn't show in drag-over mode
         (.drag-indicator :opacity 0.2)))

      `(.scenario-frame
        :height "100%" ;; :display grid :grid-template-columns "100%"
        :background "#fff" :color "#333" :font-family serif :font-weight bold
        :line-height 2.6em
        ;; :grid-template-rows "[dialog-start] 60% [dialog-end] 40% [response-end]"
        :text-shadow "1px 1px 0 #fff"
        (.setting :position absolute :margin 1em :z-index 10000  :bottom 0 :left 0 :width "90%"
                  :background "rgba(220,220,220,0.7)" :border "4px solid #ccc" :border-radius 1em
                  :box-shadow "3px 3px 1px rgba(20,20,20,0.4)"
                  (.dialog :bottom 0 :z-index 6000
                           :font-size 32px :padding 12px)
                  (.responses ;; :grid-row-start "dialog-end" :grid-row-end "response-end"
                   :z-index 5000
                   :font-size 22px :padding "16px 64px"
                   (li :cursor pointer))))
      
      ))))

(defun build-script-element (&key stream imports constructors)
  (loop :for import :in imports
        :do (if (listp import)
                (progn (format stream "import ~a" (if (listp (first import)) "{ " ""))
                       (if (listp (first import))
                           (let ((icount (1- (length (first import)))))
                             (loop :for item :in (first import) :for i :from 0
                                   :do (format stream "~a~a " (lisp->camel-case item)
                                               (if (> icount i) "," ""))))
                           (format stream "~a" (lisp->camel-case (first import))))
                       (format stream "~a from '~a'~%" (if (listp (first import)) "}" "")
                               (second import)))
                (format stream "import '~a'~%" import)))
  (format stream "~%")
  (loop :for c :in constructors :do (funcall c stream)))

(defun build-script-pdnd (stream)
  (build-script-element
   :stream stream
   :imports '(((draggable drop-target-for-elements monitor-for-elements)
               "@atlaskit/pragmatic-drag-and-drop/element/adapter")
              ((combine)
               "@atlaskit/pragmatic-drag-and-drop/combine")
              ((attach-closest-edge extract-closest-edge)
               "@atlaskit/pragmatic-drag-and-drop-hitbox/closest-edge"))
   :constructors
   (list (lambda (stream)
           (format stream (paren6::ps
                            (setf (@ global draggable) draggable
                                  (@ global attach-closest-edge) attach-closest-edge
                                  (@ global extract-closest-edge) extract-closest-edge
                                  (@ global dnd-combine) combine
                                  (@ global drop-target-for-elements) drop-target-for-elements
                                  (@ global monitor-for-elements) monitor-for-elements)))))))

(defun build-script-cmirror (stream)
  (build-script-element
   :stream stream
   :imports `(((minimal-setup -editor-view) "codemirror")
              ((highlight-active-line line-numbers highlight-active-line-gutter keymap)
               "@codemirror/view")
              ((-extension -editor-state -compartment -facet -prec) "@codemirror/state")
              ((close-brackets close-brackets-keymap) "@codemirror/autocomplete")
              ((bracket-matching fold-gutter) "@codemirror/language")
              ((python) "@codemirror/lang-python")
              ((-lisp) "@codemirror/lang-lisp")
              ((markdown) "@codemirror/lang-markdown"))
   :constructors
   (list (lambda (stream)
           (format
            stream (paren6::ps
                     (defvar |*__PS_MV_REG*|)
                     (defvar lisp-setup (funcall (lambda ()
                                                   (list (bracket-matching) (close-brackets)
                                                         (line-numbers) (highlight-active-line)
                                                         (highlight-active-line-gutter)
                                                         (fold-gutter)))))
                     (setf (@ global python) python
                           (@ global create-codemirror)
                           ;; MODE names the editor's language: "markdown", or
                           ;; Lisp by default (SEED-D30).  OPTIONS may carry KEYS,
                           ;; Seed's bindings for the edit mode, installed at the
                           ;; lowest precedence, so that the editor's own commands
                           ;; take each key first (SEED-D60).
                           (lambda (target data mode options)
                             (let* ((language (new -compartment))
                                    (tab-size (new -compartment))
                                    (state
                                      (chain -editor-state
                                             (create (create doc data
                                                             extensions
                                                             (list minimal-setup
                                                                   lisp-setup
                                                                   ;; basic-setup
                                                                   (chain language
                                                                          (of (if (= mode "markdown")
                                                                                  (markdown)
                                                                                  (-lisp))))
                                                                   (chain tab-size
                                                                          (of (chain -editor-state
                                                                                     tab-size (of 4))))
                                                                   (if (and options (@ options keys))
                                                                       (chain -prec
                                                                              (lowest
                                                                               (chain keymap
                                                                                      (of (@ options keys)))))
                                                                       (list)))
                                                             ))))
                                    (view (new (-editor-view (create state state
                                                                     parent target
                                                                     doc data)))))
                               view)))))))))

(defun build-script-pmirror (stream)
  (build-script-element
   :stream stream
   :imports `(((schema) "prosemirror-schema-basic")
              ((-editor-state) "prosemirror-state")
              ((-editor-view) "prosemirror-view")
              ((undo redo history) "prosemirror-history")
              ((base-keymap) "prosemirror-commands"))
   :constructors
   (list (lambda (stream)
           (format stream (paren6::ps
                            (defvar |*__PS_MV_REG*|)
                            (setf (@ global create-prosemirror)
                                  (lambda (target) ;; data)
                                    (let* ((state (-editor-state (create schema schema
                                                                         plugins (list
                                                                                  (history)
                                                                                  (keymap base-keymap)))))
                                           (view (new (-editor-view target (create state state)))))
                                      view)))))))))

;; (defpsmacro pcl (&rest items)
;;   `(chain console (log ,@items)))

(defpsmacro undefp (item)
  `(= "undefined" (typeof ,item)))

(create-js-collection *misc-js*)

(defun build-script-misc (stream)
  ;; Written as it is, not as a format control: the script may contain ~,
  ;; as CSS attribute selectors such as [data-seed-in~="..."] do.  The
  ;; counter Parenscript numbers renamed variables from starts at zero, so
  ;; that the same source builds the same script in any image.
  (write-string (let ((parenscript:*ps-gensym-counter* 0))
                  (paren6::ps* (cons 'progn (reverse (loop :for (key val) :on *misc-js*
                                                           :by #'cddr :collect val)))))
                stream))

(enter-js-element *misc-js* :initial-defs
  (setf (@ window seed-data) (create)
        (@ window seed-elements) (create)))

;; (enter-js-element *misc-js* :fetch-contact-defs
;;   (defun fetch-contact (system branch input handler)
;;     (chain (fetch "/contact/"
;;                   (create method "POST"
;;                           headers (create "Content-type" "application/json; charset=UTF-8"
;;                           body (chain -j-s-o-n (stringify (create system system
;;                                                                   branch branch
;;                                                                   input  input))))))
;;            (then (lambda (response) (chain response (json))))
;;            (then (lambda (data)
;;                    ;; (log :dt data (@ data oob-reload))
;;                    (if (@ data oob-reload)
;;                        (chain data oob-reload (for-each (lambda (item)
;;                                                           (log :it item)
;;                                                           (chain htmx (trigger (getprop seed-elements
;;                                                                                         item)
;;                                                                                "reload"))))))
;;                    data))
;;            (then handler))))

;; '(lambda (mode)
;;   ;; (chain htmx (trigger (@ mode form) "submit"))))))
;;   (let* ((fdata (new (-form-data (@ mode form))))
;;          (obj (chain -object
;;                      (from-entries
;;                       (chain fdata (entries))))))
;;     (setf (@ obj action) "saveNode")
;;     (fetch-contact
;;      $el mode obj
;;      (lambda (data)
;;        (chain htmx (trigger (@ mode domain main)
;;                             "reload"))))))

(enter-js-element *misc-js* :form-input-def
  (defun form-input (element context event)
    (let* ((fdata (new (-form-data (chain element (closest "form")))))
           (obj (chain -object (from-entries (chain fdata (entries))))))
      (fetch-contact element context obj event))))

(enter-js-element *misc-js* :field-in-def
  (defun field-in (element path context event)
    ;; (log :ell element context)
    (fetch-contact element context (create path path data (@ element value)
                                           branch (@ context branch) system (@ context system))
                   event)))

(enter-js-element *misc-js* :fetch-contact-defs
  (defun fetch-contact (element context input event)
    ;; (log :cc context)
    (let ((data-in (new (-form-data))))
      (chain data-in (append "path"  (chain (+ (@ context system) "*" (@ context branch))
                                            (to-upper-case))))
      (chain data-in (append "input" (new (-blob (list (chain -j-s-o-n (stringify input)))
                                                 (create type "application/json")))))
      (chain (fetch "/contact/" (create method "POST" body data-in))
             (then (lambda (response) (chain response (json))))
             (then (lambda (data)
                     ;; (log :dt data)
                     ;; (if (@ data oob-reload)
                     ;;     (chain data oob-reload
                     ;;            (for-each (lambda (item)
                     ;;                        (log :it item)
                     ;;                        (chain htmx (trigger (getprop seed-elements item) "reload"))))))
                     ;; (log :patch (@ data patch-call))
                     ;; (when (@ data patch-call)
                     ;;   (chain data patch-call (for-each (lambda (item)
                     ;;                                      (chain htmx (trigger item "reload"))))))
                     data))
             (then (if (= "function" (typeof event))
                       event (if (not (= "undefined" (typeof event)))
                                 (lambda (data)
                                   (chain htmx (trigger element (@ event next)))))))))))

;; The client side of the control protocol (SEED-D26, SEED-D27, SEED-D31,
;; SEED-D33, SEED-D34, SEED-D35), of list edits
;; (SEED-DRAFT-classiccms-D22), and of controls running operations in the
;; client (SEED-D69).  Markup declares controls, collections,
;; fields, the branch context and regions as attributes, and these functions
;; interpret them; generated markup carries no handler code.  Listeners on
;; the document handle every control and field.

(enter-js-element *misc-js* :seed-dispatch-defs
  (progn
    ;; The branch an element belongs to, from the nearest enclosing element
    ;; that declares one.
    (defun seed-context (element)
      (let ((root (chain element (closest "[data-seed-branch]"))))
        (if root
            (create system (@ root dataset seed-system)
                    branch (@ root dataset seed-branch))
            nil)))

    ;; The root of the view an element belongs to: the outermost enclosing
    ;; element declaring the same branch.  For the old panes, that is the
    ;; pane, which encloses the control banks and the content.
    (defun seed-view-root (element)
      (let ((root (chain element (closest "[data-seed-branch]"))))
        (when root
          (let ((selector (+ "[data-seed-system=\"" (@ root dataset seed-system) "\"]"
                             "[data-seed-branch=\"" (@ root dataset seed-branch) "\"]"))
                (outer nil))
            (loop :while (and (@ root parent-element)
                              (setf outer (chain root parent-element (closest selector))))
                  :do (setf root outer))))
        root))

    ;; Requests go out one at a time, so that a draft sent as a field
    ;; changes reaches the session before the submission that follows it.
    (defvar seed-queue (chain -promise (resolve)))

    (defun seed-post (element context envelope handler)
      (setf seed-queue
            (chain seed-queue
                   (then (lambda () (fetch-contact element context envelope handler)))
                   (catch (lambda (error) (chain console (error "Seed:" error)))))))

    ;; The value of a field: a list field's, the values of its items; an
    ;; editor's through its component's accessor (SEED-D32); any other's
    ;; from the element.
    (defun seed-field-value (element)
      (if (@ element dataset seed-list)
          (chain -array (from (chain element (query-selector-all "[data-seed-item]")))
                 (map (lambda (item) (@ item dataset seed-item))))
          (let ((data (and (getprop element "_x_dataStack")
                           (chain -alpine ($data element)))))
            (if (and data (@ data editor))
                (chain data editor (value))
                (@ element value)))))

    ;; The fields of a collection, gathered from the view the control
    ;; belongs to, or null when there are none.
    (defun seed-gather (control collection)
      (let ((root (or (seed-view-root control) document))
            (fields (create))
            (count 0))
        (chain root
               (query-selector-all (+ "[data-seed-in~=\"" collection "\"]"))
               (for-each (lambda (element)
                           (setf (getprop fields (@ element dataset seed-field))
                                 (seed-field-value element))
                           (incf count))))
        (if (> count 0) fields nil)))

    ;; Drafts not yet sent, by branch path, each an object of field names to
    ;; values (SEED-D34).
    (defvar seed-pending (create))

    (defun seed-path (context)
      (+ (@ context system) "*" (@ context branch)))

    ;; Take the pending drafts of CONTEXT.  Those of the fields a request
    ;; submits, named in EXCEPT, are dropped: the request carries the
    ;; fields' values, and a draft left pending would outlive the submit.
    (defun seed-take-drafts (context except)
      (let ((pending (or (getprop seed-pending (seed-path context)) (create)))
            (drafts (create)))
        (chain -object (keys pending)
               (for-each (lambda (name)
                           (unless (and except
                                        (chain -object prototype has-own-property (call except name)))
                             (setf (getprop drafts name) (getprop pending name))))))
        (setf (getprop seed-pending (seed-path context)) (create))
        drafts))

    ;; The record of the collection ELEMENT is in, as its markup names it,
    ;; or null (SEED-D136).
    (defun seed-record (element)
      (let ((collection (and element (chain element (closest "[data-seed-record]")))))
        (if collection (@ collection dataset seed-record) nil)))

    ;; The envelope every request posts (SEED-D26), naming the RECORD its
    ;; drafts and fields belong to, if any (SEED-D136), with the place of
    ;; the branch's pane, when the client keeps one (SEED-D71).
    (defun seed-make-envelope (context action args target collection fields record)
      (let ((envelope (create action     (or action nil)
                              args       (or args (create))
                              target     (or target nil)
                              collection (or collection nil)
                              fields     (or fields (create))
                              drafts     (seed-take-drafts context fields)
                              record     (or record nil)
                              focus      nil
                              state      (create)))
            (place (seed-nav-kept-place (seed-path context))))
        (when place
          (setf (@ envelope focus) (or (@ place focus) nil)
                (@ envelope visited) (seed-nav-reported-visited place context)
                (@ envelope modes) (seed-reported-modes (@ place modes))))
        envelope))

    ;; The local modes a request reports: all but those the manifest says go
    ;; unreported, as carrying an item does (SEED-D116).
    (defun seed-reported-modes (modes)
      (chain modes (filter (lambda (name)
                             (let ((mode (seed-mode name)))
                               (not (and mode (= false (@ mode reported)))))))))

    ;; The envelope for activating a control or a self-submitting field, or
    ;; null when the collection it submits has no fields here.
    (defun seed-envelope (control context)
      (let* ((args (@ control dataset args))
             (collection (@ control dataset seed-submits))
             (fields (and collection (seed-gather control collection))))
        (if (and collection (not fields))
            nil
            (seed-make-envelope context (@ control dataset action)
                                (and args (chain -j-s-o-n (parse args)))
                                (@ control dataset target) collection fields
                                (seed-record control)))))

    ;; Refresh the given regions.  For now every region falls back to a
    ;; refresh of the whole page, which also redraws the control banks
    ;; (SEED-D44).
    (defun seed-refresh-regions (regions)
      (when (> (@ regions length) 0)
        (chain htmx (trigger (chain document (get-element-by-id "main")) "refresh"))))

    ;; Refresh the regions a response names, or else the region containing
    ;; the control that made the request.
    (defun seed-refresh (control data)
      (let ((names (and data (@ data refresh)))
            (regions (list)))
        (when names
          (chain names (for-each
                        (lambda (name)
                          (chain document
                                 (query-selector-all (+ "[data-seed-region=\"" name "\"]"))
                                 (for-each (lambda (region) (chain regions (push region)))))))))
        (when (= 0 (@ regions length))
          (chain regions (push (or (chain control (closest "[data-seed-region]"))
                                   (chain document (get-element-by-id "main"))))))
        (seed-refresh-regions regions)))

    ;; Reload the view of SYSTEM's BRANCH alone, leaving the rest of the
    ;; page as it is: each body its regions load from the server, or, if the
    ;; page has none, the page.  A widget that reports to another branch's
    ;; view, as a chart reports to its figures' form, reloads that view
    ;; without being reloaded itself (SEED-D136).
    (defun seed-reload-view (system branch)
      (let ((bodies (list)))
        (chain document
               (query-selector-all (+ "[data-seed-system=\"" system "\"][data-seed-region=\"" branch "\"]"))
               (for-each (lambda (region)
                           (chain region (query-selector-all "[hx-post]")
                                  (for-each (lambda (body) (chain bodies (push body))))))))
        (if (> (@ bodies length) 0)
            (chain bodies (for-each (lambda (body) (chain htmx (trigger body "reload")))))
            (seed-refresh-regions (list (chain document (get-element-by-id "main")))))))

    ;; Run the operation a control names in the client's library of
    ;; handlers (SEED-D69), with its arguments, as a press of a mode's key
    ;; runs it: the control is the point, in its pane.  Nothing is posted.
    (defun seed-run-operation (control)
      (let* ((name (@ control dataset seed-operation))
             (operation (getprop seed-nav-operations name))
             (args (chain -j-s-o-n (parse (or (@ control dataset seed-arguments) "[]"))))
             (pane (seed-pane control)))
        (if operation
            (funcall operation (create pane pane place (and pane (seed-nav-place pane))
                                       point control target control)
                     args)
            (chain console (error "Seed: no operation" name)))))

    ;; Post a control's action, with the collection it submits, to its
    ;; branch, then refresh — unless the branch rejects it.
    (defun seed-activate (control)
      (let* ((context (seed-context control))
             (envelope (and context (seed-envelope control context))))
        (cond ((not context)
               (chain console (error "Seed: no branch context for control" control)))
              ((not envelope)
               (chain console (error "Seed: no fields to submit for"
                                     (@ control dataset seed-submits))))
              (t (seed-post control context envelope
                            (lambda (data)
                              (if (and data (@ data error))
                                  (chain console (error "Seed:" (@ data error)))
                                  (seed-refresh control data))))))))

    ;; Post an edit of a list field's draft, in a request that names no
    ;; action: the text of its entry to add, or the index of the item to
    ;; remove.  Then refresh, unless the branch rejects it.
    (defun seed-edit-list (control)
      (let* ((field (chain control (closest "[data-seed-field]")))
             (context (and field (seed-context field))))
        (if (not context)
            (chain console (error "Seed: no list field or branch context for" control))
            (let ((op (@ control dataset seed-list-op))
                  (envelope (seed-make-envelope context nil nil nil nil nil (seed-record field))))
              (setf (@ envelope list) (create field (@ field dataset seed-field) op op))
              (if (= op "extend")
                  (let ((entry (chain field (query-selector "[data-seed-list-entry]"))))
                    (setf (@ envelope list item) (if entry (@ entry value) "")))
                  (setf (@ envelope list index) (parse-int (@ control dataset seed-list-index) 10)))
              (seed-post control context envelope
                         (lambda (data)
                           (if (and data (@ data error))
                               (chain console (error "Seed:" (@ data error)))
                               (seed-refresh control data))))))))

    ;; Send a field's draft, with any others pending for its branch, in a
    ;; request that names no action and refreshes nothing.
    (defun seed-send-draft (field)
      (let ((context (seed-context field)))
        (when context
          (let ((pending (or (getprop seed-pending (seed-path context)) (create))))
            (setf (getprop pending (@ field dataset seed-field)) (seed-field-value field)
                  (getprop seed-pending (seed-path context)) pending)
            (seed-post field context (seed-make-envelope context nil nil nil nil nil
                                                         (seed-record field))
                       (lambda (data)
                         (when (and data (@ data error))
                           (chain console (error "Seed:" (@ data error))))))))))

    ;; A control is activated by a click, and a list edit made; a field is
    ;; not activated, since clicking a field enters it.
    (chain document
           (add-event-listener
            "click"
            (lambda (event)
              (when (@ event target closest)
                (let ((list-op (chain event target (closest "[data-seed-list-op]")))
                      (operation (chain event target (closest "[data-seed-operation]")))
                      (control (chain event target (closest "[data-action]"))))
                  (cond (list-op
                         (chain event (prevent-default))
                         (seed-edit-list list-op))
                        (operation
                         (chain event (prevent-default))
                         (seed-run-operation operation))
                        ((and control (not (@ control dataset seed-field)))
                         (chain event (prevent-default))
                         (seed-activate control))))))))

    ;; A field's draft is sent when it, or an input inside it, changes.  A
    ;; list field's entry is not part of its value, so its changes are not.
    (chain document
           (add-event-listener
            "change"
            (lambda (event)
              (let ((field (and (@ event target closest)
                                (not (chain event target (matches "[data-seed-list-entry]")))
                                (chain event target (closest "[data-seed-field]")))))
                (when field
                  (seed-send-draft field))))))))

;; Keyboard navigation (SEED-D38, SEED-D39, SEED-D69 to SEED-D71).  #main
;; carries the keyboard's manifest — its vocabulary, the modes with their
;; layouts, and Mousetrap's combos — which the client binds as data; the
;; server's navigation projection marks stops and groups with data-nav and
;; data-nav-key.  A pane is the root of a branch's view; its row is its
;; outermost marked elements, the control banks and the work area
;; (SEED-D70).  Each pane's place — its focus, the path of keys from its row
;; down to the point, with each row member written by its place, as
;; "@1/meta/status"; its visited map, from each group's path to the key of
;; its child last visited; and its local modes — is kept in #main's Alpine
;; data, which a refresh does not replace, and reported with each request.
;; DOM focus is the point: a press goes to the modes of the point's pane,
;; top first, and focus moved by other means moves the point.

(enter-js-element *misc-js* :seed-navigation-defs
  (progn
    (defvar seed-keys nil)

    (defun seed-load-keys ()
      (let* ((main (chain document (get-element-by-id "main")))
             (text (and main (@ main dataset seed-keys))))
        (setf seed-keys (if text (chain -j-s-o-n (parse text)) nil))))

    (defun seed-mode (name)
      (and seed-keys
           (chain seed-keys modes (find (lambda (mode) (= (@ mode name) name))))))

    ;; The client's navigation state, in #main's Alpine data: each pane's
    ;; place, by its branch's path, and the path of the pane holding the
    ;; point.
    (defun seed-nav-state ()
      (let* ((main (chain document (get-element-by-id "main")))
             (data (and main (getprop main "_x_dataStack") (chain -alpine ($data main)))))
        (if (and data (@ data nav))
            (@ data nav)
            (progn (unless (@ window seed-nav)
                     (setf (@ window seed-nav) (create places (create) active nil)))
                   (@ window seed-nav)))))

    (defun seed-nav-kept-place (path)
      (or (getprop (@ (seed-nav-state) places) path) nil))

    (defun seed-nav-place (pane)
      (let ((path (seed-pane-path pane)))
        (unless (seed-nav-kept-place path)
          (setf (getprop (@ (seed-nav-state) places) path)
                (create focus nil visited (create) modes (list))))
        (seed-nav-kept-place path)))

    ;; The pane an element is in, or null.
    (defun seed-pane (element)
      (if (and element (@ element closest)) (seed-view-root element) nil))

    (defun seed-pane-path (pane)
      (seed-path (create system (@ pane dataset seed-system)
                         branch (@ pane dataset seed-branch))))

    ;; The navigation projection, read from the marks.

    (defun seed-nav-group-p (element)
      (= "group" (@ element dataset nav)))

    (defun seed-nav-parent (element pane)
      (let ((parent (and (@ element parent-element)
                         (chain element parent-element (closest "[data-nav]")))))
        (if (and parent (chain pane (contains parent))) parent nil)))

    (defun seed-nav-row (pane)
      (let ((marked (chain -array (from (chain pane (query-selector-all "[data-nav]"))))))
        (when (chain pane (matches "[data-nav]"))
          (chain marked (unshift pane)))
        (chain marked (filter (lambda (element) (not (seed-nav-parent element pane)))))))

    (defun seed-nav-children (group pane)
      (chain -array (from (chain group (query-selector-all "[data-nav]")))
             (filter (lambda (element) (= group (seed-nav-parent element pane))))))

    ;; A path joins keys with "/", so a key's own "/" and "%", which
    ;; escapes it, are percent-encoded in a path, and decoded as it is read
    ;; (SEED-D82).  Other characters, the positions' "#" among them, are
    ;; left as they are.
    (defun seed-nav-escape-key (key)
      (chain key (replace (new (-reg-exp "%" "g")) "%25")
             (replace (new (-reg-exp "/" "g")) "%2F")))

    (defun seed-nav-unescape-key (key)
      (chain key (replace (new (-reg-exp "%2F" "gi")) "/")
             (replace (new (-reg-exp "%25" "g")) "%")))

    (defun seed-nav-path (element pane)
      (let ((keys (list)) (node element) (parent nil))
        (loop :while (setf parent (seed-nav-parent node pane))
              :do (progn (chain keys (unshift (seed-nav-escape-key (@ node dataset nav-key))))
                         (setf node parent)))
        (chain keys (unshift (+ "@" (chain (seed-nav-row pane) (index-of node)))))
        (chain keys (join "/"))))

    ;; The element a path names in a pane: as NODE, the deepest element found
    ;; along it, and as EXACT, whether that is the element named.
    (defun seed-nav-resolve (path pane)
      (let* ((keys (chain (or path "") (split "/")))
             (head (aref keys 0))
             (node (and (= "@" (chain head (char-at 0)))
                        (aref (seed-nav-row pane) (parse-int (chain head (slice 1)) 10))))
             (exact (if node t false)))
        (when node
          (loop :for i :from 1 :below (length keys)
                :do (when exact
                      (let ((child (chain (seed-nav-children node pane)
                                          (find (lambda (child)
                                                  (= (@ child dataset nav-key)
                                                     (seed-nav-unescape-key (aref keys i))))))))
                        (if child (setf node child) (setf exact false))))))
        (create node (or node nil) exact exact)))

    ;; The walker (SEED-D38).

    (defun seed-nav-visited-child (group pane place)
      (let* ((children (seed-nav-children group pane))
             (key (getprop (@ place visited) (seed-nav-path group pane))))
        (or (and key (chain children (find (lambda (child) (= (@ child dataset nav-key) key)))))
            (aref children 0)
            nil)))

    ;; Go down from NODE, to the child last visited or else the first, by
    ;; DEPTH levels, or until a stop.
    (defun seed-nav-descend (node pane place depth)
      (let ((child nil) (level 0))
        (loop :while (and (seed-nav-group-p node)
                          (or (undefp depth) (< level depth))
                          (setf child (seed-nav-visited-child node pane place)))
              :do (progn (setf node child) (incf level)))
        node))

    ;; The next or previous branch: the nearest ancestor with a child after
    ;; or before the one holding NODE; into that child, to NODE's depth below
    ;; the ancestor, or as deep as the branch goes.
    (defun seed-nav-sideways (node pane place step)
      (let ((current node) (parent nil) (depth 0) (found nil))
        (loop :while (and (not found) (setf parent (seed-nav-parent current pane)))
              :do (let* ((siblings (seed-nav-children parent pane))
                         (index (+ step (chain siblings (index-of current)))))
                    (incf depth)
                    (if (and (>= index 0) (< index (length siblings)))
                        (setf found (seed-nav-descend (aref siblings index) pane place (- depth 1)))
                        (setf current parent))))
        found))

    (defun seed-nav-step (node pane place direction)
      (cond ((= direction "up") (seed-nav-parent node pane))
            ((= direction "down")
             (and (seed-nav-group-p node) (seed-nav-visited-child node pane place)))
            (t (seed-nav-sideways node pane place (if (= direction "right") 1 -1)))))

    ;; The point.

    (defun seed-nav-record (pane place node)
      (setf (@ place focus) (seed-nav-path node pane))
      (let ((parent nil))
        (loop :while (setf parent (seed-nav-parent node pane))
              :do (progn (setf (getprop (@ place visited) (seed-nav-path parent pane))
                               (@ node dataset nav-key))
                         (setf node parent)))))

    ;; Where focus moved from script is not to move the point, as when a
    ;; place is restored to a stand-in, focus is moved quietly.
    (defvar seed-nav-quiet false)

    (defun seed-nav-focus (element quiet)
      (setf seed-nav-quiet quiet)
      (chain element (focus))
      (setf seed-nav-quiet false))

    (defun seed-nav-control-p (stop)
      (chain stop (matches "button, a, [data-action], [data-seed-list-op]")))

    ;; The element a field's edit mode focuses: its input, choice or text area.
    (defun seed-nav-field-input (stop)
      (if (seed-nav-control-p stop)
          nil
          (chain stop (query-selector "input:not([type=hidden]), select, textarea"))))

    ;; A stop's editor component (SEED-D32), if it is one.
    (defun seed-nav-widget (stop)
      (let ((data (and (getprop stop "_x_dataStack") (chain -alpine ($data stop)))))
        (if (and data (@ data editor) (@ data editor focus)) (@ data editor) nil)))

    ;; Enter a field's edit mode: focus its input, or its editor if the
    ;; editor is ready.  True if it has one to focus.
    (defun seed-nav-edit (stop quiet)
      (let ((input (seed-nav-field-input stop))
            (widget (seed-nav-widget stop)))
        (cond (widget (setf seed-nav-quiet quiet)
                      (let ((focused (chain widget (focus))))
                        (setf seed-nav-quiet false)
                        focused))
              (input (seed-nav-focus input quiet) t)
              (t false))))

    (defun seed-nav-editing-p (element)
      (if (and element (@ element matches)
               (or (chain element (matches "input, select, textarea"))
                   (chain element (closest ".cm-editor"))
                   (@ element is-content-editable)))
          t false))

    ;; Elements focused as stand-ins for a place not found, by pane path,
    ;; kept out of Alpine's data since they are elements.
    (defvar seed-nav-stand-ins (create))

    ;; The item each pane is carrying to sort it (SEED-D116), by pane path:
    ;; its pane, sequence and item, the item's position, the gap the cursor
    ;; is in, and the count of items; and the panes whose last move awaits
    ;; its refresh, where no item is picked up until it arrives.  Their
    ;; functions follow, with sorting's.
    (defvar seed-carrying (create))
    (defvar seed-sort-pending (create))

    ;; The mode each pane's widget has put it in, by pane path: the mode's
    ;; name and the widget's stop.  A widget whose component names a mode of
    ;; its own, as its keymode, enters it when it is engaged, and leaves it
    ;; when the point leaves the widget (SEED-D143).
    (defvar seed-widget-modes (create))

    ;; Enter the mode the widget at CONTEXT's point names, if it names one
    ;; the manifest has: push it on the pane's local modes, and tell the
    ;; widget, which may announce it.  True if it did.
    (defun seed-nav-enter-widget-mode (context)
      (let* ((point (@ context point))
             (data (and (getprop point "_x_dataStack") (chain -alpine ($data point))))
             (mode (and data (@ data keymode))))
        (if (and mode (seed-mode mode))
            (let ((modes (@ context place modes)))
              (unless (chain modes (includes mode))
                (chain modes (push mode)))
              (setf (getprop seed-widget-modes (seed-pane-path (@ context pane)))
                    (create mode mode stop point))
              (when (@ data enter-mode) (chain data (enter-mode)))
              (seed-nav-mark (@ context pane))
              t)
            false)))

    ;; Leave the mode a widget put the pane at PATH in, if any.
    (defun seed-nav-leave-widget-mode (path)
      (let* ((widget (getprop seed-widget-modes path))
             (place (seed-nav-kept-place path)))
        (when widget
          (delete (getprop seed-widget-modes path))
          (when place
            (setf (@ place modes)
                  (chain (@ place modes) (filter (lambda (mode) (not (= mode (@ widget mode)))))))))))

    ;; The drag-and-drop bindings of the sortable sequences in the page
    ;; (SEED-D117), each a sequence and the function that releases them.
    (defvar seed-sort-bindings (list))

    ;; Make the point follow DOM focus: the marked element holding focus
    ;; becomes the point, and focus in a field's input, choice or editor
    ;; puts it in its edit mode, which focus anywhere else leaves (SEED-D69).
    (defun seed-nav-follow (target)
      (let* ((state (seed-nav-state))
             (pane (seed-pane target))
             (node (and pane (chain target (closest "[data-nav]")))))
        (if (and node (chain pane (contains node)))
            (let ((place (seed-nav-place pane))
                  (path (seed-pane-path pane)))
              ;; Focus moved off a carried item puts it back (SEED-D116).
              (let ((carry (getprop seed-carrying path)))
                (when (and carry (not (= node (@ carry item))))
                  (seed-sort-end pane "Put back.")))
              ;; Focus moved off a widget leaves the mode it entered.
              (let ((widget (getprop seed-widget-modes path)))
                (when (and widget (not (= node (@ widget stop))))
                  (seed-nav-leave-widget-mode path)))
              (seed-nav-record pane place node)
              (setf (@ place modes)
                    (chain (@ place modes) (filter (lambda (mode) (not (= mode "field-editing"))))))
              (when (and (= "stop" (@ node dataset nav)) (seed-nav-editing-p target))
                (chain (@ place modes) (push "field-editing")))
              (delete (getprop seed-nav-stand-ins path))
              (setf (@ state active) path)
              (seed-nav-mark pane))
            (let ((place (and (@ state active) (seed-nav-kept-place (@ state active))))
                  (carry (and (@ state active) (getprop seed-carrying (@ state active)))))
              (when carry
                (seed-sort-end (@ carry pane) "Put back."))
              (when (@ state active)
                (seed-nav-leave-widget-mode (@ state active)))
              (when (and place (chain (@ place modes) (includes "field-editing")))
                (setf (@ place modes)
                      (chain (@ place modes)
                             (filter (lambda (mode) (not (= mode "field-editing")))))))))))

    ;; The roving tabindex (SEED-D38): every marked element is focusable
    ;; from script, and each member of the pane's row has one tab stop — the
    ;; point, or the place it would return to — so that Tab, left to the
    ;; browser, reaches each bank and the work area once.  Fields' own
    ;; inputs are reached through their edit mode.  The point, and the group
    ;; whose children Left and Right move among, are marked for display.
    (defun seed-nav-mark (pane)
      (let* ((state (seed-nav-state))
             (path (seed-pane-path pane))
             (place (seed-nav-kept-place path))
             (resolved (and place (@ place focus) (seed-nav-resolve (@ place focus) pane)))
             (point (and resolved (@ resolved exact) (@ resolved node))))
        (chain pane (query-selector-all ".seed-point, .seed-point-group")
               (for-each (lambda (element)
                           (chain element class-list (remove "seed-point" "seed-point-group")))))
        (chain pane (query-selector-all (+ "[data-nav], [data-nav=stop] input, [data-nav=stop] select,"
                                           " [data-nav=stop] textarea, [data-nav=stop] .cm-content"))
               (for-each (lambda (element) (chain element (set-attribute "tabindex" "-1")))))
        (when (chain pane (matches "[data-nav]"))
          (chain pane (set-attribute "tabindex" "-1")))
        (chain (seed-nav-row pane)
               (for-each (lambda (member)
                           (chain (if (and point (chain member (contains point)))
                                      point
                                      (seed-nav-descend member pane
                                                        (or place (create visited (create)))))
                                  (set-attribute "tabindex" "0")))))
        (when (and point (= path (@ state active)))
          (chain point class-list (add "seed-point"))
          (let ((group (seed-nav-parent point pane)))
            (when group (chain group class-list (add "seed-point-group")))))))

    ;; Restore a pane's point after a swap: to the element its place names,
    ;; in its edit mode if it was in one; or, if that is gone, to a stand-in,
    ;; the first stop of the place's row member, and try again at the next
    ;; swap, since the view may still be arriving.
    (defun seed-nav-restore (pane)
      (let* ((path (seed-pane-path pane))
             (place (seed-nav-place pane))
             (resolved (seed-nav-resolve (or (@ place focus) "@0") pane))
             (node (@ resolved node))
             (editing (chain (@ place modes) (includes "field-editing"))))
        (setf (@ (seed-nav-state) active) path)
        (when node
          (cond ((not (@ resolved exact))
                 (let ((stand-in (seed-nav-descend (chain (seed-nav-row pane)
                                                          (find (lambda (member)
                                                                  (chain member (contains node)))))
                                                   pane (create visited (create)))))
                   (seed-nav-focus stand-in t)
                   (setf (getprop seed-nav-stand-ins path) stand-in)))
                ((and editing (= "stop" (@ node dataset nav)) (seed-nav-edit node false))
                 (delete (getprop seed-nav-stand-ins path)))
                ((and editing (= "stop" (@ node dataset nav))
                      (not (seed-nav-control-p node)) (not (seed-nav-field-input node)))
                 ;; An editor not yet ready, or not yet started: wait for it,
                 ;; on its stop.
                 (seed-nav-focus node t)
                 (setf (getprop seed-nav-stand-ins path) node))
                (t (delete (getprop seed-nav-stand-ins path))
                   (seed-nav-focus node false))))
        (seed-nav-mark pane)))

    (defun seed-nav-focus-lost-p ()
      (let ((active (@ document active-element)))
        (or (not active) (= active (@ document body))
            (not (chain document body (contains active))))))

    ;; After a swap: adopt the place a view carries for a pane the client
    ;; keeps none for, as after a reload (SEED-D71); renew the tabindex of
    ;; every pane; and restore the point of the pane holding it, if the swap
    ;; took DOM focus away, or a stand-in holds it.
    (defun seed-nav-settle ()
      ;; A refresh ends carrying, which a list it may have changed would
      ;; leave pointing at a gap that is not there, and ends the wait for
      ;; the last move's refresh (SEED-D116).
      (chain -object (keys seed-carrying)
             (for-each (lambda (path)
                         (seed-sort-end (@ (getprop seed-carrying path) pane)
                                        "The list was refreshed; the item was put back."))))
      (setf seed-sort-pending (create))
      (let ((state (seed-nav-state)) (panes (list)))
        (chain document (query-selector-all "[data-nav]")
               (for-each (lambda (element)
                           (let ((pane (seed-pane element)))
                             (when (and pane (not (chain panes (includes pane))))
                               (chain panes (push pane)))))))
        (chain panes
               (for-each
                (lambda (pane)
                  (let* ((path (seed-pane-path pane))
                         (carrier (if (chain pane (matches "[data-seed-place]"))
                                      pane
                                      (chain pane (query-selector "[data-seed-place]")))))
                    (when (and carrier (not (seed-nav-kept-place path)))
                      (let ((carried (chain -j-s-o-n (parse (@ carrier dataset seed-place)))))
                        (setf (getprop (@ state places) path)
                              (create focus (or (@ carried focus) nil)
                                      visited (or (@ carried visited) (create))
                                      modes (or (@ carried modes) (list))))
                        (unless (@ state active)
                          (setf (@ state active) path))))
                    (seed-nav-mark pane)
                    (when (and (= path (@ state active))
                               (or (seed-nav-focus-lost-p)
                                   (= (@ document active-element)
                                      (getprop seed-nav-stand-ins path))))
                      (seed-nav-restore pane)))))))
      (seed-sort-bind-all)
      nil)

    ;; An editor that has become ready: its content leaves the tab order,
    ;; and a restored edit mode waiting on it is entered.
    (defun seed-nav-widget-ready (element)
      (let ((pane (seed-pane element)))
        (when pane
          (seed-nav-mark pane)
          (when (and (= element (getprop seed-nav-stand-ins (seed-pane-path pane)))
                     (= element (@ document active-element)))
            (seed-nav-restore pane)))))

    ;; The visited map a request reports: the entries naming groups present
    ;; in the pane (SEED-D71).
    (defun seed-nav-reported-visited (place context)
      (let* ((element (chain document
                             (query-selector (+ "[data-seed-system=\"" (@ context system) "\"]"
                                                "[data-seed-branch=\"" (@ context branch) "\"]"))))
             (pane (and element (seed-view-root element)))
             (visited (create)))
        (chain -object (keys (@ place visited))
               (for-each (lambda (path)
                           (when (or (not pane) (@ (seed-nav-resolve path pane) exact))
                             (setf (getprop visited path) (getprop (@ place visited) path))))))
        visited))

    ;; Announcements, in a live region outside #main, which swaps do not
    ;; replace.  A repeated message is changed slightly, so that it is read
    ;; again.
    (defun seed-announce (text)
      (let ((region (chain document (get-element-by-id "seed-announce"))))
        (unless region
          (setf region (chain document (create-element "div")))
          (chain region (set-attribute "id" "seed-announce"))
          (chain region (set-attribute "role" "status"))
          (chain region (set-attribute "aria-live" "polite"))
          (chain region class-list (add "is-sr-only"))
          (chain document body (append-child region)))
        (setf (@ region text-content)
              (if (= (@ region text-content) text)
                  (+ text (chain -string (from-char-code 160)))
                  text))))

    ;; The library of operations (SEED-D69), by name, or by mode and name
    ;; where a mode's differs.  Each takes the press's context — its pane,
    ;; place, point and target — and the cell's arguments, and returns true
    ;; if it acted.
    (defvar seed-nav-operations (create))

    (setf (getprop seed-nav-operations "move")
          (lambda (context args)
            (let ((target (seed-nav-step (@ context point) (@ context pane) (@ context place)
                                         (aref args 0))))
              (when target (seed-nav-focus target false))
              t))

          (getprop seed-nav-operations "bank")
          (lambda (context args)
            (let* ((pane (@ context pane))
                   (row (seed-nav-row pane))
                   (count (length row))
                   (index (chain row (find-index (lambda (member)
                                                   (chain member (contains (@ context point))))))))
              (when (> count 1)
                (seed-nav-focus (seed-nav-descend (aref row (mod (+ index count
                                                                    (if (= (aref args 0) "next") 1 -1))
                                                                 count))
                                                  pane (@ context place))
                                false))
              t))

          (getprop seed-nav-operations "engage")
          (lambda (context)
            (let ((point (@ context point)))
              (cond ((seed-nav-group-p point)
                     (let ((child (seed-nav-visited-child point (@ context pane) (@ context place))))
                       (when child (seed-nav-focus child false))
                       t))
                    ((seed-nav-control-p point)
                     (chain point (click))
                     t)
                    ((seed-nav-enter-widget-mode context) t)
                    (t (seed-nav-edit point false)))))

          ;; At an item of a sortable sequence, the other way to act on it
          ;; is to pick it up (SEED-D116); elsewhere there is none yet.
          (getprop seed-nav-operations "alternate")
          (lambda (context)
            (let ((sequence (seed-sort-item (@ context point) (@ context pane))))
              (if sequence
                  (seed-sort-pick-up context sequence)
                  (progn (seed-announce "Nothing else is available here yet.")
                         t))))

          ;; At the bottom of the stack there is nothing to cancel.
          (getprop seed-nav-operations "cancel")
          (lambda () false)

          ;; Enter in a field that submits itself submits it (SEED-D35); in a
          ;; list field's entry, it adds the entry's text.
          (getprop seed-nav-operations "field-editing:submit")
          (lambda (context)
            (let ((target (@ context target)))
              (cond ((chain target (matches "input[data-seed-submits]"))
                     (seed-activate target)
                     t)
                    ((chain target (matches "[data-seed-list-entry]"))
                     (let ((add (chain target (closest "[data-seed-field]")
                                       (query-selector "[data-seed-list-op=\"extend\"]"))))
                       (when add (seed-edit-list add))
                       t))
                    (t false))))

          (getprop seed-nav-operations "field-editing:cancel")
          (lambda (context)
            (seed-nav-focus (@ context point) false)
            t))

    ;; The commands every mode answers, below the stack (SEED-D50): the
    ;; menu, a placeholder until the menu is built, and leaving every local
    ;; mode.
    (defvar seed-menu-pressed false)

    (defun seed-nav-universal (term context)
      (let ((name (aref term (- (length term) 1))))
        (cond ((and (= name "exit-mode") (= 1 (length term)))
               (if (> (length (@ context place modes)) 0)
                   (progn (seed-sort-end (@ context pane) "Put back.")
                          (delete (getprop seed-widget-modes (seed-pane-path (@ context pane))))
                          (setf (@ context place modes) (list))
                          (seed-nav-focus (@ context point) false)
                          t)
                   false))
              ((= name "menu")
               (seed-announce "No menu is available yet.")
               ;; The browser's own menu, which the key also opens, is held back.
               (setf seed-menu-pressed t)
               (set-timeout (lambda () (setf seed-menu-pressed false)) 1000)
               t)
              (t false))))

    ;; The cell a mode's layout gives a term: its slots, then its name.
    (defun seed-nav-cell (mode term)
      (let ((name (aref term (- (length term) 1)))
            (slots (chain term (slice 0 -1) (sort) (join " "))))
        (chain mode cells (find (lambda (cell)
                                  (and (= (@ cell term) name)
                                       (= slots (chain cell slots (slice) (sort) (join " ")))))))))

    ;; The generic handler: a press goes to the modes of the point's pane,
    ;; top first; a mode whose layout has a cell for it performs the cell's
    ;; operation, an opaque mode swallows it, and a transparent one passes
    ;; it down.  True if Seed acted, so that the press is consumed.
    (defun seed-nav-press (term target)
      (let* ((pane (seed-pane target))
             (node (and pane (chain target (closest "[data-nav]")))))
        (if (not (and seed-keys node (chain pane (contains node))))
            false
            (progn
              (seed-nav-follow target)
              (let* ((place (seed-nav-place pane))
                     (stack (list (seed-mode "form-tree")))
                     (context (create pane pane place place point node target target))
                     (result nil) (done false) (index 0))
                (chain (@ place modes) (for-each (lambda (name)
                                                   (when (seed-mode name)
                                                     (chain stack (push (seed-mode name)))))))
                (setf index (- (length stack) 1))
                (loop :while (and (not done) (>= index 0))
                      :do (let* ((mode (aref stack index))
                                 (cell (seed-nav-cell mode term))
                                 (operation
                                   (and cell
                                        (or (getprop seed-nav-operations
                                                     (+ (@ mode name) ":" (@ cell operation)))
                                            (getprop seed-nav-operations (@ cell operation))))))
                            (cond (cell (setf result (if (and operation
                                                              (funcall operation context
                                                                       (@ cell arguments)))
                                                         t false)
                                              done t))
                                  ;; An opaque mode swallows the press: it
                                  ;; is left to a field, or an editor, that
                                  ;; holds the keys, and taken from the
                                  ;; browser anywhere else, as while an item
                                  ;; is carried (SEED-D116).
                                  ((@ mode opaque)
                                   (setf result (not (seed-nav-editing-p target)) done t)))
                            (decf index)))
                (if done result (seed-nav-universal term context)))))))

    ;; Mousetrap binds every combo but those typed into fields, which it
    ;; ignores, as it ignores the editors (SEED-D39); a press something has
    ;; already handled, as an editor's own keymap does, is left to it
    ;; (SEED-D60).
    (defun seed-nav-bind ()
      (when (and seed-keys (@ window -mousetrap))
        (chain seed-keys combos
               (for-each (lambda (combo)
                           (chain -mousetrap
                                  (bind (@ combo combo)
                                        (lambda (event)
                                          (if (and (not (@ event default-prevented))
                                                   (seed-nav-press (@ combo term) (@ event target)))
                                              false t))
                                        "keydown")))))))

    ;; In native fields, the client's own listener reads presses as
    ;; Mousetrap would, and gives them to the same handler, where the edit
    ;; mode takes its own and swallows the rest (SEED-D59).
    (defvar seed-key-names
      (create "ArrowLeft" "left" "ArrowRight" "right" "ArrowUp" "up" "ArrowDown" "down"
              "Enter" "enter" "Escape" "esc" "Tab" "tab" " " "space" "Backspace" "backspace"
              "Delete" "del" "Insert" "ins" "Home" "home" "End" "end"
              "PageUp" "pageup" "PageDown" "pagedown" "+" "plus"))

    (defun seed-nav-term (event)
      (let* ((key (or (@ event key) ""))
             (name (or (getprop seed-key-names key)
                       (and (= 1 (length key)) (chain key (to-lower-case)))
                       (and (chain (new (-reg-exp "^F[0-9]+$")) (test key))
                            (chain key (to-lower-case)))))
             (modifiers (list)))
        (when (@ event shift-key) (chain modifiers (push "shift")))
        (when (@ event ctrl-key) (chain modifiers (push "ctrl")))
        (when (@ event alt-key) (chain modifiers (push "alt")))
        (when (@ event meta-key) (chain modifiers (push "meta")))
        (let* ((combo (chain modifiers (concat (list name)) (join "+")))
               (found (and name seed-keys
                           (chain seed-keys combos (find (lambda (entry) (= (@ entry combo) combo)))))))
          (if found (@ found term) nil))))

    (chain document
           (add-event-listener
            "keydown"
            (lambda (event)
              (let ((target (@ event target)))
                (when (and (not (@ event default-prevented)) (@ target matches)
                           (chain target (matches "input, select, textarea")))
                  (let ((term (seed-nav-term event)))
                    (when (and term (seed-nav-press term target))
                      (chain event (prevent-default)))))))))

    ;; The Menu key, which Mousetrap reads as a modifier, is caught by name.
    (chain document
           (add-event-listener
            "keydown"
            (lambda (event)
              (when (and (= "ContextMenu" (@ event key)) (not (@ event default-prevented))
                         (seed-nav-press (list "menu") (@ event target)))
                (chain event (prevent-default))))))

    (chain document
           (add-event-listener
            "contextmenu"
            (lambda (event)
              (when seed-menu-pressed
                (setf seed-menu-pressed false)
                (chain event (prevent-default))))))

    ;; The edit mode's bindings for an editor, in its own key names, to be
    ;; installed at the lowest precedence (SEED-D60).
    (defvar seed-editor-key-names
      (create "esc" "Escape" "enter" "Enter" "tab" "Tab" "space" "Space"
              "left" "ArrowLeft" "right" "ArrowRight" "up" "ArrowUp" "down" "ArrowDown"
              "backspace" "Backspace" "del" "Delete" "ins" "Insert" "home" "Home" "end" "End"
              "pageup" "PageUp" "pagedown" "PageDown" "plus" "+"))

    (defvar seed-editor-modifiers
      (create "shift" "Shift" "ctrl" "Ctrl" "alt" "Alt" "meta" "Meta" "mod" "Mod"))

    (defun seed-editor-keys (element)
      (let ((mode (seed-mode "field-editing")) (keys (list)))
        (when mode
          (chain seed-keys combos
                 (for-each
                  (lambda (combo)
                    (when (seed-nav-cell mode (@ combo term))
                      (let ((parts (chain combo combo (split "+"))))
                        (chain keys
                               (push (create key (chain parts
                                                        (map (lambda (part index)
                                                               (if (< index (- (length parts) 1))
                                                                   (getprop seed-editor-modifiers part)
                                                                   (or (getprop seed-editor-key-names part)
                                                                       part))))
                                                        (join "-"))
                                             run (lambda ()
                                                   (seed-nav-press (@ combo term)
                                                                   (or (@ document active-element)
                                                                       element))))))))))))
        keys))

    (chain document
           (add-event-listener
            "focusin"
            (lambda (event)
              (unless seed-nav-quiet
                (seed-nav-follow (@ event target))))))

    (chain document
           (add-event-listener "htmx:afterSettle" (lambda () (seed-nav-settle))))

    (seed-load-keys)
    (seed-nav-bind)
    (seed-nav-settle)))

;; Widget behaviour, written once and registered as Alpine components
;; (SEED-D32).  Alpine has started by the time this script runs, so the
;; components are registered directly rather than on alpine:init; every
;; element that uses them arrives in a later swap, and Alpine looks the
;; component up when it initialises the element.

(enter-js-element *misc-js* :seed-component-defs
  (progn
    (defun seed-params (element)
      (let ((text (@ element dataset seed-params)))
        (if text (chain -j-s-o-n (parse text)) (create))))

    ;; How long typing in an editor pauses before its draft is sent.
    (defvar seed-draft-delay 800)

    ;; The text editor: loads its text from the branch its parameters name,
    ;; through that branch's text protocol, or from its own data-content, in
    ;; the language its parameters name;
    ;; reports its value to form gathering; sends its draft after a pause in
    ;; typing; takes focus for its edit mode, whose bindings it is given at
    ;; the lowest precedence (SEED-D60).  The CodeMirror view is kept out of
    ;; Alpine's reactive state.
    (chain -alpine
           (data "seedEditor"
                 (lambda ()
                   (let ((view nil) (initial "") (timer nil))
                     (create
                      editor (create value (lambda ()
                                             (if view (chain view state doc (to-string)) initial))
                                     focus (lambda ()
                                             (if view (progn (chain view (focus)) t) false)))
                      init (lambda ()
                             (let* ((element (@ this $el))
                                    (params (seed-params element))
                                    (start (lambda (text)
                                             (setf initial (or text "")
                                                   view (create-codemirror
                                                         element initial (@ params language)
                                                         (create keys (seed-editor-keys element))))
                                             (seed-nav-widget-ready element)
                                             (when (@ element dataset seed-field)
                                               (chain element
                                                      (add-event-listener
                                                       "keyup"
                                                       (lambda ()
                                                         (clear-timeout timer)
                                                         (setf timer (set-timeout
                                                                      (lambda () (seed-send-draft element))
                                                                      seed-draft-delay)))))))))
                               (if (@ params branch)
                                   (fetch-contact element params (create text (list 0))
                                                  (lambda (data) (start (@ data text))))
                                   (start (@ element dataset content))))))))))))

(enter-js-element *misc-js* :realize-def
  (defun realize (system branch element)
    (lambda (input)
      (chain (fetch "/contact/"
                    (create method "POST"
                            headers (create "Content-type" "application/json; charset=UTF-8")
                            body (chain -j-s-o-n (stringify (create system system
                                                                    branch branch
                                                                    input input)))))
             (then (lambda (response) (chain response (json))))
             (then (lambda (data) (chain htmx (trigger element "refresh"))))))))

;; (enter-js-element *misc-js* :manifest-locality
;;   (defun manifest-locality ()
;;     (let ((types (create)))
;;       (lambda (action option body)
;;         (case action
;;           ("register" (when (= "undefined" (typeof (getprop types option)))
;;                         (setf (getprop types option) (list)))
;;            (setf (getprop types option)
;;                  (chain (getprop types option) (concat body))))
;;           ("list" (when (!= "undefined" (typeof (getprop types option)))
;;                     (getprop types option)))
;;           ("trigger" (loop :for item :in (getprop types option)
;;                            :do (chain htmx (trigger item body)))))))))

;; (enter-js-element *misc-js* :extog-array
;;   (defun register-exclusive-toggle-array (object)
;;     (lambda (array-key item-key)
      
;;       (unless (getprop object array-key)
;;         (setf (getprop object array-key) (create)))

;;       (setf (getprop object array-key item-key) false)

;;       (lambda (item-key)
;;         (setf (getprop object array-key item-key) true)

;;         (loop :for k :in (chain -object (keys (getprop object array-key)))
;;               :do (if (= k item-key)
;;                       (progn (funcall to-activate k)
;;                              (setf (getprop object array-key k) true))
;;                       (progn (when (getprop object array-key)
;;                                (funcall to-deactivate k))
;;                              (setf (getprop object array-key k) false))))))))

(enter-js-element *misc-js* :extog-array
  (defun register-exclusive-toggle-array (data actions state)
    ;; (log :ta data actions)
    (lambda (key index)
      ;; (log :key key)

      (when key
        (log :xx data state (getprop actions key)
             actions)
        (funcall (getprop actions key) data)

        (setf (@ state index) index)))))

(enter-js-element *misc-js* :initialize-draggable
  (defun initialize-draggable (element mode in-series)
    ;; (print (list :ty types))
    (let ((handle-container) (handle))
      (chain -array (from (@ element child-nodes))
             (filter (lambda (item) (instanceof item -h-t-m-l-element)))
             (map (lambda (n item-index)
                    (if (= "FORM" (@ n tag-name))
                        (chain -array (from (@ n child-nodes))
                               (filter (lambda (item) (instanceof item -h-t-m-l-element)))
                               (map (lambda (n item-index)
                                      (when (= (@ n class-name) "field has-addons")
                                        (setf handle-container n)))))
                        (when (= (@ n class-name) "field has-addons")
                          (setf handle-container n))))))
      
      ;; (log 77 (@ element child-nodes) handle-container)
      (when handle-container
        (loop :for n :in (@ handle-container child-nodes)
              :do (when (= (@ n class-name) "control drag-handle")
                    (setf handle n)
                    (break))))

      ;; (log :ha handle in-series)
      
      (when (/= "undefined" (typeof in-series))
        (let ((drops (create element element drag-handle handle
                             on-drag-start (mcode-handler-on-drag in-series mode))))
          ;; (log :dd drops)
          (draggable drops)
          nil)))))

(enter-js-element *misc-js* :mcode-drop-target
  (defun mcode-drop-target (element mode dragging n)
    (create element n
            get-data (lambda (data)
                       (attach-closest-edge (create)
                                            (create element n
                                                    input (@ data input)
                                                    allowed-edges (list "top" "bottom"))))
            on-drag-enter (lambda (event)
                            (unless (chain event self element (is-equal-node (@ event source element)))
                              ;; don't register drag events on the same item
                              (let ((closest-edge (extract-closest-edge (@ event self data))))
                                (if (not closest-edge)
                                    (return)
                                    (let ((indicator (get-drop-indicator closest-edge "8px")))
                                      (chain n (insert-adjacent-element "afterend" indicator)))))))
            on-drag-leave (lambda (event)
                            ;; (log :inx event)
                            (unless (chain event self element (is-equal-node (@ event source element)))
                              (when (and (@ n next-element-sibling)
                                         ;; (chain n next-element-sibling class-list
                                         ;;        (contains "drop-marker"))
                                         )
                                (chain n next-element-sibling (remove)))))
            on-drop (lambda (event)
                      (let ((closest-edge (extract-closest-edge (@ event self data))))
                        (when (@ n next-element-sibling)
                          (chain n next-element-sibling (remove)))

                        ;; (chain console (log :drix element closest-edge event item-index
                        ;;                     :iid item-index
                        ;;                     ;; (@ event self element attributes index)
                        ;;                     n (chain n (get-attribute "index") "XX")
                        ;;                     :pe (@ n parent-element)
                        ;;                     (@ n parent-element parent-element)))

                        (fetch-contact element mode
                                       (create path (chain element ;; parent-element
                                                           (get-attribute "meta-path"))
                                               sort (list (parse-int (chain dragging source element
                                                                            ;; parent-element
                                                                            (get-attribute "index")))
                                                          (+ (parse-int (chain n (get-attribute "index")))
                                                             (case closest-edge ("bottom" 0)
                                                                   ("top" 0)))))
                         (lambda () (chain htmx (trigger element "reload")))))))))

(enter-js-element *misc-js* :mcode-handler-on-drag
  (defun mcode-handler-on-drag (element mode)
    (lambda (dragging)
      ;; (log :ee element mode)
      ;; (log :mm mode dragging (chain dragging source element parent-element
      ;;                               (get-attribute "index")))
      ;; (log :drag-start element (@ element child-nodes length) (@ element child-nodes))
      (chain -array (from (@ element child-nodes))
             (filter (lambda (item) (instanceof item -h-t-m-l-element)))
             (map (lambda (n item-index)
                    ;; (log :ll n item-index (chain n (get-attribute "data-drop-target-for-element")))
                    (when (and (/= 3 (@ n node-type))
                               ;; ensure the item has not already been set as a drop target
                               (= null (chain n (get-attribute "data-drop-target-for-element"))))
                      (drop-target-for-elements (mcode-drop-target element mode dragging n)))))))))

;; Sorting by keyboard (SEED-0022): at an item of a sortable sequence the
;; secondary trigger picks the item up, pushing the local, unreported mode
;; carrying; Left and Right seek with the drop cursor, as they move the
;; point among siblings (SEED-D116), drawn in the gap where the item would
;; go, across the sequence or down it as its axis has it, while the item is
;; highlighted and nothing moves (SEED-D115); placing sends one move, as a
;; list edit for a list field (SEED-D112) or the action reposition for any
;; other sequence (SEED-D113), and the server's refresh shows the new order;
;; the anti-trigger puts the item back.  Each step is announced.

(enter-js-element *misc-js* :seed-sorting-defs
  (progn
    ;; The items of SEQUENCE: its outermost marked elements.
    (defun seed-sort-items (sequence pane)
      (chain -array (from (chain sequence (query-selector-all "[data-nav]")))
             (filter (lambda (element)
                       (let ((parent (seed-nav-parent element pane)))
                         (not (and parent (not (= parent sequence))
                                   (chain sequence (contains parent)))))))))

    ;; The sortable sequence NODE is an item of, or null.
    (defun seed-sort-item (node pane)
      (let ((sequence (and node (@ node parent-element)
                           (chain node parent-element (closest "[data-seed-sort]")))))
        (if (and sequence (chain (seed-sort-items sequence pane) (includes node)))
            sequence
            nil)))

    ;; The key a move names an item by: a list field item's value, or its
    ;; navigation key.
    (defun seed-sort-key (item)
      (if (undefp (@ item dataset seed-item))
          (@ item dataset nav-key)
          (@ item dataset seed-item)))

    ;; The name an item is announced by: its value, or its text without its
    ;; handle and what is hidden from sight.
    (defun seed-sort-label (item)
      (if (undefp (@ item dataset seed-item))
          (let ((copy (chain item (clone-node t))))
            (chain copy (query-selector-all ".mfn-drag-handle, .is-sr-only")
                   (for-each (lambda (element) (chain element (remove)))))
            (chain (@ copy text-content) (replace (new (-reg-exp "\\s+" "g")) " ") (trim)))
          (@ item dataset seed-item)))

    ;; The gaps the cursor can be in: each before an item, and the end, but
    ;; the one after the carried item, which leaves it where it is, as the
    ;; one before it does.
    (defun seed-sort-gaps (carry)
      (let ((gaps (list)))
        (loop :for gap :from 0 :to (@ carry count)
              :do (unless (= gap (+ 1 (@ carry origin)))
                    (chain gaps (push gap))))
        gaps))

    (defun seed-sort-unmark (sequence)
      (chain sequence (query-selector-all ".seed-carried, .seed-drop-before, .seed-drop-after")
             (for-each (lambda (element)
                         (chain element class-list
                                (remove "seed-carried" "seed-drop-before" "seed-drop-after"))))))

    ;; Highlight the carried item, and draw the cursor in its gap: before
    ;; the item there, or after the last.
    (defun seed-sort-mark (carry)
      (let ((items (seed-sort-items (@ carry sequence) (@ carry pane))))
        (seed-sort-unmark (@ carry sequence))
        (chain (@ carry item) class-list (add "seed-carried"))
        (if (< (@ carry gap) (length items))
            (chain (aref items (@ carry gap)) class-list (add "seed-drop-before"))
            (chain (aref items (- (length items) 1)) class-list (add "seed-drop-after")))))

    ;; Where the cursor is, as announced.
    (defun seed-sort-where (carry)
      (let ((items (seed-sort-items (@ carry sequence) (@ carry pane))))
        (cond ((= (@ carry gap) (@ carry origin)) "In its place.")
              ((>= (@ carry gap) (length items)) "At the end.")
              (t (+ "Before " (seed-sort-label (aref items (@ carry gap))) ".")))))

    (defun seed-sort-pick-up (context sequence)
      (let* ((pane (@ context pane))
             (path (seed-pane-path pane))
             (item (@ context point))
             (items (seed-sort-items sequence pane))
             (origin (chain items (index-of item))))
        (if (getprop seed-sort-pending path)
            (seed-announce "The last move is not finished yet.")
            (let ((carry (create pane pane sequence sequence item item
                                 origin origin gap origin count (length items))))
              (setf (getprop seed-carrying path) carry)
              (chain (@ context place modes) (push "carrying"))
              (seed-sort-mark carry)
              (seed-announce (+ "Picked up " (seed-sort-label item) ", "
                                (+ origin 1) " of " (length items) "."))))
        t))

    ;; End PANE's carrying, if it is carrying an item: unmark it, leave the
    ;; mode, and announce MESSAGE.  The carried state, or null.
    (defun seed-sort-end (pane message)
      (let* ((path (seed-pane-path pane))
             (carry (getprop seed-carrying path))
             (place (seed-nav-kept-place path)))
        (when carry
          (delete (getprop seed-carrying path))
          (seed-sort-unmark (@ carry sequence))
          (when place
            (setf (@ place modes)
                  (chain (@ place modes) (filter (lambda (mode) (not (= mode "carrying")))))))
          (when message (seed-announce message)))
        carry))

    ;; Send the move of ITEM before the item keyed BEFORE, or to the end,
    ;; then wait: once the server accepts it, the place is recorded at the
    ;; moved item, which the refresh restores (SEED-D118); if it rejects
    ;; it, the place is left as it was, and nothing is refreshed.
    (defun seed-sort-send (pane sequence item before)
      (let* ((context (seed-context item))
             (path (seed-pane-path pane))
             (field (and (not (undefp (@ item dataset seed-item)))
                         (chain sequence (closest "[data-seed-field]"))))
             (envelope (if field
                           (seed-make-envelope context nil nil nil nil nil (seed-record field))
                           (seed-make-envelope context "reposition"
                                               (create sequence (@ sequence dataset seed-sort)
                                                       item (@ item dataset nav-key)
                                                       before before)
                                               nil nil nil))))
        (when field
          (setf (@ envelope list) (create field (@ field dataset seed-field) op "reposition"
                                          item (@ item dataset seed-item) before before)))
        (setf (getprop seed-sort-pending path) t)
        (seed-post item context envelope
                   (lambda (data)
                     (if (and data (@ data error))
                         (progn (delete (getprop seed-sort-pending path))
                                (chain console (error "Seed:" (@ data error))))
                         (progn (when (chain document body (contains item))
                                  (seed-nav-record pane (seed-nav-place pane) item))
                                (seed-refresh item data)))))))

    ;; Seeking moves the cursor to the previous or next gap, as the cell's
    ;; argument says: Left and Right, as they move the point among siblings,
    ;; whatever the sequence's layout, whose axis only draws the cursor
    ;; (SEED-D116).
    (setf (getprop seed-nav-operations "carrying:seek")
          (lambda (context args)
            (let ((carry (getprop seed-carrying (seed-pane-path (@ context pane)))))
              (when carry
                (let ((step (case (aref args 0) ("previous" -1) ("next" 1) (t 0))))
                  (unless (= step 0)
                    (let* ((gaps (seed-sort-gaps carry))
                           (index (+ step (chain gaps (index-of (@ carry gap))))))
                      (setf (@ carry gap)
                            (aref gaps (max 0 (min (- (length gaps) 1) index))))
                      (seed-sort-mark carry)
                      (seed-announce (seed-sort-where carry)))))))
            t)

          (getprop seed-nav-operations "carrying:place")
          (lambda (context)
            (let* ((pane (@ context pane))
                   (carry (getprop seed-carrying (seed-pane-path pane))))
              (when carry
                (let ((items (seed-sort-items (@ carry sequence) pane))
                      (gap (@ carry gap)))
                  ;; A gap that leaves the item where it is sends nothing.
                  (if (= gap (@ carry origin))
                      (seed-sort-end pane "Put back.")
                      (let ((before (if (< gap (length items)) (seed-sort-key (aref items gap)) nil)))
                        (seed-sort-end pane "Placed.")
                        (seed-sort-send pane (@ carry sequence) (@ carry item) before))))))
            t)

          (getprop seed-nav-operations "carrying:cancel")
          (lambda (context)
            (seed-sort-end (@ context pane) "Put back.")
            t))))

;; Sorting by pointer (SEED-D117): one handler binds Pragmatic drag-and-drop
;; to each sortable sequence as it enters the page, and releases its
;; bindings when it leaves.  Each item is draggable from its handle, and a
;; drop target at the edges of the sequence's axis, accepting only the
;; items of its own sequence; the closest edge of the item under the
;; pointer gives the gap.  The highlight and cursor are the keyboard's, and
;; a drop sends the move the keyboard's place does.

(enter-js-element *misc-js* :seed-sort-drag-defs
  (progn
    ;; The gap an item at INDEX gives when the pointer is nearest its EDGE:
    ;; the one before it, or, at its trailing edge, the one after.
    (defun seed-sort-drop-gap (index edge)
      (if (or (= edge "bottom") (= edge "right")) (+ index 1) index))

    ;; Show the cursor in GAP while SOURCE is dragged in SEQUENCE: the gap
    ;; after the item, which leaves it where it is, shown as its own.
    (defun seed-sort-show-drag (pane sequence source gap)
      (let* ((items (seed-sort-items sequence pane))
             (origin (chain items (index-of source))))
        (seed-sort-mark (create pane pane sequence sequence item source origin origin
                                gap (if (= gap (+ origin 1)) origin gap)
                                count (length items)))))

    ;; Drop SOURCE at the EDGE of the item at INDEX: send its move, unless
    ;; the gap leaves it where it is.
    (defun seed-sort-dropped (pane sequence source index edge)
      (let* ((items (seed-sort-items sequence pane))
             (origin (chain items (index-of source)))
             (gap (seed-sort-drop-gap index edge)))
        (seed-sort-unmark sequence)
        (unless (or (< origin 0) (= gap origin) (= gap (+ origin 1)))
          (seed-announce "Placed.")
          (seed-sort-send pane sequence source
                          (if (< gap (length items)) (seed-sort-key (aref items gap)) nil)))))

    ;; Bind SEQUENCE's items, and return the function that releases them.
    (defun seed-sort-bind (sequence)
      (let* ((pane (seed-pane sequence))
             (edges (if (= "horizontal" (@ sequence dataset seed-sort-axis))
                        (list "left" "right")
                        (list "top" "bottom")))
             (items (seed-sort-items sequence pane)))
        (apply dnd-combine
               (chain items
                      (map (lambda (item index)
                             (dnd-combine
                              (draggable
                               (create element item
                                       drag-handle (chain item (query-selector ".mfn-drag-handle"))
                                       can-drag (lambda ()
                                                  (not (getprop seed-sort-pending (seed-pane-path pane))))
                                       get-initial-data (lambda () (create seed-sort sequence))
                                       on-drag-start (lambda ()
                                                       ;; A drag puts back an item carried by keyboard.
                                                       (seed-sort-end pane "Put back.")
                                                       (seed-sort-show-drag pane sequence item index))
                                       on-drop (lambda () (seed-sort-unmark sequence))))
                              (drop-target-for-elements
                               (create element item
                                       can-drop (lambda (args)
                                                  (= sequence (@ args source data seed-sort)))
                                       get-data (lambda (args)
                                                  (attach-closest-edge
                                                   (create)
                                                   (create input (@ args input)
                                                           element (@ args element)
                                                           allowed-edges edges)))
                                       on-drag (lambda (args)
                                                 (seed-sort-show-drag
                                                  pane sequence (@ args source element)
                                                  (seed-sort-drop-gap index (extract-closest-edge
                                                                             (@ args self data)))))
                                       on-drop (lambda (args)
                                                 (seed-sort-dropped
                                                  pane sequence (@ args source element) index
                                                  (extract-closest-edge (@ args self data)))))))))))))

    ;; Bind the sortable sequences that have entered the page, and release
    ;; those that have left it, when Pragmatic is loaded.
    (defun seed-sort-bind-all ()
      (when (and (@ window draggable) (@ window drop-target-for-elements) (@ window dnd-combine)
                 (@ window attach-closest-edge) (@ window extract-closest-edge))
        (setf seed-sort-bindings
              (chain seed-sort-bindings
                     (filter (lambda (binding)
                               (if (chain document body (contains (@ binding sequence)))
                                   t
                                   (progn (funcall (@ binding release)) false))))))
        (chain document (query-selector-all "[data-seed-sort]")
               (for-each (lambda (sequence)
                           (unless (chain seed-sort-bindings
                                          (some (lambda (binding) (= sequence (@ binding sequence)))))
                             (chain seed-sort-bindings
                                    (push (create sequence sequence
                                                  release (seed-sort-bind sequence))))))))))))

(enter-js-element *misc-js* :get-drop-indicator
  (defun get-drop-indicator (edge gap)
    ;; (log :ee edge gap)
    (let* ((stroke-size 2) (terminal-size 8)
           (line-offset (+ "calc(-0.5 * (" gap " + " stroke-size "px))"))
           (orientation (case edge
                          ("top"    "horizontal")
                          ("bottom" "horizontal")
                          ("left"   "vertical")
                          ("right"  "vertical")))
           (element (chain document (create-element "div")))
           (offset-to-align (/ (- terminal-size stroke-size) 2)))
      
      (chain element (set-attribute "data-edge" edge))
      ;; (chain element style (set-property "--line-thickness" (+ stroke-size "px")))
      ;; (chain element style (set-property "--line-offset" line-offset))
      ;; (chain element style (set-property "--terminal-size" (+ terminal-size "px")))
      ;; (chain element style (set-property "--terminal-radius" (+ (/ terminal-size 2) "px")))
      ;; (chain element style (set-property "--negative-terminal-size" (+ "-" terminal-size "px")))
      ;; (chain element style (set-property "--offset-terminal" (+ offset-to-align "px")))

      ;; (chain element class-list
      ;;        (add "absolute" "pointer-events:none" "before:content-['']" "box-border"
      ;;             "before:absolute" "before:border-[length:--line-thickness]" "before:border-solid"))

      (chain element class-list (add "drop-marker"))
      
      element)))

(enter-js-element *misc-js* :push-form
  (defun push-form (item form-list)
    (chain form-list (push item))))

(enter-js-element *misc-js* :submit-forms
  (defun submit-forms (form-list)
    (chain form-list (for-each (lambda (form) (chain htmx (trigger form "submit")))))))

(enter-js-element *misc-js* :ejoin
  (defun ejoin (base event)
    (unless (or (undefp event) (undefp (@ event detail)))
      ;; (log :ee (@ event detail))
      (loop :for k :in (chain -object (keys (@ event detail)))
            :do (unless (or (= k "elt" ) (undefp (getprop (@ event detail) k)))
                  (setf (getprop base k)
                        (getprop (@ event detail) k)))))
    base))

(enter-js-element *misc-js* :draw-methods
  (let* ((derive-points (lambda (ent chart)
                          (list (if (or (not (@ ent layer-points))
                                        (not (@ ent layer-points 0))
                                        (= "undefined" (typeof (@ ent layer-points 0))))
                                    (chain chart (to-dom-coords (@ ent points 0 0) (@ ent points 0 1)))
                                    (@ ent layer-points 0))
                                (if (or (not (@ ent layer-points))
                                        (not (@ ent layer-points 1))
                                        (= "undefined" (typeof (@ ent layer-points 1))))
                                    (chain chart (to-dom-coords (@ ent points 1 0) (@ ent points 1 1)))
                                    (@ ent layer-points 1)))))
         (draw-line (lambda (ctx ent chart points)
                      ;; (if (and (@ ent in-flux) (/= "false" (@ ent in-flux)))
                      ;;     (setf (@ ctx line-width) 2))
                      ;; (chain console (log :wt ent))
                      (setf (@ ctx line-width) (+ 0.5 (* 0.5 (@ ent weight))))
                      (if (and (@ ent in-flux) (/= "false" (@ ent in-flux)))
                          (setf (@ ctx line-width) (* 1.25 (@ ctx line-width))))
                      (chain ctx (begin-path))
                      (let ((points (if points points (derive-points ent chart)))
                            (circle-radius 5))
                        (chain ctx (move-to (@ points 0 0) (@ points 0 1)))
                        (chain ctx (line-to (@ points 1 0) (@ points 1 1)))
                        (chain ctx (close-path))
                        (chain ctx (stroke))
                        (if (and (@ ent in-flux) (/= "false" (@ ent in-flux)))
                            (let* ((diffs (list (list (- (@ points 0 0) (@ points 1 0))
                                                      (- (@ points 0 1) (@ points 1 1)))
                                                (list (- (@ points 1 0) (@ points 0 0))
                                                      (- (@ points 1 1) (@ points 0 1)))))
                                   ;; numbers corresponding to radian intersections
                                   ;; of line with arcs encircling
                                   ;; start (0) and end (1) points
                                   (ri (list (* (chain -math (sign (@ diffs 0 1)))
                                                (acos (/ (@ diffs 0 0) (sqrt (+ (expt (@ diffs 0 0) 2)
                                                                                (expt (@ diffs 0 1) 2))))))
                                             (* (chain -math (sign (@ diffs 1 1)))
                                                (acos (/ (@ diffs 1 0) (sqrt (+ (expt (@ diffs 1 0) 2)
                                                                                (expt (@ diffs 1 1)
                                                                                      2)))))))))
                              (setf (@ ctx stroke-style) "black"
                                    (@ ctx fill-style) "black"
                                    (@ ctx line-width) 0.5)
                              (chain ctx (begin-path))
                              (chain ctx (arc (@ points 0 0) (@ points 0 1) 1 0 (* pi 2) true))
                              (chain ctx (fill))
                              (chain ctx (begin-path))
                              (chain ctx (arc (@ points 1 0) (@ points 1 1) 1 0 (* pi 2) true))
                              (chain ctx (fill))
                              (chain ctx (begin-path))

                              ;; (chain ctx (arc (@ points 0 0) (@ points 0 1) 5 0 (* pi 2) true))
                              ;; (chain ctx (stroke))
                              ;; (chain ctx (begin-path))
                              ;; (chain ctx (arc (@ points 1 0) (@ points 1 1) 5 0 (* pi 2) true))

                              (chain ctx (arc (@ points 0 0) (@ points 0 1) circle-radius
                                              (+ (- pi) (- (@ ri 0) (* pi 0.20)))
                                              (+ (- pi) (+ (@ ri 0) (* pi 0.20)))
                                              true))
                              (chain ctx (stroke))
                              (chain ctx (begin-path))
                              (chain ctx (arc (@ points 1 0) (@ points 1 1) circle-radius
                                              (+ (- pi) (- (@ ri 1) (* pi 0.20)))
                                              (+ (- pi) (+ (@ ri 1) (* pi 0.20)))
                                              true))
                              (chain ctx (stroke)))))

                      (setf (@ ctx stroke-style) "black"
                            (@ ctx line-width) 1)))
         (intersect-line (lambda (ent chart point callback)
                           ;; (log :ch chart ent)
                           (let ((line-points (list (chain chart (to-dom-coords (@ ent points 0 0)
                                                                                (@ ent points 0 1)))
                                                    (chain chart (to-dom-coords (@ ent points 1 0)
                                                                                (@ ent points 1 1)))))
                                 (margin 8))
                             (if (not (or (and (> (@ point 0) (+ (@ line-points 0 0) margin))
                                               (> (@ point 0) (+ (@ line-points 1 0) margin)))
                                          (and (< (@ point 0) (- (@ line-points 0 0) margin))
                                               (< (@ point 0) (- (@ line-points 1 0) margin)))
                                          (and (> (@ point 1) (+ (@ line-points 0 1) margin))
                                               (> (@ point 1) (+ (@ line-points 1 1) margin)))
                                          (and (< (@ point 1) (- (@ line-points 0 1) margin))
                                               (< (@ point 1) (- (@ line-points 1 1) margin)))))
                                 (let* ((ratio (/ (- (@ line-points 0 1) (@ line-points 1 1))
                                                  (- (@ line-points 1 0) (@ line-points 0 0))))
                                        (x-pos (- (@ point 0) (@ line-points 0 0)))
                                        (cross-y (abs (- (* x-pos ratio) (@ line-points 0 1)))))
                                   (if (> 8 (abs (- cross-y (@ point 1))))
                                       (funcall callback ent))))))))
    (defvar draw-methods
      (create line (create draw draw-line
                           intersect intersect-line)
              retrace-x (create draw (lambda (ctx ent chart)
                                       (let ((points (derive-points ent chart)))
                                         (funcall draw-line ctx ent chart points)
                                         (setf (@ ctx stroke-style) "blue"
                                               (@ ctx line-width) 1)
                                         (let ((x-origin (if (< (@ points 0 0) (@ points 1 0))
                                                             (@ points 0 0) (@ points 1 0)))
                                               (x-interval (- (@ points 0 0) (@ points 1 0))))
                                           (loop for ratio in (@ ent ratios 0)
                                                 do (let ((x-level (if (< (@ points 0 0) (@ points 1 0))
                                                                       (- x-origin (* ratio x-interval))
                                                                       (+ x-origin (* ratio x-interval)))))
                                                      (chain ctx (begin-path))
                                                      (chain ctx (move-to x-level 0))
                                                      (chain ctx (line-to x-level (@ ctx canvas height)))
                                                      (chain ctx (close-path))
                                                      (chain ctx (stroke)))))
                                         (setf (@ ctx stroke-style) "black"
                                               (@ ctx line-width) 1.5)))
                                intersect intersect-line)
              retrace-y (create draw (lambda (ctx ent chart)
                                       (let ((points (derive-points ent chart)))
                                         (funcall draw-line ctx ent chart points)
                                         (setf (@ ctx stroke-style) "red"
                                               (@ ctx line-width) 1)
                                         (let ((x-origin (if (< (@ points 0 0) (@ points 1 0))
                                                             (@ points 0 0) (@ points 1 0)))
                                               (y-origin (if (< (@ points 0 1) (@ points 1 1))
                                                             (@ points 0 1) (@ points 1 1)))
                                               (y-interval (- (@ points 0 1) (@ points 1 1))))
                                           (loop for ratio in (@ ent ratios 1)
                                                 do (let ((y-level (if (< (@ points 0 1) (@ points 1 1))
                                                                       (- y-origin (* ratio y-interval))
                                                                       (+ y-origin (* ratio y-interval)))))
                                                      (chain ctx (begin-path))
                                                      (chain ctx (move-to x-origin y-level))
                                                      (chain ctx (line-to (@ ctx canvas width) y-level))
                                                      (chain ctx (close-path))
                                                      (chain ctx (stroke)))))
                                         (setf (@ ctx stroke-style) "black"
                                               (@ ctx line-width) 1.5)))
                                intersect intersect-line)))))

(enter-js-element *misc-js* :candlestick-entity-templates
  (defvar candlestick-chart-entity-templates
    (create line (create)
            retrace-x (create ratios (list (list 0 0.382 0.618 1)))
            retrace-y (create ratios (list (list) (list 0 0.236 0.382 0.500 0.618 0.764 1))))))

(enter-js-element *misc-js* :commit-entities
  (defun commit-entities (mode callback)
    (fetch-contact null mode (create entities (if (= 0 (length (@ mode entities-in-flux)))
                                                  (list 0) (@ mode entities-in-flux)))
                   (lambda (data)
                     ;; (log :en data (@ mode entities-in-flux) (@ mode linked-branch-id))
                     (log :en (@ mode entities) data (@ mode linked-branch-id))
                     (setf (@ mode entities) data)
                     ;; (@ mode entities-in-flux) (list)
                     (chain htmx (trigger (+ "#" (@ mode linked-branch-id)) "reload"))
                     (if callback (funcall callback))))))

(enter-js-element *misc-js* :interactor-mousewheel
  (defun interactor-mousewheel (mode)
    (lambda (event chart context)
      (if (@ event shift-key)
          (let* ((price-range (chain chart (y-axis-range)))
                 (price-interval (- (@ price-range 0) (@ price-range 1)))
                 (zoom-interval (* 0.05 price-interval))
                 (wheel-delta (if (< 0 (@ event delta-y)) 1 -1)))
            (chain chart (update-options (create date-window (chain chart (x-axis-range))
                                                 value-range (list (if (= 1 wheel-delta)
                                                                       (- (@ price-range 0) zoom-interval)
                                                                       (+ (@ price-range 0) zoom-interval))
                                                                   (@ price-range 1))))))
          (let* ((time-range (chain chart (x-axis-range)))
                 (time-interval (- (@ time-range 1) (@ time-range 0)))
                 (zoom-interval (* 0.05 time-interval))
                 (wheel-delta (if (< 0 (@ event delta-y)) 1 -1)))
            (chain chart (update-options (create date-window (list (if (= 1 wheel-delta)
                                                                       (- (@ time-range 0) zoom-interval)
                                                                       (+ (@ time-range 0) zoom-interval))
                                                                   (@ time-range 1))
                                                 value-range (chain chart (y-axis-range))))))))))

(enter-js-element *misc-js* :interactor-mousedown
  (defun interactor-mousedown (mode)
    (lambda (event g context)
      (setf (@ mode mousedown) t)
      (let ((canvas-coords (list (@ event layer-x) (@ event layer-y)))
            (dom-coords (chain g (event-to-dom-coords event)))
            (entities-count (@ mode entities length)))
        (case (@ mode interaction)
          ("select"
           (let ((entity-clicked false))
             (loop :for entix :from 0 :to (1- entities-count)
                   :do (chain self draw-methods line
                              (intersect
                               (getprop (@ mode entities) entix) (@ mode chart) dom-coords
                               (lambda (ent)
                                 (setf entity-clicked true
                                       (@ ent layer-points)
                                       (list (chain g (to-dom-coords (@ ent points 0 0)
                                                                     (@ ent points 0 1)))
                                             (chain g (to-dom-coords (@ ent points 1 0)
                                                                     (@ ent points 1 1)))))
                                 (log :lp1 (@ ent layer-points))
                                 (if (and (@ ent in-flux) (/= "false" (@ ent in-flux)))
                                     (if (and (> 8 (abs (- (@ ent layer-points 0 0) (@ dom-coords 0))))
                                              (> 8 (abs (- (@ ent layer-points 0 1) (@ dom-coords 1)))))
                                         (chain (@ ent points-in-flux) (push 0))
                                         (if (and (> 8 (abs (- (@ ent layer-points 1 0)
                                                               (@ dom-coords 0))))
                                                  (> 8 (abs (- (@ ent layer-points 1 1)
                                                               (@ dom-coords 1)))))
                                             (chain (@ ent points-in-flux) (push 1)))))
                                 ;; (chain console (log :inter2 (@ ent layer-points)))
                                 (when (or (not (@ ent in-flux))
                                           (= "false" (@ ent in-flux)))
                                     ;; only push the entity if it isn't already in flux, else
                                     ;; entities can be pushed into the in-flux list multiple times
                                     (setf (@ ent in-flux) true)
                                     (chain mode entities-in-flux (push ent)))))))
             (unless entity-clicked
               (setf (@ mode entities-in-flux) (list))
               (loop :for ent :in (@ mode entities) :do (setf (@ ent in-flux) false)))
             ;; (chain console (log :flux (@ mode entities-in-flux)))
             (setf (@ mode moving-from) canvas-coords)
             ;; (chain console (log :mm (@ mode moving-from)))
             (if (= 0 (@ mode entities-in-flux length))
                 (progn (chain context (initialize-mouse-down event g context))
                        (chain window -dygraph (start-pan event g context)))
                 (chain g (draw-graph_)))))
          ("draw"
           (let* ((time-interval (- (@ g raw-data_ 1 0) (@ g raw-data_ 0 0)))
                  (data-pos (chain g (to-data-coords (@ dom-coords 0) (@ dom-coords 1))))
                  (remainder (mod (@ data-pos 0) time-interval)))
             (if (/= 0 remainder)
                 (setf (@ data-pos 0) (- (@ data-pos 0) remainder)))
             (let* ((this-date (new (-date)))
                    (base (create type (@ mode draw-entity)
                                  in-flux true
                                  name   (+ "obj-" (chain this-date (get-time)))
                                  points (list (list (@ data-pos 0) (@ data-pos 1))
                                               (list (@ data-pos 0) (@ data-pos 1)))
                                  points-in-flux (list)))
                    (new-entity (chain -object (assign (create)
                                                       base (getprop candlestick-chart-entity-templates
                                                                     (@ mode draw-entity))))))
               ;; (chain mode entities (push new-entity))
               (chain mode entities-in-flux (push new-entity))
               (setf (@ mode active-entity) new-entity)))))))))

(enter-js-element *misc-js* :interactor-mouseup
  (defun interactor-mouseup (mode)
    (lambda (event chart context)
      ;; (chain console (log "bbb" (@ mode entities) context))
      (let ((self this))
        (setf (@ mode mousedown) false)
        (case (@ mode interaction)
          ("select"
           (if (@ context is-panning)
               (progn (chain window -dygraph (end-pan event chart context))
                      (chain chart (draw-graph_)))
               (progn (loop :for ent :in (@ mode entities)
                            :do (if (and (@ ent in-flux) (/= "false" (@ ent in-flux)))
                                    (setf (@ ent points 0)
                                          (chain chart (to-data-coords (@ ent layer-points 0 0)
                                                                       (@ ent layer-points 0 1)))
                                          (@ ent points 1)
                                          (chain chart (to-data-coords (@ ent layer-points 1 0)
                                                                       (@ ent layer-points 1 1)))
                                          (@ ent layer-points) nil
                                          (@ ent points-in-flux) (list))))
                      ;; (commit-entities mode (lambda ()
                      ;; (chain console (log :eee))
                      (chain chart (draw-graph_)))))
          ("draw"
           (progn (setf (@ mode active-entity) nil
                        (@ mode interaction)   "select")
                  (commit-entities mode (lambda () (chain chart (draw-graph_)))))))))))

(enter-js-element *misc-js* :interactor-mousemove
  (defun interactor-mousemove (mode)
    (lambda (event chart context)
      (let ((self this)
            (temp-canvas (@ chart canvas_ctx_)))
        (if (@ mode mousedown)
            (case (@ mode interaction)
              ("select" 
               (if (= 0 (@ mode entities-in-flux length))
                   (if (@ context is-panning)
                       (chain window -dygraph (move-pan event chart context))
                       (chain chart (draw-graph_)))
                   (let ((moving-from (@ mode moving-from)))
                     (chain temp-canvas (clear-rect 0 0 (@ chart canvas_ width)
                                                    (@ chart canvas_ height)))
                     ;; (log :ent (@ mode entities-in-flux) chart)
                     (loop :for ent :in (@ mode entities-in-flux)
                           :do (if (= 0 (@ ent points-in-flux length))
                                   (setf (@ ent layer-points)
                                         (list (list (- (@ ent layer-points 0 0)
                                                        (- (@ moving-from 0) (@ event layer-x)))
                                                     (- (@ ent layer-points 0 1)
                                                        (- (@ moving-from 1) (@ event layer-y))))
                                               (list (- (@ ent layer-points 1 0)
                                                        (- (@ moving-from 0) (@ event layer-x)))
                                                     (- (@ ent layer-points 1 1)
                                                        (- (@ moving-from 1) (@ event layer-y))))))
                                   (let* ((time-interval (- (@ chart raw-data_ 1 0)
                                                            (@ chart raw-data_ 0 0)))
                                          (dom-coords (chain chart (event-to-dom-coords event)))
                                          (data-pos (chain chart (to-data-coords (@ dom-coords 0)
                                                                                 (@ dom-coords 1))))
                                          (remainder (mod (@ data-pos 0) time-interval)))
                                     (when (/= 0 remainder)
                                       (setf (@ data-pos 0) (- (@ data-pos 0) remainder)))
                                     ;; (log :ee (@ self state) mode chart data-pos
                                     ;;      (chain chart (get-row-for-x (@ data-pos 0)))
                                     ;;      (chain chart (get-value (@ data-pos 0) 1))
                                     ;;      (chain chart (get-value (@ data-pos 0) 2))
                                     ;;      )
                                     (let* ((column-value (chain chart (get-value (@ data-pos 0) 1)))
                                            (cvals (list (floor (chain chart (to-dom-y-coord
                                                                              (getprop chart "rawData_"
                                                                                       (@ data-pos 0) 2))))
                                                         (floor (chain chart (to-dom-y-coord
                                                                              (getprop chart "rawData_"
                                                                                       (@ data-pos 0) 3)))))))
                                       ;; (log :ccl column-value)
                                       (loop :for point :in (@ ent points-in-flux)
                                             :do (setf (getprop ent "layerPoints" point)
                                                       (list (@ event layer-x) (@ event layer-y))
                                                       ;; time-coord (@ cvals 0)
                                                       )
                                                 ;; (log :aabb point time-coord)
                                                 (if (> 8 (abs (- (@ cvals 0) (getprop ent "layerPoints"
                                                                                        point 1))))
                                                     (setf (getprop ent "layerPoints" point 1)
                                                           (@ cvals 0))
                                                     (if (> 8 (abs (- (@ cvals 1) (getprop ent "layerPoints"
                                                                                           point 1))))
                                                         (setf (getprop ent "layerPoints" point 1)
                                                               (@ cvals 1))))))))
                               (setf (@ mode moving-from) (list (@ event layer-x)
                                                                (@ event layer-y)))
                               (funcall (getprop draw-methods (@ ent type) "draw")
                                        temp-canvas ent chart)))))
              ;; TODO: add move-ephemera logic
              ("draw"
               (let* ((time-interval (- (@ chart raw-data_ 1 0) (@ chart raw-data_ 0 0)))
                      (dom-coords (chain chart (event-to-dom-coords event)))
                      (data-pos (chain chart (to-data-coords (@ dom-coords 0) (@ dom-coords 1))))
                      (remainder (mod (@ data-pos 0) time-interval))
                      (ent (@ mode active-entity)))
                 ;; snap to nearest rounded-down time interval
                 (if (/= 0 remainder)
                     (setf (@ data-pos 0) (- (@ data-pos 0) remainder)))
                 ;; (cl :ss remainder (@ data-pos 0))
                 (setf (@ ent points 1) (list (@ data-pos 0) (@ data-pos 1)))
                 (chain temp-canvas (clear-rect 0 0 (@ chart canvas_ width)
                                                (@ chart canvas_ height)))
                 (funcall (getprop draw-methods (@ ent type) "draw")
                          temp-canvas ent chart)

                 ))))))))

(enter-js-element *misc-js* :get-candle-plotter
  (defun get-candle-plotter (mode)
    (lambda (e)
      ;; (log :xx e)
      (if (/= 0 (@ e series-index))
          (let ((self this)
                (set-count (@ e series-count)))
            (setf (@ window bla) (@ e all-series-points))
            (if (/= 4 set-count)
                (log "Error: Exactly 4 prices each point must be provided for the candle chart.")
                (let* ((prices #())
                       (sets (@ e all-series-points))
                       (area (@ e plot-area))
                       (ctx (@ e drawing-context))
                       (candle-max-spacing 3)
                       (bar-count (let ((range (chain e dygraph (x-axis-range)))
                                        (counting false) (length 0))
                                    (loop :for point :in (@ sets 0)
                                          do (if (and (not counting)
                                                      (> (@ point xval) (@ range 0)))
                                                 (setf counting true))
                                             (if (and counting (> (@ point xval) (floor (@ range 1))))
                                                 (setf counting false))
                                             (if counting (setq length (1+ length))))
                                    length))
                       (view-width (@ (chain e dygraph (get-area)) w))
                       (bar-width (max 1 (* 0.7 (/ view-width bar-count))))
                       (up-fill-style "rgba(38,139,210,1.0)")
                       (up-stroke-style (if (< 2 bar-width) "rgba(38,139,210,1.0)" "rgba(38,139,210,0.6)"))
                       (down-fill-style "rgba(220,50,47,1.0)")
                       (down-stroke-style (if (< 2 bar-width) "rgba(220,50,47,1.0)" "rgba(220,50,47,0.6)")))
                  ;; (chain console (log :sets sets))
                  (setf (@ ctx line-width) 0.6)
                  (loop :for p :from 0 :to (1- (@ sets 0 length))
                        :do (let* ((price (create open    (getprop sets 0 p "yval")
                                                  high    (getprop sets 1 p "yval")
                                                  low     (getprop sets 2 p "yval")
                                                  close   (getprop sets 3 p "yval")
                                                  open-y  (getprop sets 0 p "y")
                                                  high-y  (getprop sets 1 p "y")
                                                  low-y   (getprop sets 2 p "y")
                                                  close-y (getprop sets 3 p "y")))
                                   (top-y (+ (@ area y) (* (@ area h) (@ price high-y))))
                                   (bottom-y (+ (@ area y) (* (@ area h) (@ price low-y))))
                                   (center-x (+ (@ area x) (* (@ area w) (getprop sets 0 p "x"))))
                                   (body-y nil)
                                   (body-height nil))
                              (chain prices (push price))
                              (chain ctx (begin-path))
                              (chain ctx (move-to center-x top-y))
                              (chain ctx (line-to center-x bottom-y))
                              (chain ctx (close-path))
                              (if (> (@ price open) (@ price close))
                                  (setf (@ ctx fill-style)   down-fill-style
                                        (@ ctx stroke-style) down-stroke-style
                                        body-y (+ (@ area y) (* (@ area h) (@ price open-y))))
                                  (setf (@ ctx fill-style)   up-fill-style
                                        (@ ctx stroke-style) up-stroke-style
                                        body-y (+ (@ area y) (* (@ area h) (@ price close-y)))))
                              (chain ctx (stroke))
                              (setq body-height (* (@ area h) (abs (- (@ price open-y) (@ price close-y)))))
                              (chain ctx (fill-rect (- center-x (/ bar-width 2))
                                                    body-y bar-width body-height))))
                  (setf (@ ctx stroke-style) "black"
                        (@ ctx line-width)   1.5)
                  ;; (chain console (log :ents mode (@ mode entities)))
                  (loop :for ent :in (@ mode entities)
                        :do (if (not (and (@ mode mousedown) (@ ent in-flux)
                                          ;; (/= "false" (@ ent in-flux))
                                          ))
                                (funcall (getprop draw-methods (@ ent type) "draw")
                                         ctx ent (@ mode chart))))
                  )))))))

