;;;; test/test-keys.lisp
;;;;
;;;; Tests of Seed's keys system (SEED-0017): the notation (SEED-D47,
;;;; SEED-D48), vocabulary tables (SEED-D49, SEED-D50, SEED-D62, SEED-D68),
;;;; mode tables (SEED-D51, SEED-D52, SEED-D56), the resolution rule
;;;; (SEED-D67), the checks and lookups (SEED-D58), and mode manifests
;;;; (SEED-D69).

(in-package #:seed.keys.test)

;;; =======================================================================
;;; The notation
;;; =======================================================================

(in-suite keys-notation)

(def-test named-keys-and-characters ()
  "A key is a named keyword or a printable character; the space character
   is the key :space."
  (is (eq :up (canonical-press :up)))
  (is (eq :page-up (canonical-press :page-up)))
  (is (eq :kp-up (canonical-press :kp-up)))
  (is (eq :f10 (canonical-press :f10)))
  (is (eql #\h (canonical-press #\h)))
  (is (eql #\? (canonical-press #\?)))
  (is (eq :space (canonical-press #\Space))))

(def-test unknown-keys-signal ()
  "A name the notation does not know, a character that prints nothing, or
   any other object, signals an error."
  (signals keys-error (canonical-press :uppp))
  (signals keys-error (canonical-press :f25))
  (signals keys-error (canonical-press #\Tab))
  (signals keys-error (canonical-press "a")))

(def-test chords-are-canonical ()
  "A chord's modifiers may be written in any order, and are put in the
   order Shift, Control, Meta, Super, Hyper."
  (is (equal '(:shift :meta :up) (canonical-press '(:meta :shift :up))))
  (is (equal '(:control #\s) (canonical-press '(:control #\s)))))

(def-test bad-chords-signal ()
  "A chord with a repeated modifier, without a key, or with a modifier as
   its key signals an error."
  (signals keys-error (canonical-press '(:shift :shift :up)))
  (signals keys-error (canonical-press '(:shift)))
  (signals keys-error (canonical-press '(:shift :control)))
  (signals keys-error (canonical-press '(:up :shift))))

(def-test shift-with-a-letter-is-its-capital ()
  "Shift with a letter is written as the capital letter, so that the two
   ways of writing one press are one press."
  (is (eql #\A (canonical-press '(:shift #\a))))
  (is (equal '(:control #\A) (canonical-press '(:shift :control #\a))))
  (is (equal '(:shift #\/) (canonical-press '(:shift #\/)))))

(def-test sequences-are-vectors ()
  "A sequence is a vector of keys and chords, each canonical; a sequence of
   one is that press, and an empty one is an error."
  (is (equalp #((:control #\x) #\s) (canonical-press #((:control #\x) #\s))))
  (is (eq :up (canonical-press #(:up))))
  (signals keys-error (canonical-press #())))

(def-test the-platform-command-key ()
  "The virtual modifier :mod is Super on macOS and Control elsewhere."
  (is (equal '(:super #\s) (resolve-mod '(:mod #\s) :platform :macos)))
  (is (equal '(:control #\s) (resolve-mod '(:mod #\s) :platform :linux)))
  (is (equal '(:shift :control :up) (resolve-mod '(:mod :shift :up) :platform :windows))))

;;; =======================================================================
;;; Vocabulary tables
;;; =======================================================================

(in-suite keys-vocabulary)

(def-test vocabulary-checks ()
  "A vocabulary signals an error when a header names an unknown term, a row
   is wider or narrower than its header, a cell is not a key, two cells
   bind one control, a slot's control is not a modifier, or the universal
   commands are not both bound."
  (signals keys-error
    (test-vocabulary :directions '(:directions (_ :left :sideways) (:arrows :left :right))))
  (signals keys-error
    (test-vocabulary :directions '(:directions (_ :left :right) (:arrows :left))))
  (signals keys-error
    (test-vocabulary :directions '(:directions (_ :left :right) (:arrows :left :nowhere))))
  (signals keys-error
    (test-vocabulary :directions '(:directions (_ :left :right) (:arrows :left :left))))
  (signals keys-error
    (test-vocabulary :slots '(:slots (_ :alpha) (:keys #\s))))
  (signals keys-error
    (test-vocabulary :commands '(:commands (_ :menu) (:keys :context-menu))))
  (signals keys-error
    (test-vocabulary :commands '(:commands (_ :menu :exit-mode) (:keys :context-menu _)))))

(def-test the-menu-needs-a-key-that-does-not-print ()
  "A keyboard's vocabulary whose menu is bound only to a printable key
   signals an error: turning printable keys off must leave the menu, and
   through it every operation, reachable (SEED-D62)."
  (signals keys-error
    (test-vocabulary :commands '(:commands (_ :menu :exit-mode) (:letters #\m #\a)))))

(def-test a-press-becomes-a-term ()
  "A press of a vocabulary control gives its term; the modifiers held with
   it give their slots, in rank order."
  (let ((v (test-vocabulary)))
    (is (eq :up (press-term v :up)))
    (is (eq :primary (press-term v :enter)))
    (is (equal '(:beta :up) (press-term v '(:control :up))))
    (is (equal '(:alpha :gamma :down) (press-term v '(:meta :shift :down))))
    (is (eq :menu (press-term v :context-menu)))
    (is (eq :exit-mode (press-term v #\a)))))

(def-test alias-sets-off-until-enabled ()
  "A press of a control in an alias set that is off gives no term; enabled,
   it does, and Shift with one of its letters gives the term with :alpha."
  (let ((v (test-vocabulary)))
    (is (null (press-term v #\k)))
    (is (eq :up (press-term v #\k :enable '(:vi))))
    (is (equal '(:alpha :up) (press-term v #\K :enable '(:vi))))))

(def-test a-modifier-without-a-slot-gives-no-term ()
  "A press held with a modifier that has no slot is not a term."
  (let ((v (test-vocabulary)))
    (is (null (press-term v '(:super :up))))
    (is (null (press-term v '(:hyper :up))))))

(def-test a-term-has-presses ()
  "A term's presses are the controls that give it in the enabled alias
   sets, in the table's order."
  (let ((v (test-vocabulary)))
    (assert-that (term-presses v :up) (contains :up))
    (assert-that (term-presses v :up :enable '(:vi)) (contains :up #\k))
    (assert-that (term-presses v :exit-mode) (contains #\a))))

(def-test a-vocabulary-describes-its-device ()
  "A vocabulary's profile gives its device's slots, whether it has a
   keyboard's keys, and the terms it supplies."
  (let ((profile (vocabulary-profile (test-vocabulary))))
    (assert-that profile
                 (has-plist-entries :slots 3
                                    :keys (has-type '(not null))
                                    :directions (contains :left :right :up :down)
                                    :commands (contains :menu :exit-mode)))))

(def-test printable-alias-sets-are-marked ()
  "The alias sets made only of printable characters are marked, so that a
   medium can let a person turn them off (SEED-D62)."
  (assert-that (printable-alias-sets (test-vocabulary)) (contains :vi :letters)))

;;; =======================================================================
;;; Mode tables
;;; =======================================================================

(in-suite keys-modes)

(def-test mode-checks ()
  "A mode signals an error when a cell names an operation it does not
   declare, a row's head names an unknown slot or one beyond its layout's
   slots, two rows share a head, or a header names a term of another
   family."
  (signals keys-error
    (test-mode '(:layout 1 (:directions (_ :up) (() :fly)))))
  (signals keys-error
    (test-mode '(:layout 1 (:directions (_ :up) ((:zeta) :move)))))
  (signals keys-error
    (test-mode '(:layout 1 (:directions (_ :up) ((:beta) :move)))))
  (signals keys-error
    (test-mode '(:layout 1 (:directions (_ :up) (() :move) (() :move)))))
  (signals keys-error
    (test-mode '(:layout 1 (:directions (_ :primary) (() :move))))))

(def-test a-term-gives-an-operation ()
  "A term, with its slots, gives the operation its cell names; a row of one
   cell gives its operation with the column's term as argument."
  (let ((m (test-mode)))
    (is (equal '(:move :up) (mode-operation m :up)))
    (is (equal '(:move :left) (mode-operation m :left)))
    (is (equal '(:bank :previous) (mode-operation m '(:beta :up))))
    (is (equal '(:engage) (mode-operation m :primary)))
    (is (null (mode-operation m :secondary)))
    (is (null (mode-operation m '(:beta :left))))
    (is (null (mode-operation m '(:gamma :up))))))

(def-test a-device-uses-the-richest-layout-it-can ()
  "A device uses the layout with the most slots it can supply; with fewer
   than any layout needs, the smallest layout without the rows it cannot
   supply."
  (let ((m (spreadsheet-mode)))
    (is (equal '(:extend-jump :up) (mode-operation m '(:alpha :beta :up) :slots 3)))
    (is (equal '(:shift-cells :up) (mode-operation m '(:gamma :up) :slots 3)))
    (is (equal '(:shift-cells :up) (mode-operation m '(:alpha :beta :up) :slots 2)))
    (is (null (mode-operation m '(:gamma :up) :slots 2)))
    (is (equal '(:extend :up) (mode-operation m '(:alpha :up) :slots 1)))
    (is (null (mode-operation m '(:beta :up) :slots 1)))))

(def-test an-operation-has-presses ()
  "An operation's presses on a device combine its cells with the
   vocabulary's controls for their terms and slots."
  (let ((m (test-mode)) (v (test-vocabulary)))
    (assert-that (operation-presses m '(:bank :previous) v) (contains '(:control :up)))
    (assert-that (operation-presses m '(:bank :previous) v :enable '(:vi))
                 (contains '(:control :up) '(:control #\k)))
    (assert-that (operation-presses m '(:engage) v) (contains :enter))))

(def-test modes-declare-how-they-stack ()
  "A mode is transparent and pushed by the server unless it says it is
   opaque or local."
  (is-false (keymode-opaque-p (test-mode)))
  (is-false (keymode-local-p (test-mode)))
  (is-true (keymode-opaque-p (test-mode '(:opaque t))))
  (is-true (keymode-local-p (test-mode '(:local t)))))

(def-test local-modes-may-go-unreported ()
  "A mode is reported to the server unless it is local and says it is not,
   as a mode that needs nothing from the server until it ends; a mode the
   server pushes cannot go unreported (SEED-0022)."
  (is-true (keymode-reported-p (test-mode)))
  (is-true (keymode-reported-p (test-mode '(:local t))))
  (is-false (keymode-reported-p (test-mode '(:local t) '(:reported nil))))
  (signals keys-error (test-mode '(:reported nil))))

;;; =======================================================================
;;; The resolution rule
;;; =======================================================================

(in-suite keys-resolution)

(def-test a-press-resolves-to-one-plane ()
  "A press of a vocabulary control resolves on the abstract plane, as a
   term with slots; any other press stays on the keyboard plane, as its
   chord (SEED-D67)."
  (let ((v (test-vocabulary)))
    (is (equal '(:abstract (:beta :up))
               (multiple-value-list (resolve-press v '(:control :up)))))
    (is (equal '(:keyboard (:control #\s))
               (multiple-value-list (resolve-press v '(:control #\s)))))
    (is (equal '(:keyboard #\h)
               (multiple-value-list (resolve-press v #\h))))
    (is (equal '(:abstract :left)
               (multiple-value-list (resolve-press v #\h :enable '(:vi)))))
    (is (equal '(:keyboard (:super :up))
               (multiple-value-list (resolve-press v '(:super :up)))))))

;;; =======================================================================
;;; Mode manifests
;;; =======================================================================

(in-suite keys-manifest)

(defun parsed-manifest (&rest keys)
  "The test vocabulary's and test modes' manifest, as JSON parsed back."
  (com.inuoe.jzon:parse
   (manifest-json (apply #'mode-manifest (test-vocabulary)
                         (list (test-mode) (test-mode '(:opaque t) '(:local t)))
                         keys))))

(defun manifest-bindings (manifest)
  (coerce (gethash "bindings" (gethash "vocabulary" manifest)) 'list))

(def-test manifest-carries-the-vocabulary ()
  "A manifest carries the device's enabled bindings, each a family, an
   alias set, a term and a control, and its slots' controls."
  (let* ((manifest (parsed-manifest))
         (bindings (manifest-bindings manifest))
         (up (find "up" bindings :key (lambda (b) (gethash "term" b)) :test #'equal))
         (slots (coerce (gethash "slots" (gethash "vocabulary" manifest)) 'list)))
    (assert-that up
                 (has-hash-entries "family" "directions"
                                   "set" "arrows"
                                   "control" (has-hash-entries
                                              "key" "up"
                                              "modifiers" (has-all (has-type 'vector)
                                                                   (has-length 0)))))
    (is (null (find "vi" bindings :key (lambda (b) (gethash "set" b)) :test #'equal)))
    (assert-that (first slots) (has-hash-entries "slot" "alpha" "control" "shift"))
    (is (= 3 (gethash "slotCount" (gethash "vocabulary" manifest))))))

(def-test manifest-enables-alias-sets ()
  "Alias sets enabled for the manifest are in it."
  (is (find "vi" (manifest-bindings (parsed-manifest :enable '(:vi)))
            :key (lambda (b) (gethash "set" b)) :test #'equal)))

(def-test manifest-carries-the-modes ()
  "A manifest carries each mode: its name, whether it is opaque or local,
   its operations, and the cells of the layout the device uses, each with
   its slots, term, operation and arguments."
  (let* ((modes (coerce (gethash "modes" (parsed-manifest)) 'list))
         (mode (first modes))
         (cells (coerce (gethash "cells" mode) 'list))
         (bank (find-if (lambda (c) (and (equal "up" (gethash "term" c))
                                         (equalp #("beta") (gethash "slots" c))))
                        cells))
         (move (find-if (lambda (c) (and (equal "left" (gethash "term" c))
                                         (equalp #() (gethash "slots" c))))
                        cells)))
    (assert-that mode
                 (has-hash-entries "name" "test-mode"
                                   "opaque" nil
                                   "layoutSlots" 2
                                   "operations" (has-item (has-hash-entries "label" "Engage"))))
    (assert-that (second modes) (has-hash-entries "opaque" t "local" t "reported" t))
    (assert-that bank
                 (has-hash-entries "operation" "bank"
                                   "arguments" (contains-in-any-order "previous")))
    (assert-that move
                 (has-hash-entries "operation" "move"
                                   "arguments" (contains-in-any-order "left")))))

;;; =======================================================================
;;; The standard tables
;;; =======================================================================

(in-suite keys-standard)

(def-test the-keyboard-vocabulary ()
  "The keyboard's vocabulary has five slots — Shift, Control, Meta, Super
   and Hyper — the arrows and the keypad for directions, hjkl off, Seed's
   trigger keys, the Menu key or Shift with F10 for the menu, and a to
   leave a mode (SEED-D49, SEED-D50, SEED-D62, SEED-D68)."
  (let ((v (find-vocabulary 'keyboard)))
    (is (= 5 (getf (vocabulary-profile v) :slots)))
    (is (equal '(:alpha :beta :gamma :delta :epsilon :up)
               (press-term v '(:shift :control :meta :super :hyper :up))))
    (is (eq :up (press-term v :kp-up)))
    (is (null (press-term v #\k)))
    (is (eq :primary (press-term v :enter)))
    (is (eq :secondary (press-term v :space)))
    (is (eq :cross (press-term v :tab)))
    (is (eq :anti (press-term v :escape)))
    (is (eq :menu (press-term v :context-menu)))
    (is (eq :menu (press-term v '(:shift :f10))))
    (is (eq :exit-mode (press-term v #\a)))
    (assert-that (printable-alias-sets v) (contains :vi :letters))))

(def-test the-form-tree-mode ()
  "The form-tree mode moves the point with the directions, steps along the
   pane's row with :beta and Up or Down, engages with Enter, alternates with
   Space, cancels with Escape, and leaves Tab unbound until section movement
   (SEED-0015, step 8)."
  (let ((m (find-keymode 'form-tree)))
    (is (equal '(:move :down) (mode-operation m :down)))
    (is (equal '(:bank :next) (mode-operation m '(:beta :down))))
    (is (equal '(:engage) (mode-operation m :primary)))
    (is (equal '(:alternate) (mode-operation m :secondary)))
    (is (null (mode-operation m :cross)))
    (is (equal '(:cancel) (mode-operation m :anti)))
    (is-false (keymode-opaque-p m))
    (is-false (keymode-local-p m))))

(def-test the-field-editing-mode ()
  "A field's edit mode is opaque and local: Enter submits a field that
   submits itself, and Escape leaves (SEED-D60, SEED-D69)."
  (let ((m (find-keymode 'field-editing)))
    (is (equal '(:submit) (mode-operation m :primary)))
    (is (equal '(:cancel) (mode-operation m :anti)))
    (is (null (mode-operation m :up)))
    (is-true (keymode-opaque-p m))
    (is-true (keymode-local-p m))))

(def-test the-carrying-mode ()
  "Carrying an item is opaque, local and not reported: Left and Right seek
   the previous and next gap with the drop cursor, as they move the point
   among siblings; Up and Down, kept for moves between levels, do nothing;
   Enter or Space places the item, Escape puts it back, and Tab does nothing
   (SEED-D116)."
  (let ((m (find-keymode 'carrying)))
    (is (equal '(:seek :previous) (mode-operation m :left)))
    (is (equal '(:seek :next) (mode-operation m :right)))
    (is (null (mode-operation m :up)))
    (is (null (mode-operation m :down)))
    (is (equal '(:place) (mode-operation m :primary)))
    (is (equal '(:place) (mode-operation m :secondary)))
    (is (equal '(:cancel) (mode-operation m :anti)))
    (is (null (mode-operation m :cross)))
    (is-true (keymode-opaque-p m))
    (is-true (keymode-local-p m))
    (is-false (keymode-reported-p m))
    (is-true (keymode-reported-p 'field-editing))))

(def-test the-standard-presses ()
  "On the keyboard, the form-tree mode's step back along the pane's row is
   Control with Up, on the arrows or the keypad."
  (assert-that (operation-presses (find-keymode 'form-tree) '(:bank :previous)
                                  (find-vocabulary 'keyboard))
               (contains '(:control :up) '(:control :kp-up))))

(def-test run-suite-rejects-unknown-names (:suite keys)
  "Running a suite by a name that names no suite is an error, not a run
   of nothing that passes."
  (signals error (run-suite :no-such-suite-anywhere))
  (signals error (run-suite "no-such-suite-anywhere")))
