;;;; test/test-catalog.lisp
;;;;
;;;; Tests of the Philo catalog's branch (SEED-0022, step 1b): its four
;;;; demonstrations of Philo's readings, kept; its sortable :tools; a move,
;;;; written back to the catalog file form by form, keeping each form's text
;;;; (SEED-D119); a move that does not resolve, annotated; and the working
;;;; copy of the catalog the branch writes to, apart from the tracked file.
;;;; Each test runs against a copy of the catalog in a temporary file.

(in-package #:seed.cms.test)

(in-suite cms-catalog)

(defun tracked-catalog ()
  "The tracked catalog file of demo.access."
  (asdf:system-relative-pathname :demo.access "catalog.lisp"))

(defun file-text (path)
  "The text of the file at PATH."
  (uiop:read-file-string path :external-format :utf-8))

(defmacro with-catalog-copy ((path &optional (text '(file-text (tracked-catalog)))) &body body)
  "Run BODY with the catalog branch reading and writing a temporary file at
   PATH, holding TEXT, by default the tracked catalog's, deleted afterwards."
  `(uiop:with-temporary-file (:pathname ,path :type "lisp" :keep nil)
     (with-open-file (out ,path :direction :output :if-exists :supersede :external-format :utf-8)
       (write-string ,text out))
     (let ((seed.branch.demo.access::*catalog-path* ,path))
       ,@body)))

(defun call-catalog (session input)
  "Call the catalog's branch, as the portal does, with SESSION and INPUT."
  (seed.branch.demo.access::grow :demo.access :catalog session input))

(defun catalog-view (session)
  "The catalog's view for SESSION, as the branch renders it: HTML."
  (call-catalog session '(:system "DEMO.ACCESS")))

(defun move-tool (session item before &key (sequence "tools"))
  "Post a move of the tool ITEM before BEFORE, or to the end, in SEQUENCE."
  (call-catalog session (envelope :action "reposition"
                                  :args `(("sequence" . ,sequence) ("item" . ,item)
                                          ("before" . ,(or before 'null))))))

(defun tool-names (path)
  "The names of the tools in the catalog at PATH, in order."
  (mapcar (lambda (form) (cdr (assoc :name (cddr form))))
          (seed.generate:philo path :tools :region t)))

(defun view-tool-keys (html)
  "The keys of the tools the view HTML shows, in order."
  (let ((found nil))
    (cl-ppcre:do-register-groups (key) ("data-nav-key=\"(tool[0-9]+)\"" html)
      (push key found))
    (nreverse found)))

(defun tool-text (path name)
  "The source text of the tool named NAME in the catalog at PATH."
  (let ((index (position name (tool-names path))))
    (seed.generate:philo path :tools :offset index :as-string t)))

(def-test the-catalog-keeps-its-demonstrations ()
  "The catalog's view still shows Philo's four readings of the catalog —
   single, offset, range and region — with the values they read."
  (with-catalog-copy (path)
    (let ((html (catalog-view (make-session))))
      (dolist (text '("Single" "Offset" "Range" "Region" "Hammer" "Wrench" "42" "Violet"))
        (is (search text html) "the view shows ~s" text)))))

(def-test the-tools-are-sortable ()
  "The view holds the :tools region as a sortable sequence named tools,
   each tool an item keyed by its name, in the file's order."
  (with-catalog-copy (path)
    (let ((html (catalog-view (make-session))))
      (is (search "data-seed-sort=\"tools\"" html))
      (assert-that (view-tool-keys html) (contains "tool1" "tool2" "tool3" "tool4")))))

(def-test a-move-rewrites-the-region-keeping-each-form-s-text ()
  "A move reorders the tools in the catalog file: each tool keeps its text
   as written, and the text outside the region is unchanged; the refreshed
   view shows the new order."
  (with-catalog-copy (path)
    (let* ((session (make-session))
           (before (file-text path))
           (texts (mapcar (lambda (name) (cons name (tool-text path name))) (tool-names path))))
      (assert-that (move-tool session "tool3" "tool1") (has-plist-entries :ok t))
      (assert-that (tool-names path) (contains :tool-3 :tool-1 :tool-2 :tool-4))
      (loop :for (name . text) :in texts
            :do (is (string= text (tool-text path name)) "~s keeps its text" name))
      (let ((after (file-text path))
            (start (search "(fx \"Hammer\"" before))
            (end (search "(fx \"Pliers\"" before)))
        (is (string= (subseq before 0 start) (subseq after 0 start)))
        (is (string= (subseq before (+ end (length (cdr (assoc :tool-4 texts)))))
                     (subseq after (+ end (length (cdr (assoc :tool-4 texts))))))))
      (assert-that (view-tool-keys (catalog-view session)) (contains "tool3" "tool1" "tool2" "tool4")))))

(def-test a-move-to-the-end ()
  "A move with no place puts the tool at the end."
  (with-catalog-copy (path)
    (move-tool (make-session) "tool1" nil)
    (assert-that (tool-names path) (contains :tool-2 :tool-3 :tool-4 :tool-1))))

(def-test a-move-that-changes-nothing-writes-nothing ()
  "A move that leaves a tool where it is does not rewrite the file."
  (with-catalog-copy (path)
    (let ((written (file-write-date path)))
      (sleep 1.1)
      (assert-that (move-tool (make-session) "tool2" "tool2") (has-plist-entries :ok t))
      (assert-that (move-tool (make-session) "tool2" "tool3") (has-plist-entries :ok t))
      (is (= written (file-write-date path))))))

(def-test a-stale-move-is-annotated-and-changes-nothing ()
  "A move naming a tool no longer in the region leaves the file as it was,
   and the refreshed view says the list has changed; the next move that
   resolves clears it."
  (with-catalog-copy (path)
    (let ((session (make-session))
          (before (file-text path)))
      (assert-that (move-tool session "tool9" "tool1") (has-plist-entries :ok t))
      (assert-that (move-tool session "tool2" "tool9") (has-plist-entries :ok t))
      (is (string= before (file-text path)))
      (is (search "The list has changed" (catalog-view session)))
      (move-tool session "tool2" "tool1")
      (is (null (search "The list has changed" (catalog-view session)))))))

(def-test malformed-moves-are-refused ()
  "A move of a sequence the view does not hold, of an item that is not a
   string, or an action the catalog does not declare, is answered with an
   error, and changes nothing."
  (with-catalog-copy (path)
    (let ((session (make-session))
          (before (file-text path)))
      (assert-that (move-tool session "color1" nil :sequence "colors")
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (call-catalog session (envelope :action "reposition"
                                                   :args '(("sequence" . "tools") ("item" . 3)
                                                           ("before" . null))))
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (call-catalog session (envelope :action "explode"))
                   (has-plist-entries :error (has-type 'string)))
      (is (string= before (file-text path))))))

(def-test a-comment-between-tools-is-not-kept ()
  "The region is rewritten from its first form to its last, so that a
   comment between two tools is lost by a move, while one before the first
   is kept (SEED-0022's risk of comments inside a region)."
  (with-catalog-copy (path (format nil ":tools~%;; before~%(fx \"A\" (:name . :tool-1))~%;; between~%(fx \"B\" (:name . :tool-2))~%~%:colors~%(fx \"Red\" (:name . :color-1))~%"))
    (move-tool (make-session) "tool2" "tool1")
    (assert-that (tool-names path) (contains :tool-2 :tool-1))
    (is (search ";; before" (file-text path)))
    (is (null (search ";; between" (file-text path))))))

(def-test the-working-copy-is-made-once-and-kept ()
  "The catalog the branch writes is a copy of the tracked one, made when
   first needed and kept afterwards, so that moves never change the tracked
   file."
  (uiop:with-temporary-file (:pathname directory :keep nil)
    (let ((target (merge-pathnames "seed/catalog.lisp"
                                   (uiop:ensure-directory-pathname (format nil "~a.d" (namestring directory))))))
      (unwind-protect
           (progn
             (seed.branch.demo.access::ensure-catalog-copy (tracked-catalog) target)
             (is (string= (file-text (tracked-catalog)) (file-text target)))
             (with-open-file (out target :direction :output :if-exists :supersede)
               (write-string ":tools" out))
             (seed.branch.demo.access::ensure-catalog-copy (tracked-catalog) target)
             (is (string= ":tools" (file-text target))))
        (uiop:delete-directory-tree (uiop:pathname-directory-pathname
                                     (uiop:pathname-parent-directory-pathname target))
                                    :validate t :if-does-not-exist :ignore)))))
