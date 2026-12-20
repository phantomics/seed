;;;; test/test-axes.lisp
;;;;
;;;; Tests of the axes as objects (SEED-0028, step B1; SEED-O87, SEED-O89):
;;;; AS and BY each one value of plain data, its terms and its typed
;;;; entries; entries declared once, checked, and given defaults, so that a
;;;; feature adds one without a slot; a sub-form no entry declares refused;
;;;; an axis written back as the grammar's spec; and the dx grammar reading
;;;; the value after an identity keyword as a value.

(in-package #:seed.modulate2.test)

(in-suite m2-axes)

(def-test each-axis-is-one-value ()
  "A node's AS and BY are each one value: its terms, and its entries as a
   plist of plain data, read through the axis and through the node's
   readers alike."
  (let* ((node (dx (:as :workspace (:layout :horizontal :even) (:member :article)
                    :by :sorting (:valence (-2 4)) (:adapting :upload))
                   (list "a" "b")))
         (as (mfn-as-axis node))
         (by (mfn-by-axis node)))
    (assert-that as (instance-of 'axis))
    (is (eq :as (axis-name as)))
    (assert-that (axis-terms as) (contains :workspace))
    (assert-that (axis-entries as) (contains :layout '(:horizontal :even) :member '(:article)))
    (assert-that (axis-terms by) (contains :sorting))
    (assert-that (axis-entries by) (contains :valence '(-2 4) :adapting '(:upload)))
    (assert-that node (has-accessors 'mfn-as (contains :workspace)
                                     'mfn-layout (contains :horizontal :even)
                                     'mfn-member (contains :article)
                                     'mfn-valence (contains -2 4)
                                     'mfn-adapting (contains :upload)))))

(def-test an-entry-not-written-takes-its-default ()
  "An entry an axis does not hold takes its declared default; an entry its
   axis declares none of is an error, not a quiet NIL."
  (let ((by (mfn-by-axis (dx (:by :entering :name :x) ""))))
    (is (null (axis-entry by :options)))
    (is (null (axis-entry by :submits)))
    (signals axis-error (axis-entry by :layout))))

(def-test a-term-an-entry-asserts-implies-it ()
  "A term an entry asserts, written alone, gives the entry its implied
   value; its sub-form asserts the term as well."
  (assert-that (axis-entry (parse-axis :by '(:submitting)) :submits)
               (contains :collection :nearest :action nil))
  (let ((by (parse-axis :by '(:entering (:submitting :article :action :save)))))
    (assert-that (axis-terms by) (contains :entering :submitting))
    (assert-that (axis-entry by :submits) (contains :collection :article :action :save))))

(def-test a-sub-form-no-entry-declares-is-refused ()
  "A sub-form no entry of its axis declares, anything neither a term nor a
   sub-form, an entry written twice that may not be, and a value its entry
   may not hold are refused when the form is built, naming what is wrong."
  (signals axis-error (dx (:by :entering (:bogus 1) :name :x) ""))
  (signals axis-error (parse-axis :as '(:workspace (:valence (-2 4)))))
  (signals axis-error (parse-axis :by '(:entering "text")))
  (signals axis-error (parse-axis :by '((:valence (1)) (:valence (2)))))
  (signals axis-error (parse-axis :by '((:valence "four"))))
  (assert-that (axis-entry (parse-axis :as '((:member :a) (:member :b))) :member)
               (contains :a :b))
  (is (search ":BOGUS" (handler-case (parse-axis :by '((:bogus 1)))
                         (axis-error (condition) (axis-error-message condition))))))

(def-test a-feature-adds-an-entry-without-a-slot ()
  "A feature declares an entry of an axis, and a form writes it as a
   sub-form, read, checked and defaulted, with no slot added to the class
   (SEED-O89)."
  (with-clean-axis-entries ()
    (let ((slots (length (sb-mop:class-slots (find-class 'mfn-atom)))))
      (define-axis-entry :by :tempo :parse #'first :check #'integerp :default 60
        :write (lambda (value) (list :tempo value)))
      (let ((node (dx (:by :entering (:tempo 90) :name :x) "")))
        (is (= 90 (axis-entry (mfn-by-axis node) :tempo)))
        (is (= 60 (axis-entry (mfn-by-axis (dx (:by :entering :name :y) "")) :tempo))))
      (signals axis-error (parse-axis :by '((:tempo :fast))))
      (is (= slots (length (sb-mop:class-slots (find-class 'mfn-atom)))))))
  (signals axis-error (parse-axis :by '((:tempo 90)))))

(def-test an-axis-writes-itself-back ()
  "An axis written back as the grammar's spec reads as the same axis, so
   that a tree, or the forms that build it, can cross between images; an
   entry holding the value its term implies is written as its term alone."
  (dolist (spec '((:workspace (:layout :horizontal :even) (:member :article :meta))
                  (:sorting :reducing (:valence (-2 4)) (:adapting :upload-spec :info-spec))
                  (:entering (:submitting :article :action :save))
                  (:choosing (:options "none" "right"))
                  (:activating (:operation :chart :draw "seed-trend-line"))))
    (let* ((name (if (eq :workspace (first spec)) :as :by))
           (axis (parse-axis name spec)))
      (is (equalp axis (parse-axis name (axis-spec axis))) "~s" spec)))
  (assert-that (axis-spec (parse-axis :by '(:submitting :activating))) (contains :submitting :activating)))

(def-test a-choices-options-and-a-controls-operation-are-entries ()
  "A choice's options and a control's operation in the client are entries
   of BY, not modalities nor parts of the control's value."
  (let ((choice (dx (:by :choosing (:options "a" "b") :name :pick) "a"))
        (control (make-control :draw "Draw" :operation '(:chart :draw "seed-note"))))
    (assert-that (mfn-by choice) (contains :choosing))
    (assert-that (axis-entry (mfn-by-axis choice) :options) (contains "a" "b"))
    (assert-that (axis-entry (mfn-by-axis control) :operation) (contains :chart :draw "seed-note"))
    (is (null (member :operation (mfn-value control))))))

(def-test a-field-may-be-named-for-an-identity-keyword ()
  "The value after :name, :label or :record is read as that value, whatever
   it is, so that a field may be named :name, and an axis's terms after it
   are still read."
  (let ((field (dx (:by :entering :name :name :label :label :as :title) "")))
    (assert-that field (has-accessors 'mfn-name :name 'mfn-label :label))
    (assert-that (mfn-as field) (contains :title))
    (assert-that (mfn-by field) (contains :entering))))

(def-test an-axis-given-as-a-list-is-read-as-its-spec ()
  "A node made with an AS or BY given as a list reads it as the grammar's
   spec of its axis."
  (let ((node (make-instance 'mfn-atom :value "x" :by '(:observing (:adapting :a)))))
    (assert-that (mfn-by-axis node) (instance-of 'axis))
    (assert-that (mfn-adapting node) (contains :a))))
