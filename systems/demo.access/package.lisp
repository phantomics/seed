;;;; package.lisp

(defpackage #:demo.access
  (:use #:cl)
  (:export #:*blog* #:*default-account*
           ;; The wiki demo (SEED-0018)
           #:*wiki* #:*wiki-account* #:wiki-error #:wiki-error-message
           #:wiki-slug #:wiki-page #:wiki-pages #:wiki-title-problem
           #:write-wiki-page #:publish-wiki-page #:make-demo-wiki
           #:revise-wiki-page #:wiki-body-problem #:+wiki-body-limit+
           #:wiki-missing-links
           ;; Its public face (SEED-0018, W3)
           #:*wiki-public-prefix* #:wiki-public-document #:wiki-public-answer
           #:wiki-page-href #:wiki-published-p))
