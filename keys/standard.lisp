;;;; standard.lisp
;;;;
;;;; The standard tables of SEED-0015's step 8: the keyboard's vocabulary,
;;;; and the two modes of the initial implementation — moving through the
;;;; form's tree, and a field's edit mode.

(in-package #:seed.keys)

(defvocabulary keyboard
  "A keyboard's vocabulary: the arrows and the keypad for directions, with
   hjkl off until a person turns it on; Seed's trigger keys; Shift, Control,
   Meta, Super and Hyper as the five slots (SEED-D49, SEED-D68); the Menu
   key, or Shift with F10, for the menu; and a to leave a mode (SEED-D50,
   SEED-D62)."
  (:keys t)
  (:off :vi)
  (:directions
   (_          :left     :right     :up     :down)
   (:arrows    :left     :right     :up     :down)
   (:keypad    :kp-left  :kp-right  :kp-up  :kp-down)
   (:vi        #\h       #\l        #\k     #\j))
  (:triggers
   (_          :primary  :secondary :cross  :anti)
   (:standard  :enter    :space     :tab    :escape))
  (:slots
   (_          :alpha    :beta      :gamma  :delta   :epsilon)
   (:standard  :shift    :control   :meta   :super   :hyper))
  (:commands
   (_          :menu            :exit-mode)
   (:standard  :context-menu    _)
   (:pc        (:shift :f10)    _)
   (:letters   _                #\a)))

(defkeymode form-tree
  "Moving the point through the form's tree (SEED-D38): the directions
   move it, and :beta with Up or Down steps along the pane's row of control
   banks and work area (SEED-D61, SEED-D70).  The triggers name intentions,
   which the modality at the point decides (SEED-D51).  Tab is left to the
   browser until section movement arrives (SEED-0015, step 8)."
  (:operations
   (:move       "Move"          "Move the point through the form's tree."
                :arguments (:direction))
   (:bank       "Control bank"
                "Move to the previous or next of the pane's control banks and work area."
                :arguments ((:previous :next)))
   (:engage     "Engage"        "Engage the node at the point.")
   (:alternate  "Alternate"     "Act on the node at the point in its other way.")
   (:cancel     "Cancel"        "Cancel, or leave this mode."))
  (:layout 2
   (:directions
    (_         :left  :right  :up                :down)
    (()        :move)
    ((:beta)   _      _       (:bank :previous)  (:bank :next)))
   (:triggers
    (_         :primary  :secondary  :cross  :anti)
    (()        :engage   :alternate  _       :cancel))))

(defkeymode field-editing
  "A field in edit mode (SEED-D39): the field holds the keys, and only these
   reach Seed — rendered into an editor's own keymap at the lowest
   precedence (SEED-D60).  Opaque, and pushed by the client (SEED-D69)."
  (:opaque t)
  (:local t)
  (:operations
   (:submit  "Submit"       "Submit the field, if it submits itself (SEED-D35).")
   (:cancel  "Leave field"  "Leave edit mode."))
  (:layout 0
   (:triggers
    (_    :primary  :secondary  :cross  :anti)
    (()   :submit   _           _       :cancel))))

(defkeymode carrying
  "Carrying an item of a sortable sequence to a new place (SEED-D116): Left
   and Right seek the previous and next gap with the drop cursor, as they
   move the point among siblings, whatever the sequence's layout; Up and
   Down, kept for moves between levels, do nothing; Enter or Space places
   the item, and Escape puts it back.  Opaque, pushed by the client, and not
   reported: nothing about carrying needs the server until the item is
   placed, and a reload ends it."
  (:opaque t)
  (:local t)
  (:reported nil)
  (:operations
   (:seek    "Seek"     "Move the drop cursor to the previous or next gap."
             :arguments ((:previous :next)))
   (:place   "Place"    "Move the item to the drop cursor's gap.")
   (:cancel  "Put back" "Put the item back, and leave this mode."))
  (:layout 0
   (:directions
    (_    :left              :right         :up  :down)
    (()   (:seek :previous)  (:seek :next)  _    _))
   (:triggers
    (_    :primary  :secondary  :cross  :anti)
    (()   :place    :place      _       :cancel))))
