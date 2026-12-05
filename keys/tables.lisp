;;;; tables.lisp
;;;;
;;;; What every kind of table shares: the vocabulary's terms, the ranked
;;;; slots, and the grid itself — a header row naming its columns, rows headed
;;;; by their heads, and _ for an empty cell, after SpecOps's defcodetable
;;;; (SEED-0017, "The tables").

(in-package #:seed.keys)

(defparameter +directions+ '(:left :right :up :down))
(defparameter +triggers+ '(:primary :secondary :cross :anti))
(defparameter +commands+ '(:menu :exit-mode)
  "The universal commands every device binds (SEED-D50).")
(defparameter +slots+ '(:alpha :beta :gamma :delta :epsilon)
  "The modifier slots, in rank order (SEED-D49, SEED-D68).")

(defun slot-rank (slot)
  "SLOT's rank, from 1 for :alpha."
  (let ((position (position slot +slots+)))
    (and position (1+ position))))

(defun sort-slots (slots)
  (sort (copy-list slots) #'< :key #'slot-rank))

(defun empty-cell-p (cell)
  "True for _, the mark of an empty cell, in whatever package it was read."
  (and (symbolp cell) (not (keywordp cell)) (string= "_" (symbol-name cell))))

(defun parse-grid (clause terms what)
  "The header's terms and the rows of the grid CLAUSE, a list of its name,
   its header — _ followed by terms from TERMS — and its rows, each a head
   followed by cells.  Signal a KEYS-ERROR for a header naming a term not in
   TERMS; WHAT names the grid in messages.  Rows are returned as (head .
   cells), unchecked for width."
  (destructuring-bind (name &optional header &rest rows) clause
    (declare (ignore name))
    (unless (and (consp header) (empty-cell-p (first header)))
      (keys-error "the ~a has no header beginning with _" what))
    (let ((columns (rest header)))
      (dolist (term columns)
        (unless (member term terms)
          (keys-error "the ~a's header names ~s, which is not one of ~s" what term terms)))
      (when (/= (length columns) (length (remove-duplicates columns)))
        (keys-error "the ~a's header repeats a term" what))
      (dolist (row rows)
        (unless (consp row)
          (keys-error "the ~a has a row ~s that is not a list" what row)))
      (values columns rows))))

(defun json-name (keyword)
  "KEYWORD as JSON writes names: in lower case."
  (string-downcase (symbol-name keyword)))
