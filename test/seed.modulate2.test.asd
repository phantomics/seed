;;;; seed.modulate2.test.asd
;;;;
;;;; Test suite for seed.modulate2 (IS/AS/BY ontology, manifestation pipeline),
;;;; using FiveAM.

(asdf:defsystem #:seed.modulate2.test
  :description "Test suite for seed.modulate2: expression, construction, rendering."
  :author "Andrew Sengul"
  :license "GPL-3.0"
  :serial t
  :depends-on ("seed.modulate2" "fiveam" "hamcrest/fiveam" "com.inuoe.jzon")
  :components ((:file "package-m2")
               (:file "helpers-m2")
               (:file "test-modulate2")
               (:file "test-collections")
               (:file "test-lists")
               (:file "test-navigation")
               (:file "test-links")
               (:file "test-sorting")
               (:file "test-adapting")
               (:file "test-rendering")
               (:file "test-axes")
               (:file "test-renderers")
               (:file "test-presentations")
               (:file "test-affordances"))
  :perform (test-op (o s)
             (uiop:symbol-call :seed.modulate2.test :run-all-tests)))
