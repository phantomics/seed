;;;; test/test-wiki-public.lisp
;;;;
;;;; Tests of the wiki demo's public face (SEED-0018, W3), called as a
;;;; function, without HTTP: published pages composed in Seed's frame, their
;;;; links and the marks of links to pages not available, backlinks, the
;;;; index, the stylesheet, and the pages not found.

(in-package #:seed.cms.test)

(in-suite cms-wiki-public)

(def-test the-index-lists-published-pages-alphabetically ()
  "The index, at the empty path, links to each published page by its
   title, alphabetically, and leaves drafts out."
  (with-clean-wiki
    (publish-test-page "Seed")
    (publish-test-page "Classic")
    (write-test-page "Roadmap")
    (let ((list (first-tree (public-document "") (classed "wiki-index"))))
      (assert-that (link-pairs list)
                   (contains '("Classic" "/wiki/classic") '("Seed" "/wiki/seed"))))))

(def-test an-empty-index-says-so ()
  "The index of a wiki with no published pages says that none are."
  (with-clean-wiki
    (write-test-page "Roadmap")
    (let ((document (public-document "")))
      (is (null (first-tree document (classed "wiki-index"))))
      (is (search "No pages have been published yet" (tree-text document))))))

(def-test a-page-is-headed-by-its-title ()
  "A page's title is its document's one h1, and, with the wiki's name, its
   head's title; the headings of its body follow as h2."
  (with-clean-wiki
    (publish-test-page "Seed" (format nil "Intro.~%~%## Details~%~%More."))
    (let ((document (public-document "seed")))
      (assert-that (mapcar #'tree-text (find-trees document (tagged :h1))) (contains "Seed"))
      (assert-that (mapcar #'tree-text (find-trees document (tagged :h2))) (has-item "Details"))
      (is (string= "Seed — Test Wiki" (tree-text (first-tree document (tagged :title))))))))

(def-test a-page-renders-its-body ()
  "A published page renders its Markdown body."
  (with-clean-wiki
    (publish-test-page "Seed" "Seed is a *system* for interfaces.")
    (let ((document (public-document "seed")))
      (is (search "Seed is a system for interfaces." (tree-text document)))
      (is-true (first-tree document (tagged :em))))))

(def-test links-to-published-pages-are-links ()
  "A link to a published page is a link to its address, showing the
   link's text or its display text."
  (with-clean-wiki
    (publish-test-page "Classic")
    (publish-test-page "Seed" "Kept by [[Classic]], the [[Classic|engine]].")
    (assert-that (link-pairs (first-tree (public-document "seed") (tagged :article)))
                 (contains '("Classic" "/wiki/classic") '("engine" "/wiki/classic")))))

(def-test links-to-pages-not-available-are-marked ()
  "A link to a page that does not exist, or to a draft, is not a link but
   the missing mark: a span of the class wiki-missing, titled to say the
   page is not available, showing the link's text, and saying it too in a
   part the stylesheet hides from sight."
  (with-clean-wiki
    (write-test-page "Roadmap")
    (publish-test-page "Seed" "See [[Nowhere]] and the [[Roadmap]].")
    (let* ((article (first-tree (public-document "seed") (tagged :article)))
           (marks (find-trees article (classed "wiki-missing"))))
      (is (null (find-trees article (tagged :a))))
      (assert-that (mapcar (lambda (mark) (tree-text (first (tree-children mark)))) marks)
                   (contains "Nowhere" "Roadmap"))
      (assert-that (mapcar (lambda (mark) (tree-attr mark :title)) marks)
                   (every-item "This page is not available"))
      (assert-that (mapcar (lambda (mark) (tree-text (first-tree mark (classed "wiki-unseen")))) marks)
                   (every-item " (page not available)")))))

(def-test backlinks-list-published-pages-only ()
  "A page lists the published pages that link to it, and not the drafts
   that do; a page nothing published links to lists none."
  (with-clean-wiki
    (publish-test-page "Seed")
    (publish-test-page "Lexis" "Used by [[Seed]].")
    (write-test-page "Roadmap" "About [[Seed]].")
    (assert-that (link-pairs (first-tree (public-document "seed") (classed "wiki-backlinks")))
                 (contains '("Lexis" "/wiki/lexis")))
    (is (null (first-tree (public-document "lexis") (classed "wiki-backlinks"))))))

(def-test drafts-and-unknown-paths-are-not-found ()
  "A draft's address and an address naming no page have no document, and
   are answered with a 404 page linking to the index."
  (with-clean-wiki
    (write-test-page "Roadmap")
    (is (null (public-document "roadmap")))
    (is (null (public-document "nowhere")))
    (dolist (path '("roadmap" "nowhere" "seed/extra"))
      (let ((answer (public-answer path)))
        (assert-that answer (has-plist-entries :status 404))
        (is (search "<a href=\"/wiki/\">See the pages that are</a>" (getf answer :body)))))))

(def-test pages-are-found-by-their-slugs ()
  "A page is found at its slug, which its links name, whatever the case of
   the link; letters outside ASCII are kept, percent-encoded in links."
  (with-clean-wiki
    (publish-test-page "AC/DC")
    (publish-test-page "Café Ü")
    (publish-test-page "Seed" "Hear [[ac/dc]] at the [[Café Ü]].")
    (is-true (public-document "ac-dc"))
    (is-true (public-document "café-ü"))
    (assert-that (link-pairs (first-tree (public-document "seed") (tagged :article)))
                 (contains '("ac/dc" "/wiki/ac-dc") '("Café Ü" "/wiki/caf%C3%A9-%C3%BC")))))

(def-test text-and-links-are-served-as-written ()
  "A page as served keeps its text as written around its links and marks:
   no space is put between a link and the punctuation after it."
  (with-clean-wiki
    (publish-test-page "Classic")
    (publish-test-page "Seed" "Kept by [[Classic]], not by [[Nowhere]].")
    (let ((html (public-answer "seed")))
      (is (search "Kept by <a href=/wiki/classic>Classic</a>, not by" html))
      (is (search "(page not available)</span></span></span>." html)))))

(def-test html-in-a-body-is-escaped ()
  "HTML in a page's body is shown as text, and a link with a scheme not
   allowed is reduced to its text, in the page as served."
  (with-clean-wiki
    (publish-test-page "Seed" "<script>alert(1)</script> and [a link](javascript:alert(1)).")
    (let ((html (public-answer "seed")))
      (is (null (search "<script" html)))
      (is (search "&lt;script" html))
      (is (null (search "javascript:" html))))))

(def-test a-page-is-served-in-seed-s-frame ()
  "A page is served as a whole HTML document: its stylesheet linked, and a
   header naming the wiki, linking to the index."
  (with-clean-wiki
    (publish-test-page "Seed")
    (let ((document (public-document "seed")))
      (is (string= "/wiki/wiki.css" (tree-attr (first-tree document (tagged :link)) :href)))
      (assert-that (link-pairs (first-tree document (tagged :header)))
                   (contains '("Test Wiki" "/wiki/"))))
    (let ((html (public-answer "seed")))
      (is (stringp html))
      (is (eql 0 (search "<!DOCTYPE html>" html :test #'char-equal))))))

(def-test the-stylesheet-is-served-as-css ()
  "The face answers wiki.css with its stylesheet, as CSS, which styles the
   missing mark."
  (let ((answer (public-answer "wiki.css")))
    (assert-that answer (has-plist-entries :content-type "text/css; charset=utf-8"))
    (is (search ".wiki-missing" (getf answer :body)))))

(def-test a-body-too-long-is-not-rendered ()
  "A page whose body is over the limit, stored around the access layer, is
   served with a note in place of its body, which is not read."
  (with-clean-wiki
    (publish-test-page "Seed")
    (setf (classic.schema.alpha:body (demo.access:wiki-page "Seed"))
          (make-string (1+ demo.access:+wiki-body-limit+) :initial-element #\a))
    (let ((document (public-document "seed")))
      (is (search "too long to show" (tree-text document)))
      (is (null (search "aaaa" (tree-text document)))))))

(def-test the-composer-s-hooks-hold-only-for-the-face ()
  "The face's methods for the composer's hooks apply only while it composes
   a page: otherwise a wiki page has the composer's defaults, no link
   resolver and no address."
  (with-clean-wiki
    (publish-test-page "Seed")
    (let ((page (demo.access:wiki-page "Seed")))
      (is (null (classic.composer:markdown-options nil page 'classic.schema:body)))
      (is (null (classic.composer:entity-href nil page))))))

(def-test the-branch-answers-through-the-portal ()
  "The branch :wiki-public answers the portal's public fetch, which grows
   it through the portal with no session, as the face's function does."
  (with-clean-wiki
    (publish-test-page "Seed" "A system.")
    (let ((fetch (nth-value 1 (pla.browser.maple:make-public-fetch
                               '(("/wiki/" :demo.access :wiki-public))
                               'portal.demo1::grow :portal.demo1))))
      (is (search "A system." (funcall fetch "/wiki/" "seed")))
      (assert-that (funcall fetch "/wiki/" "nowhere") (has-plist-entries :status 404)))))
