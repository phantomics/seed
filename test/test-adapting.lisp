;;;; test/test-adapting.lisp
;;;;
;;;; Tests for the second tier of processing (SEED-D16): processors a branch
;;;; supplies, answering the (:adapting …) hooks a form names on its BY axis,
;;;; applied by APPLY-NAMED-PROCESSORS and MANIFEST, and reached from the old
;;;; grammar through the *express-foreign* hook.  They witness what the tier
;;;; does before the form ontology's refactor changes the class its
;;;; processors receive (SEED-D128).
;;;;
;;;; Pure: each test builds its own trees and processors, and rendering binds
;;;; its branch context and reported state with IN-CMS.

(in-package #:seed.modulate2.test)

(in-suite m2-adapting)

(defun recorder ()
  "Two functions: MAKE, of a TAG, returning a processor that records TAG with
   the node's name, or else its value, and returns the node; and RECORDS,
   returning what the processors recorded, in the order they ran."
  (let ((seen '()))
    (values (lambda (tag)
              (lambda (node)
                (push (list tag (or (mfn-name node) (mfn-value node))) seen)
                node))
            (lambda () (reverse seen)))))

(defun upload-dialog ()
  "A dialog for uploading a file: a collection holding a field for the file's
   name and a control that submits it."
  (dx (:as :upload-dialog :by :collecting :name :upload)
      (dx (:by :entering :name :file-name :label "File") "")
      (make-control :upload "Upload" :submitting t)))

(defun attach-upload-dialog (node)
  "A processor that attaches an upload dialog at the end of NODE's members."
  (setf (mfn-members node) (append (mfn-members node) (list (upload-dialog))))
  node)

(def-test adapting-hooks-are-read-from-by ()
  "The (:adapting …) sub-form of a form's BY axis names the hooks its node is
   receptive to, in the order written, apart from its modalities."
  (assert-that (express-new '(fx ("a" "b") (:by :observing (:adapting :first :second))))
               (instance-of 'mfn-sequence
                            (has-accessors 'mfn-adapting (contains :first :second)
                                           'mfn-by (contains :observing)))))

(def-test processors-run-in-the-order-hooks-are-declared ()
  "A node's processors run in the order its hooks are declared, whatever the
   order of the lexicon that supplies them."
  (multiple-value-bind (make records) (recorder)
    (apply-named-processors (make-instance 'mfn-atom :value "x" :by '((:adapting :second :first)))
                            (list :first (funcall make :first)
                                  :second (funcall make :second)))
    (assert-that (funcall records) (contains '(:second "x") '(:first "x")))))

(def-test members-are-processed-before-their-parent ()
  "Processors are applied to a node's members, in order, before the node's
   own."
  (multiple-value-bind (make records) (recorder)
    (manifest '(fx ((fx "a" (:by :observing (:adapting :visit)))
                    (fx "b" (:by :observing (:adapting :visit))))
                (:name . :parent) (:by :observing (:adapting :visit)))
              :processors (list :visit (funcall make :visit)))
    (assert-that (funcall records)
                 (contains '(:visit "a") '(:visit "b") '(:visit :parent)))))

(def-test a-parent-processor-sees-its-members-replacements ()
  "A processor on a node receives the node with its members already
   replaced by their own processors' results."
  (let ((seen nil))
    (manifest '(fx ((fx "a" (:by :observing (:adapting :upcase)))
                    (fx "b" (:by :observing (:adapting :upcase))))
                (:by :observing (:adapting :collect)))
              :processors (list :upcase (lambda (node)
                                          (make-instance 'mfn-atom
                                                         :value (string-upcase (mfn-value node))))
                                :collect (lambda (node)
                                           (setf seen (mapcar #'mfn-value (mfn-members node)))
                                           node)))
    (assert-that seen (contains "A" "B"))))

(def-test a-hook-no-processor-answers-is-skipped ()
  "A hook the lexicon has no processor for is skipped: the hooks that are
   answered still run, and the node is returned as it was."
  (multiple-value-bind (make records) (recorder)
    (let* ((node (make-instance 'mfn-atom :value "x" :by '((:adapting :missing :present))))
           (result (apply-named-processors node (list :present (funcall make :present)))))
      (is (eq node result))
      (assert-that (funcall records) (contains '(:present "x"))))))

(def-test no-processors-leave-the-tree-as-expressed ()
  "Manifesting a form with hooks but no processors returns the tree as
   expressed, its hooks still declared on it."
  (assert-that (manifest '(fx ("a" "b") (:name . :files) (:by :observing (:adapting :upload))))
               (instance-of 'mfn-sequence
                            (has-accessors 'mfn-name :files
                                           'mfn-adapting (contains :upload)
                                           'mfn-members (has-length 2)))))

(def-test a-processor-may-replace-a-member ()
  "A processor's result takes the place of the member it was given, in the
   same position among its parent's members."
  (let* ((replacement (make-instance 'mfn-atom :value "new"))
         (tree (manifest '(fx ((fx "a" (:by :observing))
                               (fx "b" (:by :observing (:adapting :swap)))
                               (fx "c" (:by :observing)))
                           (:by :observing))
                         :processors (list :swap (lambda (node)
                                                   (declare (ignore node))
                                                   replacement)))))
    (assert-that (mfn-members tree)
                 (contains (has-accessors 'mfn-value "a")
                           replacement
                           (has-accessors 'mfn-value "c")))
    (is (eq replacement (second (mfn-members tree))))))

(def-test a-processor-may-replace-the-root ()
  "A processor on the root of a tree may replace it, and MANIFEST returns
   the replacement."
  (let ((replacement (make-instance 'mfn-atom :value "new")))
    (is (eq replacement
            (manifest '(fx "old" (:by :observing (:adapting :swap)))
                      :processors (list :swap (lambda (node)
                                                (declare (ignore node))
                                                replacement)))))))

(def-test an-attached-upload-dialog-is-a-member-of-the-list ()
  "A processor answering a list's :upload hook attaches an upload dialog at
   the end of the list's members, after the pathnames the data holds."
  (in-cms ()
    (let ((tree (manifest '(fx (#P"/srv/a.txt" #P"/srv/b.txt")
                            (:name . :files) (:by :observing (:adapting :upload)))
                          :processors (list :upload #'attach-upload-dialog))))
      (assert-that (mfn-members tree)
                   (contains (has-accessors 'mfn-value #P"/srv/a.txt")
                             (has-accessors 'mfn-value #P"/srv/b.txt")
                             (instance-of 'mfn-sequence
                                          (has-accessors 'mfn-name :upload
                                                         'mfn-by (has-item :collecting))))))))

(def-test an-attached-upload-dialog-renders-as-any-member ()
  "An upload dialog a processor attaches is rendered as any other member of
   the list: an item after the pathnames' items, holding a collection whose
   field belongs to it and whose control submits it."
  (in-cms ()
    (let* ((tree (manifest '(fx (#P"/srv/a.txt" #P"/srv/b.txt")
                             (:name . :files) (:by :observing (:adapting :upload)))
                           :processors (list :upload #'attach-upload-dialog)))
           (items (remove-if-not (lambda (n) (equal "mfn-item" (tree-class n)))
                                 (tree-children (generate (make-web-medium) tree))))
           (dialog (third items)))
      (assert-that items (has-length 3))
      (assert-that (mapcar #'tree-text (subseq items 0 2))
                   (contains "/srv/a.txt" "/srv/b.txt"))
      (assert-that (tree-attrs (find-tree dialog (lambda (n) (tree-attr n :data-seed-collection))))
                   (has-plist-entries :data-seed-collection "upload" :role "form"))
      (assert-that (tree-attrs (find-tree dialog (tagged :input)))
                   (has-plist-entries :data-seed-field "fileName" :data-seed-in "upload"))
      (assert-that (tree-attrs (find-tree dialog (tagged :button)))
                   (has-plist-entries :data-action "upload" :data-seed-submits "upload")))))

(def-test express-passes-processors-to-manifest ()
  "The old grammar's EXPRESS hands a new-grammar fx form to MANIFEST through
   the *express-foreign* hook, with the processors it is given."
  (multiple-value-bind (make records) (recorder)
    (assert-that (seed.modulate::express '(fx "a" (:by :observing (:adapting :visit)))
                                         nil nil :processors (list :visit (funcall make :visit)))
                 (instance-of 'mfn-atom (has-accessors 'mfn-value "a")))
    (assert-that (funcall records) (contains '(:visit "a")))))
