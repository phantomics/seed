;;;; portal.demo1.lisp

(in-package #:portal.demo1)

;; implement start/restart/stop functionality for the portal using the
;; (grow) function assigned in seed.lisp

;; The portal's public faces, served without a session (SEED-D77): the
;; wiki demo's published pages, under /wiki/ (SEED-0018).
(implement-start-controls grow contact-start contact-restart contact-stop
  :public (("/wiki/" :demo.access :wiki-public)))

;; build the needed browser-side files unless they already exist, in which
;; case the expressions below can be used as a control panel to rebuild said files

(gen-provision portal-browser-faculties
  (:index    (write-to-file stream *package* "./ui-browser/index.html"
               (build-static-page stream :portal.demo1)))
  (:int-css  (write-to-file stream *package* "./ui-browser/build/int.css"
               (build-styles stream)))
  (:cmirror  (write-to-file stream *package* "./ui-browser/npm-interfaces/codemirror/cm-app.js"
               (build-script-cmirror stream)))
  (:pmirror  (write-to-file stream *package* "./ui-browser/npm-interfaces/prosemirror/pm-app.js"
               (build-script-pmirror stream)))
  (:prag-dnd (write-to-file stream *package* "./ui-browser/npm-interfaces/pragmatic-dnd/pdnd.js"
               (build-script-pdnd stream)))
  (:int-js   (write-to-file stream *package* "./ui-browser/build/int.js"
               (build-script-misc stream)))
  ;; The libraries and scripts of the add-ons loaded, such as the chart's,
  ;; follow the portal's own (SEED-O127).
  (:ext-js   (let ((js-paths (retrieve-flat-source (append '(:htmx :alpine :mousetrap :dygraph)
                                                           (mapcar #'first (client-asset-sources)))
                                                   *package* (append pla.browser.maple:*flat-sources*
                                                                     (client-asset-sources))
                                                   "./ui-browser/static/")))
                 (write-to-file stream *package* "./ui-browser/build/ext.js"
                   (apply #'concat-files stream *package*
                          (append js-paths
                                  (list "./ui-browser/node_modules/canvas-datagrid/dist/canvas-datagrid.js"
                                        "./ui-browser/npm-interfaces/pragmatic-dnd/build/iface.bundle.js"
                                        "./ui-browser/npm-interfaces/codemirror/build/iface.bundle.js"
                                        "./ui-browser/npm-interfaces/prosemirror/build/iface.bundle.js")))
                   (write-string (client-asset-scripts) stream))))
  (:css-base (let ((css-paths (retrieve-flat-source '(:bulma :bulma-theme-yeti)
                                                    *package* pla.browser.maple:*flat-sources*
                                                    "./ui-browser/static/")))
               (write-to-file stream *package* "./ui-browser/build/ext.css"
                 (apply #'concat-files stream *package* css-paths)))))


;; (portal-browser-faculties :int-css)

(unless (probe-file (asdf:system-relative-pathname (intern (package-name *package*) "KEYWORD")
                                                   "./ui-browser/index.html"))

  (portal-browser-faculties)

  ;; (write-to-file stream *package* "./ui-browser/index.html"
  ;;   (build-static-page stream :portal.demo1))

  ;; (write-to-file stream *package* "./ui-browser/build/int.css"
  ;;   (build-styles stream))

  ;; (write-to-file stream *package* "./ui-browser/npm-interfaces/codemirror/cm-app.js"
  ;;   (build-script-cmirror stream))

  ;; (write-to-file stream *package* "./ui-browser/npm-interfaces/prosemirror/pm-app.js"
  ;;   (build-script-pmirror stream))

  ;; (write-to-file stream *package* "./ui-browser/npm-interfaces/pragmatic-dnd/pdnd.js"
  ;;   (build-script-pdnd stream))

  ;; (write-to-file stream *package* "./ui-browser/build/int.js"
  ;;   (build-script-misc stream))

  ;; (let ((js-paths (retrieve-flat-source '(:htmx :alpine :mousetrap :dygraph)
  ;;                                         *package* pla.browser.maple:*flat-sources*
  ;;                                         "./ui-browser/static/")))
    
  ;;   (write-to-file stream *package* "./ui-browser/build/ext.js"
  ;;     (apply #'concat-files stream *package*
  ;;            (append js-paths (list "./ui-browser/node_modules/canvas-datagrid/dist/canvas-datagrid.js"
  ;;                                   "./ui-browser/npm-interfaces/pragmatic-dnd/build/iface.bundle.js"
  ;;                                   "./ui-browser/npm-interfaces/codemirror/build/iface.bundle.js"
  ;;                                   "./ui-browser/npm-interfaces/prosemirror/build/iface.bundle.js")))))

  ;; (let ((css-paths (retrieve-flat-source '(:bulma :bulma-theme-yeti)
  ;;                                        *package* pla.browser.maple:*flat-sources* "./ui-browser/static/")))

  ;;   (write-to-file stream *package* "./ui-browser/build/ext.css"
  ;;     (concat-files stream *package* css-paths)))

  ;; (write-to-file stream *package* "./ui-browser/build/ext.css"
  ;;   (concat-files stream *package* "./ui-browser/node_modules/bulma/css/bulma.css"))

  (format t "Browser files generated successfully for portal ~a.~%" *package*))

#|

(defvar *portal*)

(modes (:atom modes-atom-base)
       (:form modes-form-base)
       (:meta modes-meta-common))

(media media-spec-base media-spec-chart-base media-spec-graph-garden-path)

(glyphs glyphs-base)

(test-core-systems)

(browser-interface (:markup (html-index-header "Seed: Demo Portal")
			    (html-index-body))
		   (:script (key-ui keystroke-maps key-ui-base
				    key-ui-map-apl-meta-specialized)
			    (react-ui (with (:url "portal")
					    (:component :-portal)
					    (:glyph-sets material-design-glyph-set-common))
				      (react-portal-core (component-set interface-units interface-units)
							 (component-set view-modes
									form-view-mode
									text-view-mode
									(html-view-mode :script-effects
											standard-form-effects)
									document-view-mode
									sheet-view-mode
									block-space-view-mode
									dygraph-chart-view-mode
									(graph-shape-view-mode
									 :effects standard-vector-effects)))))
		   (:style (css-styles (with (:palettes (:standard palette-hicontrast-solarized)
							(:adjunct palette-medcontrast-adjunct)
							(:backdrop palette-medcontrast-dropcloth)))
			   	       css-base css-overview css-adjunct css-column-view
				       (css-form-view (with (:palette-contexts :holder)))
				       (css-form-view-interface-elements (with (:palette-contexts :element)))
			   	       css-text-view css-ivector-standard css-font-spec-ddin
				       (css-glyph-display (with (:palette-contexts :element)))
				       css-symbol-style-camel-case)
			   css-animation-silicon-sky)
		   (:foundation (:scripts foundational-browser-script-base
					  foundational-browser-script-dygraphs)
				(:styles foundational-browser-style-base
					 foundational-browser-style-material-design-icons
					 foundational-browser-style-dygraphs)))

(portal)

(stage (simple-stage :branches
		     (simple-branch-layout :menu (stage-extension-menu-base)
					   :controls (stage-control-set :by-spec (stage-controls-base-contextual)
									:by-parameters
									(stage-controls-graph-base
									 stage-controls-document-base
									 stage-controls-chart-base)))
		     :sub-nav (simple-sub-navigation-layout :omit (:stage :clipboard :history))))

(defun grow (system key &optional session input)
  (let ((system (if (eq t system) :portal.demo1
                    (or system :all))))
    (if (eq system :portal.demo1)
        (funcall (getf views key) session input)
        (funcall (gethash *portal-interfaces* system)
                 key session input))))


|#

