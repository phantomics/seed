;;;; test/test-affordances.lisp
;;;;
;;;; Tests of affordances ranked by their sources (SEED-0028, step B3; SEED-O85):
;;;; what the Tier-1 defaults infer from a sequence's modalities is held
;;;; beside what a node declares in its BY's entry :affording, and for each
;;;; action the one of highest rank is in effect — a declared control in
;;;; place of the inferred one, none where a declaration withholds it, and a
;;;; control nothing infers added — kept by the rendering, never the tree.
;;;;
;;;; Pure: each test builds its own tree, and a rendering of its own.

(in-package #:seed.modulate2.test)

(in-suite m2-affordances)

(defun rendering-of (tree)
  "A rendering of TREE for the web, made within IN-CMS."
  (in-cms () (make-rendering (make-web-medium) tree)))

(defun affordance-kind (control)
  "What CONTROL is: :drag-handle for a drag handle, else its action."
  (if (member :drag-handle (mfn-as control)) :drag-handle (getf (mfn-value control) :action)))

(defun control-labels (node rendering)
  "The actions and labels of the controls in effect for NODE's header in
   RENDERING, in the order shown."
  (mapcar (lambda (control)
            (list (getf (mfn-value control) :action) (getf (mfn-value control) :label)))
          (remove-if (lambda (control) (member :drag-handle (mfn-as control)))
                     (rendered-controls node rendering))))

(def-test affording-is-an-entry-of-by ()
  "A node declares its affordances in BY's entry :affording: a plist of
   actions, each a control with a label, and any of its arguments, its
   submission and its operation, or NIL, withholding it; anything else, and
   a sortable sequence's drag handle, which is its marks', are refused, and
   the entry is written back as it was written."
  (let ((by (parse-axis :by '(:observing (:affording :remove (:label "Delete" :args (:confirm t))
                                                    :archive nil)))))
    (assert-that (axis-entry by :affording)
                 (contains :remove (has-plist-entries :label "Delete") :archive nil))
    (is (equalp by (parse-axis :by (axis-spec by)))))
  (dolist (spec '((:affording :remove (:args (:x 1)))
                  (:affording :remove (:label "Delete" :colour :red))
                  (:affording "remove" (:label "Delete"))
                  (:affording :drag-handle nil)
                  (:affording :remove)))
    (signals axis-error (parse-axis :by (list spec)) "~s" spec)))

