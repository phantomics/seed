;;; setup.lisp
;;;
;;; Workspace setup for demo.access. Initializes:
;;;  - The Philo catalog (catalog.lisp, read at runtime by branches)
;;;  - A Classic blog imprint with an in-memory persistence backend
;;;    and a default writer account for the CMS demo
;;;  - A Classic wiki, with an editor account and sample pages, for the wiki
;;;    demo (SEED-0018), and the one layer through which the demo uses it

(in-package #:demo.access)

;;; ---------------------------------------------------------------------------
;;; Classic CMS setup
;;; ---------------------------------------------------------------------------

(defvar *blog*
  (classic.models.common:make-blog
   :name "Demo Blog"
   :authority "seed-demo.local"
   :authority-date "2026")
  "The Classic blog imprint backing the CMS demo. Uses in-memory persistence.")

(defvar *default-account*
  (classic.models.common:create-account
   *blog* :name "Demo Author" :role :writer)
  "Default writer account for the CMS demo.")

;;; ---------------------------------------------------------------------------
;;; The wiki demo (SEED-0018)
;;; ---------------------------------------------------------------------------

;;; The wiki has an imprint of its own, so that its pages do not join the
;;; blog's articles (SEED-D74).  The demo reaches Classic's wiki only through
;;; the functions below, which silence Classic's reports to standard output
;;; and turn its several ways of failing — a plain error for a duplicate
;;; anchor, a printed note and NIL for an unknown page or a refused
;;; transition — into one condition, so that a change in Classic touches
;;; one place.

(define-condition wiki-error (error)
  ((message :initarg :message :reader wiki-error-message))
  (:report (lambda (condition stream)
             (write-string (wiki-error-message condition) stream)))
  (:documentation "A write to the demo's wiki refused, with a message for
   the person writing."))

(defun wiki-refuse (control &rest arguments)
  (error 'wiki-error :message (apply #'format nil control arguments)))

(defmacro quietly (&body body)
  "Run BODY with standard output discarded: Classic's page functions print
   their reports."
  `(let ((*standard-output* (make-broadcast-stream)))
     ,@body))

(defvar *wiki* nil
  "The Classic wiki backing the wiki demo, with in-memory persistence.")

(defvar *wiki-account* nil
  "The wiki demo's account: an editor, who can both write and publish.")

(defun wiki-slug (anchor)
  "The slug of ANCHOR, which addresses its page: its letters and digits,
   lowercased, with each run of other characters between them made one
   hyphen, and none at either end (SEED-D78).  Letters outside ASCII are
   kept."
  (with-output-to-string (out)
    (let ((gap nil) (started nil))
      (loop :for char :across anchor
            :do (if (alphanumericp char)
                    (progn (when (and gap started) (write-char #\- out))
                           (write-char (char-downcase char) out)
                           (setf gap nil started t))
                    (setf gap t))))))

(defun wiki-page (anchor &optional (wiki *wiki*))
  "The page of WIKI whose anchor is ANCHOR, ignoring case, or NIL."
  (classic.models.common:find-page wiki anchor))

(defun wiki-missing-links (page)
  "The anchors PAGE links to that name no page, from Classic's records of
   the page's broken links, which Classic heals as the pages are written."
  (classic.models.common:page-broken-links page))

(defun wiki-pages (&optional (wiki *wiki*))
  "The pages of WIKI that are not deleted, in the order of their titles,
   ignoring case."
  (sort (remove-if-not #'classic.schema.alpha:entity-visible-p
                       (classic.models.common::all-wiki-pages wiki))
        #'string-lessp :key #'classic.schema.alpha:headline))

(defun wiki-title-problem (title &optional (wiki *wiki*))
  "Why TITLE cannot name a new page of WIKI, or NIL: a title with no letter
   or digit gives no address; one naming a page that exists, or whose slug
   another page has, gives an address that names that page."
  (let ((slug (wiki-slug title)))
    (cond ((string= "" slug)
           "A page's title needs a letter or a digit, to give the page an address.")
          ((wiki-page title wiki)
           (format nil "A page named ~s already exists." (classic.models.common:page-anchor
                                                         (wiki-page title wiki))))
          (t (let ((other (find slug (classic.models.common::all-wiki-pages wiki)
                                :key (lambda (page)
                                       (wiki-slug (classic.models.common:page-anchor page)))
                                :test #'string=)))
               (and other
                    (format nil "The page ~s already has this title's address, /wiki/~a."
                            (classic.models.common:page-anchor other) slug)))))))

(defconstant +wiki-body-limit+ 65536
  "The most octets a page's body may hold, in UTF-8: 64 KB (SEED-D83).  The
   Markdown reader has no limit of its own, and a page is rendered for
   anyone.")

(defun wiki-body-problem (body)
  "Why BODY cannot be a page's body, or NIL: it is longer than
   +WIKI-BODY-LIMIT+ octets in UTF-8."
  (let ((octets (length (babel:string-to-octets body :encoding :utf-8))))
    (when (> octets +wiki-body-limit+)
      (format nil "A page's body may hold at most 64 KB; this one holds ~:d bytes."
              octets))))

(defun write-wiki-page (title body &key (wiki *wiki*) (account *wiki-account*))
  "Write a new page of WIKI, a draft, titled TITLE, its anchor, with BODY,
   in Markdown, and return it; signal WIKI-ERROR, writing nothing, if TITLE
   cannot name a new page or BODY is too long."
  (let ((problem (or (wiki-title-problem title wiki) (wiki-body-problem body))))
    (when problem (wiki-refuse "~a" problem)))
  (quietly (classic.models.common:create-page wiki :account account :title title :body body)))

(defun revise-wiki-page (anchor &key title body (wiki *wiki*) (account *wiki-account*))
  "Give the page of WIKI whose anchor is ANCHOR the new TITLE and BODY, those
   given, keeping its anchor, by which links name it, and return it; signal
   WIKI-ERROR, changing nothing, if there is no such page or BODY is too
   long."
  (unless (wiki-page anchor wiki)
    (wiki-refuse "There is no page named ~s." anchor))
  (let ((problem (and body (wiki-body-problem body))))
    (when problem (wiki-refuse "~a" problem)))
  (or (quietly (classic.models.common:edit-page wiki anchor :account account
                                                            :title title :body body))
      (wiki-refuse "The page ~s could not be saved." anchor)))

(defun publish-wiki-page (anchor &key (wiki *wiki*) (account *wiki-account*))
  "Publish the draft of WIKI whose anchor is ANCHOR, and return it; signal
   WIKI-ERROR if there is no such page, or its workflow refuses."
  (unless (wiki-page anchor wiki)
    (wiki-refuse "There is no page named ~s." anchor))
  (or (quietly (classic.models.common:publish-page wiki anchor :account account))
      (wiki-refuse "The page ~s could not be published from its state, ~a."
                   anchor (classic.schema.alpha:current-state (wiki-page anchor wiki)))))

;;; The sample pages: something to show after every restart, since the
;;; store is in memory, with each kind of link — to a published page, to a
;;; draft, and to a page not yet written (SEED-D74).

(defparameter +sample-wiki-pages+
  '(("Welcome" :published
     "This is Seed's demonstration wiki. Its pages are written in Markdown,
and a link to another page is its title in double square brackets.

Read about [[Seed]], which edits these pages; [[Classic]], which keeps
them; and [[Lexis]], which reads and renders them. What comes next is on
the [[Roadmap]].")
    ("Seed" :published
     "Seed is a Common Lisp system for building interfaces: a form is
described once, as data, and rendered for each medium. This wiki's pages
are edited in Seed's portal, through the same kind of forms as the
[[Classic]] blog's articles, and read through [[Lexis]].")
    ("Classic" :published
     "Classic is a Common Lisp publishing engine. It keeps this wiki's
pages, their revisions and the links between them, and its composer
arranges a page for reading. The pages are edited with [[Seed]] and
rendered by [[Lexis]].")
    ("Lexis" :published
     "Lexis is a representation of documents as Lisp forms, with readers
for its own notation and for [[Markdown]], and a renderer to HTML. It
turns the links of these pages into links to the wiki's other pages, such
as [[Classic]] and [[Seed]].")
    ("Roadmap" :draft
     "Next for this demo: publishing pages, then serving them to visitors
at addresses of their own. Back to the [[Welcome]]."))
  "The demo's sample pages: each a title, its state, and its body.")

(defun make-demo-wiki ()
  "A fresh in-memory wiki holding the sample pages, and, as a second value,
   its editor account."
  (let* ((wiki (classic.models.common:make-wiki :name "Demo Wiki"
                                                :authority "seed-demo.local"
                                                :authority-date "2026"))
         (account (quietly (classic.models.common:create-account
                            wiki :name "Demo Editor" :role :editor))))
    (loop :for (title state body) :in +sample-wiki-pages+
          :do (write-wiki-page title body :wiki wiki :account account)
              (when (eq state :published)
                (publish-wiki-page title :wiki wiki :account account)))
    (values wiki account)))

(unless *wiki*
  (multiple-value-setq (*wiki* *wiki-account*) (make-demo-wiki)))

