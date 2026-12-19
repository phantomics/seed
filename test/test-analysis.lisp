;;;; test/test-analysis.lisp
;;;;
;;;; Tests of analyses as data (SEED-D135): an analysis's file read through
;;;; Philo as keyed forms of plain data, its figures checked at its
;;;; precision, its bars read from its series, and figures written into it
;;;; and removed, the rest of the file kept; nothing in it is run.
;;;;
;;;; Isolated: each test that writes works on an analysis in a fresh
;;;; directory of its own, which WITH-ANALYSIS deletes; the prototypes and
;;;; the template are only read.

(in-package #:seed.fin-chart.test)

(in-suite fc-analyses)

(defvar *ran* nil
  "Set by a form that should never be run.")

(def-test the-prototypes-are-read-as-data ()
  "Both prototype analyses are read from their files as data, with their
   series of bars at two places, the first with a trend line and a price
   retracement over its bars' low and high, the second, viewed blind, with a
   trend line."
  (let ((eurcad (read-analysis (merge-pathnames "eurcad-proto/" *analyses-directory*)))
        (usdjpy (read-analysis (merge-pathnames "usdjpy-proto/" *analyses-directory*))))
    (assert-that eurcad (has-accessors 'analysis-name "EURCAD Proto"
                                       'analysis-precision 2
                                       'analysis-series "price.csv"
                                       'analysis-blind nil))
    (assert-that (mapcar #'figure-id (analysis-figures eurcad)) (contains "f1" "f2"))
    (assert-that (mapcar (lambda (figure) (definition-name (figure-definition figure)))
                         (analysis-figures eurcad))
                 (contains :trend-line :price-retracement))
    (is (= 48 (length (analysis-bars eurcad))))
    (is (= 39254 (bar-open (aref (analysis-bars eurcad) 0))))
    (assert-that usdjpy (has-accessors 'analysis-name "USDJPY Proto" 'analysis-blind t))
    (assert-that (mapcar #'figure-id (analysis-figures usdjpy)) (contains "f1"))
    (is (= 48 (length (analysis-bars usdjpy))))))

(def-test the-analyses-are-found-in-their-directory ()
  "abcd's analyses are the directories under its analyses directory that
   hold an analysis's file."
  (assert-that (mapcar (lambda (directory) (first (last (pathname-directory directory))))
                       (analysis-directories))
               (contains "eurcad-proto" "usdjpy-proto")))

(def-test the-template-is-an-analysis-without-series-or-figures ()
  "The template of new analyses is an analysis of the same form, with an
   empty name, no series and no figures."
  (let ((template (read-analysis (asdf:system-relative-pathname :abcd "template/"))))
    (assert-that template (has-accessors 'analysis-series nil 'analysis-figures nil
                                         'analysis-precision nil))
    (is (= 0 (length (analysis-bars template))))))

(def-test an-analysis-is-read-from-its-file ()
  "An analysis is read as its properties, the path of its series, and its
   figures, checked at its precision, which its bars are read at too."
  (with-analysis (directory . #.+analysis-lines+)
    (let ((analysis (read-analysis directory)))
      (assert-that analysis (has-accessors 'analysis-name "Test"
                                           'analysis-description "For a test."
                                           'analysis-precision 2
                                           'analysis-series "price.csv"))
      (assert-that (mapcar #'figure-anchors (analysis-figures analysis))
                   (contains (list (list (parse-time "2011-12-06") 38938)
                                   (list (parse-time "2011-12-08") 39550))
                             (list (list (parse-time "2011-12-07") 39000))))
      (assert-that (map 'list #'bar-close (analysis-bars analysis)) (contains 39095 38909 39066)))))

(def-test an-unstated-precision-is-found-in-the-series ()
  "An analysis whose properties state no precision takes the one its
   series' prices are written to."
  (with-analysis (directory ":properties" "(:name \"Test\")" ":series" "\"price.csv\""
                            ":figures" "(:note :id \"n1\" :anchors ((\"2011-12-07\" 390.5)) :text \"\")")
    (let ((analysis (read-analysis directory)))
      (is (= 2 (analysis-precision analysis)))
      (assert-that (mapcar #'second (figure-anchors (first (analysis-figures analysis))))
                   (contains 39050)))))

(def-test nothing-in-an-analysis-is-run ()
  "An analysis's file is read as data: a form that would run code when read
   is refused, and is not run."
  (setf *ran* nil)
  (with-analysis (directory ":properties"
                            "#.(setf seed.fin-chart.test::*ran* t)"
                            ":figures")
    (signals error (read-analysis directory))
    (is-false *ran*)))

(def-test a-figure-written-replaces-its-namesake ()
  "A figure written into an analysis replaces the figure with its
   identifier, in place, and the rest of the file — its properties, its
   other figures, and its comments — is kept as it was."
  (with-analysis (directory . #.+analysis-lines+)
    (let* ((analysis (read-analysis directory))
           (moved (read-figure '(:trend-line :id "f1"
                                 :anchors (("2011-12-06" 389.38) ("2011-12-08" 396.25)) :extend :right)
                               :precision 2))
           (written (write-figure analysis moved))
           (text (file-text (analysis-file directory))))
      (assert-that (mapcar #'figure-id (analysis-figures written)) (contains "f1" "n1"))
      (is (equal (figure-form moved) (figure-form (find-figure written "f1"))))
      (is-true (search ";; The second figure." text))
      (is-true (search ";;;; An analysis, for a test." text))
      (is-true (search "(:name \"Test\" :description \"For a test.\" :precision 2)" text)))))

(def-test a-new-figure-is-written-after-the-last ()
  "A figure written with an identifier the analysis does not have is added
   after its last figure."
  (with-analysis (directory . #.+analysis-lines+)
    (let ((written (write-figure (read-analysis directory)
                                 (read-figure '(:price-retracement :id "r1"
                                                :anchors (("2011-12-06" 389.38) ("2011-12-08" 395.5)))
                                              :precision 2))))
      (assert-that (mapcar #'figure-id (analysis-figures written)) (contains "f1" "n1" "r1")))))

(def-test figures-are-written-in-readable-decimals ()
  "A figure is written with its values and ratios as the decimals they
   are, not as floats of a format, and reads back as it was written."
  (with-analysis (directory . #.+analysis-lines+)
    (write-figure (read-analysis directory)
                  (read-figure '(:price-retracement :id "r1"
                                 :anchors (("2011-12-06" 389.38) ("2011-12-08" 395.5))
                                 :levels (0 38.2 61.8 100))
                               :precision 2))
    (let ((text (file-text (analysis-file directory))))
      (is-true (search "(\"2011-12-06\" 389.38)" text))
      (is-true (search ":levels (0 38.2 61.8 100)" text))
      (is-false (search "d0" text))
      (assert-that (figure-parameter (find-figure (read-analysis directory) "r1") :levels)
                   (contains 0 382/10 618/10 100)))))

(def-test a-figure-removed-leaves-the-rest ()
  "A figure removed from an analysis leaves its other figures; removing the
   last leaves none; and removing one it does not have is an error."
  (with-analysis (directory . #.+analysis-lines+)
    (let ((analysis (remove-figure (read-analysis directory) "f1")))
      (assert-that (mapcar #'figure-id (analysis-figures analysis)) (contains "n1"))
      (is (null (analysis-figures (remove-figure analysis "n1"))))
      (signals analysis-error (remove-figure (read-analysis directory) "n1")))))

(def-test a-figure-at-another-precision-is-not-written ()
  "A figure read at a precision other than its analysis's is not written
   into it."
  (with-analysis (directory . #.+analysis-lines+)
    (signals analysis-error
      (write-figure (read-analysis directory)
                    (read-figure '(:note :id "n2" :anchors (("2011-12-06" 390)) :text "")
                                 :precision 4)))))

(def-test what-cannot-be-read-is-refused-in-the-analysiss-terms ()
  "An analysis that cannot be read signals an ANALYSIS-ERROR: no file;
   properties not keywords and values; a :blind neither t nor nil; a series that is not a path, or not
   a file; figures with no precision to read them at; a figure that does
   not suit its definition, named with the analysis; and two figures with
   one identifier."
  (signals analysis-error (read-analysis (uiop:temporary-directory)))
  (dolist (lines '((":properties" "(:name)")
                   (":properties" "(:name \"T\")" ":series" "42")
                   (":properties" "(:name \"T\" :blind :yes)")
                   (":properties" "(:name \"T\")" ":series" "\"missing.csv\"")
                   (":properties" "(:name \"T\")" ":series" "nil"
                    ":figures" "(:note :id \"n1\" :anchors ((\"2011-12-07\" 390)) :text \"\")")
                   (":properties" "(:name \"T\" :precision 2)" ":series" "nil"
                    ":figures" "(:note :id \"n1\" :anchors ((\"2011-12-07\")) :text \"\")")
                   (":properties" "(:name \"T\" :precision 2)" ":series" "nil"
                    ":figures" "(:note :id \"n1\" :anchors ((\"2011-12-07\" 1)) :text \"\")"
                    "(:note :id \"n1\" :anchors ((\"2011-12-08\" 2)) :text \"\")")))
    (with-analysis (directory . nil)
      (write-lines (analysis-file directory) lines)
      (signals analysis-error (read-analysis directory))))
  (with-analysis (directory ":properties" "(:name \"Named\" :precision 2)" ":series" "nil"
                            ":figures" "(:trend-line :id \"f1\" :anchors ((\"2011-12-07\" 1)))")
    (let ((message (handler-case (progn (read-analysis directory) nil)
                     (analysis-error (condition) (princ-to-string condition)))))
      (is-true (search "In the analysis \"Named\"" message))
      (is-true (search "takes 2 (a, b)" message)))))

(def-test an-analysis-is-named-to-the-page-by-a-digest ()
  "An analysis is named to the page by its record, the first ten
   hexadecimal digits of the digest of its directory's name: stable, apart
   from every other analysis's, and saying nothing of the name; and its
   directory is found by it."
  (let* ((eurcad (merge-pathnames "eurcad-proto/" *analyses-directory*))
         (usdjpy (merge-pathnames "usdjpy-proto/" *analyses-directory*))
         (record (analysis-record usdjpy)))
    (is (= 10 (length record)))
    (is (every (lambda (char) (digit-char-p char 16)) record))
    (is (string= record (analysis-record (namestring usdjpy))))
    (is (string/= record (analysis-record eurcad)))
    (is (equal usdjpy (find-analysis-directory record)))
    (is (null (find-analysis-directory "0000000000")))
    (is (null (find-analysis-directory nil)))))

(def-test a-new-analysiss-directory-is-named-from-its-name ()
  "A new analysis's directory is named from its name: its letters and
   digits in lower case, each run of anything else a hyphen."
  (assert-that (mapcar #'analysis-slug '("EURCAD Proto" "A \"quoted\" (name)" "  -- " "Über 2"))
               (contains "eurcad-proto" "a-quoted-name" "analysis" "ber-2")))

(def-test an-analysis-is-created-as-data ()
  "An analysis is created in a directory named from its name, numbered if
   that is taken, from the template, its properties written as data: a
   name holding quotes and parentheses is kept as text, nothing in it read
   as code; a blind analysis says so; and one without a name is refused."
  (with-clean-analyses ()
    (let* ((first (create-analysis "GBP (test) \"one\"" :description "A test." :blind t))
           (second (create-analysis "GBP (test) \"one\"")))
      (is (string= "gbp-test-one" (first (last (pathname-directory first)))))
      (is (string= "gbp-test-one-2" (first (last (pathname-directory second)))))
      (assert-that (read-analysis first)
                   (has-accessors 'analysis-name "GBP (test) \"one\"" 'analysis-description "A test."
                                  'analysis-blind t 'analysis-series nil 'analysis-figures nil))
      (assert-that (read-analysis second) (has-accessors 'analysis-blind nil 'analysis-description ""))
      (signals analysis-error (create-analysis "   "))
      (is (= 2 (length (analysis-directories)))))))
