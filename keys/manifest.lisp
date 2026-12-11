;;;; manifest.lisp
;;;;
;;;; Mode manifests (SEED-D69): what a client needs to run a stack of modes
;;;; on its device — the device's enabled bindings and slots, and each mode's
;;;; operations and the cells of the layout the device uses — as data, which
;;;; a medium renders into its own input handling (SEED-D59).

(in-package #:seed.keys)

(defun json-object (&rest pairs)
  "A hash table of PAIRS, alternating names and values, for jzon."
  (let ((table (make-hash-table :test #'equal)))
    (loop :for (name value) :on pairs :by #'cddr
          :do (setf (gethash name table) value))
    table))

(defun json-array (list)
  "LIST as a vector, so that jzon writes an array even when it is empty."
  (coerce list 'vector))

(defun json-key (key)
  (if (characterp key) (string key) (json-name key)))

(defun json-value (value)
  "VALUE as a manifest writes an argument: keywords as names."
  (if (keywordp value) (json-name value) value))

(defun json-control (vocabulary control)
  "CONTROL as an object of its key and modifiers."
  (multiple-value-bind (modifiers key)
      (if (vocabulary-keys vocabulary)
          (if (consp control)
              (values (butlast control) (first (last control)))
              (values nil control))
          (control-parts vocabulary control))
    (json-object "key" (json-key key)
                 "modifiers" (json-array (mapcar #'json-name modifiers)))))

(defun vocabulary-manifest (vocabulary enable)
  (json-object
   "name" (json-name (vocabulary-name vocabulary))
   "keys" (and (vocabulary-keys vocabulary) t)
   "slotCount" (vocabulary-slot-count vocabulary :enable enable)
   "bindings" (json-array
               (loop :for (family set term control) :in (vocabulary-entries vocabulary)
                     :when (set-enabled-p vocabulary set enable)
                       :collect (json-object "family" (json-name family)
                                             "set" (json-name set)
                                             "term" (json-name term)
                                             "control" (json-control vocabulary control))))
   "slots" (json-array
            (loop :for (set slot modifier) :in (vocabulary-slots vocabulary)
                  :when (set-enabled-p vocabulary set enable)
                    :collect (json-object "slot" (json-name slot)
                                          "control" (json-name modifier))))))

(defun keymode-manifest (keymode slots)
  (multiple-value-bind (cells layout-slots) (keymode-layout keymode slots)
    (json-object
     "name" (json-name (keymode-name keymode))
     "opaque" (and (keymode-opaque keymode) t)
     "local" (and (keymode-local keymode) t)
     "reported" (and (keymode-reported keymode) t)
     "layoutSlots" layout-slots
     "operations" (json-array
                   (loop :for operation :in (keymode-operations keymode)
                         :collect (json-object "name" (json-name (getf operation :name))
                                               "label" (getf operation :label)
                                               "description" (getf operation :description)
                                               "group" (let ((group (getf operation :group)))
                                                         (if group (json-name group) 'null)))))
     "cells" (json-array
              (loop :for (head term operation) :in cells
                    :collect (json-object "slots" (json-array (mapcar #'json-name head))
                                          "term" (json-name term)
                                          "operation" (json-name (first operation))
                                          "arguments" (json-array
                                                       (mapcar #'json-value (rest operation)))))))))

(defun mode-manifest (vocabulary keymodes &key enable)
  "The manifest of KEYMODES, a stack's modes bottom to top, on VOCABULARY's
   device, with the alias sets in ENABLE enabled beyond those on by default
   (SEED-D69).  JSON-ready data; see MANIFEST-JSON."
  (let ((vocabulary (find-vocabulary vocabulary)))
    (json-object
     "vocabulary" (vocabulary-manifest vocabulary enable)
     "modes" (json-array
              (let ((slots (vocabulary-slot-count vocabulary :enable enable)))
                (loop :for keymode :in keymodes
                      :collect (keymode-manifest (find-keymode keymode) slots)))))))

(defun manifest-json (manifest)
  "MANIFEST as the JSON text a client receives."
  (com.inuoe.jzon:stringify manifest))
