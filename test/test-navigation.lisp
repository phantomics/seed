;;;; test/test-navigation.lisp
;;;;
;;;; Tests of the navigation projection (SEED-D38, SEED-D40): which nodes
;;;; are stops and groups, the keys they carry, and the roles and focus
;;;; attributes of SEED-D73.

(in-package #:seed.modulate2.test)

(in-suite m2-navigation)

(defun nav-form ()
  "A form with a title, a choice, an editor, an observed value and two
   controls."
  (dx (:by :collecting :name :article :record 3)
      (dx (:by :entering :name :title :label "Title") "T")
      (dx (:by :choosing :name :status) "draft")
      (dx (:as :markdown :by :provision-text :name :body :label "Body") "B")
      (dx (:name :state :label "State") "draft")
      (dx (:as :controls)
          (make-control :save "Save" :submitting t)
          (make-control :back "Back"))))

(def-test fields-and-controls-are-stops ()
  "Fields, editors and controls are stops, keyed by their names and
   actions; observed values are not marked."
  (let ((tree (generate (make-web-medium) (nav-form))))
    (is (equal "stop" (tree-attr (nav-element tree "title") :data-nav)))
    (is (equal "stop" (tree-attr (nav-element tree "status") :data-nav)))
    (is (equal "stop" (tree-attr (nav-element tree "body") :data-nav)))
    (is (equal "stop" (tree-attr (nav-element tree "save") :data-nav)))
    (is (equal "stop" (tree-attr (nav-element tree "back") :data-nav)))
    (is (null (nav-element tree "state")))))

(def-test a-field-stop-is-its-wrapper ()
  "A field's stop is its wrapper: focusable from script but not by Tab, a
   group labelled by the field's label and described by how to edit it;
   its input is not itself a stop (SEED-D39, SEED-D73)."
  (let* ((tree (generate (make-web-medium) (nav-form)))
         (wrapper (nav-element tree "title"))
         (input (find-tree wrapper (tagged :input)))
         (hint (find-tree tree (lambda (n) (equal (tree-attr wrapper :aria-describedby)
                                                  (tree-attr n :id))))))
    (assert-that (tree-attrs wrapper) (has-plist-entries :tabindex "-1" :role "group"))
    (is (equal "Title" (label-of tree wrapper)))
    (is (search "Enter" (tree-text hint)))
    (is (null (tree-attr input :data-nav)))
    (is (equal "-1" (tree-attr (nav-element tree "body") :tabindex)))))

(def-test controls-keep-their-tab-order ()
  "A control is a stop as it is, a button, whose place in the browser's own
   tab order the client manages (SEED-D73)."
  (let ((save (nav-element (generate (make-web-medium) (nav-form)) "save")))
    (is (eq :button (tree-tag save)))
    (is (null (tree-attr save :tabindex)))))

(def-test groups-hold-stops ()
  "A node holding two or more stops is a group, keyed by its name, with the
   role group unless it has a role of its own; its children in the
   projection are its stops and groups."
  (let* ((tree (generate (make-web-medium) (nav-form)))
         (form (nav-element tree "article")))
    (assert-that (tree-attrs form) (has-plist-entries :data-nav "group" :role "form"))
    (assert-that (nav-keys (nav-children form)) (contains "title" "status" "body" "#4"))
    (is (equal "toolbar" (tree-attr (first (last (nav-children form))) :role)))
    (assert-that (nav-keys (nav-children (first (last (nav-children form))))) (contains "save" "back"))))

(def-test a-node-with-one-stop-collapses-into-it ()
  "A node holding a single stop is not marked; the stop takes its key, so
   that a list's rows, each with one control, are told apart by the rows'
   keys."
  (let* ((rows (dx (:as :list)
                   (dx (:as :row :record 7) "Seven" (make-control :edit "edit" :args '(:index 7)))
                   (dx (:as :row :record 9) "Nine" (make-control :edit "edit" :args '(:index 9)))))
         (tree (generate (make-web-medium) rows)))
    (assert-that (nav-keys (nav-children (first (nav-elements tree)))) (contains "7" "9"))
    (is (eq :button (tree-tag (nav-element tree "7"))))
    (is (null (find-tree tree (lambda (n) (and (search "row" (or (tree-class n) ""))
                                               (tree-attr n :data-nav))))))))

(def-test keys-fall-back-to-position ()
  "A node without a name, a record or an action is keyed by its position
   among its parent's members, written with #, so that it cannot be taken
   for a record's key."
  (let* ((tree (generate (make-web-medium)
                         (dx (:as :page)
                             (dx (:as :pair) (dx (:by :entering :name :a) "") (dx (:by :entering :name :b) ""))
                             (dx (:as :pair) (dx (:by :entering :name :c) "") (dx (:by :entering :name :d) ""))))))
    (assert-that (nav-keys (nav-children (first (nav-elements tree)))) (contains "#0" "#1"))))

(def-test toolbars-and-roots-are-always-groups ()
  "A toolbar is a group even with one control, and so is the root of a
   rendered tree, so that a client can find a pane's banks and work area
   among its outermost marked elements (SEED-D70)."
  (let ((bank (generate (make-web-medium) (dx (:as :controls) (make-control :new "new"))))
        (view (generate (make-web-medium)
                        (dx (:as :edit-view) "No such article." (dx (:by :entering :name :x) "")))))
    (assert-that (tree-attrs bank) (has-plist-entries :data-nav "group" :role "toolbar"))
    (is (equal "group" (tree-attr view :data-nav)))
    (assert-that (nav-keys (nav-children view)) (contains "x"))))

(def-test a-list-field-is-a-group ()
  "A list field is a group keyed by its name, whose stops are each item's
   remove control, keyed by item- and the item, the entry's wrapper and the
   add control."
  (let* ((tree (generate (make-web-medium) (tag-form)))
         (field (nav-element tree "tags"))
         (entry (nav-element field "entry")))
    (is (equal "group" (tree-attr field :data-nav)))
    (assert-that (nav-keys (nav-children field)) (contains "item-news" "item-lisp" "entry" "add"))
    (is (equal "-1" (tree-attr entry :tabindex)))
    (is (find-tree entry (lambda (n) (tree-attr n :data-seed-list-entry))))))

(def-test tier-one-controls-are-counted ()
  "The controls the Tier-1 defaults inject are stops: a :reducing
   sequence's members each collapse into their remove control."
  (let* ((tree (generate (make-web-medium) (construct '(:by :reducing) (list "a" "b"))))
         (removes (nav-children tree)))
    (is (equal "group" (tree-attr tree :data-nav)))
    (assert-that (nav-keys removes) (contains "#0" "#1"))
    (assert-that (mapcar #'tree-attrs removes) (every-item (has-plist-entries :data-action "remove")))))

(def-test sibling-keys-are-distinct ()
  "Within every group of a form, the children's keys are distinct, so
   that a key names one place."
  (let ((tree (generate (make-web-medium) (tag-form))))
    (let ((keys (mapcar (lambda (group) (nav-keys (nav-children group)))
                        (remove-if-not (lambda (n) (equal "group" (tree-attr n :data-nav)))
                                       (nav-elements tree)))))
      ;; There are groups to check, so that the loop below cannot pass
      ;; vacuously; a failure shows the keys, and the keys without
      ;; duplicates.
      (is-true keys)
      (dolist (group-keys keys)
        (is (equal group-keys (remove-duplicates group-keys :test #'equal)))))))

(def-test run-suite-rejects-unknown-names (:suite modulate2)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
