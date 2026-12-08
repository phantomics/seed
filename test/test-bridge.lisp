;;;; test/test-bridge.lisp
;;;;
;;;; Tests of the Classic→fx bridge (SEED-DRAFT-classiccms-D19 to
;;;; SEED-DRAFT-classiccms-D21): finding a panel's lens, and generating one
;;;; field for each of its properties from the slot's metadata, the lens's
;;;; display mode and whether the branch can write the slot.

(in-package #:seed.bridge.classic.test)

;;; =======================================================================
;;; Finding the lens
;;; =======================================================================

(in-suite bridge-lens)

(def-test theme-lens-preferred ()
  "A theme's lens for the class and purpose is used rather than the
   branch's own."
  (let ((theme (lens 'headline))
        (default (lens 'keywords)))
    (is (eq theme (panel-lens 'test-work :metadata
                              :theme-lenses (list (cons '(test-work . :metadata) theme))
                              :default default)))))

(def-test theme-lens-for-a-superclass ()
  "A theme's lens for a superclass applies to its subclasses, as Classic's
   find-lens finds it."
  (let ((theme (lens 'headline)))
    (is (eq theme (panel-lens 'test-article :metadata
                              :theme-lenses (list (cons '(test-work . :metadata) theme)))))))

(def-test default-lens-without-a-theme-lens ()
  "Without a theme's lens for the class and purpose, the branch's own lens
   is used — for its class or a subclass."
  (let ((default (lens 'keywords))
        (other-purpose (list :class 'test-work :purpose :label :properties '(headline))))
    (is (eq default (panel-lens 'test-work :metadata :default default)))
    (is (eq default (panel-lens 'test-article :metadata :default default
                                :theme-lenses (list (cons '(test-work . :label) other-purpose)))))))

(def-test default-lens-must-fit ()
  "The branch's own lens is not used for a class it does not describe, or
   for another purpose."
  (let ((default (lens 'keywords)))
    (is (null (panel-lens 'test-other :metadata :default default)))
    (is (null (panel-lens 'test-work :label :default default)))
    (is (null (panel-lens 'test-work :metadata)))))

;;; =======================================================================
;;; Generating fields
;;; =======================================================================

(in-suite bridge-fields)

(def-test one-field-per-property-in-order ()
  "The bridge generates one field for each of the lens's properties, in the
   lens's order, each named after its slot."
  (let ((fields (generated '(author headline (keywords :display :list)) (test-article))))
    (is (equal '(:author :headline :keywords) (mapcar #'mfn-name fields)))))

(def-test text-slot ()
  "A text slot is an :entering field when the branch can write it, and an
   :observing value otherwise."
  (let* ((article (test-article :headline "Hello"))
         (written (first (generated '(headline) article :writable '(headline))))
         (observed (first (generated '(headline) article))))
    (is (member :entering (mfn-by written)))
    (is (equal "Hello" (mfn-value written)))
    (is (member :observing (mfn-by observed)))
    (is (equal "Hello" (mfn-value observed)))))

(def-test list-slot ()
  "A slot whose type is a list is a list field that can gain and lose items
   when the branch can write it, and the list, observed, otherwise."
  (let* ((article (test-article :keywords '("news" "lisp")))
         (written (first (generated '(keywords) article :writable '(keywords))))
         (observed (first (generated '(keywords) article))))
    (is (typep written 'mfn-sequence))
    (is (subsetp '(:extending :reducing) (mfn-by written)))
    (is (equal '("news" "lisp") (mapcar #'mfn-value (mfn-members written))))
    (is (typep observed 'mfn-atom))
    (is (member :observing (mfn-by observed)))
    (is (equal "news, lisp" (mfn-value observed)))))

(def-test list-by-display-mode ()
  "A slot the lens displays as a list is a list field, whatever its type."
  (let ((field (first (generated '((subjects :display :list)) (test-article :subjects '("a"))
                                 :writable '(subjects)))))
    (is (typep field 'mfn-sequence))
    (is (member :extending (mfn-by field)))))

(def-test date-slot ()
  "A date is observed, formatted as a date, with the AS role :date; the
   bridge has no field for writing one."
  (let* ((created (local-time:encode-timestamp 0 0 0 9 21 11 2026))
         (field (first (generated '((date-created :display :date))
                                  (test-article :date-created created)))))
    (is (member :observing (mfn-by field)))
    (is (member :date (mfn-as field)))
    (is (equal "2026-11-21" (mfn-value field)))
    (signals bridge-error
      (generated '(date-created) (test-article :date-created created)
                 :writable '(date-created)))))

(def-test relation-and-derived-slots ()
  "A relation and a derived slot are observed; the bridge has no field for
   writing either."
  (let* ((article (test-article :author "Ada" :word-count 120))
         (fields (generated '(author word-count) article)))
    (is (equal "Ada" (mfn-value (field-named fields :author))))
    (is (equal "120" (mfn-value (field-named fields :word-count))))
    (is (every (lambda (f) (member :observing (mfn-by f))) fields))
    (signals bridge-error (generated '(author) article :writable '(author)))
    (signals bridge-error (generated '(word-count) article :writable '(word-count)))))

(def-test blob-slot ()
  "A blob with a format is a text editor in that format when the branch can
   write it, and its text, observed, otherwise."
  (let* ((article (test-article :body "*Hi*"))
         (written (first (generated '(body) article :writable '(body))))
         (observed (first (generated '(body) article))))
    (is (member :provision-text (mfn-by written)))
    (is (member :markdown (mfn-as written)))
    (is (equal "*Hi*" (mfn-value written)))
    (is (member :observing (mfn-by observed)))
    (is (equal "*Hi*" (mfn-value observed)))))

(def-test field-labels ()
  "A field is labelled with the branch's label for its slot, or else with
   the slot's name made readable."
  (let ((fields (generated '(keywords date-created) (test-article)
                           :labels '((keywords . "Categories")))))
    (is (equal "Categories" (mfn-label (field-named fields :keywords))))
    (is (equal "Date created" (mfn-label (field-named fields :date-created))))))

(def-test slot-without-a-value-is-empty ()
  "A slot without a value, or unbound, is shown empty."
  (let ((fields (generated '(author summary (keywords :display :list)) (test-article)
                           :writable '(summary keywords))))
    (is (equal "" (mfn-value (field-named fields :author))))
    (is (equal "" (mfn-value (field-named fields :summary))))
    (is (null (mfn-members (field-named fields :keywords))))))

(def-test without-an-instance ()
  "Without an instance, as when creating one, only the writable slots are
   generated, empty."
  (let ((fields (generated '((keywords :display :list) author headline) nil
                           :writable '(keywords headline))))
    (is (equal '(:keywords :headline) (mapcar #'mfn-name fields)))
    (is (typep (first fields) 'mfn-sequence))
    (is (null (mfn-members (first fields))))
    (is (equal "" (mfn-value (second fields))))))

(def-test property-naming-no-slot-signals ()
  "A lens property naming no slot of the class is an error, not a field
   silently missing."
  (signals bridge-error (generated '(headline no-such-slot) (test-article)))
  (signals bridge-error (generated '(:headline) (test-article))))

(def-test instance-of-another-class-signals ()
  "An instance that is not of the lens's class is an error."
  (signals bridge-error (generated '(headline) (make-instance 'test-other))))

(def-test fields-in-a-collection ()
  "Placed in a collection, the writable fields are its fields and the
   observed ones are not; the list field renders its items."
  (let* ((collection (construct '(:by :collecting :name :meta :record 3)
                                (generated '((keywords :display :list) headline author)
                                           (test-article :keywords '("news") :author "Ada")
                                           :writable '(keywords headline))))
         (fields (view-fields collection))
         (tree (render collection)))
    (is (equal '(:keywords :headline) (mapcar (lambda (f) (getf f :name)) fields)))
    (is (search "Ada" (format nil "~s" tree)))
    (is (search "data-seed-item" (string-downcase (format nil "~s" tree))))))

(def-test run-suite-rejects-unknown-names (:suite bridge)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
