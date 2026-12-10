;;;; public.lisp
;;;;
;;;; The wiki demo's public face (SEED-0018, W3): the published pages of the
;;;; wiki, served by the portal under /wiki/ (SEED-D77) to anyone, without a
;;;; session.  A page's content is composed by classic.composer and rendered
;;;; by lexis.html (SEED-D76), and placed in a page frame of Seed's own, with
;;;; its backlinks; the index lists the published pages.  Visitors see only
;;;; published pages (SEED-D79), and a link to any other page is marked as
;;;; not available (SEED-D80).

(in-package #:demo.access)

(defparameter *wiki-public-prefix* "/wiki/"
  "The address under which the portal serves the wiki's public face, which
   the face's own links name (SEED-D78).")

(defvar *public-wiki* nil
  "The wiki whose page the public face is composing, bound while it does.
   Outside a composition it is NIL, and the face's methods for the
   composer's hooks give the composer's defaults.")

(defun wiki-published-p (page)
  "Whether PAGE is published, and so seen by visitors."
  (and page
       (classic.schema.alpha:entity-visible-p page)
       (equal "published" (classic.schema.alpha:current-state page))))

(defun wiki-published-pages (&optional (wiki *wiki*))
  "The published pages of WIKI, in the order of their titles."
  (remove-if-not #'wiki-published-p (wiki-pages wiki)))

(defun wiki-page-href (page)
  "The public address of PAGE: the face's prefix and its anchor's slug,
   percent-encoded, as letters outside ASCII are kept in it (SEED-D78)."
  (concatenate 'string *wiki-public-prefix*
               (quri:url-encode (wiki-slug (classic.models.common:page-anchor page)))))

(defun wiki-public-page (slug &optional (wiki *wiki*))
  "The published page of WIKI whose address is SLUG, or NIL."
  (find slug (wiki-published-pages wiki)
        :key (lambda (page) (wiki-slug (classic.models.common:page-anchor page)))
        :test #'string=))

(defun wiki-name (wiki)
  "The name WIKI was made with."
  (classic.schema:label (classic.models.common:imprint-publication wiki)))

;;; The composer's hooks, for wiki pages.  They are generic functions
;;; specialised on Classic's class, which hold for every wiki page in the
;;; image, so they apply only while the face composes, with the wiki bound;
;;; the composition context carries no imprint.

(defun wiki-link-form (target display)
  "The Lexis form of a link to the page TARGET names, showing DISPLAY: a
   link to its address if it is published, else the missing mark, a span
   of the class wiki-missing (SEED-D80).  The mark's title says why to
   those who point at it; its last part, hidden from sight by the face's
   stylesheet, says it to those who listen.  Its texts are in elements of
   their own, since Lexis joins the strings beside one another, an
   attribute's value among them."
  (let ((page (wiki-page target *public-wiki*)))
    (if (wiki-published-p page)
        `(lexis::web-link (lexis::@ :uri ,(wiki-page-href page)) ,display)
        `(lexis::passthrough (lexis::@ :medium :html)
                             (:span :class "wiki-missing" :title "This page is not available"
                                    (:span ,display)
                                    (:span :class "wiki-unseen" (:span " (page not available)")))))))

(defmethod classic.composer:markdown-options
    (context (entity classic.models.common:wiki-page) slot-name)
  "While the face composes a page, its wiki links are resolved to the
   wiki's pages."
  (declare (ignore context slot-name))
  (if *public-wiki*
      (list :wiki-link-resolver #'wiki-link-form)
      (call-next-method)))

(defmethod classic.composer:entity-href (context (entity classic.models.common:wiki-page))
  "While the face composes a page, a published page's address."
  (declare (ignore context))
  (if *public-wiki*
      (and (wiki-published-p entity) (wiki-page-href entity))
      (call-next-method)))

;;; The page's content.

(defun lift-section-title (feature title)
  "A Lexis document of FEATURE, the composer's content of a page: a section
   titled by the page's title, whose title becomes the document's, and so
   the page's h1, and whose content follows.  Content of any other shape is
   kept whole under TITLE."
  (flet ((tag-p (form name)
           (and (consp form) (symbolp (first form)) (string= name (symbol-name (first form))))))
    (if (and (tag-p feature "SECTION") (tag-p (second feature) "@"))
        `(lexis::document (lexis::@ :title ,(getf (rest (second feature)) :title title))
                          ,@(cddr feature))
        `(lexis::document (lexis::@ :title ,title) ,@(and feature (list feature))))))

(defun wiki-page-article (page wiki)
  "PAGE's content as a Spinneret tree: composed by classic.composer, without
   the theme's frame, with WIKI bound for the composer's hooks, and rendered
   by lexis.html; or, for a body over the limit, a note in its place, the
   body unread (SEED-D83)."
  (let* ((title (classic.schema.alpha:headline page))
         (document
           (if (wiki-body-problem (or (classic.schema.alpha:body page) ""))
               `(lexis::document (lexis::@ :title ,title)
                                 (lexis::paragraph "This page is too long to show."))
               (let ((*public-wiki* wiki))
                 (lift-section-title
                  (classic.composer:compose-feature
                   (classic.composer:make-context
                    :strategy (classic.models.common:imprint-strategy wiki)
                    :publication (classic.models.common:imprint-publication wiki)
                    :entity page))
                  title)))))
    ;; The text is not processed as Lexis's inline markup: it is the
    ;; Markdown reader's, and titles are the authors' plain text.
    (lexis.html:render-html-tree (lexis:parse-document document))))

(defun wiki-backlinks (page wiki)
  "The published pages of WIKI that link to PAGE, from Classic's records,
   in the order of their titles."
  (let ((from (classic.models.common:page-linked-from page)))
    (remove-if-not (lambda (other)
                     (member (classic:uri-string (classic.schema:uri other)) from
                             :test #'string=))
                   (wiki-published-pages wiki))))

(defun wiki-page-list (pages class)
  "A list of PAGES, each its title linked to its address, of CLASS."
  `(:ul :class ,class
        ,@(mapcar (lambda (page)
                    `(:li (:a :href ,(wiki-page-href page)
                              ,(classic.schema.alpha:headline page))))
                  pages)))

(defun wiki-backlinks-aside (page wiki)
  "The published pages linking to PAGE, as \"What links here\", or NIL."
  (let ((pages (wiki-backlinks page wiki)))
    (and pages
         `(:aside :class "wiki-backlinks" :aria-labelledby "wiki-backlinks-heading"
                  (:h2 :id "wiki-backlinks-heading" "What links here")
                  ,(wiki-page-list pages "wiki-backlinks-list")))))

(defun wiki-index-article (wiki)
  "The index: the published pages of WIKI, alphabetically, or a note that
   there are none."
  (let ((pages (wiki-published-pages wiki)))
    `(:article (:header (:h1 "Pages"))
               ,(if pages
                    (wiki-page-list pages "wiki-index")
                    '(:p "No pages have been published yet.")))))

(defun wiki-not-found-article ()
  "The content of a page not found: a short note, linking to the index."
  `(:article (:header (:h1 "This page is not available"))
             (:p "No published page has this address. "
                 (:a :href ,*wiki-public-prefix* "See the pages that are") ".")))

;;; The frame and the answers.

(defun wiki-frame (wiki title &rest content)
  "A whole HTML document, as a Spinneret tree, titled TITLE, holding
   CONTENT under a header that names WIKI and links to its index."
  `(:html :lang "en"
          (:head (:meta :charset "utf-8")
                 (:meta :name "viewport" :content "width=device-width, initial-scale=1")
                 (:title ,title)
                 (:link :rel "stylesheet"
                        :href ,(concatenate 'string *wiki-public-prefix* "wiki.css")))
          (:body (:header :class "wiki-header"
                          (:a :href ,*wiki-public-prefix* ,(wiki-name wiki)))
                 (:main ,@(remove nil content)))))

(defun wiki-public-document (path &optional (wiki *wiki*))
  "The document the face shows at PATH, the rest of an address under its
   prefix, as a Spinneret tree: the index for the empty path, a published
   page at its slug; or NIL."
  (if (string= path "")
      (wiki-frame wiki (wiki-name wiki) (wiki-index-article wiki))
      (let ((page (wiki-public-page path wiki)))
        (and page
             (wiki-frame wiki (format nil "~a — ~a" (classic.schema.alpha:headline page)
                                      (wiki-name wiki))
                         (wiki-page-article page wiki)
                         (wiki-backlinks-aside page wiki))))))

(defun render-document (tree)
  "The HTML of TREE, a whole document as a Spinneret tree, after its
   doctype, which Spinneret does not write for a tree.  It is printed
   without Spinneret's indentation, and without the spaces it puts after
   each string, which would come between a link and the punctuation after
   it: the text is as Lexis gives it."
  (with-output-to-string (stream)
    (write-line "<!DOCTYPE html>" stream)
    (let ((spinneret:*html* stream)
          (spinneret:*suppress-inserted-spaces* t)
          (*print-pretty* nil))
      (spinneret:interpret-html-tree tree))))

(defparameter +wiki-stylesheet+
  "body { margin: 0 auto; max-width: 44rem; padding: 0 1rem 2rem;
       font: 1.0625rem/1.6 system-ui, sans-serif; color: #1f1f1f; background: #fff; }
a { color: #0b55b4; }
a:focus-visible { outline: 3px solid #0b55b4; outline-offset: 2px; }
.wiki-header { padding: .75rem 0; border-bottom: 1px solid #c8c8c8; margin-bottom: 1.5rem; }
.wiki-header a { font-weight: 600; text-decoration: none; }
h1 { line-height: 1.25; }
.wiki-missing { color: #a00000; border-bottom: 1px dashed #a00000; cursor: help; }
.wiki-unseen { position: absolute; width: 1px; height: 1px; overflow: hidden;
               clip: rect(0 0 0 0); white-space: nowrap; }
.wiki-backlinks { margin-top: 2.5rem; padding-top: .5rem; border-top: 1px solid #c8c8c8; }
.wiki-backlinks h2 { font-size: 1.1rem; }
"
  "The face's stylesheet, for its frame, the index, backlinks and the
   missing mark, which is marked by more than its colour.")

(defun wiki-public-answer (path &optional (wiki *wiki*))
  "The face's answer at PATH, as the HTTP contact takes it (SEED-D77): the
   stylesheet at wiki.css, as CSS; the document at PATH, as HTML; or, for
   an address naming no published page, a page saying so, with the status
   404.  Slugs hold no dots, so no page's address is the stylesheet's."
  (cond ((string= path "wiki.css")
         (list :body +wiki-stylesheet+ :content-type "text/css; charset=utf-8"))
        (t (let ((document (wiki-public-document path wiki)))
             (if document
                 (render-document document)
                 (list :status 404
                       :body (render-document
                              (wiki-frame wiki (format nil "Not available — ~a" (wiki-name wiki))
                                          (wiki-not-found-article)))))))))
