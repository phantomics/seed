;;;; package.lisp

(defpackage #:seed.modulate2
  (:use #:cl #:symbol-munger #:spinneret)
  (:export ;; core expression / pipeline
           #:express-new
           #:construct
           #:ensure-manifestation
           #:manifest
           #:apply-named-processors
           #:apply-modality-defaults
           #:make-control
           #:generate
           #:render
           ;; metadata / spec parsing
           #:parse-fx-metadata
           #:parse-as-spec
           #:parse-by-spec
           #:parse-dx-spec
           ;; the axes as objects (SEED-0028, step B1)
           #:axis
           #:axis-name
           #:axis-terms
           #:axis-entries
           #:axis-entry
           #:axis-term-p
           #:make-axis
           #:parse-axis
           #:axis-spec
           #:define-axis-entry
           #:axis-error
           #:axis-error-message
           ;; renderers, a table per medium (SEED-0028, step B4)
           #:define-renderer
           #:renderer
           #:renderer-name
           #:renderer-rank
           #:select-renderer
           #:render-body
           #:provisioning-modality
           ;; presentations, how a value is presented and read (SEED-0028, step B6)
           #:define-presentation
           #:presentation
           #:presentation-name
           #:select-presentation
           #:present-as
           #:read-as
           #:presented-value
           #:stored-value
           #:read-field
           #:read-submission
           #:with-presentation-context
           #:presentation-context
           ;; manifestation classes
           #:manifestation
           #:mfn-atom
           #:mfn-sequence
           #:mfn-container
           ;; manifestation accessors
           #:mfn-value
           #:mfn-is
           #:mfn-as
           #:mfn-by
           #:mfn-is-axis
           #:mfn-as-axis
           #:mfn-by-axis
           #:mfn-name
           #:mfn-label
           #:mfn-members
           #:mfn-valence
           #:mfn-layout
           #:mfn-adapting
           #:mfn-context
           #:mfn-member
           #:mfn-submits
           #:mfn-record
           ;; renderings: the results of the passes, beside the tree
           #:rendering
           #:make-rendering
           #:with-rendering
           #:rendered-controls
           #:rendered-stop-count
           #:add-rendered-controls
           #:rendered-affordances
           ;; collections
           #:resolve-membership
           #:view-fields
           #:membership-error
           ;; the envelope: submissions, drafts and focus
           #:adapt-envelope
           #:envelope-rejected
           #:field-draft
           #:branch-drafts
           #:reported-focus
           #:reported-place
           #:clear-drafts
           #:discard-drafts
           ;; validation and errors
           #:validate-submission
           #:report-errors
           #:field-errors
           #:collection-errors
           ;; sorting (SEED-0022)
           #:sorting-error
           #:rendered-sorting
           #:reposition
           #:sort-member-key
           #:+unresolved-move-message+
           #:report-sequence-error
           #:clear-sequence-errors
           #:sequence-errors
           ;; IS vocabulary
           #:infer-data-character
           #:resolve-is
           ;; AS vocabulary - program element roles
           #:+as-program-roles+
           #:+as-atomic-roles+
           ;; AS vocabulary - interface modality roles (for dx)
           #:+as-interface-roles+
           ;; BY vocabulary
           #:+by-modalities+)
  (:shadowing-import-from #:parenscript #:ps #:ps* #:ps-inline #:ps-inline*
                          #:create #:@ #:chain #:new #:getprop #:lisp)
  (:shadowing-import-from #:seed.modulate #:uim-web #:render)
  ;; Times and exact decimals, which IS presents and reads (SEED-0028, step B6).
  (:import-from #:seed.app.time #:parse-time #:format-time)
  (:import-from #:seed.app.decimal #:+most-decimal-places+ #:parse-decimal #:exact-number
                #:decimal-text #:units-text #:to-units))
