;;;; test/test-links.lisp
;;;;
;;;; Tests of links (SEED-D81): an atom whose BY is :linking, its value an
;;;; address, rendered on the web as an anchor to it, opening in a new tab,
;;;; labelled by its :label, and a stop in the navigation projection.  Only
;;;; paths and http and https URLs are linked.

(in-package #:seed.modulate2.test)

(in-suite m2-links)

(defun link-view (address &key (label "The public page"))
  "A view holding a link to ADDRESS, named public, and a control."
  (dx (:as :page)
      (if label
          (dx (:by :linking :name :public :label label) address)
          (dx (:by :linking :name :public) address))
      (make-control :back "Back")))

(defun rendered-link (address &rest keys)
  "The rendering of the link to ADDRESS in its view, by its navigation key,
   or NIL if it is not a stop."
  (nav-element (generate (make-web-medium) (apply #'link-view address keys)) "public"))

(def-test linking-is-a-modality-of-by ()
  ":linking is in the vocabulary of the BY axis, and a node given it has it."
  (is (member :linking seed.modulate2::+by-modalities+))
  (assert-that (seed.modulate2::mfn-by (dx (:by :linking :name :public) "/wiki/"))
               (contains :linking)))

(def-test a-link-is-an-anchor-to-its-address ()
  "A link is rendered as an anchor whose href is its address, opening in a
   new tab without giving the page it opens a hold on this one."
  (let ((link (rendered-link "/wiki/seed")))
    (is (eq :a (tree-tag link)))
    (assert-that (tree-attrs link)
                 (has-plist-entries :href "/wiki/seed" :target "_blank" :rel "noopener noreferrer"))))

(def-test a-link-is-labelled-and-says-where-it-opens ()
  "A link shows its label, and tells those who listen that it opens in a
   new tab, in a part hidden from sight; without a label it shows its
   address."
  (let ((link (rendered-link "/wiki/seed")))
    (is (eql 0 (search "The public page" (tree-text link))))
    (is (string= " (opens in a new tab)"
                 (tree-text (find-tree link (lambda (n) (equal "is-sr-only" (tree-attr n :class))))))))
  (is (eql 0 (search "/wiki/" (tree-text (rendered-link "/wiki/" :label nil))))))

(def-test a-link-is-a-stop ()
  "A link is a stop, keyed by its name, and is in the browser's tab order as
   an anchor is, as controls are."
  (let ((link (rendered-link "/wiki/seed")))
    (assert-that (tree-attrs link) (has-plist-entries :data-nav "stop" :data-nav-key "public"))
    (is (null (tree-attr link :tabindex)))))

(def-test paths-and-web-addresses-are-linked ()
  "A path from the root, and an http or https URL, in any case, are linked
   as they are."
  (dolist (address '("/wiki/" "/wiki/caf%C3%A9?from=x#top" "http://example.org/a"
                     "https://example.org/" "HTTPS://Example.org/b"))
    (is (equal address (tree-attr (rendered-link address) :href)) "~s is linked" address)))

(def-test other-addresses-are-not-linked ()
  "Any other value — a script, another scheme, a protocol-relative or a
   relative address, a value not a string — is not linked: its label is
   shown as observed text, which is not a stop."
  (dolist (address (list "javascript:alert(1)" " javascript:alert(1)" "data:text/html,x"
                         "ftp://example.org/" "//example.org/x" "wiki/seed" "" "http:/x" 42))
    (let ((tree (generate (make-web-medium) (link-view address))))
      (is (null (nav-element tree "public")) "~s is not a stop" address)
      (is (null (find-tree tree (tagged :a))) "~s is not an anchor" address)
      (is (search "The public page" (tree-text tree)) "~s keeps its label" address))))
