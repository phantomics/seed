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
