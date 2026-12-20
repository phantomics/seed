;;;; test/test-renderers.lisp
;;;;
;;;; Tests of the table of renderers (SEED-0028, step B4; SEED-O88): a node's
;;;; body rendered by the renderer registered for its medium's class whose
;;;; test it passes with the highest rank, the latest registered among
;;;; equals; tests over IS as well as AS and BY; and a renderer added, as an
;;;; add-on adds its own, without a change to modulate2.

(in-package #:seed.modulate2.test)

(in-suite m2-renderers)

(defclass test-medium (seed.modulate::uim-web) ()
  (:documentation "A medium of the web's kind, for a renderer of its own."))

(defun renderer-of (node &optional (medium (make-web-medium)))
  "The name of the renderer NODE's body is rendered by, for MEDIUM."
  (let ((renderer (select-renderer medium node)))
    (and renderer (renderer-name renderer))))

(def-test an-atom-is-rendered-by-its-first-modalitys-renderer ()
  "An atom is rendered by the renderer of its first modality, a provisioned
   node by its provision's, ranked above them, a drag handle by its own, and
   any other atom by the last resort."
  (assert-that (mapcar #'renderer-of
                       (list (dx (:by :entering :name :a) "")
                             (dx (:by :choosing (:options "x") :name :b) "x")
                             (dx (:by :linking :name :c) "/wiki/a")
                             (dx (:name :d) "observed")
                             (make-control :save "Save")
                             (dx (:by :entering :provision-text :name :e) "text")
                             (dx (:by :provision-graph :name :f) "graph")
                             (make-instance 'mfn-atom :value nil :as '(:drag-handle) :by '(:bare))
                             (make-instance 'mfn-atom :value 1 :by '(:bare))))
               (contains :entering :choosing :linking :observing :control
                         :provision-text :provision :drag-handle :atom)))

(def-test the-highest-rank-is-chosen-and-the-latest-among-equals ()
  "Of the renderers whose tests a node passes, the one of highest rank
   renders it, and among equals the latest registered, which may override
   one of modulate2's; a renderer registered again under its name replaces
   itself."
  (with-clean-renderers ()
    (let ((field (dx (:by :entering :name :a) "")))
      (define-renderer :low ((medium seed.modulate::uim-web) m) :rank 5 :test t "low")
      (is (eq :entering (renderer-of field)))
      (define-renderer :entering-again ((medium seed.modulate::uim-web) m)
        :rank 10 :test (member :entering (mfn-by m)) "again")
      (is (eq :entering-again (renderer-of field)))
      (let ((count (length seed.modulate2::*renderers*)))
        (define-renderer :entering-again ((medium seed.modulate::uim-web) m)
          :rank 10 :test (member :entering (mfn-by m)) "again, redefined")
        (is (= count (length seed.modulate2::*renderers*))))
      (is (equal "again, redefined" (generate (make-web-medium) field))))))

(def-test a-renderer-is-chosen-by-what-a-value-is ()
  "A renderer's test may read IS, as K chooses a display by what the data
   is: a field specialized as a :time is rendered by a renderer of times,
   ranked above the fields', and other fields as before."
  (with-clean-renderers ()
    (define-renderer :time ((medium seed.modulate::uim-web) m)
      :rank 11
      :test (and (member :entering (mfn-by m)) (member :time (mfn-is m)))
      `(:input :type "date" :value ,(mfn-value m)))
    (let ((time (dx (:is :- :time :by :entering :name :at) "2011-12-06"))
          (text (dx (:by :entering :name :title) "Title")))
      (is (eq :time (renderer-of time)))
      (assert-that (tree-attrs (generate (make-web-medium) time)) (has-plist-entries :type "date"))
      (is (eq :entering (renderer-of text))))))

(def-test a-renderer-renders-for-its-mediums-class-alone ()
  "A renderer registered for a class of media renders for media of that
   class, and for no other."
  (with-clean-renderers ()
    (define-renderer :test-field ((medium test-medium) m)
      :rank 50 :test (member :entering (mfn-by m)) "test medium")
    (let ((field (dx (:by :entering :name :a) "")))
      (is (eq :test-field (renderer-of field (make-instance 'test-medium))))
      (is (eq :entering (renderer-of field))))))

(def-test an-add-on-registers-a-provisions-renderer ()
  "A renderer an add-on registers for a provision renders its nodes, atoms
   and sequences alike, in place of the generic provision, with no change to
   modulate2, as the chart's add-on registers the chart's."
  (with-clean-renderers ()
    (let ((atom (dx (:by :provision-graph :name :g) "graph"))
          (sequence (dx (:by :provision-graph :name :h) (list :a :b))))
      (is (eq :provision (renderer-of atom)))
      (define-renderer :graph ((medium seed.modulate::uim-web) m)
        :rank 20 :test (eq :provision-graph (provisioning-modality (mfn-by m)))
        `(:svg :class "graph"))
      (is (eq :graph (renderer-of atom)))
      (is (equal "graph" (tree-class (generate (make-web-medium) atom))))
      (is (equal "graph" (tree-class (generate (make-web-medium) sequence))))))
  (is (eq :provision (renderer-of (dx (:by :provision-graph :name :g) "graph")))))
