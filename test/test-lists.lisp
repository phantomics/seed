;;;; test/test-lists.lisp
;;;;
;;;; Tests for labels declared beside names (SEED-DRAFT-classiccms-D23) and
;;;; for list fields, edited on the server as drafts
;;;; (SEED-DRAFT-classiccms-D22).

(in-package #:seed.modulate2.test)

;;; =======================================================================
;;; Labels
;;; =======================================================================

(in-suite m2-labels)

(def-test dx-label-evaluated ()
  "The value after :label in a dx form is evaluated, as those after :name
   and :record are."
  (let* ((text "Categories")
         (m (dx (:by :entering :name :keywords :label text) "")))
    (assert-that m (has-accessors 'mfn-label "Categories" 'mfn-name :keywords))))

(def-test express-label ()
  "A stored fx form may carry :label, as a dx form may."
  (let ((m (express-new '(fx "" (:name . :title) (:label . "Title") (:by :entering)))))
    (is (equal "Title" (mfn-label m)))))

(def-test render-field-label-associated ()
  "A field renders its label associated with its input, through
   aria-labelledby."
  (let* ((tree (generate (make-web-medium)
                         (dx (:by :collecting :name :article)
                             (dx (:by :entering :name :title :label "Title") ""))))
         (input (find-tree tree (tagged :input))))
    (is (equal "Title" (label-of tree input)))))

(def-test render-field-label-defaults-to-name ()
  "A field without a label is labelled with its name, still associated with
   its input."
  (let* ((tree (generate (make-web-medium)
                         (dx (:by :collecting :name :article)
                             (dx (:by :entering :name :title) ""))))
         (input (find-tree tree (tagged :input))))
    (is (equal "title" (label-of tree input)))))

(def-test render-choosing-label-associated ()
  "A :choosing field's label is associated with its select."
  (let* ((tree (generate (make-web-medium)
                         (dx (:by :collecting :name :meta)
                             (dx (:by :choosing :name :status :label "Status") "draft"))))
         (select (find-tree tree (tagged :select))))
    (is (equal "Status" (label-of tree select)))))

(def-test render-choosing-options ()
  "A :choosing field's (:options …) are its BY's entry :options, apart from
   its modalities, and are rendered as its select's options, the one its
   value names selected."
  (let* ((field (dx (:by :choosing (:options "none" "right") :name :extend :label "Extend") "right"))
         (tree (generate (make-web-medium) (dx (:by :collecting :name :figure) field)))
         (options (find-trees tree (tagged :option))))
    (assert-that (mfn-by field) (contains :choosing))
    (assert-that (axis-entry (mfn-by-axis field) :options) (contains "none" "right"))
    (assert-that (mapcar #'tree-text options) (contains "none" "right"))
    (assert-that (mapcar (lambda (option) (tree-attr option :selected)) options)
                 (contains nil "selected"))))

(def-test render-observing-label ()
  "An :observing atom with a label renders it beside its value; one without
   renders its value alone."
  (let ((labelled (generate (make-web-medium) (dx (:name :current-state :label "State") "draft")))
        (bare (generate (make-web-medium) (dx (:name :current-state) "draft"))))
    (is (equal "State" (tree-text (find-tree labelled (lambda (n) (search "mfn-label" (or (tree-class n) "")))))))
    (is (search "draft" (tree-text labelled)))
    (is (equal "draft" (tree-text bare)))))

;;; =======================================================================
;;; List fields
;;; =======================================================================

(in-suite m2-lists)

(defun tag-form (&key (record 3) (tags '("news" "lisp")) (by '(:extending :reducing)))
  "A form whose nested :meta collection holds the list field :tags, with BY's
   modalities, and a required title in the outer :article collection."
  (dx (:as :article-form :by :collecting :name :article :record record)
      (dx (:by :entering :required :name :title) "Title")
      (dx (:as :properties :by :collecting :name :meta)
          (construct (append (list :by) by (list :name :tags :label "Tags")) tags)
          (make-control :update-meta "Update" :submitting t))
      (make-control :save "Save" :submitting t)))

(defvar *tags-by* '(:extending :reducing)
  "The modalities of the test view's list field.")

(defun tag-view (state)
  "The test branch's current view forms."
  (declare (ignore state))
  (tag-form :by *tags-by*))

(defun adapt-tags (session input)
  "Run the envelope adapter of the test branch on INPUT."
  (funcall (adapt-envelope #'tag-view) session input))

(defun list-element (tree)
  "The element of TREE holding the list field :tags."
  (find-tree tree (lambda (n) (equal "tags" (tree-attr n :data-seed-field)))))

(defun rendered-items (tree)
  "The values of the items of TREE's list field, as rendered."
  (mapcar (lambda (n) (tree-attr n :data-seed-item))
          (find-trees (list-element tree) (lambda (n) (tree-attr n :data-seed-item)))))

(defun list-ops (tree op)
  "The controls of TREE's list field that make the edit OP."
  (find-trees (list-element tree) (lambda (n) (equal op (tree-attr n :data-seed-list-op)))))

(def-test list-field-is-a-field ()
  "A named sequence that is :extending or :reducing is a list field: it
   belongs to the collections around it, and its items are not fields."
  (let ((fields (view-fields (tag-form))))
    (assert-that (field-named fields :tags) (has-plist-entries :collections (contains :meta :article)))
    (assert-that fields (contains (has-plist-entries :name :title)
                                  (has-plist-entries :name :tags)))))

(def-test empty-list-field-is-a-sequence ()
  "A list field with no items is still a sequence, and still a field."
  (let ((m (construct '(:by :extending :reducing :name :tags) nil)))
    (assert-that m (instance-of 'mfn-sequence (has-accessors 'mfn-members nil)))
    (is (field-named (view-fields (tag-form :tags nil)) :tags))))

(def-test unnamed-reducing-sequence-is-not-a-field ()
  "A sequence without a name is not a field, and its :reducing default still
   gives each member a remove action for the branch."
  (let* ((seq (dx (:by :collecting :name :list) (construct '(:by :reducing) (list "a" "b"))))
         (tree (generate (make-web-medium) seq)))
    (is (null (view-fields seq)))
    (is (= 2 (length (find-trees tree (lambda (n) (equal "remove" (tree-attr n :data-action)))))))))

(def-test render-list-field ()
  "A list field renders its field attributes, its items, a remove control
   for each item, and an entry with an add control; none of its controls is
   an action, and the entry is not a field."
  (let* ((tree (generate (make-web-medium) (tag-form)))
         (field (list-element tree))
         (entry (find-tree field (lambda (n) (tree-attr n :data-seed-list-entry)))))
    (assert-that (tree-attrs field) (has-plist-entries :data-seed-in "meta article"
                                                       :data-seed-list "true"))
    (assert-that (rendered-items tree) (contains "news" "lisp"))
    (assert-that (mapcar (lambda (n) (tree-attr n :data-seed-list-index))
                         (list-ops tree "reduce"))
                 (contains "0" "1"))
    (is (= 1 (length (list-ops tree "extend"))))
    (is (eq :input (tree-tag entry)))
    (is (null (tree-attr entry :data-seed-field)))
    (is (null (find-trees field (lambda (n) (tree-attr n :data-action)))))))

(def-test render-list-field-labelled ()
  "A list field is a group labelled by its label."
  (let* ((tree (generate (make-web-medium) (tag-form)))
         (field (list-element tree)))
    (is (equal "group" (tree-attr field :role)))
    (is (equal "Tags" (label-of tree field)))))

(def-test render-list-field-modalities ()
  "Only an :extending list field has an entry and an add control, and only
   a :reducing one has remove controls."
  (let ((extending (generate (make-web-medium) (tag-form :by '(:extending))))
        (reducing (generate (make-web-medium) (tag-form :by '(:reducing)))))
    (is (= 1 (length (list-ops extending "extend"))))
    (is (null (list-ops extending "reduce")))
    (is (null (list-ops reducing "extend")))
    (is (= 2 (length (list-ops reducing "reduce"))))
    (is (null (find-tree (list-element reducing)
                         (lambda (n) (tree-attr n :data-seed-list-entry)))))))

(def-test list-extend-kept-as-draft ()
  "Adding an item to a list field keeps the list with it as the field's
   draft, and ends the pipeline with a reply that refreshes the view."
  (in-cms ()
    (let ((session (make-session)))
      (multiple-value-bind (output final)
          (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "extend")
                                                ("item" . "rust"))))
        (is (equal '(:ok t) output))
        (is-true final))
      (assert-that (field-draft :tags 3) (contains "news" "lisp" "rust")))))

(def-test list-edits-build-on-the-draft ()
  "Each edit applies to the field's draft, when it has one; a list emptied
   is a draft too, and renders with no items."
  (in-cms ()
    (let ((session (make-session)))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "extend") ("item" . "rust"))))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "reduce") ("index" . 0))))
      (assert-that (field-draft :tags 3) (contains "lisp" "rust"))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "reduce") ("index" . 0))))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "reduce") ("index" . 0))))
      (multiple-value-bind (value found) (field-draft :tags 3)
        (is (null value))
        (is-true found))
      (is (null (rendered-items (generate (make-web-medium) (tag-form))))))))

(def-test list-draft-renders ()
  "A list field renders its draft's items, for its own record only."
  (in-cms ()
    (adapt-tags (make-session) (envelope :list '(("field" . "tags") ("op" . "extend")
                                                 ("item" . "rust"))))
    (assert-that (rendered-items (generate (make-web-medium) (tag-form))) (contains "news" "lisp" "rust"))
    (assert-that (rendered-items (generate (make-web-medium) (tag-form :record 5))) (contains "news" "lisp"))))

(def-test list-extend-blank-or-duplicate-ignored ()
  "Adding a blank item, or one already in the list, changes nothing; an item
   is added without surrounding spaces."
  (in-cms ()
    (let ((session (make-session)))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "extend") ("item" . "  "))))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "extend") ("item" . "news"))))
      (is (null (nth-value 1 (field-draft :tags 3))))
      (adapt-tags session (envelope :list '(("field" . "tags") ("op" . "extend") ("item" . " rust "))))
      (assert-that (field-draft :tags 3) (contains "news" "lisp" "rust")))))

