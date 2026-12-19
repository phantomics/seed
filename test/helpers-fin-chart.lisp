;;;; test/helpers-fin-chart.lisp
;;;;
;;;; Shared test infrastructure for abcd: the suite hierarchy, an analysis
;;;; in a directory of its own, and the test runners.

(in-package #:seed.fin-chart.test)

;;; -----------------------------------------------------------------------
;;; Suite hierarchy
;;; -----------------------------------------------------------------------

(def-suite fin-chart :description "All tests of abcd, Seed's financial chart tool")

(def-suite fc-analyses :in fin-chart
  :description "Analyses as data: read and written through Philo, nothing run")

(def-suite fc-chart :in fin-chart
  :description "abcd's chart: its pane, its data, and the portal's client holding its assets")

(def-suite fc-figures :in fin-chart
  :description "abcd's figures: their list, the selected figure's form, its drafts, and Save")

(def-suite fc-nav :in fin-chart
  :description "abcd's list of analyses: its rows, keyed by record, choosing, and creating an analysis")

;;; -----------------------------------------------------------------------
;;; Fixtures
;;; -----------------------------------------------------------------------

(defparameter +bars+
  '("Date,Open,Close,High,Low"
    "2011-12-06,392.54,390.95,394.63,389.38"
    "2011-12-07,389.93,389.09,390.94,386.76"
    "2011-12-08,391.45,390.66,395.50,390.23")
  "The lines of a small series of bars, at two places.")

(defun write-lines (path lines)
  "Write LINES to the file PATH, replacing it."
  (with-open-file (out path :direction :output :if-exists :supersede :external-format :utf-8)
    (format out "~{~a~%~}" lines)))

(defun file-text (path)
  "The text of the file PATH."
  (uiop:read-file-string path))

(defmacro with-analysis ((directory &rest lines) &body body)
  "Run BODY with DIRECTORY bound to a fresh directory holding an analysis
   whose file is LINES, and a file of bars, price.csv; delete the directory
   after, however BODY ends."
  `(let ((,directory (uiop:ensure-directory-pathname
                      (merge-pathnames (format nil "seed-fin-chart-test-~36r" (random (expt 36 8)
                                                                                     (make-random-state t)))
                                       (uiop:temporary-directory)))))
     (ensure-directories-exist ,directory)
     (unwind-protect
          (progn (write-lines (analysis-file ,directory) (list ,@lines))
                 (write-lines (merge-pathnames "price.csv" ,directory) +bars+)
                 ,@body)
       (uiop:delete-directory-tree ,directory :validate t :if-does-not-exist :ignore))))

(defun blind-lines (lines)
  "LINES, the lines of an analysis's file, with its properties saying it is
   viewed blind."
  (mapcar (lambda (line)
            (if (search ":precision 2)" line)
                (concatenate 'string (subseq line 0 (1- (length line))) " :blind t)")
                line))
          lines))

(defparameter +analysis-lines+
  '(";;;; An analysis, for a test."
    ""
    ":properties"
    "(:name \"Test\" :description \"For a test.\" :precision 2)"
    ""
    ":series"
    "\"price.csv\""
    ""
    ":figures"
    "(:trend-line :id \"f1\" :anchors ((\"2011-12-06\" 389.38) (\"2011-12-08\" 395.5)) :extend :none)"
    ";; The second figure."
    "(:note :id \"n1\" :anchors ((\"2011-12-07\" 390)) :text \"Look\")")
  "The lines of an analysis's file, with a comment among its figures.")

(defmacro with-clean-analyses ((&rest analyses) &body body)
  "Run BODY with the directory of analyses bound to a fresh one holding
   ANALYSES, each a form giving the lines of an analysis's file, in directories named
   analysis-1, analysis-2 and so on, each with the file of bars price.csv;
   delete the directory after, however BODY ends."
  (let ((root (gensym "ROOT")))
    `(let* ((,root (uiop:ensure-directory-pathname
                    (merge-pathnames (format nil "seed-fin-chart-test-~36r" (random (expt 36 8)
                                                                                  (make-random-state t)))
                                     (uiop:temporary-directory))))
            (*analyses-directory* ,root))
       (unwind-protect
            (progn (loop :for lines :in (list ,@analyses)
                         :for index :from 1
                         :do (let ((directory (merge-pathnames (format nil "analysis-~d/" index) ,root)))
                               (ensure-directories-exist directory)
                               (write-lines (analysis-file directory) lines)
                               (write-lines (merge-pathnames "price.csv" directory) +bars+)))
                   ,@body)
         (uiop:delete-directory-tree ,root :validate t :if-does-not-exist :ignore)))))

