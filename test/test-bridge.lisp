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
    (assert-that (mapcar #'mfn-name fields) (contains :author :headline :keywords))))

(def-test text-slot ()
  "A text slot is an :entering field when the branch can write it, and an
   :observing value otherwise."
  (let* ((article (test-article :headline "Hello"))
         (written (first (generated '(headline) article :writable '(headline))))
         (observed (first (generated '(headline) article))))
    (assert-that written (has-accessors 'mfn-by (has-item :entering) 'mfn-value "Hello"))
    (assert-that observed (has-accessors 'mfn-by (has-item :observing) 'mfn-value "Hello"))))

(def-test list-slot ()
  "A slot whose type is a list is a list field that can gain and lose items
   when the branch can write it, and the list, observed, otherwise."
  (let* ((article (test-article :keywords '("news" "lisp")))
         (written (first (generated '(keywords) article :writable '(keywords))))
         (observed (first (generated '(keywords) article))))
    (assert-that written
                 (instance-of 'mfn-sequence
                              (has-accessors 'mfn-by (has-items :extending :reducing)
                                             'mfn-members (contains (has-accessors 'mfn-value "news")
                                                                    (has-accessors 'mfn-value "lisp")))))
    (assert-that observed
                 (instance-of 'mfn-atom
                              (has-accessors 'mfn-by (has-item :observing)
                                             'mfn-value "news, lisp")))))

(def-test list-by-display-mode ()
  "A slot the lens displays as a list is a list field, whatever its type."
  (let ((field (first (generated '((subjects :display :list)) (test-article :subjects '("a"))
                                 :writable '(subjects)))))
    (assert-that field (instance-of 'mfn-sequence (has-accessors 'mfn-by (has-item :extending))))))

(def-test list-sorted-by-the-lens ()
  "A list field whose lens property says :sorting can have its items
   reordered, besides gaining and losing them; one whose property does not
   cannot, and a list observed is not a field to sort."
  (let ((article (test-article :keywords '("news" "lisp"))))
    (assert-that (first (generated '((keywords :display :list :sorting t)) article
                                   :writable '(keywords)))
                 (has-accessors 'mfn-by (has-items :extending :reducing :sorting)))
    (is (null (member :sorting (mfn-by (first (generated '((keywords :display :list)) article
                                                         :writable '(keywords)))))))
    (assert-that (first (generated '((keywords :display :list :sorting t)) article))
                 (instance-of 'mfn-atom (has-accessors 'mfn-by (has-item :observing))))))

(def-test date-slot ()
  "A date is observed, formatted as a date, with the AS role :date; the
   bridge has no field for writing one."
  (let* ((created (local-time:encode-timestamp 0 0 0 9 21 11 2026))
         (field (first (generated '((date-created :display :date))
                                  (test-article :date-created created)))))
    (assert-that field (has-accessors 'mfn-by (has-item :observing)
                                      'mfn-as (has-item :date)
                                      'mfn-value "2026-11-21"))
    (signals bridge-error
      (generated '(date-created) (test-article :date-created created)
                 :writable '(date-created)))))

(def-test relation-and-derived-slots ()
  "A relation and a derived slot are observed; the bridge has no field for
   writing either."
  (let* ((article (test-article :author "Ada" :word-count 120))
         (fields (generated '(author word-count) article)))
    (assert-that fields
                 (has-items (has-accessors 'mfn-name :author 'mfn-value "Ada")
                            (has-accessors 'mfn-name :word-count 'mfn-value "120"))
                 (every-item (has-accessors 'mfn-by (has-item :observing))))
    (signals bridge-error (generated '(author) article :writable '(author)))
    (signals bridge-error (generated '(word-count) article :writable '(word-count)))))

(def-test blob-slot ()
  "A blob with a format is a text editor in that format when the branch can
   write it, and its text, observed, otherwise."
  (let* ((article (test-article :body "*Hi*"))
         (written (first (generated '(body) article :writable '(body))))
         (observed (first (generated '(body) article))))
    (assert-that written (has-accessors 'mfn-by (has-item :provision-text)
                                        'mfn-as (has-item :markdown)
                                        'mfn-value "*Hi*"))
    (assert-that observed (has-accessors 'mfn-by (has-item :observing) 'mfn-value "*Hi*"))))

(def-test field-labels ()
  "A field is labelled with the branch's label for its slot, or else with
   the slot's name made readable."
  (let ((fields (generated '(keywords date-created) (test-article)
                           :labels '((keywords . "Categories")))))
    (assert-that fields
                 (has-items (has-accessors 'mfn-name :keywords 'mfn-label "Categories")
                            (has-accessors 'mfn-name :date-created 'mfn-label "Date created")))))

(def-test slot-without-a-value-is-empty ()
  "A slot without a value, or unbound, is shown empty."
  (let ((fields (generated '(author summary (keywords :display :list)) (test-article)
                           :writable '(summary keywords))))
    (assert-that fields
                 (has-items (has-accessors 'mfn-name :author 'mfn-value "")
                            (has-accessors 'mfn-name :summary 'mfn-value "")
                            (has-accessors 'mfn-name :keywords 'mfn-members nil)))))

(def-test without-an-instance ()
  "Without an instance, as when creating one, only the writable slots are
   generated, empty."
  (let ((fields (generated '((keywords :display :list) author headline) nil
                           :writable '(keywords headline))))
    (assert-that fields
                 (contains (instance-of 'mfn-sequence
                                        (has-accessors 'mfn-name :keywords 'mfn-members nil))
                           (has-accessors 'mfn-name :headline 'mfn-value "")))))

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
    (assert-that fields (contains (has-plist-entries :name :keywords :collection :meta)
                                  (has-plist-entries :name :headline :collection :meta)))
    (is (search "Ada" (format nil "~s" tree)))
    (is (search "data-seed-item" (string-downcase (format nil "~s" tree))))))

(def-test run-suite-rejects-unknown-names (:suite bridge)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