(def-test a-declared-control-outranks-the-inferred ()
  "A member of a :reducing sequence declaring its :remove control is given
   it in place of the inferred one, targeting the member by its navigation
   key, in its context; both are held, by their sources; its siblings keep
   the inferred control."
  (let* ((tree (in-cms () (dx (:by :reducing)
                              (dx (:by :observing (:affording :remove (:label "Delete tool")) :name :hammer)
                                  "Hammer")
                              "Wrench")))
         (rendering (rendering-of tree))
         (hammer (first (mfn-members tree)))
         (wrench (second (mfn-members tree))))
    (assert-that (control-labels hammer rendering) (contains (contains :remove "Delete tool")))
    (assert-that (control-labels wrench rendering) (contains (contains :remove "×")))
    (assert-that (first (rendered-controls hammer rendering))
                 (has-accessors 'mfn-value (has-plist-entries :target :hammer)
                                'mfn-context (has-plist-entries :branch :cms)))
    (assert-that (mapcar (lambda (held) (getf held :source)) (rendered-affordances hammer rendering))
                 (contains :inferred :declared))
    (let ((markup (in-cms () (with-rendering (rendering) (generate (make-web-medium) tree)))))
      (assert-that (mapcar #'tree-text (action-buttons markup "remove"))
                   (contains "Delete tool" "×")))))

(def-test a-declaration-withholds-an-inferred-control ()
  "A member declaring NIL for an action is given no control for it, though
   the inferred one is still held, outranked; its stops are counted without
   it."
  (let* ((tree (in-cms () (dx (:by :reducing)
                              (dx (:by :observing (:affording :remove nil) :name :fixed) "Fixed")
                              "Loose")))
         (rendering (rendering-of tree))
         (fixed (first (mfn-members tree))))
    (is (null (rendered-controls fixed rendering)))
    (assert-that (rendered-affordances fixed rendering)
                 (contains (has-plist-entries :action :remove :source :inferred)
                           (has-plist-entries :action :remove :source :declared :control nil)))
    (assert-that (list (rendered-stop-count fixed rendering) (rendered-stop-count tree rendering))
                 (contains 0 1))))

(def-test a-declared-action-nothing-infers-is-added ()
  "An action nothing infers, declared, adds its control to the node's
   header, after those inferred, a nameless member targeted by its position;
   the root declares for itself; and a node in no modality sequence gets
   its declared controls all the same."
  (let* ((tree (in-cms () (dx (:by :reducing (:affording :export (:label "Export")))
                              "a"
                              (dx (:by :observing (:affording :archive (:label "Archive" :args (:days 30))))
                                  "b"))))
         (rendering (rendering-of tree))
         (second (second (mfn-members tree))))
    (assert-that (control-labels second rendering) (contains (contains :remove "×") (contains :archive "Archive")))
    (assert-that (second (rendered-controls second rendering))
                 (has-accessors 'mfn-value (has-plist-entries :target 1 :args '(:days 30))))
    (assert-that (control-labels tree rendering) (contains (contains :export "Export"))))
  (let* ((tree (in-cms () (dx (:as :row) (dx (:by :observing (:affording :open (:label "Open")) :name :doc)
                                             "Doc"))))
         (rendering (rendering-of tree)))
    (assert-that (control-labels (first (mfn-members tree)) rendering) (contains (contains :open "Open")))))

(def-test a-declared-control-makes-a-sort-item-a-group ()
  "An item of a sortable sequence is a group if the controls in effect for
   it hold stops, its declared ones among them, and a stop if none do; its
   marks and drag handle stay the sequence's."
  (let* ((tree (in-cms () (dx (:by :sorting :name :tools)
                              (dx (:as :row :name :hammer) "Hammer")
                              (dx (:as :row :by (:affording :archive (:label "Archive")) :name :anvil)
                                  "Anvil"))))
         (rendering (rendering-of tree)))
    (assert-that (mapcar (lambda (member) (getf (rendered-sorting member rendering) :group)) (mfn-members tree))
                 (contains nil t))
    (assert-that (mapcar (lambda (member) (rendered-stop-count member rendering)) (mfn-members tree))
                 (contains 1 2))
    (assert-that (mapcar (lambda (member) (getf (rendered-sorting member rendering) :key)) (mfn-members tree))
                 (contains "hammer" "anvil"))
    (assert-that (mapcar (lambda (member) (mapcar #'affordance-kind (rendered-controls member rendering)))
                         (mfn-members tree))
                 (contains (contains :drag-handle) (contains :drag-handle :archive)))))

(def-test affordances-are-ranked-by-source-not-order ()
  "Of the affordances held for an action, the one whose source ranks
   highest is in effect — declared over attached over inferred — whatever
   the order they were held in, the latest among equals, in the place the
   action was first held; a source outside the ranking is refused."
  (let* ((node (in-cms () (dx (:by :observing) "a")))
         (rendering (rendering-of node)))
    (flet ((hold (action source label)
             (seed.modulate2::hold-affordance rendering node action source
                                              (and label (make-control action label))))
           (in-effect ()
             (mapcar (lambda (control) (getf (mfn-value control) :label))
                     (seed.modulate2::controls-in-effect (rendered-affordances node rendering)))))
      (hold :edit :declared "Declared edit")
      (hold :edit :attached "Attached edit")
      (hold :remove :inferred "Inferred remove")
      (hold :edit :inferred "Inferred edit")
      (assert-that (in-effect) (contains "Declared edit" "Inferred remove"))
      (hold :remove :attached "Attached remove")
      (hold :remove :attached "Later remove")
      (assert-that (in-effect) (contains "Declared edit" "Later remove"))
      (hold :edit :declared nil)
      (assert-that (in-effect) (contains "Later remove"))
      (signals error (hold :remove :preferred "Preferred remove")))))

(def-test declared-affordances-are-the-renderings ()
  "A declaration is read by each rendering, which builds its own controls:
   the tree is not changed, two renderings' declared controls are not the
   same objects, and the tree renders the same each time."
  (let* ((tree (in-cms () (dx (:by :reducing)
                              (dx (:by :observing (:affording :remove (:label "Delete")) :name :a) "A"))))
         (member (first (mfn-members tree)))
         (first-rendering (rendering-of tree))
         (second-rendering (rendering-of tree)))
    (is (not (eq (first (rendered-controls member first-rendering))
                 (first (rendered-controls member second-rendering)))))
    (is (equal (rendered tree) (rendered tree)))
    (assert-that (axis-spec (mfn-by-axis member))
                 (contains :observing (contains :affording :remove (contains :label "Delete"))))))
