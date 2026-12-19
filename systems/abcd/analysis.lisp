;;;; analysis.lisp
;;;;
;;;; Analyses as data (SEED-D135).  Each analysis is a directory under
;;;; analyses/ holding its bars and its file, analysis.lisp: keyed forms of
;;;; plain data — its properties, among them the precision of its prices;
;;;; the path of its series of bars, relative to the analysis; and its
;;;; figures, one form each, as seed.app.fin-chart stores them.  The file is
;;;; read and written through Philo, which reads with *READ-EVAL* false, so
;;;; nothing in it is run.  Numbers are read and printed with double floats
;;;; as the default, so that a decimal reads as the number it writes and
;;;; prints as it was written (SEED-DRAFT-fin-chart-log-D2).  An analysis
;;;; whose properties say :blind t is viewed blind (SEED-D140): its file
;;;; keeps its real times, and the chart is shown counts of bars.

(defpackage #:abcd.analysis
  (:use #:cl)
  (:documentation "abcd's analyses as data: read and written through Philo (SEED-D135).")
  (:import-from #:seed.generate #:philo #:philo-append)
  (:import-from #:seed.app.fin-chart #:read-figure #:figure-form #:figure-id #:figure-precision
                #:read-bars #:figure-error #:figure-error-message
                #:series-error #:series-error-message
                #:count-time #:timestamp-count)
  (:export #:*analyses-directory*
           #:analysis
           #:analysis-directory
           #:analysis-name
           #:analysis-description
           #:analysis-precision
           #:analysis-series
           #:analysis-figures
           #:analysis-blind
           #:analysis-error
           #:analysis-error-message
           #:analysis-file
           #:analysis-directories
           #:analysis-record
           #:find-analysis-directory
           #:analysis-slug
           #:create-analysis
           #:read-analysis-properties
           #:read-analysis
           #:analysis-bars
           #:find-figure
           #:write-figure
           #:remove-figure
           #:analysis-time))

(in-package #:abcd.analysis)

(defvar *analyses-directory* (asdf:system-relative-pathname :abcd "analyses/")
  "The directory holding abcd's analyses, one directory each.")

(define-condition analysis-error (error)
  ((message :initarg :message :reader analysis-error-message))
  (:report (lambda (condition stream)
             (write-string (analysis-error-message condition) stream)))
  (:documentation "Signalled when an analysis cannot be read or written."))

(defun analysis-error (control &rest arguments)
  (error 'analysis-error :message (apply #'format nil control arguments)))

(defmacro with-decimals (&body body)
  "Run BODY reading and printing numbers as an analysis's file writes them:
   decimals as double floats, each form printed on a line of its own."
  `(let ((*read-default-float-format* 'double-float)
         (*print-pretty* nil))
     ,@body))

(defstruct analysis
  "An analysis read from its file: its directory, its name and description,
   the precision of its prices in decimal places, the path of its series of
   bars relative to its directory, if it has one, its figures, and whether
   it is viewed blind."
  (directory nil :read-only t)
  (name "" :read-only t)
  (description "" :read-only t)
  (precision nil :read-only t)
  (series nil :read-only t)
  (figures nil :read-only t)
  (blind nil :read-only t))

(defun analysis-file (directory)
  "The file of the analysis in DIRECTORY."
  (merge-pathnames "analysis.lisp" (uiop:ensure-directory-pathname directory)))

(defun analysis-directories (&optional (root *analyses-directory*))
  "The directories under ROOT that hold an analysis, ordered by name."
  (sort (remove-if-not (lambda (directory) (probe-file (analysis-file directory)))
                       (uiop:subdirectories root))
        #'string< :key #'namestring))

(defun analysis-record (directory)
  "The record naming the analysis in DIRECTORY to the page: the first ten
   hexadecimal digits of the SHA-256 digest of its directory's name, which
   is stable, unlike its place among the analyses, and says nothing of a
   blind analysis's asset, which its name may (SEED-D140)."
  (subseq (ironclad:byte-array-to-hex-string
           (ironclad:digest-sequence :sha256 (babel:string-to-octets
                                              (first (last (pathname-directory
                                                            (uiop:ensure-directory-pathname directory))))
                                              :encoding :utf-8)))
          0 10))

(defun find-analysis-directory (record &optional (root *analyses-directory*))
  "The directory under ROOT holding the analysis whose record is RECORD, or
   NIL."
  (and (stringp record)
       (find record (analysis-directories root) :key #'analysis-record :test #'string=)))

(defun analysis-slug (name)
  "The name of a directory for an analysis named NAME: its letters and
   digits in lower case, each run of anything else a hyphen, as
   eurcad-proto for EURCAD Proto; analysis if it has none."
  (let ((slug (string-trim "-" (with-output-to-string (out)
                                 (let ((gap nil))
                                   (loop :for char :across name
                                         :do (if (and (alphanumericp char) (< (char-code char) 128))
                                                 (progn (when gap (write-char #\- out))
                                                        (setf gap nil)
                                                        (write-char (char-downcase char) out))
                                                 (setf gap t))))))))
    (if (zerop (length slug)) "analysis" slug)))

(defun create-analysis (name &key (description "") blind (root *analyses-directory*)
                               (template (asdf:system-relative-pathname :abcd "template/")))
  "Create an analysis named NAME, with DESCRIPTION, viewed BLIND if true,
   in a new directory under ROOT named from its name — its ANALYSIS-SLUG,
   with -2, -3 and so on after it if that is taken — from the file of
   TEMPLATE, an analysis without series or figures, its properties written
   through Philo as data, so that nothing a name holds is read as code.
   Return the new directory."
  (unless (and (stringp name) (plusp (length (string-trim " " name))))
    (analysis-error "An analysis needs a name."))
  (unless (stringp description)
    (analysis-error "The description of an analysis is text, not ~s." description))
  (let* ((slug (analysis-slug name))
         (directory (loop :for count :from 1
                          :for candidate := (merge-pathnames (if (= count 1)
                                                                 (format nil "~a/" slug)
                                                                 (format nil "~a-~d/" slug count))
                                                             (uiop:ensure-directory-pathname root))
                          :unless (probe-file candidate) :return candidate))
         (path (analysis-file directory)))
    (ensure-directories-exist directory)
    (uiop:copy-file (analysis-file template) path)
    (with-decimals
      (setf (philo path :properties)
            (append (list :name (string-trim " " name) :description description)
                    (and blind (list :blind t)))))
    directory))

(defun read-analysis-properties (directory)
  "The properties of the analysis in DIRECTORY, a plist of keywords and
   values: its :name, :description and :precision."
  (let ((path (analysis-file directory)))
    (unless (probe-file path)
      (analysis-error "~a holds no analysis." directory))
    (let ((properties (with-decimals (philo path :properties))))
      (unless (and (listp properties) (evenp (length properties))
                   (loop :for key :in properties :by #'cddr :always (keywordp key)))
        (analysis-error "The analysis in ~a states its properties as ~s, not as keywords and values."
                        directory properties))
      properties)))

(defun read-analysis (directory)
  "The analysis in DIRECTORY, read from its file as data: its properties,
   the path of its series, and its figures, each checked against its
   definition at the analysis's precision.  The precision is the one its
   properties state, or else the one its series' prices are written to.
   Signal an ANALYSIS-ERROR for a file that cannot be read so, naming the
   analysis."
  (let* ((path (analysis-file directory))
         (properties (read-analysis-properties directory))
         (name (getf properties :name ""))
         (series (with-decimals (philo path :series)))
         (forms (with-decimals (philo path :figures :region t))))
    (unless (stringp name)
      (analysis-error "The analysis in ~a has the name ~s, not text." directory name))
    (unless (member (getf properties :blind) '(nil t))
      (analysis-error "The analysis ~s has :blind ~s, not t or nil." name (getf properties :blind)))
    (unless (or (null series) (stringp series))
      (analysis-error "The analysis ~s has the series ~s, not the path of a file of bars." name series))
    (let ((precision (or (getf properties :precision)
                         (and series (nth-value 1 (read-series directory series name))))))
      (unless (or (null precision) (and (integerp precision) (<= 0 precision)))
        (analysis-error "The analysis ~s has the precision ~s, not a number of decimal places."
                        name precision))
      (when (and forms (null precision))
        (analysis-error "The analysis ~s has figures, but states no precision and has no series to find it in."
                        name))
      (let ((figures (handler-case (mapcar (lambda (form) (read-figure form :precision precision))
                                           forms)
                       (figure-error (condition)
                         (analysis-error "In the analysis ~s: ~a" name (figure-error-message condition))))))
        (loop :for (figure . rest) :on figures
              :when (find (figure-id figure) rest :key #'figure-id :test #'string=)
                :do (analysis-error "The analysis ~s has two figures with the identifier ~s."
                                    name (figure-id figure)))
        (make-analysis :directory (uiop:ensure-directory-pathname directory)
                       :name name
                       :description (getf properties :description "")
                       :precision precision
                       :series series
                       :figures figures
                       :blind (getf properties :blind))))))

(defun read-series (directory series name &optional precision)
  "The bars of the file SERIES, relative to DIRECTORY, and their precision,
   as READ-BARS gives them, for the analysis NAME."
  (let ((path (merge-pathnames series (uiop:ensure-directory-pathname directory))))
    (unless (probe-file path)
      (analysis-error "The analysis ~s has the series ~s, which is not a file." name series))
    (handler-case (read-bars path :precision precision)
      (series-error (condition)
        (analysis-error "In the series of the analysis ~s: ~a" name (series-error-message condition))))))

(defun analysis-bars (analysis)
  "The bars of ANALYSIS's series, at its precision, as a vector ordered by
   time: none, if it has no series."
  (if (analysis-series analysis)
      (values (read-series (analysis-directory analysis) (analysis-series analysis)
                           (analysis-name analysis) (analysis-precision analysis)))
      (vector)))

(defun find-figure (analysis id)
  "The figure of ANALYSIS whose identifier is ID, or NIL."
  (find id (analysis-figures analysis) :key #'figure-id :test #'equal))

(defun stored-figure-forms (analysis)
  "The forms of ANALYSIS's figures as its file now holds them."
  (with-decimals (philo (analysis-file (analysis-directory analysis)) :figures :region t)))

(defun write-figure (analysis figure)
  "Write FIGURE into ANALYSIS's file, in place of the figure with its
   identifier, or after the last figure if it has none, and return the
   analysis read again.  The rest of the file is kept as it was."
  (unless (eql (figure-precision figure) (analysis-precision analysis))
    (analysis-error "The figure ~s is at a precision of ~d, where the analysis ~s is at ~d."
                    (figure-id figure) (figure-precision figure)
                    (analysis-name analysis) (analysis-precision analysis)))
  (let* ((path (analysis-file (analysis-directory analysis)))
         (position (position (figure-id figure) (stored-figure-forms analysis)
                             :key (lambda (form) (getf (rest form) :id)) :test #'equal)))
    (unless (with-decimals
              (if position
                  (setf (philo path :figures :offset position) (figure-form figure))
                  (philo-append path :figures (figure-form figure))))
      (analysis-error "The file of the analysis ~s has no :figures to write into."
                      (analysis-name analysis)))
    (read-analysis (analysis-directory analysis))))

(defun remove-figure (analysis id)
  "Remove the figure whose identifier is ID from ANALYSIS's file, and return
   the analysis read again.  The rest of the file is kept as it was."
  (let* ((path (analysis-file (analysis-directory analysis)))
         (forms (stored-figure-forms analysis))
         (position (position id forms :key (lambda (form) (getf (rest form) :id)) :test #'equal)))
    (unless position
      (analysis-error "The analysis ~s has no figure with the identifier ~s."
                      (analysis-name analysis) id))
    (with-decimals
      (setf (philo path :figures :range (list 0 (length forms)))
            (append (subseq forms 0 position) (subseq forms (1+ position)))))
    (read-analysis (analysis-directory analysis))))

(defun analysis-time (analysis timestamp)
  "The time, in milliseconds, a TIMESTAMP the chart of ANALYSIS reports
   stands for: for a blind analysis, a synthetic timestamp, converted back to
   the real time of its count of bars, to the nearest millisecond
   (SEED-D140); for any other, the timestamp itself."
  (if (analysis-blind analysis)
      (round (count-time (analysis-bars analysis) (timestamp-count timestamp)))
      (round timestamp)))