(def-test list-edit-with-drafts ()
  "Drafts sent with a list edit are stored with it."
  (in-cms ()
    (let ((session (make-session)))
      (adapt-tags session (envelope :drafts '(("title" . "Unsaved"))
                                    :list '(("field" . "tags") ("op" . "extend") ("item" . "rust"))))
      (is (equal "Unsaved" (field-draft :title 3)))
      (assert-that (field-draft :tags 3) (contains "news" "lisp" "rust")))))

(def-test list-edits-rejected ()
  "A list edit is rejected, and nothing is stored, when its index is out of
   range, its field is not a list field or is not declared, its edit is
   unknown, or the field does not allow it."
  (in-cms ()
    (let ((session (make-session)))
      (flet ((rejected (edit &optional (*tags-by* *tags-by*))
               (multiple-value-bind (output final)
                   (adapt-tags session (envelope :drafts '(("title" . "Unsaved")) :list edit))
                 (and (getf output :error) final))))
        (is-true (rejected '(("field" . "tags") ("op" . "reduce") ("index" . 2))))
        (is-true (rejected '(("field" . "tags") ("op" . "reduce") ("index" . -1))))
        (is-true (rejected '(("field" . "tags") ("op" . "reduce") ("index" . "0"))))
        (is-true (rejected '(("field" . "title") ("op" . "extend") ("item" . "x"))))
        (is-true (rejected '(("field" . "bogus") ("op" . "extend") ("item" . "x"))))
        (is-true (rejected '(("field" . "tags") ("op" . "sort"))))
        (is-true (rejected '(("field" . "tags") ("op" . "extend") ("item" . 7))))
        (is-true (rejected '(("field" . "tags") ("op" . "extend") ("item" . "x")) '(:reducing)))
        (is-true (rejected '(("field" . "tags") ("op" . "reduce") ("index" . 0)) '(:extending))))
      (is (null (field-draft :title 3)))
      (is (null (nth-value 1 (field-draft :tags 3)))))))

(def-test list-edit-of-another-record-rejected ()
  "A list edit whose envelope names another record than the view's form
   edits is rejected, and nothing is stored; one naming the view's record is
   applied (SEED-D136)."
  (in-cms ()
    (let ((session (make-session)))
      (multiple-value-bind (output final)
          (adapt-tags session (envelope :record "5"
                                        :list '(("field" . "tags") ("op" . "extend") ("item" . "rust"))))
        (assert-that output (has-plist-entries :error (has-type 'string)))
        (is-true final))
      (is (null (nth-value 1 (field-draft :tags 3))))
      (adapt-tags session (envelope :record "3"
                                    :list '(("field" . "tags") ("op" . "extend") ("item" . "rust"))))
      (assert-that (field-draft :tags 3) (contains "news" "lisp" "rust")))))

(def-test list-submitted-as-a-list ()
  "A list field is submitted as a JSON array, which the branch receives as a
   list, and which is kept as the field's draft."
  (in-cms ()
    (let* ((session (make-session))
           (output (adapt-tags session (envelope :action "update-meta" :collection "meta"
                                                 :fields `(("tags" . #("news" "rust")))))))
      (assert-that (getf (getf output :fields) :tags) (contains "news" "rust"))
      (assert-that (field-draft :tags 3) (contains "news" "rust")))))

(def-test list-draft-sent-as-a-list ()
  "A list field's draft sent as an array is kept as a list, and dropped when
   it equals the list the field renders with."
  (in-cms ()
    (let ((session (make-session)))
      (adapt-tags session (envelope :drafts `(("tags" . #("rust")))))
      (assert-that (field-draft :tags 3) (contains "rust"))
      (adapt-tags session (envelope :drafts `(("tags" . #("news" "lisp")))))
      (is (null (nth-value 1 (field-draft :tags 3)))))))

(def-test list-value-must-be-a-list-of-strings ()
  "A list field's draft or submitted value that is not a list of strings is
   rejected."
  (in-cms ()
    (let ((session (make-session)))
      (is (getf (adapt-tags session (envelope :drafts '(("tags" . "news")))) :error))
      (is (getf (adapt-tags session (envelope :drafts `(("tags" . #(1 2))))) :error))
      (is (getf (adapt-tags session (envelope :action "update-meta" :collection "meta"
                                              :fields '(("tags" . "news"))))
                :error))
      (is (null (nth-value 1 (field-draft :tags 3)))))))

(def-test list-required-means-not-empty ()
  "A :required list field must have at least one item."
  (let ((form (dx (:by :collecting :name :meta)
                  (dx (:by :extending :required :name :tags) nil)
                  (make-control :update-meta "Update" :submitting t))))
    (assert-that (validate-submission form :meta '(:tags nil))
                 (contains (has-plist-entries :field :tags)))
    (is (null (validate-submission form :meta '(:tags ("news")))))))
