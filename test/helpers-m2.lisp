;;;; test/helpers-m2.lisp
;;;;
;;;; Shared test infrastructure for seed.modulate2: suite hierarchy, a web
;;;; medium factory, and the test runners.

(in-package #:seed.modulate2.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite modulate2 :description "All seed.modulate2 tests")

(def-suite m2-is         :in modulate2 :description "IS inference and resolution")
(def-suite m2-expression :in modulate2 :description "express-new: fx → manifestation")
(def-suite m2-construct  :in modulate2 :description "construct: dx spec → manifestation")
(def-suite m2-controls   :in modulate2 :description "make-control and Tier-1 defaults")
(def-suite m2-rendering  :in modulate2 :description "generate for uim-web")
(def-suite m2-bridge     :in modulate2 :description "modulate ↔ modulate2 bridge hooks")
(def-suite m2-context    :in modulate2 :description "Branch context: captured at construction, rendered on roots")
(def-suite m2-collections :in modulate2 :description "Collections: grammar, membership, rendering")
(def-suite m2-envelope   :in modulate2 :description "The envelope adapter: submissions, drafts and focus")
(def-suite m2-validation :in modulate2 :description "Validating submissions; reporting and rendering errors")
(def-suite m2-labels     :in modulate2 :description "Labels declared beside names, and rendered with their fields")
(def-suite m2-lists      :in modulate2 :description "List fields: rendering, values, and edits applied to drafts")
(def-suite m2-navigation :in modulate2 :description "The navigation projection: stops, groups and their keys")
(def-suite m2-links      :in modulate2 :description "Links: atoms whose BY is :linking, rendered as anchors to their addresses")
(def-suite m2-sorting    :in modulate2 :description "Sorting on the server: marks, keys, handles, errors, moves and their annotations")
(def-suite m2-adapting   :in modulate2 :description "The second tier: :adapting processors applied by manifest")
(def-suite m2-renderings :in modulate2 :description "Renderings: the passes' results kept beside the tree, which rendering leaves unchanged")
(def-suite m2-axes       :in modulate2 :description "The axes as objects: terms and typed entries, declared, checked and written back")
(def-suite m2-renderers  :in modulate2 :description "Renderers: a table per medium, chosen by tests over the axes and ranks")
(def-suite m2-presentations :in modulate2 :description "Presentations: stored values presented by their IS, and submissions read back")
(def-suite m2-affordances :in modulate2 :description "Affordances: inferred, attached and declared, ranked, the highest in effect")

;;; -----------------------------------------------------------------------
;;; Helpers
;;; -----------------------------------------------------------------------

(defun make-web-medium ()
  "Create a uim-web instance for rendering tests."
  (make-instance 'seed.modulate::uim-web))

(defun tree-tag (tree)
  "Return the tag keyword of a Spinneret tree (its first element)."
  (and (listp tree) (first tree)))

(defun tree-attr (tree attr)
  "Return the value of ATTR in a Spinneret tree's attribute plist."
  (loop :for (k v) :on (rest tree) :by #'cddr
        :when (and (keywordp k) (eql k attr))
          :return v))

(defun tree-attrs (tree)
  "The attribute plist of a Spinneret TREE: its keyword/value pairs before its first child."
  (loop :for (k v) :on (rest tree) :by #'cddr :while (keywordp k) :append (list k v)))

(defun tree-class (tree)
  "Return the :class string of a Spinneret tree."
  (tree-attr tree :class))

(defun tree-children (tree)
  "Return the non-attribute children of a Spinneret tree."
  (let ((rest (rest tree))
        (children))
    (loop :while rest
          :do (if (keywordp (first rest))
                  (setf rest (cddr rest))
                  (progn (push (first rest) children)
                         (setf rest (cdr rest)))))
    (nreverse children)))

(defun find-tree (tree predicate)
  "Return the first node of a Spinneret TREE, depth-first and including TREE
   itself, that satisfies PREDICATE, or NIL."
  (cond ((and (consp tree) (keywordp (first tree)))
         (if (funcall predicate tree)
             tree
             (loop :for child :in (tree-children tree)
                   :thereis (find-tree child predicate))))
        ((consp tree)
         (loop :for item :in tree :thereis (find-tree item predicate)))
        (t nil)))

(defun find-trees (tree predicate)
  "Return every node of a Spinneret TREE, depth-first and including TREE
   itself, that satisfies PREDICATE."
  (let ((found))
    (labels ((walk (node)
               (cond ((and (consp node) (keywordp (first node)))
                      (when (funcall predicate node) (push node found))
                      (mapc #'walk (tree-children node)))
                     ((consp node) (mapc #'walk node)))))
      (walk tree))
    (nreverse found)))

(defun tree-text (tree)
  "The text of a Spinneret TREE: its strings, in order, concatenated."
  (with-output-to-string (out)
    (labels ((walk (node)
               (cond ((stringp node) (write-string node out))
                     ((and (consp node) (keywordp (first node)))
                      (mapc #'walk (tree-children node)))
                     ((consp node) (mapc #'walk node)))))
      (walk tree))))

(defun tagged (tag)
  "A predicate for Spinneret nodes whose tag is TAG."
  (lambda (node) (eq tag (tree-tag node))))

(defmacro with-clean-axis-entries (() &body body)
  "Run BODY with a registry of the axes' entries of its own, holding those
   declared, so that the entries BODY declares leave no trace."
  `(let ((seed.modulate2::*axis-entries*
           (let ((copy (make-hash-table :test #'equal)))
             (maphash (lambda (key definition) (setf (gethash key copy) definition))
                      seed.modulate2::*axis-entries*)
             copy)))
     ,@body))

(defmacro with-clean-presentations (() &body body)
  "Run BODY with a table of presentations of its own, holding those
   registered, so that the presentations BODY registers leave no trace."
  `(let ((seed.modulate2::*presentations* (copy-list seed.modulate2::*presentations*)))
     ,@body))

(defmacro with-clean-renderers (() &body body)
  "Run BODY with a table of renderers of its own, holding those registered,
   so that the renderers BODY registers leave no trace."
  `(let ((seed.modulate2::*renderers* (copy-list seed.modulate2::*renderers*)))
     ,@body))

(defmacro in-cms ((&optional (branch :cms)) &body body)
  "Run BODY as if within the demo.access system's BRANCH function: with its
   branch context bound and no reported state yet."
  `(let ((seed.generate:*branch-context* '(:system :demo.access :branch ,branch))
         (seed.generate:*reported-state* nil))
     ,@body))

(defun make-session ()
  "A stand-in for a session's state function, of (system key &rest value),
   backed by a hash table."
  (let ((store (make-hash-table :test #'equal)))
    (lambda (system key &rest value)
      (if value
          (setf (gethash (list system key) store) (first value))
          (gethash (list system key) store)))))

(defun envelope (&rest keys &key action args target collection fields drafts focus
                                 ((:list list-edit)) (visited nil visited-p) (modes nil modes-p)
                                 (record nil record-p))
  "The JSON text of an envelope, as the client's dispatcher posts it.  ARGS,
   FIELDS and DRAFTS are alists of (name . value), a list value written as a
   vector; LIST, when given, is an alist for the envelope's list element.
   RECORD, when given, is the record the envelope names its drafts as
   belonging to.
   VISITED, when given, is the pane's visited map, an alist, or any other
   value to send as it is; MODES, when given, its local modes, a vector."
  (declare (ignore keys))
  (flet ((object (alist)
           (let ((table (make-hash-table :test #'equal)))
             (loop :for (k . v) :in alist :do (setf (gethash k table) v))
             table))
         (nullable (value) (or value 'null)))
    (let ((table (make-hash-table :test #'equal)))
      (setf (gethash "action" table)     (nullable action)
            (gethash "args" table)       (object args)
            (gethash "target" table)     (nullable target)
            (gethash "collection" table) (nullable collection)
            (gethash "fields" table)     (object fields)
            (gethash "drafts" table)     (object drafts)
            (gethash "focus" table)      (nullable focus)
            (gethash "state" table)      (object nil))
      (when list-edit
        (setf (gethash "list" table) (object list-edit)))
      (when visited-p
        (setf (gethash "visited" table) (if (listp visited) (object visited) visited)))
      (when modes-p
        (setf (gethash "modes" table) modes))
      (when record-p
        (setf (gethash "record" table) (nullable record)))
      (com.inuoe.jzon:stringify table))))

(defun nav-elements (tree)
  "Every element of TREE the navigation projection marks, in order."
  (find-trees tree (lambda (n) (tree-attr n :data-nav))))

(defun nav-element (tree key)
  "The element of TREE marked with the navigation key KEY."
  (find-tree tree (lambda (n) (equal key (tree-attr n :data-nav-key)))))

(defun nav-children (element)
  "The marked elements nearest below ELEMENT: its children in the
   projection."
  (let ((found))
    (labels ((walk (node)
               (cond ((and (consp node) (keywordp (first node)))
                      (if (tree-attr node :data-nav)
                          (push node found)
                          (mapc #'walk (tree-children node))))
                     ((consp node) (mapc #'walk node)))))
      (mapc #'walk (tree-children element)))
    (nreverse found)))

(defun nav-keys (elements)
  (mapcar (lambda (n) (tree-attr n :data-nav-key)) elements))

(defun label-of (tree element)
  "The text of the element of TREE that labels ELEMENT through its
   aria-labelledby, or NIL."
  (let* ((id (tree-attr element :aria-labelledby))
         (label (and id (find-tree tree (lambda (n) (equal id (tree-attr n :id)))))))
    (and label (tree-text label))))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every modulate2 test.  Returns T if all pass."
  (let ((results (fiveam:run 'modulate2)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.modulate2.test))
                  (string (find-symbol (string-upcase name) :seed.modulate2.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.modulate2.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
