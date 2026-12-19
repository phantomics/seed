;;;; test/test-modulate2.lisp
;;;;
;;;; Tests for seed.modulate2: IS inference and resolution, expression of fx
;;;; forms into manifestation trees, dx construction, Tier-1 defaults,
;;;; rendering for uim-web, and the modulate ↔ modulate2 bridge.
;;;;
;;;; Tests check manifestation trees and generated HTML trees (Spinneret lists),
;;;; not rendered strings, so they survive changes of markup.

(in-package #:seed.modulate2.test)

;;; =======================================================================
;;; IS inference and resolution
;;; =======================================================================

(in-suite m2-is)

(def-test infer-integer ()
  "An integer infers as :integer."
  (is (eq :integer (infer-data-character 42))))

(def-test infer-string ()
  "A string infers as :string."
  (is (eq :string (infer-data-character "hello"))))

(def-test infer-nil ()
  "NIL infers as :null."
  (is (eq :null (infer-data-character nil))))

(def-test infer-boolean ()
  "T infers as :boolean."
  (is (eq :boolean (infer-data-character t))))

(def-test infer-keyword ()
  "A keyword infers as :keyword."
  (is (eq :keyword (infer-data-character :foo))))

(def-test infer-symbol ()
  "A plain symbol infers as :symbol."
  (is (eq :symbol (infer-data-character 'foo))))

(def-test infer-float ()
  "A float infers as :float."
  (is (eq :float (infer-data-character 3.14))))

(def-test infer-list ()
  "A cons cell infers as :list."
  (is (eq :list (infer-data-character '(a b c)))))

(def-test resolve-is-explicit ()
  "An explicit IS without the :- sentinel is used as given."
  (assert-that (resolve-is "foo" '(:pathname)) (contains :pathname)))

(def-test resolve-is-sentinel ()
  "The :- sentinel prepends the inferred type to the asserted specializers."
  (assert-that (resolve-is "foo" '(:- :pathname)) (contains :string :pathname)))

(def-test resolve-is-nil ()
  "A nil explicit IS falls back to pure inference."
  (assert-that (resolve-is 42 nil) (contains :integer)))

;;; =======================================================================
;;; Expression: fx → manifestation
;;; =======================================================================

(in-suite m2-expression)

(def-test express-atom-string ()
  "A bare string fx form becomes an mfn-atom with inferred :string IS."
  (let ((m (express-new '(fx "hello" (:by :observing)))))
    (assert-that m (instance-of 'mfn-atom
                                (has-accessors 'mfn-value "hello"
                                               'mfn-is (contains :string)
                                               'mfn-by (contains :observing))))))

(def-test express-atom-integer ()
  "An integer fx form with :as :counter keeps its AS role."
  (let ((m (express-new '(fx 42 (:as :counter) (:by :observing)))))
    (assert-that m (instance-of 'mfn-atom
                                (has-accessors 'mfn-value 42
                                               'mfn-is (contains :integer)
                                               'mfn-as (has-item :counter))))))

(def-test express-sequence ()
  "An fx list with sub-fx forms becomes an mfn-sequence with mfn-atom members."
  (let ((m (express-new '(fx ((fx "a" (:by :observing))
                              (fx "b" (:by :observing)))
                             (:by :observing)))))
    (assert-that m (instance-of 'mfn-sequence
                                (has-accessors 'mfn-members (contains (instance-of 'mfn-atom)
                                                                      (instance-of 'mfn-atom)))))))

(def-test express-is-sentinel ()
  "The :- sentinel in fx metadata produces inferred + asserted IS."
  (let ((m (express-new '(fx "foo" (:is :- :pathname) (:by :observing)))))
    (assert-that m (instance-of 'mfn-atom (has-accessors 'mfn-is (contains :string :pathname))))))

(def-test express-named-atom ()
  "A named fx form carries its name in the manifestation."
  (let ((m (express-new '(fx "x" (:name . :title) (:by :entering)))))
    (is (eq :title (mfn-name m)))))

(def-test manifestations-carry-no-path ()
  "A manifestation records no position in its tree: its data address is its
   name or record (SEED-D127), so neither a manifestation nor EXPRESS-NEW
   takes a path."
  ;; Applied, so that the compiler does not reject the arguments first.
  (signals error (apply #'make-instance 'mfn-atom (list :value "a" :path '(0 1))))
  (signals error (apply #'express-new '(fx "a" (:by :observing)) (list :path '(0)))))

;;; =======================================================================
;;; Construction: dx spec → manifestation
;;; =======================================================================

(in-suite m2-construct)

(def-test construct-atom ()
  "A dx spec with a single non-list child builds an mfn-atom."
  (let ((m (construct '(:by :observing :name :title) "hello")))
    (assert-that m (instance-of 'mfn-atom
                                (has-accessors 'mfn-value "hello"
                                               'mfn-name :title
                                               'mfn-by (contains :observing))))))

(def-test construct-nil-child ()
  "A dx spec with nil children builds an mfn-atom."
  (let ((m (construct '(:by :observing) nil)))
    (assert-that m (instance-of 'mfn-atom (has-accessors 'mfn-value nil)))))

(def-test construct-sequence ()
  "A dx spec with a list of children builds an mfn-sequence."
  (let ((m (construct '(:as :workspace :by :observing) (list "a" "b"))))
    (assert-that m (instance-of 'mfn-sequence
                                (has-accessors 'mfn-members (has-length 2)
                                               'mfn-as (has-item :workspace))))))

(def-test construct-layout ()
  "A (:layout ...) sub-form in :as is extracted into the layout slot."
  (let ((m (construct '(:as :workspace (:layout :horizontal :even) :by :observing)
                      (list "a" "b"))))
    (assert-that (mfn-layout m) (contains :horizontal :even))))

(def-test construct-valence ()
  "A (:valence ...) sub-form in :by is extracted into the valence slot."
  (let ((m (construct '(:by :observing (:valence (-2 4)))
                      (list "h1" "h2" "b1" "b2" "b3" "b4"))))
    (assert-that (mfn-valence m) (contains -2 4))))

(def-test construct-is-sentinel ()
  "The :- sentinel in a dx spec yields the IS inferred from the value,
   followed by the specializers asserted after it."
  (let ((m (construct '(:is :- :pathname :by :observing) "/tmp/foo")))
    (assert-that m (instance-of 'mfn-atom (has-accessors 'mfn-is (contains :string :pathname))))))

(def-test construct-is-inferred-when-absent ()
  "When no :is is given, IS is inferred from the value."
  (let ((m (construct '(:by :observing) 42)))
    (assert-that (mfn-is m) (contains :integer))))

(def-test construct-default-by ()
  "When no :by is given, the default is (:observing)."
  (let ((m (construct '(:name :x) "test")))
    (assert-that (mfn-by m) (contains :observing))))

(def-test construct-mixed-children ()
  "Manifestation and non-manifestation children mix in a sequence."
  (let* ((child (make-instance 'mfn-atom :value "pre-built" :by '(:observing)))
         (m (construct '(:by :observing) (list child "plain"))))
    (assert-that m (instance-of 'mfn-sequence
                                (has-accessors 'mfn-members (contains child (instance-of 'mfn-atom)))))))

;;; =======================================================================
;;; Controls and Tier-1 defaults
;;; =======================================================================

(in-suite m2-controls)

(defun controls-given (affordances node)
  "The controls the Tier-1 defaults' AFFORDANCES give NODE."
  (getf (rest (assoc node affordances)) :controls))

(def-test make-control-structure ()
  "make-control builds an mfn-atom with :activating modality and :controls AS,
   carrying its action, label and the navigation key of its target."
  (let ((c (make-control :edit "Edit" :target :title)))
    (assert-that c (instance-of 'mfn-atom
                                (has-accessors 'mfn-by (contains :activating)
                                               'mfn-as (has-item :controls)
                                               'mfn-value (has-plist-entries :action :edit
                                                                             :label "Edit"
                                                                             :target :title))))))

(def-test make-control-args ()
  "make-control carries its arguments, as a plist, in its value."
  (let ((c (make-control :edit "Edit" :args '(:index 3))))
    (assert-that (mfn-value c) (has-plist-entries :args '(:index 3) :target nil))))

(def-test make-control-no-args ()
  "A control made without arguments carries none."
  (is (null (getf (mfn-value (make-control :back "Back")) :args))))

(def-test reducing-injects-controls ()
  "The :reducing default gives each member a remove control for its header."
  (let* ((m1 (make-instance 'mfn-atom :value "a" :by '(:observing)))
         (m2 (make-instance 'mfn-atom :value "b" :by '(:observing)))
         (seq (make-instance 'mfn-sequence
                             :value '("a" "b")
                             :by '(:reducing)
                             :members (list m1 m2)))
         (affordances (apply-modality-defaults (make-web-medium) seq)))
    (assert-that (mapcar (lambda (m) (controls-given affordances m)) (list m1 m2))
                 (every-item (contains (has-accessors 'mfn-value
                                                      (has-plist-entries :action :remove)))))))

(def-test reducing-targets-navigation-keys ()
  "A :reducing remove control targets its member by navigation key — the
   member's name, or its position when it has none."
  (let* ((m1 (make-instance 'mfn-atom :value "a" :name :alpha))
         (m2 (make-instance 'mfn-atom :value "b"))
         (seq (make-instance 'mfn-sequence
                             :value '("a" "b")
                             :by '(:reducing)
                             :members (list m1 m2)))
         (affordances (apply-modality-defaults (make-web-medium) seq)))
    (is (eq :alpha (getf (mfn-value (first (controls-given affordances m1))) :target)))
    (is (eql 1 (getf (mfn-value (first (controls-given affordances m2))) :target)))))

(def-test bare-suppresses-defaults ()
  "A sequence with :bare does not get Tier-1 affordances."
  (let* ((m1 (make-instance 'mfn-atom :value "a" :by '(:observing)))
         (seq (make-instance 'mfn-sequence
                             :value '("a")
                             :by '(:reducing :bare)
                             :members (list m1))))
    (is (null (apply-modality-defaults (make-web-medium) seq)))))

;;; =======================================================================
;;; Rendering: generate for uim-web
;;; =======================================================================

(in-suite m2-rendering)

(def-test render-observing-atom ()
  "An :observing atom renders as a span with the value."
  (let* ((m (make-instance 'mfn-atom :value "hello" :by '(:observing)))
         (tree (generate (make-web-medium) m)))
    (is (eq :span (tree-tag tree)))
    (is (search "observing" (tree-class tree)))
    (is (member "hello" (tree-children tree) :test #'equal))))

(def-test render-entering-atom ()
  "An :entering atom renders as a div containing a label and an input."
  (let* ((m (make-instance 'mfn-atom :value "val" :by '(:entering) :name :title))
         (tree (generate (make-web-medium) m)))
    (is (eq :div (tree-tag tree)))
    (is (search "entering" (tree-class tree)))
    (let ((input (find-tree tree (tagged :input))))
      (is-true input)
      (is (equal "title" (label-of tree input))))))

(def-test render-activating-atom ()
  "An :activating control renders as a button with data-action, and with no
   data-args or data-target when it has neither."
  (let* ((m (make-control :save "Save"))
         (tree (generate (make-web-medium) m)))
    (is (eq :button (tree-tag tree)))
    (is (search "mfn-control" (tree-class tree)))
    (assert-that (tree-attrs tree)
                 (has-plist-entries :data-action "save")
                 (hasnt-plist-keys :data-args :data-target))))

(def-test render-control-args-as-json ()
  "A control's arguments render as a JSON object in data-args, with
   camel-cased keys, as the dispatcher posts them."
  (let* ((tree (generate (make-web-medium)
                         (make-control :edit "Edit" :args '(:index 3 :article-kind "post"))))
         (args (com.inuoe.jzon:parse (tree-attr tree :data-args))))
    (assert-that args (has-hash-entries "index" 3 "articleKind" "post"))))

(def-test render-control-target-key ()
  "A control's target renders as a navigation key: a name camel-cased as
   field names are, or a position as a decimal string."
  (let ((medium (make-web-medium)))
    (is (equal "articleTitle"
               (tree-attr (generate medium (make-control :remove "×" :target :article-title))
                          :data-target)))
    (is (equal "2"
               (tree-attr (generate medium (make-control :remove "×" :target 2))
                          :data-target)))))

(def-test render-control-target-rejects-path ()
  "A positional path is not a navigation key; rendering a control that
   targets one signals an error rather than putting the path in the markup."
  (signals error
    (generate (make-web-medium) (make-control :remove "×" :target '(0 1)))))

(def-test render-control-running-an-operation ()
  "A control made with an operation renders the operation's name, as
   mode:operation, and its arguments, as a JSON array with keywords as
   names, for the client to run it; it posts no action."
  (let ((tree (generate (make-web-medium)
                        (make-control :draw "Trend line" :operation '(:chart :draw "seed-trend-line" :next)))))
    (assert-that (tree-attrs tree)
                 (has-plist-entries :data-seed-operation "chart:draw")
                 (hasnt-plist-keys :data-action :data-args))
    (assert-that (coerce (com.inuoe.jzon:parse (tree-attr tree :data-seed-arguments)) 'list)
                 (contains "seed-trend-line" "next"))
    (is (equal "Trend line" (tree-text tree)))))

(def-test render-controls-sequence-as-toolbar ()
  "A sequence whose AS role is :controls renders with the ARIA role toolbar,
   as a control bank does."
  (let ((tree (generate (make-web-medium)
                        (construct '(:as :controls)
                                   (list (make-control :new "new")
                                         (make-control :back "back"))))))
    (is (equal "toolbar" (tree-attr tree :role)))))

(def-test render-sequence-roles-as-classes ()
  "A sequence's AS roles appear in its class list, so that styles for a role,
   such as the control banks' styles for controls, apply to it."
  (let ((tree (generate (make-web-medium)
                        (construct '(:as :controls) (list (make-control :new "new"))))))
    (is (search "mfn-sequence" (tree-class tree)))
    (is (search "controls" (tree-class tree)))))

(def-test render-plain-sequence-not-toolbar ()
  "A sequence without the :controls role has no toolbar role."
  (is (null (tree-attr (generate (make-web-medium) (construct '(:by :observing) (list "a" "b")))
                       :role))))

(def-test render-sequence ()
  "A sequence renders as a div with mfn-item children."
  (let* ((m1 (make-instance 'mfn-atom :value "a" :by '(:observing)))
         (m2 (make-instance 'mfn-atom :value "b" :by '(:observing)))
         (seq (make-instance 'mfn-sequence
                             :value '("a" "b")
                             :by '(:observing)
                             :members (list m1 m2)))
         (tree (generate (make-web-medium) seq)))
    (is (eq :div (tree-tag tree)))
    (is (search "mfn-sequence" (tree-class tree)))
    (assert-that (mapcar #'tree-class (tree-children tree)) (contains "mfn-item" "mfn-item"))))

(def-test render-provision-text-server ()
  "A :provision-text atom with a (system branch) value renders the registered
   seedEditor component, which loads its text from that branch; its markup
   carries no script."
  (let* ((m (make-instance 'mfn-atom
                           :value '(:demo.access :cms)
                           :by '(:provision-text)
                           :name :text))
         (tree (generate (make-web-medium) m)))
    (is (eq :div (tree-tag tree)))
    (is (search "provision-text" (tree-class tree)))
    (assert-that (tree-attrs tree)
                 (has-plist-entries :x-data "seedEditor")
                 (hasnt-plist-keys :x-init))
    (assert-that (com.inuoe.jzon:parse (tree-attr tree :data-seed-params))
                 (has-hash-entries "branch" "cms"))))

(def-test render-provision-text-direct ()
  "A :provision-text atom with a string value renders a div with data-content."
  (let* ((m (make-instance 'mfn-atom
                           :value "some text"
                           :by '(:provision-text)
                           :name :editor))
         (tree (generate (make-web-medium) m)))
    (is (eq :div (tree-tag tree)))
    (is (search "provision-text" (tree-class tree)))
    (is (equal "some text" (tree-attr tree :data-content)))))

(def-test render-provision-chart ()
  "A :provision-chart node with a (system branch) value renders the
   registered seedChart component, which loads its bars and figures from
   that branch, with a height to draw in and its label as its name; its
   markup carries no script."
  (let* ((m (make-instance 'mfn-atom
                           :value '(:abcd :chart)
                           :by '(:provision-chart)
                           :label "Chart"))
         (tree (generate (make-web-medium) m)))
    (is (eq :div (tree-tag tree)))
    (is (search "provision-chart" (tree-class tree)))
    (assert-that (tree-attrs tree)
                 (has-plist-entries :x-data "seedChart" :aria-label "Chart"
                                    :style "height: 32rem"))
    (assert-that (com.inuoe.jzon:parse (tree-attr tree :data-seed-params))
                 (has-hash-entries "system" "abcd" "branch" "chart"))
    (is (null (tree-children tree)))))

(def-test provision-form-retired ()
  ":provision-form is no longer a modality: :collecting replaces it, and
   :submitting marks what submits a collection."
  (is (null (member :provision-form +by-modalities+)))
  (is (member :collecting +by-modalities+))
  (is (member :submitting +by-modalities+)))

(def-test render-with-controls ()
  "An atom the rendering gives controls gets wrapped with a header."
  (let* ((medium (make-web-medium))
         (m (make-instance 'mfn-atom :value "x" :by '(:observing)))
         (c (make-control :remove "×"))
         (rendering (make-rendering medium m)))
    (add-rendered-controls rendering m (list c))
    (let ((tree (with-rendering (rendering) (generate medium m))))
      (is (eq :div (tree-tag tree)))
      (is (search "mfn-item-wrap" (tree-class tree)))
      (let ((header (find-tree tree (lambda (n) (equal "mfn-header" (tree-class n))))))
        (is-true header)
        (is-true (find-tree header (lambda (n) (equal "remove" (tree-attr n :data-action)))))))))

;;; =======================================================================
;;; Bridge: modulate ↔ modulate2
;;; =======================================================================

(in-suite m2-bridge)

(def-test bridge-express-hook-set ()
  "The *express-foreign* hook is a function after modulate2 loads."
  (is (functionp seed.modulate::*express-foreign*)))

(def-test bridge-generate-hook-set ()
  "The *generate-foreign* hook is a function after modulate2 loads."
  (is (functionp seed.modulate::*generate-foreign*)))

(def-test bridge-dx-hook-set ()
  "The *dx-foreign* hook is a function after modulate2 loads."
  (is (functionp seed.modulate::*dx-foreign*)))

(def-test bridge-express-ignores-the-path ()
  "The old grammar's EXPRESS, given a path for a new-grammar fx form, hands
   the form to modulate2, which expresses it as it would without one."
  (assert-that (seed.modulate::express '(fx ((fx "a" (:by :observing))) (:by :observing))
                                       nil '(3 1))
               (instance-of 'mfn-sequence
                            (has-accessors 'mfn-members
                                           (contains (has-accessors 'mfn-value "a"))))))

(def-test bridge-generate-delegates-to-modulate ()
  "A string passed to modulate2's generate delegates to modulate's generate."
  (let ((result (generate (make-web-medium) "plain string")))
    (is (equal "plain string" result))))

(def-test bridge-dx-new-grammar ()
  "The dx macro with keyword specs produces a manifestation via the bridge."
  (let ((m (seed.modulate::dx (:by :observing :name :test) "hello")))
    (assert-that m (instance-of 'mfn-atom (has-accessors 'mfn-value "hello" 'mfn-name :test)))))

(def-test bridge-join-root-renders-context ()
  "An old-grammar component with a :join — the root of a dual-bank pane —
   renders the branch's context and region attributes, so that controls in
   its banks and its content find their branch there."
  (let ((tree (seed.modulate::generate
               (make-web-medium)
               (seed.modulate::dx (seed.modulate::uic-series :join (list :demo.access :cms)
                                                             :type (:column))
                   (list "a" "b")))))
    (assert-that (tree-attrs tree) (has-plist-entries :data-seed-system "demo.access"
                                                      :data-seed-branch "cms"
                                                      :data-seed-region "cms"))))

(def-test bridge-join-root-not-repeated-inside ()
  "A manifestation of the same branch rendered inside a :join root does not
   repeat the context the root already declares."
  (let* ((control (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
                    (make-control :new "new")))
         (tree (seed.modulate::generate
                (make-web-medium)
                (seed.modulate::dx (seed.modulate::uic-series :join (list :demo.access :cms)
                                                              :type (:column))
                    (list control))))
         (button (find-tree tree (lambda (node) (eq :button (tree-tag node))))))
    (is (not (null button)))
    (is (null (tree-attr button :data-seed-branch)))))

(def-test bridge-legacy-controls-series-as-toolbar ()
  "An old-grammar series of type :controls, as the existing systems return
   for their control banks, renders with the ARIA role toolbar."
  (let ((tree (seed.modulate::generate
               (make-web-medium)
               (seed.modulate::dx (seed.modulate::uic-series :type (:ui :controls))
                   (list "one" "two")))))
    (is (equal "toolbar" (tree-attr tree :role)))))

;;; =======================================================================
;;; Branch context: captured at construction, rendered on subtree roots
;;; =======================================================================

(in-suite m2-context)

(def-test context-captured-at-construction ()
  "A manifestation built while a branch's function runs records that
   branch's context."
  (let ((c (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
             (make-control :new "new"))))
    (assert-that (mfn-context c) (has-plist-entries :system :demo.access :branch :cms) (has-length 4))))

(def-test context-captured-by-dx ()
  "A manifestation built by a new-grammar dx form records the branch context,
   as do its members."
  (let ((m (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
             (seed.modulate::dx (:as :controls) (list "a" (make-control :new "new"))))))
    (assert-that m (has-accessors 'mfn-context (has-all (has-plist-entries :system :demo.access :branch :cms)
                                                        (has-length 4))
                                  'mfn-members (every-item (has-accessors 'mfn-context (mfn-context m)))))))

(def-test context-captured-by-express ()
  "A manifestation expressed from a stored fx form records the branch context."
  (let ((m (let ((seed.generate:*branch-context* '(:system :demo.access :branch :catalog)))
             (express-new '(fx "x" (:by :observing))))))
    (assert-that (mfn-context m) (has-plist-entries :system :demo.access :branch :catalog) (has-length 4))))

(def-test context-absent-outside-a-branch ()
  "A manifestation built outside any branch's function has no context."
  (is (null (mfn-context (make-control :new "new")))))

(def-test context-rendered-on-root ()
  "The root of a rendered subtree carries its recorded context as the
   branch's address and region."
  (let* ((c (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
              (make-control :back "Back")))
         (tree (generate (make-web-medium) c)))
    (assert-that (tree-attrs tree) (has-plist-entries :data-seed-system "demo.access"
                                                      :data-seed-branch "cms"
                                                      :data-seed-region "cms"
                                                      :data-action "back"))))

(def-test context-kept-under-another-binding ()
  "A manifestation rendered while another branch's function runs keeps the
   context it was built with, as bank controls rendered by the :view branch
   must."
  (let* ((c (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
              (make-control :new "new")))
         (tree (let ((seed.generate:*branch-context* '(:system :demo.access :branch :view)))
                 (generate (make-web-medium) c))))
    (is (equal "cms" (tree-attr tree :data-seed-branch)))))

(def-test context-not-repeated-in-members ()
  "Members sharing their root's context do not repeat it."
  (let* ((seq (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
                (construct '(:as :controls) (list (make-control :new "new")))))
         (tree (generate (make-web-medium) seq))
         (button (find-tree tree (lambda (node) (eq :button (tree-tag node))))))
    (is (equal "cms" (tree-attr tree :data-seed-branch)))
    (is (not (null button)))
    (is (null (tree-attr button :data-seed-branch)))))

(def-test context-declared-where-it-changes ()
  "A member built in another branch declares its own context inside its
   root's."
  (let* ((inner (let ((seed.generate:*branch-context* '(:system :demo.access :branch :catalog)))
                  (make-control :open "open")))
         (seq (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
                (construct '(:as :controls) (list inner))))
         (button (find-tree (generate (make-web-medium) seq)
                            (lambda (node) (eq :button (tree-tag node))))))
    (is (equal "catalog" (tree-attr button :data-seed-branch)))))

(def-test context-injected-controls-take-member-context ()
  "Controls the Tier-1 defaults generate while rendering take the context of
   the member they act on, not the branch whose render is running."
  (let* ((medium (make-web-medium))
         (seq (let ((seed.generate:*branch-context* '(:system :demo.access :branch :cms)))
                (construct '(:by :reducing) (list "a" "b"))))
         (rendering (let ((seed.generate:*branch-context* '(:system :demo.access :branch :view)))
                      (make-rendering medium seq)))
         (tree (let ((seed.generate:*branch-context* '(:system :demo.access :branch :view)))
                 (with-rendering (rendering) (generate medium seq))))
         (button (find-tree tree (lambda (node) (eq :button (tree-tag node))))))
    (assert-that (mfn-context (first (rendered-controls (first (mfn-members seq)) rendering)))
                 (has-plist-entries :system :demo.access :branch :cms) (has-length 4))
    (is (not (null button)))
    (is (null (tree-attr button :data-seed-branch)))))

(def-test context-absent-renders-no-attributes ()
  "A manifestation with no recorded context renders no context attributes."
  (let ((tree (generate (make-web-medium) (make-control :new "new"))))
    (assert-that (tree-attrs tree) (hasnt-plist-keys :data-seed-branch :data-seed-region))))
