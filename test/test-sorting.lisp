;;;; test/test-sorting.lisp
;;;;
;;;; Tests of sorting on the server (SEED-0022, step 1a): the Tier-1 :sorting
;;;; default's marks, handles and instructions; members keyed by name,
;;;; record or value (SEED-D113); the errors for sequences that cannot be
;;;; sorted; a list field's move as a list edit (SEED-D112); moves resolved
;;;; by key; and the annotations that report a move that cannot be.

(in-package #:seed.modulate2.test)

(in-suite m2-sorting)

(defun sorted (sequence)
  "The rendering of SEQUENCE, generated for the web."
  (generate (make-web-medium) sequence))

(defun tool-list (&rest members)
  "A sortable sequence named tools holding MEMBERS."
  (construct '(:by :sorting :name :tools) members))

(defun sort-items (tree)
  "The elements of TREE that are items of a sortable sequence."
  (find-trees tree (lambda (n) (equal "listitem" (tree-attr n :role)))))

(defun described-by (tree element)
  "The text of the element of TREE that describes ELEMENT."
  (let ((id (tree-attr element :aria-describedby)))
    (and id (tree-text (find-tree tree (lambda (n) (equal id (tree-attr n :id))))))))

;;; -----------------------------------------------------------------------
;;; The sorting default
;;; -----------------------------------------------------------------------

(def-test a-sortable-sequence-is-marked-with-its-name ()
  "A sortable sequence carries its name in data-seed-sort, and is a list."
  (let ((tree (sorted (tool-list (dx (:name :hammer) "Hammer") (dx (:name :wrench) "Wrench")))))
    (assert-that (tree-attrs tree) (has-plist-entries :data-seed-sort "tools" :role "list"))))

(def-test members-are-keyed-by-name-record-or-value ()
  "A sortable sequence's members are keyed by their names, else their
   records, else their values: each is a stop, an item of the list, keyed
   so in the navigation projection."
  (let ((tree (sorted (tool-list (dx (:name :claw-hammer) "Hammer")
                                 (dx (:record 7) "Seven")
                                 "Wrench"
                                 :pliers))))
    (assert-that (mapcar (lambda (n) (tree-attr n :data-nav-key)) (sort-items tree))
                 (contains "clawHammer" "7" "Wrench" "PLIERS"))
    (assert-that (mapcar (lambda (n) (tree-attr n :data-nav)) (sort-items tree))
                 (every-item "stop"))))

(def-test a-member-holding-stops-is-a-group ()
  "A member that holds stops of its own is a group, however few, whose
   stops are reached inside it."
  (let* ((tree (sorted (tool-list (dx (:as :row :name :row-a) "A" (make-control :edit "edit"))
                                  (dx (:as :row :name :row-b) "B" (make-control :edit "edit")))))
         (row (nav-element tree "rowA")))
    (is (equal "group" (tree-attr row :data-nav)))
    (is (equal "listitem" (tree-attr row :role)))
    (assert-that (nav-keys (nav-children row)) (contains "edit"))))

(def-test each-item-has-a-handle-hidden-from-screen-readers ()
  "Each item holds a drag handle for the pointer, hidden from screen
   readers, and not itself draggable: the client makes the item draggable
   from it."
  (let* ((tree (sorted (tool-list (dx (:name :hammer) "Hammer") (dx (:name :wrench) "Wrench"))))
         (handles (mapcar (lambda (item)
                            (find-tree item (lambda (n) (search "mfn-drag-handle" (or (tree-class n) "")))))
                          (sort-items tree))))
    (is (= 2 (length (remove nil handles))))
    (assert-that (mapcar #'tree-attrs handles)
                 (every-item (has-plist-entries :aria-hidden "true")))
    (is (null (find-if (lambda (handle) (or (tree-attr handle :data-nav) (tree-attr handle :draggable)))
                       handles)))))

(def-test each-item-is-described-by-the-instruction ()
  "Each item is described by the instruction to pick it up."
  (let ((tree (sorted (tool-list (dx (:name :hammer) "Hammer") (dx (:name :wrench) "Wrench")))))
    (assert-that (mapcar (lambda (item) (described-by tree item)) (sort-items tree))
                 (every-item "Press Space to pick up."))))

(def-test an-unsorted-sequence-is-unchanged ()
  "A sequence that is not sortable has no sorting marks, and its observed
   members are not stops."
  (let ((tree (sorted (construct '(:name :tools) (list (dx (:name :hammer) "Hammer"))))))
    (is (null (tree-attr tree :data-seed-sort)))
    (is (null (sort-items tree)))
    (is (null (nav-element tree "hammer")))))

;;; -----------------------------------------------------------------------
;;; Sequences that cannot be sorted
;;; -----------------------------------------------------------------------

(def-test a-sortable-sequence-needs-a-name ()
  "A sortable sequence without a name is an error when its view is built."
  (signals sorting-error
    (sorted (construct '(:by :sorting) (list (dx (:name :hammer) "Hammer"))))))

(def-test a-compound-member-needs-a-name-or-record ()
  "A member that is not an atom, with neither a name nor a record, is an
   error when its view is built."
  (signals sorting-error
    (sorted (tool-list (dx (:name :hammer) "Hammer") (dx (:as :row) "A" "B")))))

(def-test repeated-values-are-refused ()
  "Members keyed by value whose values print the same are an error when
   their view is built: no key would tell them apart."
  (signals sorting-error (sorted (tool-list :a :b :a)))
  (signals sorting-error (sorted (tool-list :a "A"))))

(def-test sequences-in-two-directions-are-refused ()
  "A sortable sequence with valence groups, which runs in two directions,
   or with a layout in a direction a move cannot follow, is an error when
   its view is built."
  (signals sorting-error
    (sorted (construct '(:by :sorting (:valence (1 2)) :name :tools) (list "a" "b" "c"))))
  (signals sorting-error
    (sorted (construct '(:as (:layout :diagonal :even) :by :sorting :name :tools)
                       (list "a" "b" "c")))))

(def-test a-sortable-sequence-carries-its-axis ()
  "A sortable sequence carries the axis its items run along: vertical
   without a layout or with a vertical one, horizontal with a horizontal
   one, as SEED-D115 reads layouts."
  (flet ((axis (as)
           (tree-attr (sorted (construct (append (and as (list* :as as)) '(:by :sorting :name :tools))
                                         (list "a" "b")))
                      :data-seed-sort-axis)))
    (is (equal "vertical" (axis nil)))
    (is (equal "vertical" (axis '((:layout :vertical :even)))))
    (is (equal "horizontal" (axis '((:layout :horizontal :even)))))))

;;; -----------------------------------------------------------------------
;;; Sortable list fields
;;; -----------------------------------------------------------------------

(defun sortable-tags (&rest by)
  "The tag form with a sortable list field, with BY's other modalities."
  (sorted (tag-form :by (cons :sorting by))))

(defun tag-items (tree)
  "The item elements of TREE's list field."
  (find-trees (list-element tree) (lambda (n) (tree-attr n :data-seed-item))))

(def-test a-sortable-list-field-is-marked ()
  "A sortable list field marks its list with the field's name, and each item
   is a stop keyed by its value, holding a handle, described by the
   instruction to pick it up."
  (let* ((tree (sortable-tags :extending))
         (items (tag-items tree)))
    (is (equal "tags" (tree-attr (find-tree (list-element tree) (tagged :ul)) :data-seed-sort)))
    (assert-that (mapcar #'tree-attrs items)
                 (contains (has-plist-entries :data-nav "stop" :data-nav-key "item-news")
                           (has-plist-entries :data-nav "stop" :data-nav-key "item-lisp")))
    (assert-that (mapcar (lambda (item) (described-by tree item)) items)
                 (every-item "Press Space to pick up."))
    (assert-that (mapcar (lambda (item)
                           (tree-attrs (find-tree item (lambda (n) (search "mfn-drag-handle" (or (tree-class n) ""))))))
                         items)
                 (every-item (has-plist-entries :aria-hidden "true")))))

(def-test a-sortable-reducing-item-is-a-group-holding-its-remove-control ()
  "An item of a sortable list field that is also :reducing is a group,
   keyed by its value, holding its remove control, keyed remove."
  (let* ((tree (sortable-tags :extending :reducing))
         (item (first (tag-items tree))))
    (assert-that (tree-attrs item) (has-plist-entries :data-nav "group" :data-nav-key "item-news"))
    (assert-that (tree-attrs (find-tree item (lambda (n) (equal "reduce" (tree-attr n :data-seed-list-op)))))
                 (has-plist-entries :data-nav "stop" :data-nav-key "remove"
                                    :data-seed-list-index "0"))))

(def-test an-unsorted-list-field-keeps-its-keys ()
  "A list field that is not sortable is unchanged: its items are not stops,
   and its remove controls are keyed by item- and their values."
  (let* ((tree (sorted (tag-form)))
         (item (first (tag-items tree))))
    (is (null (tree-attr item :data-nav)))
    (is (null (tree-attr (find-tree (list-element tree) (tagged :ul)) :data-seed-sort)))
    (is (equal "item-news" (tree-attr (find-tree item (lambda (n) (tree-attr n :data-seed-list-op)))
                                      :data-nav-key)))))

;;; -----------------------------------------------------------------------
;;; Moves resolved by key
;;; -----------------------------------------------------------------------

(def-test reposition-moves-an-item-before-another ()
  "A move puts the item before the one named, or, with none, at the end;
   a move before itself leaves the order as it is."
  (assert-that (reposition '("a" "b" "c" "d") "d" "b") (contains "a" "d" "b" "c"))
  (assert-that (reposition '("a" "b" "c" "d") "a" "d") (contains "b" "c" "a" "d"))
  (assert-that (reposition '("a" "b" "c" "d") "b" nil) (contains "a" "c" "d" "b"))
  (assert-that (reposition '("a" "b" "c") "b" "b") (contains "a" "b" "c")))

(def-test reposition-resolves-by-a-key ()
  "A move names items by a key of each, compared as text."
  (assert-that (reposition '((:k "x" :v 1) (:k "y" :v 2)) "y" "x" :key (lambda (i) (getf i :k)))
               (contains (has-plist-entries :v 2) (has-plist-entries :v 1))))

(def-test reposition-refuses-what-does-not-resolve ()
  "A move whose item or target is not in the list, or is in it more than
   once, does not resolve, and gives NIL."
  (is (null (reposition '("a" "b") "z" "a")))
  (is (null (reposition '("a" "b") "a" "z")))
  (is (null (reposition '("a" "b" "a") "a" "b")))
  (is (null (reposition '("a" "b" "b") "a" "b"))))

;;; -----------------------------------------------------------------------
;;; A list field's move as a list edit
;;; -----------------------------------------------------------------------

(defmacro with-sortable-tags ((&rest by) &body body)
  "Run BODY with the test branch's list field sortable, with BY's other
   modalities, as if within the branch."
  `(let ((*tags-by* (list* :sorting ',by)))
     (in-cms () ,@body)))

(defun move-tag (session item before)
  "Post a move of the list field's ITEM before BEFORE, or to the end."
  (adapt-tags session (envelope :list `(("field" . "tags") ("op" . "reposition")
                                        ("item" . ,item) ("before" . ,(or before 'null))))))

(def-test a-list-move-is-kept-as-draft ()
  "A move in a sortable list field reorders its draft, and ends the
   pipeline with a reply that refreshes the view; a move to the end that
   restores the stored order leaves no draft, as any edit does."
  (with-sortable-tags (:extending :reducing)
    (let ((session (make-session)))
      (multiple-value-bind (output final) (move-tag session "lisp" "news")
        (is (equal '(:ok t) output))
        (is-true final))
      (assert-that (field-draft :tags 3) (contains "lisp" "news"))
      (assert-that (rendered-items (sorted (tag-form :by *tags-by*))) (contains "lisp" "news"))
      (move-tag session "lisp" nil)
      (is-false (nth-value 1 (field-draft :tags 3)))
      (assert-that (rendered-items (sorted (tag-form :by *tags-by*))) (contains "news" "lisp")))))

(def-test a-list-move-that-does-not-resolve-is-annotated ()
  "A move naming a value not in the list, or in it twice, leaves the draft
   as it was, and is answered with a refresh showing an error on the field;
   the next move that resolves clears it."
  (with-sortable-tags (:extending :reducing)
    (let ((session (make-session)))
      (is (equal '(:ok t) (move-tag session "rust" "news")))
      (multiple-value-bind (value found) (field-draft :tags 3)
        (declare (ignore value))
        (is-false found))
      (assert-that (field-errors :tags 3) (contains "The list has changed; the item was not moved."))
      (is (search "The list has changed" (tree-text (list-element (sorted (tag-form :by *tags-by*))))))
      (move-tag session "lisp" "news")
      (is (null (field-errors :tags 3)))))
  (let ((*tags-by* '(:sorting :extending :reducing)))
    (in-cms ()
      (let ((session (make-session)))
        (adapt-tags session (envelope :drafts '(("tags" . #("news" "lisp" "news")))))
        (move-tag session "news" "lisp")
        (assert-that (field-draft :tags 3) (contains "news" "lisp" "news"))
        (is-true (field-errors :tags 3))))))

(def-test a-list-move-is-refused-where-sorting-is-not ()
  "A move in a list field that is not :sorting, or of an item that is not
   a string, is rejected, as malformed."
  (in-cms ()
    (assert-that (adapt-tags (make-session) (envelope :list '(("field" . "tags") ("op" . "reposition")
                                                             ("item" . "lisp") ("before" . "news"))))
                 (has-plist-entries :error (has-type 'string))))
  (with-sortable-tags (:extending)
    (assert-that (adapt-tags (make-session) (envelope :list '(("field" . "tags") ("op" . "reposition")
                                                             ("item" . 3) ("before" . "news"))))
                 (has-plist-entries :error (has-type 'string)))))

;;; -----------------------------------------------------------------------
;;; Annotations on a sequence
;;; -----------------------------------------------------------------------

(defmacro with-reported-errors (() &body body)
  "Run BODY with a reported state holding no errors, and no session."
  `(let ((seed.generate:*reported-state* (list :errors nil)))
     ,@body))

(def-test a-sequence-carries-its-errors ()
  "An error reported on a sortable sequence is shown with it, as an alert,
   until it is cleared; a new report replaces the last."
  (with-reported-errors ()
    (report-sequence-error :tools "The list has changed; the item was not moved.")
    (report-sequence-error :tools "The list has changed; the item was not moved.")
    (assert-that (sequence-errors :tools) (contains "The list has changed; the item was not moved."))
    (let ((alert (find-tree (sorted (tool-list (dx (:name :hammer) "Hammer")))
                            (lambda (n) (equal "alert" (tree-attr n :role))))))
      (is (search "The list has changed" (tree-text alert))))
    (clear-sequence-errors :tools)
    (is (null (sequence-errors :tools)))
    (is (null (find-tree (sorted (tool-list (dx (:name :hammer) "Hammer")))
                         (lambda (n) (equal "alert" (tree-attr n :role))))))))

(def-test a-sequence-s-errors-are-its-own ()
  "An error reported on one sequence is not shown on another, nor taken
   for a field's."
  (with-reported-errors ()
    (report-sequence-error :tools "Not moved.")
    (is (null (sequence-errors :colors)))
    (is (null (field-errors :tools nil)))))
