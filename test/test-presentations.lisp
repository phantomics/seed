;;;; test/test-presentations.lisp
;;;;
;;;; Tests of presentations (SEED-0028, step B6): a field holding what is
;;;; stored, presented as text by the presentation its IS chooses — a whole
;;;; number, a decimal with its places, a time as ISO 8601, a choice's
;;;; keyword by its name, a list's items — and a submission read back,
;;;; keeping the stored value of a field submitted as it was presented; and
;;;; a presentation reading what IS cannot carry from its branch's context.

(in-package #:seed.modulate2.test)

(in-suite m2-presentations)

(defun price-form (&key (price 3/2) (places 2))
  "A form holding a price, stored exactly, presented with PLACES places;
   a required time; a choice of keywords; and a list of ratios."
  (dx (:by :collecting :name :figure :record "f1")
      (construct (list :is :float (list :places places) :by :entering :name :price) price)
      (dx (:is :- :time :by :entering :required :name :at) (parse-time "2011-12-06"))
      (construct (list :by :choosing (list :options :none :right) :name :extend) :right)
      (construct (list :is :- '(:items :float) :by :extending :reducing :name :levels) (list 0 309/5 100))))

(defun field-of (tree name)
  "The node of TREE's field NAME."
  (getf (find name (view-fields tree) :key (lambda (field) (getf field :name))) :node))

(def-test is-is-an-axis-of-terms-and-entries ()
  "IS is an axis, as AS and BY are: its terms, read as before, and its
   entries, the parameters of a value's presentation."
  (let ((price (field-of (price-form) :price))
        (levels (field-of (price-form) :levels)))
    (assert-that (mfn-is price) (contains :float))
    (is (= 2 (axis-entry (mfn-is-axis price) :places)))
    (assert-that (axis-entry (mfn-is-axis levels) :items) (contains :float))
    (signals axis-error (parse-axis :is '(:float (:places -1))))))

(def-test a-stored-value-is-presented-by-its-is ()
  "A field holding what is stored is presented as its IS chooses: a decimal
   with all its places, a time in milliseconds as ISO 8601, a choice's
   keyword and its options by their names, a list's items each as their IS
   gives, and text as it is."
  (let ((tree (price-form)))
    (assert-that (mapcar (lambda (name) (presented-value (field-of tree name))) '(:price :at :extend :levels))
                 (contains "1.50" "2011-12-06" "right" '("0" "61.8" "100")))
    (let ((select (find-tree (generate (make-web-medium) tree) (tagged :select))))
      (assert-that (mapcar #'tree-text (find-trees select (tagged :option))) (contains "none" "right")))
    (is (equal "a text" (presented-value (dx (:by :entering :name :x) "a text"))))
    (is (equal "7" (presented-value (dx (:by :entering :name :n) 7))))))

(def-test a-presentation-that-rounds-is-written-with-its-places ()
  "A decimal stored with more places than it is presented with is rounded
   for its text, and one no decimal writes is written to six places."
  (is (equal "0.33" (presented-value (field-of (price-form :price 1/3) :price))))
  (is (equal "0.333333" (present-as '(:float) 1/3))))

(def-test a-submission-is-read-back-into-what-is-stored ()
  "A submission is read back into what each field stores: a decimal exactly,
   a time in milliseconds, a choice as its keyword, a list's items each as
   their IS reads them."
  (multiple-value-bind (values errors)
      (read-submission (price-form) :figure
                       '(:price "2.25" :at "2011-12-07T08:00Z" :extend "None" :levels ("0" "50")))
    (is (null errors))
    (assert-that values (has-plist-entries :price 9/4 :at (+ (parse-time "2011-12-07") 28800000)
                                           :extend :none :levels '(0 50)))))

(def-test a-field-submitted-as-presented-keeps-what-is-stored ()
  "A field submitted as it was presented, or not submitted, keeps what it
   stores, so that a value rounded for its text moves nothing not edited
   (SEED-D154)."
  (assert-that (read-submission (price-form :price 1/3) :figure '(:price "0.33" :levels ("0" "61.8" "100")))
               (has-plist-entries :price 1/3 :at (parse-time "2011-12-06") :extend :right
                                  :levels '(0 309/5 100))))

(def-test what-cannot-be-read-back-is-an-error-on-its-field ()
  "Text a field's presentation cannot read is an error on the field, saying
   what is required: a decimal with more places than its own, a time that
   is not one, a choice that is not an option, an item that is not a number;
   and a required field left blank; the validation of a submission finds
   the same."
  (let ((fields '(:price "1.234" :at "" :extend "sideways" :levels ("0" "half"))))
    (multiple-value-bind (values errors) (read-submission (price-form) :figure fields)
      (declare (ignore values))
      (assert-that (mapcar (lambda (error) (getf error :field)) errors)
                   (contains :price :at :extend :levels))
      (assert-that (first errors) (has-plist-entries :message "A number of at most 2 decimal places is required."))
      (assert-that (third errors) (has-plist-entries :message "One of none, right is required.")))
    (assert-that (mapcar (lambda (error) (getf error :field)) (validate-submission (price-form) :figure fields))
                 (contains :price :at :extend :levels))))

(def-test a-presentation-is-added-and-chosen-by-rank ()
  "A presentation registered with a higher rank presents and reads the
   values whose IS it tests for, in place of the one it ranks above; one of
   a lower rank, registered later, does not."
  (with-clean-presentations ()
    (define-presentation :anything (is)
      :rank 1
      :present (lambda (value is node) (declare (ignore value is node)) "anything")
      :read (lambda (text is node) (declare (ignore text is node)) (values nil t)))
    (is (equal "50" (present-as '(:integer) 50)))
    (is (equal "2011-12-06" (present-as '(:integer :time) (parse-time "2011-12-06"))))
    (is (equal "anything" (present-as '(:list) '(1 2))))
    (define-presentation :percent (is)
      :rank 20 :test (axis-term-p is :percent)
      :present (lambda (value is node) (declare (ignore is node)) (format nil "~d%" value))
      :read (lambda (text is node)
              (declare (ignore is node))
              (let ((number (parse-integer (string-right-trim "%" text) :junk-allowed t)))
                (if number (values number t) (values nil nil "A percentage is required.")))))
    (is (equal "50%" (present-as '(:integer :percent) 50)))
    (assert-that (multiple-value-list (read-as '(:integer :percent) "75%")) (contains 75 t))
    (is (equal "50" (present-as '(:integer) 50))))
  (is (equal "50" (present-as '(:integer :percent) 50))))

(def-test a-presentation-reads-its-context ()
  "A presentation reads what IS cannot carry from the presentation context,
   by the key IS names: bound by its branch, or kept with the reported state
   by the envelope stage; a key the context lacks is an error."
  (with-clean-axis-entries ()
    (with-clean-presentations ()
      (define-axis-entry :is :scaled :parse #'first :check #'keywordp)
      (define-presentation :scaled (is)
        :rank 20 :test (axis-entry is :scaled)
        :present (lambda (value is node)
                   (declare (ignore node))
                   (princ-to-string (* value (presentation-context (axis-entry is :scaled)))))
        :read (lambda (text is node)
                (declare (ignore node))
                (values (/ (parse-integer text) (presentation-context (axis-entry is :scaled))) t)))
      (let ((field (dx (:is :integer (:scaled :factor) :by :entering :name :n) 3)))
        (with-presentation-context (:factor 10)
          (is (equal "30" (presented-value field)))
          (assert-that (multiple-value-list (read-field field "50")) (contains 5 t)))
        (let ((seed.generate:*reported-state* (list :presentation-context (list :factor 2))))
          (is (equal "6" (presented-value field))))
        (let ((seed.generate:*reported-state* nil))
          (signals error (presented-value field)))))))

(def-test the-envelope-compares-drafts-with-what-is-presented ()
  "A draft equal to the text a field's value is presented as is not a
   draft, as before: a decimal stored as 3/2 and drafted as 1.50 keeps no
   draft; and the envelope stage keeps the context its branch supplies."
  (in-cms ()
    (let ((session (make-session)))
      (funcall (adapt-envelope (lambda (state) (declare (ignore state)) (price-form))
                               :context (lambda (state) (declare (ignore state)) (list :factor 3)))
               session (envelope :drafts '(("price" . "1.50"))))
      (is (null (field-draft :price "f1")))
      (is (equal '(:factor 3) (getf seed.generate:*reported-state* :presentation-context)))
      (funcall (adapt-envelope (lambda (state) (declare (ignore state)) (price-form)))
               session (envelope :drafts '(("price" . "1.75"))))
      (is (equal "1.75" (field-draft :price "f1"))))))