;;; -----------------------------------------------------------------------
;;; Sessions and branches
;;; -----------------------------------------------------------------------

(defun make-session ()
  "A stand-in for a session's state function, of (system key &rest value),
   holding a web medium as the portal's session does."
  (let ((store (make-hash-table :test #'equal)))
    (setf (gethash (list nil :medium) store)
          (make-instance 'seed.modulate::uim-web :portal :portal.demo1))
    (lambda (system key &rest value)
      (if value
          (setf (gethash (list system key) store) (first value))
          (gethash (list system key) store)))))

(defun analysis-directory-named (name)
  "The directory of analyses' subdirectory NAME."
  (merge-pathnames (format nil "~a/" name) *analyses-directory*))

(defun choose-analysis (session name)
  "Choose the analysis in the directory NAME, by its record, as the list of
   analyses does."
  (funcall session :abcd :analysis (analysis-record (analysis-directory-named name))))

(defun call-nav (session input)
  "Call abcd's list of analyses, as the portal does, with SESSION and INPUT:
   a JSON string as /contact/ posts it, or a plist."
  (seed.branch.abcd::grow :abcd :nav session input))

(defun nav-view (session)
  "The list of analyses for SESSION, as the branch renders it: HTML."
  (call-nav session '(:system "ABCD")))

(defun call-figures (session input)
  "Call abcd's figures' branch, as the portal does, with SESSION and INPUT:
   a JSON string as /contact/ posts it, or a plist."
  (seed.branch.abcd::grow :abcd :chentity session input))

(defun figures-view (session)
  "The figures' view for SESSION, as the branch renders it: HTML."
  (call-figures session '(:system "ABCD")))

(defun envelope (&key action args collection fields drafts record)
  "The JSON text of an envelope, as the client's dispatcher posts it.  ARGS,
   FIELDS and DRAFTS are alists of (name . value), a list value written as a
   vector; RECORD, when given, is the record it names its drafts as
   belonging to (SEED-D136)."
  (flet ((object (alist)
           (let ((table (make-hash-table :test #'equal)))
             (loop :for (k . v) :in alist :do (setf (gethash k table) v))
             table)))
    (let ((table (make-hash-table :test #'equal)))
      (setf (gethash "action" table)     (or action 'null)
            (gethash "args" table)       (object args)
            (gethash "target" table)     'null
            (gethash "collection" table) (or collection 'null)
            (gethash "fields" table)     (object fields)
            (gethash "drafts" table)     (object drafts)
            (gethash "record" table)     (or record 'null)
            (gethash "focus" table)      'null
            (gethash "state" table)      (object nil))
      (com.inuoe.jzon:stringify table))))

(defun select-figure (session id)
  "Select the figure ID for the form, as its control in the list does."
  (call-figures session (envelope :action "select" :args (list (cons "id" id)))))

(defun figure-drafts (session)
  "The figures' branch's drafts in SESSION."
  (getf (getf (funcall session :abcd :seed-reported) :chentity) :drafts))

(defun figure-errors (session)
  "The figures' branch's reported errors in SESSION."
  (getf (getf (funcall session :abcd :seed-reported) :chentity) :errors))

(defun stored-figure (id)
  "The stored form of the figure ID of the first analysis in the directory
   of analyses, read again from its file."
  (figure-form (find-figure (read-analysis (first (uiop:subdirectories *analyses-directory*))) id)))

;;; -----------------------------------------------------------------------
;;; Test runners
;;; -----------------------------------------------------------------------

(defun run-all-tests ()
  "Run every test of abcd.  Returns T if all pass."
  (let ((results (fiveam:run 'fin-chart)))
    (fiveam:explain! results)
    (fiveam:results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite name (keyword, string, or symbol) to the interned symbol
   naming a suite; signal an error if it names none, rather than running
   nothing and reporting success."
  (let ((symbol (etypecase name
                  (keyword (find-symbol (symbol-name name) :seed.fin-chart.test))
                  (string (find-symbol (string-upcase name) :seed.fin-chart.test))
                  (symbol name))))
    (if (and symbol (fiveam:get-test symbol))
        symbol
        (error "No suite of seed.fin-chart.test is named ~s." name))))

(defun run-suite (suite-name)
  "Run a single named suite.  Accepts a keyword, string, or symbol."
  (run! (%resolve-suite-name suite-name)))
