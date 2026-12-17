;;;; test/test-rendering.lisp
;;;;
;;;; Tests of renderings (SEED-D124 to SEED-D126, SEED-D129): a rendering
;;;; runs the passes over a tree and keeps their results beside it, so that
;;;; rendering writes nothing into the tree, two renderings of one tree agree,
;;;; and what one rendering derives is never seen by the next.
;;;;
;;;; Pure: each test builds its own trees; views are built and rendered
;;;; within IN-CMS, which binds their branch context and reported state.

(in-package #:seed.modulate2.test)

(in-suite m2-renderings)

(defun rich-view ()
  "A view holding what the passes derive results for: the article form's
   collections, fields and submitting controls; a sortable sequence whose
   items hold stops of their own; a sequence whose members can be removed;
   and a sortable list field."
  (in-cms ()
    (dx (:as :page)
        (article-form)
        (dx (:by :sorting :name :tools)
            (dx (:as :row :name :hammer) "Hammer" (make-control :edit "edit"))
            (dx (:as :row :name :wrench) "Wrench" (make-control :edit "edit")))
        (dx (:by :reducing) "draft" "notes")
        (dx (:by :extending :reducing :sorting :name :categories) (list "news" "notes")))))

(defun rendered (tree)
  "The markup of TREE, rendered for the web within IN-CMS."
  (in-cms () (generate (make-web-medium) tree)))

(defun tree-nodes (tree)
  "Every manifestation of TREE, depth-first."
  (when (typep tree 'manifestation)
    (cons tree (and (typep tree '(or mfn-sequence mfn-container))
                    (mapcan #'tree-nodes (mfn-members tree))))))

(defun tree-state (tree)
  "For every node of TREE, the node and a copy of what its slots hold."
  (loop :for node :in (tree-nodes tree)
        :collect (cons node
                       (copy-tree
                        (list (mfn-value node) (mfn-is node) (mfn-as node) (mfn-by node)
                              (mfn-name node) (mfn-label node) (mfn-record node)
                              (mfn-adapting node) (mfn-context node) (mfn-member node)
                              (mfn-submits node)
                              (and (typep node '(or mfn-sequence mfn-container))
                                   (list (mfn-members node) (mfn-layout node)))
                              (and (typep node 'mfn-sequence) (mfn-valence node)))))))

(defun action-buttons (tree action)
  "The buttons of TREE whose data-action is ACTION."
  (find-trees tree (lambda (n) (and (eq :button (tree-tag n))
                                    (equal action (tree-attr n :data-action))))))

(def-test the-class-holds-no-results-of-passes ()
  "The base class holds what the author declared, the parts of its axes, and
   the context it was built in: eleven slots, none of them a pass's result."
  (let ((class (find-class 'manifestation)))
    (sb-mop:finalize-inheritance class)
    (assert-that (mapcar (lambda (slot) (symbol-name (sb-mop:slot-definition-name slot)))
                         (sb-mop:class-slots class))
                 (contains-in-any-order "%VALUE" "%IS" "%AS" "%BY" "%NAME" "%LABEL" "%RECORD"
                                        "%MEMBER" "%SUBMITS" "%ADAPTING" "%CONTEXT"))))

(def-test rendering-leaves-the-tree-unchanged ()
  "Rendering a tree writes nothing into it: every node holds what it held,
   and no node gains a member."
  (let* ((tree (rich-view))
         (before (tree-state tree)))
    (rendered tree)
    (is (equal before (tree-state tree)))))

(def-test two-renderings-of-one-tree-agree ()
  "Two renderings of one tree produce the same markup, each with the
   controls its defaults generate, and no more."
  (let* ((tree (rich-view))
         (first-markup (rendered tree))
         (second-markup (rendered tree)))
    (is (equal first-markup second-markup))
    (assert-that (action-buttons second-markup "remove") (has-length 2))))

(def-test counting-stops-first-changes-nothing ()
  "A tree whose stops a rendering has counted renders as one never
   rendered."
  (let ((counted (rich-view)))
    (in-cms () (make-rendering (make-web-medium) counted))
    (is (equal (rendered (rich-view)) (rendered counted)))))

(def-test a-renderings-controls-are-not-seen-by-the-next ()
  "The controls one rendering holds are its own: the next rendering of the
   tree shows none of them, and builds its own controls from the defaults."
  (let* ((medium (make-web-medium))
         (tree (in-cms () (construct '(:by :reducing) (list "a" "b"))))
         (member (first (mfn-members tree)))
         (first-rendering (make-rendering medium tree))
         (second-rendering (make-rendering medium tree)))
    (add-rendered-controls first-rendering member (list (make-control :extra "Extra")))
    (assert-that (in-cms () (with-rendering (first-rendering) (action-buttons (generate medium tree) "extra")))
                 (has-length 1))
    (is (null (in-cms () (with-rendering (second-rendering) (action-buttons (generate medium tree) "extra")))))
    (is (null (action-buttons (rendered tree) "extra")))
    (flet ((remove-control (rendering)
             (find :remove (rendered-controls member rendering)
                   :key (lambda (c) (getf (mfn-value c) :action)))))
      (is-true (remove-control first-rendering))
      (is-true (remove-control second-rendering))
      (is (not (eq (remove-control first-rendering) (remove-control second-rendering)))))))

(def-test a-members-stops-count-what-its-parent-gives-it ()
  "A member's stops are counted once its parent's defaults have given it its
   controls and marks: a member given a remove control holds one stop; an
   item of a sortable sequence that holds none is a stop; one that holds
   stops is a group, counted as two; and a sequence counts its members'."
  (flet ((counts (tree)
           (let ((rendering (in-cms () (make-rendering (make-web-medium) tree))))
             (list (rendered-stop-count (first (mfn-members tree)) rendering)
                   (rendered-stop-count tree rendering)))))
    (assert-that (counts (in-cms () (dx (:by :reducing) "a" "b")))
                 (contains 1 2))
    (assert-that (counts (in-cms () (dx (:by :sorting :name :tools)
                                        (dx (:name :hammer) "Hammer")
                                        (dx (:name :wrench) "Wrench"))))
                 (contains 1 2))
    (assert-that (counts (in-cms () (dx (:by :sorting :name :tools)
                                        (dx (:as :row :name :hammer) "Hammer" (make-control :edit "edit"))
                                        (dx (:as :row :name :wrench) "Wrench" (make-control :edit "edit")))))
                 (contains 2 4))))

(def-test a-node-the-passes-missed-signals-an-error ()
  "Generation within a rendering reaches only nodes its passes visited: a
   manifestation built after them, and so never counted, signals an error
   rather than be counted on demand."
  (let* ((medium (make-web-medium))
         (rendering (make-rendering medium (in-cms () (construct '(:by :observing) (list "a"))))))
    (signals error
      (with-rendering (rendering)
        (generate medium (make-instance 'mfn-atom :value "late" :by '(:observing)))))))

(def-test results-of-passes-are-read-within-a-rendering ()
  "The results of the passes exist only while their tree is rendered:
   reading them with no rendering current signals an error."
  (signals error (rendered-controls (make-instance 'mfn-atom :value "a"))))
