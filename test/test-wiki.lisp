;;;; test/test-wiki.lisp
;;;;
;;;; Tests of the wiki demo's store (SEED-0018, W1a): the access layer
;;;; through which demo.access writes, publishes and lists Classic's wiki
;;;; pages, silencing Classic's reports and signalling one condition for
;;;; its several ways of failing; a page's address, its slug, unique and
;;;; never empty (SEED-D78); and the sample pages the demo's wiki starts
;;;; with (SEED-D74).  Integration, in-image: each test builds a fresh
;;;; in-memory wiki, with with-clean-wiki; no I/O.

(in-package #:seed.cms.test)

(in-suite cms-wiki)

(def-test slugs-are-lowercase-words-joined-by-hyphens ()
  "A page's slug is its anchor's letters and digits, lowercased, with each
   run of other characters between them made one hyphen, and none at
   either end."
  (is (string= "welcome" (demo.access:wiki-slug "Welcome")))
  (is (string= "ac-dc" (demo.access:wiki-slug "AC/DC")))
  (is (string= "two-words" (demo.access:wiki-slug "  Two   words! ")))
  (is (string= "c" (demo.access:wiki-slug "C++")))
  (is (string= "été" (demo.access:wiki-slug "Été")))
  (is (string= "" (demo.access:wiki-slug "++"))))

(def-test a-page-is-written-as-a-draft ()
  "Writing a page makes a draft with the title as its headline and its
   anchor, and the body given."
  (with-clean-wiki
    (let ((page (demo.access:write-wiki-page "First steps" "Some *text*.")))
      (assert-that page (has-accessors 'classic.schema.alpha:headline "First steps"
                                       'classic.models.common:page-anchor "First steps"
                                       'classic.schema.alpha:body "Some *text*."
                                       'classic.schema.alpha:current-state "draft"))
      (is (eq page (demo.access:wiki-page "first steps"))))))

(def-test classic-reports-are-silenced ()
  "Writing and publishing a page print nothing: Classic's reports to
   standard output are discarded by the access layer."
  (with-clean-wiki
    (is (string= "" (with-output-to-string (*standard-output*)
                      (demo.access:write-wiki-page "Quiet" "Body")
                      (demo.access:publish-wiki-page "Quiet"))))))

(def-test a-title-without-letters-or-digits-is-refused ()
  "A title with no letter or digit, which would give the page no address,
   is refused, and nothing is written."
  (with-clean-wiki
    (signals demo.access:wiki-error (demo.access:write-wiki-page "++" "Body"))
    (is (null (demo.access:wiki-pages)))))

(def-test a-title-whose-address-is-taken-is-refused ()
  "A title whose slug another page has is refused, naming that page, and
   nothing is written: a slug names one page."
  (with-clean-wiki
    (demo.access:write-wiki-page "C" "The language.")
    (let ((condition (handler-case (progn (demo.access:write-wiki-page "C++" "Another.") nil)
                       (demo.access:wiki-error (c) c))))
      (is-true condition)
      (is (search "\"C\"" (princ-to-string condition))))
    (is (equal '("C") (page-titles (demo.access:wiki-pages))))))

(def-test a-title-naming-an-existing-page-is-refused ()
  "A title naming a page that exists, in any case, is refused as the
   wiki's one condition, rather than Classic's plain error, and nothing is
   written."
  (with-clean-wiki
    (demo.access:write-wiki-page "Seed" "One.")
    (signals demo.access:wiki-error (demo.access:write-wiki-page "seed" "Two."))
    (is (equal '("Seed") (page-titles (demo.access:wiki-pages))))))

(def-test a-draft-is-published ()
  "Publishing a draft makes it published."
  (with-clean-wiki
    (demo.access:write-wiki-page "News" "Body")
    (demo.access:publish-wiki-page "News")
    (is (string= "published" (classic.schema.alpha:current-state
                              (demo.access:wiki-page "News"))))))

(def-test publishing-an-unknown-page-is-refused ()
  "Publishing a page that does not exist signals the wiki's one condition,
   where Classic would print a note and return nothing."
  (with-clean-wiki
    (signals demo.access:wiki-error (demo.access:publish-wiki-page "Nowhere"))))

(def-test publishing-twice-is-refused ()
  "Publishing a page already published, which Classic's workflow does not
   allow, signals the wiki's one condition."
  (with-clean-wiki
    (demo.access:write-wiki-page "Once" "Body")
    (demo.access:publish-wiki-page "Once")
    (signals demo.access:wiki-error (demo.access:publish-wiki-page "Once"))))

(def-test pages-are-listed-by-title ()
  "The wiki's pages are listed in the order of their titles, ignoring
   case."
  (with-clean-wiki
    (dolist (title '("banana" "Apple" "cherry"))
      (demo.access:write-wiki-page title "Body"))
    (assert-that (page-titles (demo.access:wiki-pages)) (contains "Apple" "banana" "cherry"))))

(def-test the-sample-pages ()
  "The demo's wiki starts with a published Welcome linking to published
   pages on Seed, Classic and Lexis, which link to each other; a draft,
   Roadmap, linked from Welcome; and a link from Lexis to a page not yet
   written, Markdown, so that each kind of link shows (SEED-D74)."
  (let ((wiki (demo.access:make-demo-wiki)))
    (let ((demo.access:*wiki* wiki))
      (assert-that (page-titles (demo.access:wiki-pages))
                   (contains "Classic" "Lexis" "Roadmap" "Seed" "Welcome"))
      (dolist (title '("Welcome" "Seed" "Classic" "Lexis"))
        (is (string= "published" (classic.schema.alpha:current-state (demo.access:wiki-page title)))
            "~a is not published" title))
      (is (string= "draft" (classic.schema.alpha:current-state (demo.access:wiki-page "Roadmap"))))
      (flet ((uri-of (title) (classic:uri-string (demo.access:wiki-page title))))
        (assert-that (classic.models.common:page-links-to (demo.access:wiki-page "Welcome"))
                     (has-items (uri-of "Seed") (uri-of "Classic") (uri-of "Lexis") (uri-of "Roadmap")))
        (assert-that (classic.models.common:page-linked-from (demo.access:wiki-page "Seed"))
                     (has-items (uri-of "Welcome") (uri-of "Classic") (uri-of "Lexis"))))
      (assert-that (classic.models.common:page-broken-links (demo.access:wiki-page "Lexis"))
                   (contains "Markdown")))))

(def-test a-page-is-revised ()
  "Revising a page changes its title and body, and keeps its anchor, by
   which links name it (SEED-D75)."
  (with-clean-wiki
    (write-test-page "Draft one" "Old body")
    (demo.access:revise-wiki-page "Draft one" :title "First draft" :body "New body")
    (assert-that (demo.access:wiki-page "Draft one")
                 (has-accessors 'classic.schema.alpha:headline "First draft"
                                'classic.schema.alpha:body "New body"
                                'classic.models.common:page-anchor "Draft one"))))

(def-test revising-an-unknown-page-is-refused ()
  "Revising a page that does not exist signals the wiki's one condition."
  (with-clean-wiki
    (signals demo.access:wiki-error (demo.access:revise-wiki-page "Nowhere" :body "x"))))

(def-test a-body-is-bounded-in-octets ()
  "A page's body may be at most 64 KB, counted in the octets of its UTF-8
   encoding (SEED-D83): the limit itself passes, one octet more does not,
   and a letter outside ASCII counts for its octets."
  (let ((limit demo.access:+wiki-body-limit+))
    (is (= 65536 limit))
    (is (null (demo.access:wiki-body-problem (make-string limit :initial-element #\a))))
    (is (stringp (demo.access:wiki-body-problem (make-string (1+ limit) :initial-element #\a))))
    (is (stringp (demo.access:wiki-body-problem (make-string (1+ (floor limit 2))
                                                             :initial-element #\é))))))

(def-test a-body-too-long-is-refused-when-written ()
  "Writing or revising a page with a body over the limit is refused, and
   nothing is written."
  (with-clean-wiki
    (let ((long (make-string (1+ demo.access:+wiki-body-limit+) :initial-element #\a)))
      (signals demo.access:wiki-error (demo.access:write-wiki-page "Long" long))
      (is (null (demo.access:wiki-pages)))
      (write-test-page "Short" "Short body")
      (signals demo.access:wiki-error (demo.access:revise-wiki-page "Short" :body long))
      (is (string= "Short body" (classic.schema.alpha:body (demo.access:wiki-page "Short")))))))

;;; The authoring branch (SEED-0018, W1b).

(in-suite cms-wiki-authoring)

(def-test the-list-shows-each-page-with-its-state ()
  "The wiki's list shows each page not deleted, by title, with its state,
   and a control to edit it, carrying its anchor."
  (with-clean-wiki
    (write-test-page "Beta")
    (write-test-page "Alpha")
    (demo.access:publish-wiki-page "Alpha")
    (let* ((tree (view-tree (seed.branch.demo.access::wiki-list-view)))
           (rows (find-trees tree (lambda (n) (search "page-row" (or (tree-attr n :class) ""))))))
      (assert-that (mapcar #'tree-text rows) (contains (has-type 'string) (has-type 'string)))
      (is (search "Alpha" (tree-text (first rows))))
      (is (search "published" (tree-text (first rows))))
      (is (search "Beta" (tree-text (second rows))))
      (is (search "draft" (tree-text (second rows))))
      (assert-that (mapcar (lambda (row)
                             (let ((edit (first (find-trees row (lambda (n) (equal "edit" (tree-attr n :data-action)))))))
                               (gethash "anchor" (com.inuoe.jzon:parse (tree-attr edit :data-args)))))
                           rows)
                   (contains "Alpha" "Beta")))))

(def-test list-rows-are-keyed-by-anchor ()
  "Each row of the list is keyed by its page's anchor in the navigation
   projection, so that a row's key names its page."
  (with-clean-wiki
    (write-test-page "AC/DC")
    (write-test-page "Seed")
    (let ((tree (view-tree (seed.branch.demo.access::wiki-list-view))))
      (assert-that (mapcar (lambda (n) (tree-attr n :data-nav-key))
                           (find-trees tree (lambda (n) (equal "edit" (tree-attr n :data-action)))))
                   (contains "AC/DC" "Seed")))))

(def-test an-empty-wiki-says-so ()
  "A wiki with no pages shows a note saying how to write one."
  (with-clean-wiki
    (is (search "new" (tree-text (view-tree (seed.branch.demo.access::wiki-list-view)))))))

(def-test the-bank-holds-new ()
  "The wiki's primary control bank holds the control that opens the
   create view."
  (with-clean-wiki
    (let ((tree (view-tree (call-wiki (make-session) '(:uimod :cbank-primary)))))
      (is-true (first-tree tree (lambda (n) (equal "new" (tree-attr n :data-action))))))))

(def-test wiki-new-opens-the-create-view ()
  "New opens the create view: the page form, empty, with Create."
  (with-clean-wiki
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (is (eq :create (session-value session :wiki-mode)))
      (let ((tree (view-tree (seed.branch.demo.access::wiki-create-view))))
        (is-true (first-tree tree (lambda (n) (equal "create" (tree-attr n :data-action)))))
        (is (equal "" (tree-attr (field-element tree "title") :value)))))))

(def-test create-writes-a-draft-and-returns-to-the-list ()
  "Create writes the submitted title and body as a draft, clears the
   form's drafts, and returns to the list."
  (with-clean-wiki
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (submit-page session "create" '(("title" . "Fresh") ("body" . "Some [[Seed]].")))
      (assert-that (demo.access:wiki-page "Fresh")
                   (has-accessors 'classic.schema.alpha:body "Some [[Seed]]."
                                  'classic.schema.alpha:current-state "draft"))
      (is (null (session-value session :wiki-mode)))
      (is (null (wiki-reported session :drafts))))))

(def-test wiki-create-blank-title-refused ()
  "Create with a blank title is refused with an error on the title, and
   nothing is written."
  (with-clean-wiki
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (submit-page session "create" '(("title" . "") ("body" . "Body")))
      (is (null (demo.access:wiki-pages)))
      (assert-that (wiki-reported session :errors) (contains (has-plist-entries :field :title))))))

(def-test create-title-without-an-address-refused ()
  "Create with a title that gives no address, or one another page has, is
   refused with the access layer's message on the title, and nothing is
   written."
  (with-clean-wiki
    (write-test-page "C")
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (submit-page session "create" '(("title" . "C++") ("body" . "Body")))
      (is (equal '("C") (page-titles (demo.access:wiki-pages))))
      (assert-that (wiki-reported session :errors)
                   (contains (has-plist-entries :field :title :message (has-type 'string)))))))

(def-test create-body-too-long-refused ()
  "Create with a body over the limit is refused with an error on the body,
   and nothing is written."
  (with-clean-wiki
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (submit-page session "create" `(("title" . "Long")
                                      ("body" . ,(make-string (1+ demo.access:+wiki-body-limit+)
                                                              :initial-element #\a))))
      (is (null (demo.access:wiki-pages)))
      (assert-that (wiki-reported session :errors) (contains (has-plist-entries :field :body))))))

(def-test edit-opens-the-page-by-anchor ()
  "Edit opens the edit view of the page whose anchor the control carries:
   the form filled with its title, its anchor shown, and Save carrying the
   anchor."
  (with-clean-wiki
    (write-test-page "Seed" "About Seed.")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (is (eq :edit (session-value session :wiki-mode)))
      (is (equal "Seed" (session-value session :wiki-edit-anchor)))
      (let* ((tree (view-tree (seed.branch.demo.access::wiki-edit-view session)))
             (save (first-tree tree (lambda (n) (equal "save" (tree-attr n :data-action))))))
        (is (equal "Seed" (tree-attr (field-element tree "title") :value)))
        (is (search "Seed" (tree-text (first-tree tree (lambda (n) (search "page-anchor" (or (tree-attr n :class) "")))))))
        (assert-that (com.inuoe.jzon:parse (tree-attr save :data-args)) (has-hash-entries "anchor" "Seed"))))))

(def-test edit-rejects-an-unknown-page ()
  "Edit of a page that does not exist is answered with an error, and the
   view does not change."
  (with-clean-wiki
    (let ((session (make-session)))
      (assert-that (open-page-edit session "Nowhere") (has-plist-entries :error (has-type 'string)))
      (is (null (session-value session :wiki-mode))))))

(def-test save-revises-the-page ()
  "Save writes the submitted title and body to the page, keeps its anchor,
   clears the form's drafts, and stays in the edit view."
  (with-clean-wiki
    (write-test-page "Seed" "Old.")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (submit-page session "save" '(("title" . "Seed, the system") ("body" . "New.")) "Seed")
      (assert-that (demo.access:wiki-page "Seed")
                   (has-accessors 'classic.schema.alpha:headline "Seed, the system"
                                  'classic.schema.alpha:body "New."
                                  'classic.models.common:page-anchor "Seed"))
      (is (eq :edit (session-value session :wiki-mode)))
      (is (null (wiki-reported session :drafts))))))

(def-test wiki-save-blank-title-refused ()
  "Save with a blank title is refused with an error on the title, and the
   page is unchanged."
  (with-clean-wiki
    (write-test-page "Seed" "Old.")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (submit-page session "save" '(("title" . "") ("body" . "New.")) "Seed")
      (is (string= "Old." (classic.schema.alpha:body (demo.access:wiki-page "Seed"))))
      (assert-that (wiki-reported session :errors) (contains (has-plist-entries :field :title))))))

(def-test the-editor-loads-the-page-body ()
  "The body's editor loads the page's body through the branch's text
   protocol, or its draft when there is one."
  (with-clean-wiki
    (write-test-page "Seed" "Stored body.")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (assert-that (call-wiki session "{\"text\":[0]}")
                   (has-plist-entries :text "Stored body."))
      (call-wiki session (envelope :drafts '(("body" . "Draft body."))))
      (assert-that (call-wiki session "{\"text\":[0]}")
                   (has-plist-entries :text "Draft body.")))))

(def-test wiki-back-returns-to-the-list-and-discards-drafts ()
  "Back returns to the list and discards the form's drafts."
  (with-clean-wiki
    (let ((session (make-session)))
      (call-wiki session (envelope :action "new"))
      (call-wiki session (envelope :drafts '(("title" . "Abandoned"))))
      (is-true (wiki-reported session :drafts))
      (call-wiki session (envelope :action "back"))
      (is (null (session-value session :wiki-mode)))
      (is (null (wiki-reported session :drafts))))))

(def-test unknown-wiki-action-rejected ()
  "An action the wiki's branch does not declare is answered with an
   error."
  (with-clean-wiki
    (assert-that (call-wiki (make-session) (envelope :action "seed-test-undeclared-action"))
                 (has-plist-entries :error (has-type 'string)))))

;;; Publishing (SEED-0018, W2).

(in-suite cms-wiki-publishing)

(def-test missing-links-are-the-pages-not-yet-written ()
  "A page's missing links are those to pages that do not exist, from
   Classic's records, and writing a page they name removes it from them."
  (with-clean-wiki
    (write-test-page "Lexis" "Reads [[Markdown]] and [[Seed]].")
    (write-test-page "Seed" "A system.")
    (assert-that (demo.access:wiki-missing-links (demo.access:wiki-page "Lexis")) (contains "Markdown"))
    (write-test-page "Markdown" "A notation.")
    (is (null (demo.access:wiki-missing-links (demo.access:wiki-page "Lexis"))))))

(def-test a-draft-s-edit-view-has-publish ()
  "The edit view of a draft has a Publish control carrying the page's
   anchor, and shows the page's state."
  (with-clean-wiki
    (write-test-page "Seed")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (let* ((tree (view-tree (seed.branch.demo.access::wiki-edit-view session)))
             (publish (publish-page-control tree)))
        (is-true publish)
        (assert-that (com.inuoe.jzon:parse (tree-attr publish :data-args)) (has-hash-entries "anchor" "Seed"))
        (is (search "draft" (tree-text (first-tree tree (lambda (n) (search "page-state" (or (tree-attr n :class) "")))))))))))

(def-test a-published-page-s-edit-view-has-no-publish ()
  "The edit view of a page already published has no Publish control, and
   shows that it is published."
  (with-clean-wiki
    (write-test-page "Seed")
    (demo.access:publish-wiki-page "Seed")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (let ((tree (view-tree (seed.branch.demo.access::wiki-edit-view session))))
        (is (null (publish-page-control tree)))
        (is (search "published" (tree-text (first-tree tree (lambda (n) (search "page-state" (or (tree-attr n :class) "")))))))))))

(def-test publish-publishes-the-page-and-stays ()
  "Publish publishes the page whose anchor the control carries, and the
   edit view stays open on it."
  (with-clean-wiki
    (write-test-page "Seed")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (assert-that (call-wiki session (envelope :action "publish" :args '(("anchor" . "Seed"))))
                   (has-plist-entries :ok t))
      (is (string= "published" (classic.schema.alpha:current-state (demo.access:wiki-page "Seed"))))
      (is (eq :edit (session-value session :wiki-mode))))))

(def-test publish-refusals-are-answered-with-an-error ()
  "Publishing a page that does not exist, or one already published, is
   answered with the access layer's message as an error."
  (with-clean-wiki
    (write-test-page "Seed")
    (demo.access:publish-wiki-page "Seed")
    (let ((session (make-session)))
      (assert-that (call-wiki session (envelope :action "publish" :args '(("anchor" . "Nowhere"))))
                   (has-plist-entries :error (has-type 'string)))
      (assert-that (call-wiki session (envelope :action "publish" :args '(("anchor" . "Seed"))))
                   (has-plist-entries :error (has-type 'string))))))

(def-test the-edit-view-lists-missing-links ()
  "The edit view of a page with links to pages not yet written lists them,
   and that of a page without any shows no such list."
  (with-clean-wiki
    (write-test-page "Lexis" "Reads [[Markdown]] and [[Notation]].")
    (write-test-page "Seed" "A system.")
    (let ((session (make-session)))
      (flet ((missing-text (anchor)
               (open-page-edit session anchor)
               (let ((node (first-tree (view-tree (seed.branch.demo.access::wiki-edit-view session))
                                       (lambda (n) (search "page-missing-links" (or (tree-attr n :class) ""))))))
                 (and node (tree-text node)))))
        (let ((text (missing-text "Lexis")))
          (is (search "Markdown" text))
          (is (search "Notation" text)))
        (is (null (missing-text "Seed")))))))

(def-test the-list-marks-pages-with-missing-links ()
  "A row of the list whose page has links to pages not yet written says
   how many; the others do not."
  (with-clean-wiki
    (write-test-page "Lexis" "Reads [[Markdown]] and [[Notation]].")
    (write-test-page "Seed" "A system.")
    (let* ((tree (view-tree (seed.branch.demo.access::wiki-list-view)))
           (rows (find-trees tree (lambda (n) (search "page-row" (or (tree-attr n :class) ""))))))
      (is (search "2 links to pages not yet written" (tree-text (first rows))))
      (is (null (search "not yet written" (tree-text (second rows))))))))

;;; Links to the public pages (SEED-0018, W4).

(in-suite cms-wiki-links)

(defun public-link (tree)
  "The link of a rendered TREE to a public page, or NIL."
  (first-tree tree (lambda (n) (and (eq :a (tree-tag n)) (tree-attr n :href)
                                    (eql 0 (search "/wiki/" (tree-attr n :href)))))))

(def-test a-published-page-s-edit-view-links-to-its-public-page ()
  "The edit view of a published page has a link to its public address, a
   stop, opening in a new tab."
  (with-clean-wiki
    (write-test-page "Café Ü")
    (demo.access:publish-wiki-page "Café Ü")
    (let ((session (make-session)))
      (open-page-edit session "Café Ü")
      (let ((link (public-link (view-tree (seed.branch.demo.access::wiki-edit-view session)))))
        (assert-that (tree-attrs link)
                     (has-plist-entries :href "/wiki/caf%C3%A9-%C3%BC" :target "_blank"
                                        :data-nav "stop" :data-nav-key "publicPage"))
        (is (eql 0 (search "View the public page" (tree-text link))))))))

(def-test a-draft-s-edit-view-has-no-public-link ()
  "The edit view of a draft, which visitors cannot see, has no link to a
   public page."
  (with-clean-wiki
    (write-test-page "Seed")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (is (null (public-link (view-tree (seed.branch.demo.access::wiki-edit-view session))))))))

(def-test the-bank-links-to-the-public-index ()
  "The wiki's primary bank holds, beside New, a link to the public index."
  (with-clean-wiki
    (let* ((tree (view-tree (call-wiki (make-session) '(:uimod :cbank-primary))))
           (link (public-link tree)))
      (is-true (first-tree tree (lambda (n) (equal "new" (tree-attr n :data-action)))))
      (assert-that (tree-attrs link) (has-plist-entries :href "/wiki/" :data-nav-key "publicIndex"))
      (is (eql 0 (search "The public pages" (tree-text link)))))))

(def-test the-edit-view-opens-on-its-first-field ()
  "The link to a published page's public address follows its form, so that
   the edit view's first stop is still the title field."
  (with-clean-wiki
    (write-test-page "Seed")
    (demo.access:publish-wiki-page "Seed")
    (let ((session (make-session)))
      (open-page-edit session "Seed")
      (let ((keys (mapcar (lambda (n) (tree-attr n :data-nav-key))
                          (find-trees (view-tree (seed.branch.demo.access::wiki-edit-view session))
                                      (lambda (n) (equal "stop" (tree-attr n :data-nav)))))))
        (is (equal "title" (first keys)))
        (is (equal "publicPage" (car (last keys))))))))
