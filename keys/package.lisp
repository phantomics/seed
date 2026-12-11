;;;; package.lisp

(defpackage #:seed.keys
  (:use #:cl)
  (:export ;; the notation (SEED-D47, SEED-D48)
           #:keys-error #:canonical-press #:resolve-mod
           ;; vocabulary tables (SEED-D50)
           #:defvocabulary #:vocabulary-from-spec #:find-vocabulary
           #:vocabulary-name #:vocabulary-profile #:press-term #:term-presses
           #:printable-alias-sets
           ;; mode tables (SEED-D52, SEED-D56)
           #:defkeymode #:keymode-from-spec #:find-keymode
           #:keymode-name #:keymode-opaque-p #:keymode-local-p #:keymode-reported-p
           #:mode-operation #:operation-presses
           ;; the resolution rule (SEED-D67)
           #:resolve-press
           ;; mode manifests (SEED-D69)
           #:mode-manifest #:manifest-json
           ;; the standard tables
           #:keyboard #:form-tree #:field-editing #:carrying))
