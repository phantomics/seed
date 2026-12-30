---
id:            SEED-0017
title:         "The Keymapping Architecture"
genre:         Architecture
scope:         project
project:       Seed
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-03
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0015
  - SEED-0016
  - SEED-0003
  - SEED-0004
  - SEED-0006
cites:
  - title:     "Seed's React-era key UI: specify-key-ui and the base and APL key specs"
    locator:   "~/src/lisp/seed-old/seed.ui-model.keys/ui-model.keys.lisp, seed.ui-spec.keys.base/keys.base.lisp and seed.ui-spec.keys.map-apl/keys.map-apl.lisp, at 1e31c79"
    external:  true
  - title:     "SpecOps's defcodetable and its code tables"
    locator:   "~/src/lisp/specops/src/serial.lisp, mod/map/cp437/cp437.lisp and mod/map/ebcdic/ebcdic.lisp, at 6c44560"
    external:  true
  - title:     "Mousetrap: keyboard shortcuts in JavaScript"
    locator:   "Craig Campbell, https://craig.is/killing/mice (version 1.6.5 is the one Seed loads; consulted November 2026)"
    external:  true
  - title:     "CodeMirror Reference Manual: key bindings and @codemirror/commands keymaps"
    locator:   "https://codemirror.net/docs/ref/ (consulted November 2026); Seed builds @codemirror/view 6.21.3 and @codemirror/commands 6.3.0"
    external:  true
  - title:     "prosemirror-keymap, src/keymap.ts"
    locator:   "https://github.com/ProseMirror/prosemirror-keymap (consulted November 2026; the repository was shown as archived on 1 April 2026)"
    external:  true
  - title:     "Comprehensive keyboard handling in terminals (the kitty keyboard protocol)"
    locator:   "Kovid Goyal, https://sw.kovidgoyal.net/kitty/keyboard-protocol/ (consulted November 2026)"
    external:  true
  - title:     "KeyboardEvent: getModifierState() method"
    locator:   "MDN Web Docs, https://developer.mozilla.org/en-US/docs/Web/API/KeyboardEvent/getModifierState (consulted November 2026)"
    external:  true
  - title:     "GNU Emacs Manual, 51.3.7 Modifier Keys"
    locator:   "https://www.gnu.org/software/emacs/manual/html_node/emacs/Modifier-Keys.html (consulted November 2026)"
    external:  true
  - title:     "Understanding Success Criterion 2.1.4: Character Key Shortcuts"
    locator:   "W3C WAI, WCAG 2.2 Understanding Docs, https://www.w3.org/WAI/WCAG22/Understanding/character-key-shortcuts.html (consulted November 2026)"
    external:  true
decisions:
  - SEED-D46
  - SEED-D47
  - SEED-D48
  - SEED-D49
  - SEED-D50
  - SEED-D51
  - SEED-D52
  - SEED-D53
  - SEED-D54
  - SEED-D55
  - SEED-D56
  - SEED-D57
  - SEED-D58
  - SEED-D59
  - SEED-D60
  - SEED-D61
  - SEED-D62
  - SEED-D63
  - SEED-D64
  - SEED-D65
  - SEED-D66
  - SEED-D67
  - SEED-D68
  - SEED-D69
  - SEED-D70
  - SEED-D71
  - SEED-D72
  - SEED-D73
  - SEED-D120
open-questions:
  - SEED-O57
  - SEED-O58
  - SEED-O59
  - SEED-O60
  - SEED-O61
  - SEED-O62
  - SEED-O63
  - SEED-O64
  - SEED-O65
  - SEED-O66
  - SEED-O67
  - SEED-O68
  - SEED-O69
  - SEED-O91
  - SEED-O92
  - SEED-O93
---

# The Keymapping Architecture

Seed treats input as the movement of a point through a space, under a mode
that decides which space it moves through (SEED-D37, in the Plan for the
Classic CMS, SEED-0015). This document specifies how Seed declares the
inputs that drive that movement and what they mean: once, in Lisp, as
tables laid out like code charts, which every medium — the browser, a
terminal, a game controller and others — renders into its own input
handling. A small vocabulary of directions, triggers and ranked modifier
slots abstracts every device; movement has two tiers, within a section of
the screen and between sections; modes, kept on a stack for each section,
give the vocabulary its meaning through layouts suited to how many
modifiers a device has; keys
only a keyboard has enter modes and run commands; and every operation a
device cannot reach directly stays reachable through a menu. The document
also describes how the tables reach the text editors that hold the keys in
edit mode. It was written in service of the CMS's step 8, keyboard
navigation, and proposes answers to two of that plan's questions:
SEED-O78 (how keymaps reach the editors) and SEED-O56 (how
the control banks are reached). Its initial implementation, step 8 of
SEED-0015 — the keys system, the navigation projection, and the browser's
client, with point navigation and edit mode — landed at `028c690` (the
Roadmap's first item); the rest is not yet built.

## Canonical Terms

Table: Terms used in this design, with their definitions.

| Term | Definition |
|---|---|
| Device | A source of input: a keyboard, a game controller, a terminal's keyboard, a switch, speech |
| Control | One key or button of a device. A keyboard's keys are named in Seed's notation (SEED-D47); another device's controls by keywords its vocabulary table declares |
| Modifier | A keyboard key held while another is pressed: `:shift`, `:control`, `:meta`, `:super` or `:hyper`, named as Emacs names them (SEED-D46) |
| Chord | A key pressed with modifiers, written as a list: `(:control #\s)` |
| Press | One control or chord, as a medium reports it |
| Term | A word of the vocabulary: a direction (`:left`, `:right`, `:up`, `:down`), a trigger (`:primary`, `:secondary`, `:cross`, `:anti`), a modifier slot, or a universal command |
| Slot | One of five ranked, abstract modifiers — `:alpha`, `:beta`, `:gamma`, `:delta`, `:epsilon` — to which each device assigns its own modifier controls (SEED-D49, SEED-D68) |
| Plane | One of the three levels at which modifiers are named: the platform's, the keyboard's and the abstract slots (SEED-D67) |
| Universal command | One of two commands every device binds: `:menu` and `:exit-mode` (SEED-D50) |
| Mode menu | The menu of the mode on top of a section's stack, opened by `:menu`, an overlay (SEED-D57); not to be confused with the system menu, which is a section |
| Intention | What a trigger asks: `:engage`, `:alternate`, `:section` or `:cancel`; the modality of the node at the point decides what `:engage` and `:alternate` do (SEED-D51) |
| Section | A major region of the screen with a space of its own: an onscreen branch, the branch menu, the system menu (SEED-D63) |
| Point tier | Movement of the point within a section's space: through a form's tree, a text editor's cursor, a spreadsheet's active cell |
| Section tier | Movement of the focus between sections |
| Section plane | The section tier's mode in its plane form, in which the directions move the focus between sections (SEED-D64) |
| Toggle form | The section tier in its simple form, in which the cross trigger moves the focus to the next section (SEED-D64) |
| Overlay | A temporary surface that takes input within a section — the mode menu, a dialog, an editor's completion list — kept as a mode on the section's stack (SEED-D66) |
| Mode | What the terms mean at the moment, held by the server on each section's stack (SEED-D37, SEED-D54) |
| Default mode | The bottom of the stack, to which `:exit-mode` returns: for the CMS, moving through the form's tree |
| Operation | Something a mode can do, declared once with a label: a name, with arguments, never a function, such as `:move` or `(:bank :next)` |
| Mode manifest | The server's description of a stack for the client: its modes, bottom to top, with their layouts as JSON (SEED-D69) |
| Handler | A function in the client's library that receives presses for one kind of mode, and acts on each or passes it down the stack |
| Transparent, opaque | Whether a mode passes the presses it does not bind down the stack, or swallows them |
| Local mode | A mode the client pushes and pops by itself, reporting the change to the server, such as a field's edit mode |
| Screen-level stack | The stack above the sections' stacks, for modes that range over the whole screen: the section plane and hint mode (SEED-D71) |
| Hint mode | A mode that labels every visible stop with a short code in the device's hint alphabet, typed to move the point there (SEED-D72) |
| Layout | A mode's assignment of operations to the cells of its matrices, for devices with a given number of slots (SEED-D56) |
| Profile | What a device supplies: the directions and triggers, how many slots, the universal commands, and whether it has a keyboard's keys |
| Held binding | A binding that enters a mode for as long as its control is held, where the medium reports releases (SEED-D55) |
| Layer | A modifier set under which keys produce other characters, as the APL map's Meta layer does |
| Rendering | A medium's translation of the tables into its own input handling |

## Thesis / Concerns

**Thesis.** A key or a button is a device's input; what it means belongs to
Seed. The meaning lives in a small vocabulary — four directions, four
triggers, four ranked modifier slots and two universal commands — that any
device can supply, and in modes that give the vocabulary its operations.
Both are declared once, as tables people can read like a code chart and
programs can look up in both directions; each medium renders them into its
own input handling; and nothing a mode can do is out of reach on a device
that supplies the vocabulary, because what a device cannot reach directly
it reaches through a menu.

The concerns this architecture must serve:

- **Portability.** The same declarations serve the browser, a terminal and
  game controllers, so no table that a mode depends on holds one device's
  keys, one medium's syntax, event timing or functions.
- **Graceful reduction.** A device with fewer modifiers or no letter keys
  loses convenience, never capability.
- **Two scales of movement.** Moving within what one is working on, and
  moving between the things on screen, are different acts at different
  scales, and both must be quick on every device.
- **Readability.** A keymap is read far more often than it is written; its
  layout should show what each input does without reading the macro that
  expands it.
- **Discovery.** Every binding can be found from its input and from its
  operation, so that a medium can show the keys for a control, and a person
  can ask what a key does — the `describe-key` culture SEED-0006 recommends.
- **Editors.** Text editors (CodeMirror now, ProseMirror later) hold the keys
  in edit mode and have their own conventions for binding them; Seed must
  work with them rather than fight them for the keys.
- **Accessibility.** Bindings must not trap the keyboard, must leave
  single-character keys optional, and must keep working with screen
  readers.
- **The server owns the model.** Modes, their stack, the point and
  configuration are the server's (SEED-D37, SEED-D34); a client binds what
  it is given and reports terms, never deciding what they mean.

## Influences

Table: What each influence contributes to this design, and what it rejects.

| Influence | Contributes | Rejected |
|---|---|---|
| Seed's React-era key UI (cited above) | Keys grouped by kind and by mode; a navigational table of keys by directions over alias sets; several keys for one action; letter keys held as modifiers of others, written as combos such as `"e h"`; a character keymap laid out as a keyboard chart | Implicit column meanings; empty cells padded with functions; actions repeated across directions; translation mixed with meaning; one library's options and Parenscript functions in cells; macros generating macros (SEED-D97) |
| SpecOps's `defcodetable` (cited above) | A table laid out as a labelled grid: a header row, row heads, `_` for an empty cell; expansion to a lookup in both directions | Sharing the macro itself: its cells are characters indexed by codes (SEED-D97) |
| GNU Emacs (cited above; SEED-0006) | The modifier names Shift, Control, Meta, Super and Hyper, with the key labelled Alt issuing Meta; key sequences as vectors; modes; `M-x`, which reaches any command by name; `describe-key` and `describe-mode` | Its separate Alt modifier, which keyboards rarely issue; keymaps as imperative, mutable structures |
| Vim (from general knowledge) | Modes as the main organiser of keys; `hjkl` as directions | Modes the client owns |
| Jef Raskin's quasimodes (*The Humane Interface*, from general knowledge) | A mode held only while a key is held, which a person cannot forget they are in (SEED-D55) | — |
| Steam Input, Unity's Input System and Godot's InputMap (from general knowledge; not re-checked) | Actions declared apart from their bindings, with bindings per device or control scheme (SEED-D56) | — |
| Ultima VI and the MAME emulator (raised in review; from general knowledge) | Tab entering a special mode in which the movement keys do something different | — |
| WAI-ARIA landmarks (from general knowledge) | Major regions of a page marked so that assistive technology can move between them, as sections are (SEED-D63) | — |
| PlayStation's XrossMediaBar (from general knowledge) | A menu of sections across and items down, moved through with a directional pad, remembering the place in each section (SEED-D57) | — |
| Mousetrap (cited above) | The browser medium's binder: key strings, `mod`, ignoring keys in inputs, binding on key down or key up | Its string syntax as Seed's notation |
| CodeMirror 6 (cited above) | Bindings as data, with precedence, platform-specific keys and scopes; `Mod-` | Its key-name syntax as Seed's notation |
| prosemirror-keymap (cited above) | Precedence by order of plugins; an error for two bindings of one key in one keymap; a fallback to the physical key when a modifier changes the character | — |
| The kitty keyboard protocol (cited above) | Terminal key events that report Shift, Alt, Ctrl, Super, Hyper and Meta separately, distinguish Escape from escape codes, report releases, and report a key's base-layout key | — |
| UI Events' `KeyboardEvent` (MDN, cited above) | What browsers report: `altKey`, `ctrlKey`, `metaKey`, `shiftKey`; that Firefox reports neither Super nor Hyper, and reports the Windows logo key and Command as Meta | — |
| WCAG 2.1.4, Character Key Shortcuts (cited above) | Single-character shortcuts must be possible to turn off or remap, unless they act only on the focused component (SEED-D62) | — |
| Classic's theme lenses (CLASSIC-0011) | A child overriding its parent's entries that have the same key, as a model for tables extending tables (SEED-D58) | — |

## Settled Decisions

The Plan's SEED-D97 (tables, one macro for each kind),
SEED-D98 (an abstract notation) and
SEED-D99 (a system of their own, provisionally `seed.keys`)
are the ground of this document, and are not repeated here. The records
below build on them. The four kinds of table they settle are vocabulary
tables (SEED-D50), mode tables (SEED-D52,
SEED-D56), key tables (SEED-D53) and layer
tables.

### SEED-D46 — Keyboard modifiers are named as Emacs names them

**Status:** Accepted
**Context:** Keyboards label their modifiers differently, and media report
them under names that disagree. A PC has Shift, Ctrl, Alt and the Windows
logo key; a Mac has Shift, Control, Option and Command. Browsers report the
Windows logo key and Command as `metaKey`, and Alt and Option as `altKey`;
CodeMirror and ProseMirror follow the browser, with `Meta-` or `Cmd-` for
Command. Emacs names the modifiers Shift, Control, Meta, Super and Hyper,
plus a rarely issued Alt, and the key labelled Alt usually issues Meta. The
kitty keyboard protocol reports Shift, Alt, Ctrl, Super, Hyper and Meta,
with Super the Windows or Command key and Alt the Option key.
**Decision:** Seed names a keyboard's five modifiers as Emacs does:

Table: Seed's keyboard modifiers and the keys that issue them.

| Modifier | PC key | Mac key |
|---|---|---|
| `:shift` | Shift | Shift |
| `:control` | Ctrl | Control |
| `:meta` | Alt | Option |
| `:super` | Windows logo | Command |
| `:hyper` | None standard | None standard |

Emacs's separate Alt modifier is not adopted. These names belong to the
keyboard: they appear in key tables, layer tables and a keyboard's
vocabulary table, which assigns them to slots. Mode tables use the slots of
SEED-D49 instead. Each medium maps its own names to these, as
the media design below tabulates.
**Alternatives:**
- The browser's names (`alt`, `ctrl`, `meta`, `shift`) — rejected: its
  `meta` is the Windows or Command key, so Seed's notation would carry one
  medium's confusion into every other.
- The keys' labels (Alt, Ctrl, Win, Cmd) — rejected: they differ between
  platforms for the same modifier.
- Adding Emacs's Alt — rejected: keyboards seldom issue it, and no medium
  Seed targets reports it apart from Meta.

### SEED-D47 — Keys, chords and sequences

**Status:** Accepted
**Context:** SEED-D98 requires an abstract notation and
leaves its details to this document.
**Decision:**

- **A key** is a keyword from a closed list of named keys, or the character
  a key produces:
  - named keys: `:left`, `:right`, `:up`, `:down`, `:enter`, `:escape`,
    `:tab`, `:space`, `:backspace`, `:delete`, `:insert`, `:home`, `:end`,
    `:page-up`, `:page-down`, `:context-menu`, `:f1` to `:f24`, and keypad
    keys as `:kp-` followed by the key's name, as Emacs names them;
  - character keys: the character itself, as `#\h` or `#\/`. An upper-case
    letter means the letter with Shift, as CodeMirror and ProseMirror read
    it, and a character produced with Shift, such as `#\?`, is written as
    that character. `#\Space` is the key `:space`.
- **A chord** is a list of one or more modifiers followed by a key:
  `(:control #\s)`, `(:shift :meta :up)`. Modifiers may be written in any
  order; the canonical order is Shift, Control, Meta, Super, Hyper.
- **A sequence** is a vector of keys and chords, pressed one after another,
  as Emacs represents key sequences (from general knowledge):
  `#((:control #\x) #\s)`. Holding one key while pressing another is not a
  sequence or a chord; it is a held binding (SEED-D55).
- **Other devices' controls** are named by keywords their vocabulary tables
  declare, such as a controller's `:grip-left`.
- **The keys system reads and canonicalises the notation,** signalling an
  error for a name it does not know, so that two ways of writing one press
  are one press to every lookup.

**Alternatives:**
- Emacs's `kbd` strings, such as `"C-x s"` — rejected: a string must be
  parsed, while lists and vectors are read by Lisp, and Seed's tables are
  Lisp data.
- Writing a Shift chord, `(:shift #\/)`, rather than the character it
  produces — rejected as the main form: which key produces `?` depends on
  the layout. Whether keys are named by what they produce or by where they
  are is SEED-O57.

### SEED-D48 — A virtual modifier for the platform's command key

**Status:** Accepted
**Context:** The platforms disagree on the modifier for common commands:
Command on a Mac, Control elsewhere. Mousetrap's `mod` and CodeMirror's and
ProseMirror's `Mod-` resolve to whichever the platform uses.
**Decision:** The notation has a virtual modifier, `:mod`, which a medium
resolves to `:super` on macOS and `:control` elsewhere. A key table may use
it wherever a binding should follow the platform's convention.
**Alternatives:**
- Writing both chords in every table — rejected: every such binding would
  be doubled, and a platform would get the other's binding too, as
  Mousetrap's documentation notes of binding both `ctrl+s` and `command+s`.
- No platform convention — rejected: editors already follow it, and Seed's
  bindings should agree with theirs.

### SEED-D49 — Four ranked modifier slots

**Status:** Accepted
**Context:** Modes such as a spreadsheet's use modifiers with directions and
triggers for much of their range. A keyboard has four usable modifiers; a
game controller may have only two buttons free to act as modifiers, the
rest being needed for other inputs. If modes named a keyboard's modifiers,
every other device would have to pretend to have them.
**Decision:** The vocabulary has four abstract modifier slots, ranked:
`:alpha`, `:beta`, `:gamma` and `:delta`. A mode places the modified
operations it relies on most under `:alpha`, then `:beta`, and so on; a
device with fewer modifiers lacks the lowest-ranked slots first. Each
device's vocabulary table assigns its own modifier controls to slots. The
keyboard's default assignment is:

Table: The keyboard's default assignment of modifiers to slots.

| Slot | Keyboard modifier | Why |
|---|---|---|
| `:alpha` | `:shift` | The most comfortable, and already the modifier that extends a movement on every platform |
| `:beta` | `:control` | |
| `:gamma` | `:meta` | |
| `:delta` | `:super` | Last, since operating systems often reserve chords with it |

`:hyper` has no slot by default. By convention, `:alpha` with a direction
extends a movement, as Shift extends a selection; modes are encouraged but
not required to follow it. A person may reassign the slots
(SEED-D58).
**Alternatives:**
- Slots named by role, such as `:extend` or `:jump` — rejected: a role that
  suits one mode is wrong for another.
- Slots named A to D — rejected in review for Greek letters, which are more
  distinctive in tables and in speech.
- Keyboard modifiers in mode tables, mapped onto controllers — rejected:
  modes would be written for the keyboard first, and every other device
  would be an imitation of it.

### SEED-D50 — Vocabulary tables describe a device

**Status:** Accepted
**Context:** SEED-D97 has vocabulary tables translate a
device's inputs into terms. With slots and universal commands added to the
directions and triggers, a vocabulary table is also the description of
what its device can supply.
**Decision:**

- **Four sub-tables.** A vocabulary table has sub-tables for directions,
  triggers, slots and the two universal commands, `:menu` and
  `:exit-mode`; in each, the header names terms and each row is an alias
  set: one way of supplying each term, such as the arrows or `hjkl`.
- **The profile.** The terms a vocabulary's enabled rows supply, how many
  slots, and whether the device has a keyboard's keys, so that key tables
  apply, make up its device's profile. Whether the medium reports releases
  is the medium's, not the vocabulary's.
- **Universal commands are required.** Every vocabulary must supply `:menu`
  and `:exit-mode`, which is checked when it is defined, so that every
  device can reach every mode's operations (SEED-D57) and
  return to the default mode (SEED-D54).
- **Translation.** A press of a control in the vocabulary gives its term,
  together with the slots of the modifiers held with it: Shift with Up on a
  keyboard is `(:alpha :up)`. A press that matches no direction, trigger or
  command reaches the key tables as itself.

**Alternatives:** Modifier slots and commands bound in each mode — rejected:
every mode would repeat them, and a device could lack a way back.

### SEED-D51 — Triggers name intentions

**Status:** Accepted
**Context:** SEED-D39 lists what each trigger does by the modality at the
point: Enter fires a control or enters edit mode on a field, Space acts on
a cycling control or picks an item up. Written into key tables, that list
would be repeated in every mode, and a mode's trigger table would need a row
for each modality.
**Decision:** The cells of a mode's triggers matrix name intentions:
`:engage`, `:alternate`, `:section` and `:cancel`. What `:engage` and
`:alternate` do belongs to the modality of the node at the point, defined
with the modality, on the server and in the client's walker: `:engage` fires an
`:activating` control and enters edit mode on an `:entering` field, as
SEED-D39 tabulates. A mode may bind other operations to modified triggers.
`:cancel` first cancels what is in progress at the point, such as a picked
up item, and otherwise leaves the mode on top of the stack
(SEED-D54). `:section` moves between sections
(SEED-D64).
**Alternatives:** Trigger rows by modality, as an earlier draft of this
document had — rejected: what a control does is part of what the control
is, not of the keys that reach it.

### SEED-D52 — A mode's layout is two matrices

**Status:** Accepted
**Context:** The React-era navigational table repeated one operation four
times with four direction vectors, and filled unused cells with empty
functions.
**Decision:** A layout is two matrices, each with a header of terms:

- **The directions matrix** has the four directions as columns.
- **The triggers matrix** has the four triggers as columns.
- **Rows are headed by slot sets:** `()` for no modifier, `(:alpha)`,
  `(:alpha :beta)` and so on, so that the modifier and the direction or
  trigger together give the operation.
- **A row with a single cell** applies that operation to every column, with
  the column's term as its argument: `(() :move)` moves in whichever
  direction is pressed. A row with a cell for each column names each
  operation, and `_` marks a press the row does not bind.

Matrices hold only the vocabulary, so a layout serves every device with
enough slots. Keys only a keyboard has belong to key tables
(SEED-D53).
**Alternatives:** One flat list of key and operation pairs — rejected: it
loses the grid that makes a mode readable and the factoring that keeps it
short.

### SEED-D53 — Key tables bind a keyboard's other keys

**Status:** Accepted
**Context:** Letter and other keys are specific to keyboards: "`c` enters
the clipboard mode, Shift-h the history mode" cannot be said with a game
controller's directions and triggers. The React-era base spec used such
keys, with combos like `"e h"` meaning `e` held while `h` is pressed.
**Decision:** A key table binds keys and chords, in the notation of
SEED-D47 with keyboard modifiers, to operations — mostly to
entering modes. Its header names its columns: the operation, and whether
the binding may be held (SEED-D55). A key table applies in the
modes it names, or in every mode that is not an edit mode, and only on a
device whose profile has a keyboard's keys. Every operation a key table
binds is also declared by a mode, so that a device without keys reaches it
through the menu (SEED-D57).
**Alternatives:** Letter keys as rows of a mode's matrices — rejected: the
matrices would cease to be device-independent.

### SEED-D54 — Modes are kept on a stack

**Status:** Accepted
**Context:** The React-era spec entered specialised behaviour — retracing,
the clipboard, reader macros — through keys held with others. Seed's
server owns the mode (SEED-D37).
**Decision:** The server keeps a stack of modes for each section
(SEED-D63):

- **The default mode** is the bottom of the stack, and depends on what the
  section holds: for a branch view such as the CMS, the form-tree mode.
- **Entering a mode pushes it,** from any mode: the clipboard mode may be
  entered from the retrace mode. Engaging a text field pushes its edit
  mode.
- **`:cancel` pops** the mode on top, after cancelling anything in progress
  in it (SEED-D51).
- **`:exit-mode` empties the stack** back to the default mode, from any
  depth. On a keyboard it is `#\a` by default, in every mode but an edit
  mode, where letters are text.
- **Section movement leaves stacks as they are:** moving to another section
  and back resumes the mode, and the point, that were left
  (SEED-D64).

**Alternatives:**
- A single current mode, each mode's exit returning to the default —
  rejected: a mode entered from another could not return to it.
- One-shot modes that end after one operation, as an earlier draft of this
  document had for prefixes — rejected: retracing, the clipboard and
  history are worked in, not visited for one move.

### SEED-D55 — A binding may enter a mode while its control is held

**Status:** Accepted
**Context:** The React-era combo `"e h"` meant `h` pressed while `e` is held:
a letter key used as a modifier for others. Modelling it needs key-down and
key-up events, which browsers and game controllers report, as does a
terminal under the kitty protocol, but a legacy terminal does not.
**Decision:** A binding that enters a mode may be marked as holdable. A
holdable binding acts in two ways, told apart by the medium:

- **Tapped** — pressed and released — it latches the mode, which stays until
  `:cancel` or `:exit-mode`.
- **Held** while other inputs are pressed, it enters the mode only while it
  is held: a quasimode. Releasing it pops the mode and any modes entered
  above it.

Where the medium does not report releases, a holdable binding only latches.
The tables need no key-up abstraction: one mode serves both, and only the
rendering tells a tap from a hold (SEED-O59).
**Alternatives:**
- Held keys as modifiers in the matrices — rejected: a held letter is
  keyboard-specific, and the matrices are not.
- Latching only — rejected: the held form is the natural one on devices
  that report releases, and the one the React-era spec intended.

### SEED-D56 — Modes declare operations; layouts assign them

**Status:** Accepted
**Context:** A mode's full range may need more modifiers than a device has:
a spreadsheet's navigation and entry might use three slots on a keyboard,
where a game controller has two. Systems built for several devices, such as
Steam Input, declare actions apart from their bindings.
**Decision:**

- **Operations.** A mode declares its operations once, each with a name, a
  label, a description, the arguments it takes, and optionally a group,
  which becomes a section of its menu.
- **Layouts.** A mode has one or more layouts, each a pair of matrices for
  devices with a given number of slots. A medium uses the layout with the
  most slots that its device's profile can supply.
- **Reduction.** When a mode has no layout a device can use, the medium
  uses its smallest layout without the rows needing slots the device lacks.
  A hand-written layout for fewer slots is better, since which operations
  to consolidate and which to leave to the menu is an ergonomic judgment
  (Appendix C).
- **Checks.** Every operation a layout or key table names must be declared
  by the mode, which is checked when they are defined.

**Alternatives:** One layout for every device, with operations dropped
where slots are missing — kept only as the fallback, since it cannot
consolidate.

### SEED-D57 — Every operation is reachable through the mode's menu

**Status:** Accepted
**Context:** A layout for fewer slots, or a device without letter keys,
leaves some of a mode's operations without a binding. Emacs's `M-x` reaches
any command by name, and a game console's menu reaches any function with a
directional pad.
**Decision:** `:menu` opens the menu of the mode on top of the stack, as a
mode of its own pushed onto the stack. The menu lists every operation the
mode declares — with the keys that perform it on the current device, if
any, so that the menu also serves discovery — in sections by the
operations' groups, or as a single list when the mode declares none. It is
laid out as PlayStation's XrossMediaBar was: Left and Right move between
sections, Up and Down within a section, `:engage` performs the operation,
asking for its arguments where it has any, and `:cancel` closes the menu.
The menu remembers the place in each section, as the form's tree does
(SEED-D38). It is rendered as a Seed form, so every medium presents it.
**Alternatives:** A menu only of the operations a device cannot reach —
rejected: a full menu also shows what the keys do, and does not change with
the device.

### SEED-D58 — Tables are data, checked when they are defined

**Status:** Accepted
**Context:** SEED-D97 requires each table to expand to
data with lookups in both directions.
**Decision:**

- **Expansion.** Each defining macro expands to a definition of a named
  table object, registered by name, holding its header, rows and lookup
  indexes. No macro defines other macros.
- **Checks.** A header naming an unknown term, a row wider than its header,
  a key the notation does not know, two cells binding one press within a
  table or across the enabled tables of a device, an operation a mode does
  not declare, or a vocabulary without `:menu` or `:exit-mode`, signal an
  error when the table is defined or enabled.
- **Lookups.** From a press to its term and slots, and back; from a mode, a
  slot set and a term to an operation; from a key to a key table's
  operation; and from an operation to every press that performs it on a
  device.
- **Extension.** A table may extend another, replacing the rows whose heads
  match and adding the rest, as a child theme's lens replaces its parent's
  for the same class and purpose (CLASSIC-0011). This is the mechanism for
  configuration (SEED-O61).

**Alternatives:** Tables compiled into functions — rejected: a function can
answer "what does this key do" but not "which keys do this".

### SEED-D59 — Each medium renders the tables; the browser binds them as data

**Status:** Accepted
**Context:** SEED-D37 has `maple` render the declarations as Mousetrap
bindings. Seed's client is a generic interpreter of what the server
renders, with no generated script in its markup (SEED-D27, SEED-D31).
**Decision:**

- **The browser.** `maple` renders the device's vocabulary, the layout of
  the mode on top of the stack, the key tables that apply, and which
  bindings are holdable, into key strings in Mousetrap's syntax, each paired
  with its term or operation; the page carries them as data. One generic
  binder in the client binds them, listening for releases where bindings
  are holdable, and reports each press as its term or operation: to the
  client's walker for moves within the form's tree, which need no request
  (SEED-D37), and to the server otherwise. When the server changes the mode
  stack, it sends the new rendering, and the binder rebinds.
- **A terminal.** A terminal medium, in Lisp, reads key events, canonicalises
  them to the notation and looks them up in the tables directly. It renders
  nothing.
- **A game controller.** A controller medium, in the browser through its
  gamepad interface or natively, does as the browser does, with its own
  vocabulary table.
- **The editors.** An editor in edit mode receives a rendering of the
  edit mode's layout in its own keymap's format (SEED-D60).
- **Timing and defaults.** Whether a binding fires on a key's going down or
  coming up, how a tap is told from a hold, and whether a binding prevents
  the medium's default, are decided by the rendering, not by the tables
  (SEED-O59).

**Alternatives:** Generating a JavaScript binding function for each key —
rejected: it would put generated code back into the client, which SEED-D27
removed.

### SEED-D60 — Editors keep their keymaps; Seed's edit-mode bindings join them at the lowest precedence

**Status:** Accepted
**Context:** In edit mode a text editor holds DOM focus and the keys
(SEED-D39). Mousetrap ignores keys in inputs and content-editable elements,
which is why edit mode exists. CodeMirror and ProseMirror bind keys through
their own keymaps, which run commands that return whether they handled the
key, with precedence among keymaps: CodeMirror by extension precedence,
ProseMirror by the order of its plugins. Seed's CodeMirror editor uses
`minimalSetup`, whose keymap binds Escape to `simplifySelection`; that
command returns false when there is a single cursor and nothing to
simplify, so the key passes on. SEED-O78 asks how keymaps
should reach the editors.
**Decision:** Each editor keeps its own keymaps. Seed's edit mode — the
anti trigger, whose `:cancel` pops the edit mode, the primary trigger of a
field that submits itself (SEED-D35), and the cross trigger, whose
`:section` moves to another section (SEED-D65) — is rendered
into the editor's
native keymap and installed at the lowest precedence: in CodeMirror with
`Prec.lowest`, in ProseMirror as its last keymap plugin. The editor's
commands take each key first, and Seed's operation runs only when they
decline it. Escape therefore first collapses a selection, and a second
press leaves edit mode. Mousetrap does not reach into the editors. This
proposes an answer to SEED-O78.
**Alternatives:**
- Mousetrap's bindings reaching into the editors, through the `bindGlobal`
  extension or the `mousetrap` class — rejected, as SEED-D39 rejected it as
  the primary means: Seed and the editor would both act on the same keys.
- Leaving the editors' keymaps alone and catching keys that bubble out of
  them — rejected: it depends on every editor command declining the keys
  Seed needs, and on the event's reaching the document, which neither
  editor promises.
- Replacing the editors' keymaps with renderings of Seed's tables —
  deferred: Seed would have to describe every editing command. Describing
  them for discovery, without replacing them, is in the roadmap.

### SEED-D61 — `:beta` with Up and Down reaches the control banks

**Status:** Accepted
**Context:** A pane's primary bank, content and secondary bank are siblings
in the navigation tree (SEED-D38), so reaching a bank from deep in the
content means moving up to the pane, then across (SEED-O56). The cross
trigger moves between top-level spaces (SEED-D39), and the medium decides
where a bank is placed (SEED-D45). `:alpha` with a direction conventionally
extends a movement (SEED-D49).
**Decision:** In the form-tree mode's layout, the `(:beta)` row of the
directions matrix moves to a control bank: `:up` to the pane's primary
bank, `:down` to its secondary bank, and either again returns the point to
where it was in the content. Its `:left` and `:right` cells are left
unbound. On a keyboard this is Control with Up and Down. The row names
banks, not places, so a medium may present the banks anywhere. This
proposes an answer to SEED-O56.
**Alternatives:**
- `:alpha` — rejected: it would spend the most comfortable slot against its
  convention.
- The cross trigger cycling through content and banks within a pane —
  rejected: it would give the cross trigger two scopes, panes and the parts
  of a pane.
- A key for each bank in a key table — rejected: a device without keys
  would reach the banks only through the menu, for a frequent move.

### SEED-D62 — Printable keys are optional

**Status:** Accepted
**Context:** WCAG 2.1.4 requires that a shortcut using only printable
characters can be turned off or remapped, unless it acts only on the
component that has focus. `hjkl` as directions, `#\a` for `:exit-mode` and
the letter keys of key tables are such shortcuts.
**Decision:** Every alias set or key-table row made only of printable
characters can be turned off and remapped through the configuration of
SEED-D58; the keys system marks such rows when a table is
defined, so that a medium can list them. Every operation they bind remains
reachable without them, through the menu, and `:menu` itself has a
non-printable binding on every keyboard: the Menu key, or Shift with F10.
`hjkl` is off until a person turns it on; `#\a` and the mode-entering keys
are on by default, since they are how Seed's modes are worked.
**Alternatives:** Relying on "active only on focus" — rejected as the sole
measure: Seed's bindings act on the point within a whole view, which is not
plainly one focused component.

### SEED-D63 — Movement has two tiers: the point and the section

**Status:** Accepted
**Context:** SEED-D37 distinguishes movement through a branch view's form
tree from "top-level movement between branches and the sidebar", and
SEED-D39 has the cross trigger move between top-level spaces. Raised in
review: ordinary movement moves a point within a branch — a cursor in a
CodeMirror editor, the active cell of a spreadsheet — while section
movement shifts the focus between the branches on screen, the system menu
and the other major regions present. To change which branch is shown, a
person section-moves to the branch menu on the left, moves its point to the
branch wanted, and presses Enter to toggle its display.
**Decision:**

- **Two tiers.** In the *point tier*, the directions move the point within
  the focused section, as its modes direct. In the *section tier*, they
  move the focus between sections (SEED-D64).
- **Sections** are the top-level regions a portal lays out: each branch
  view on screen, the branch menu, the system menu, and any other major
  region the portal declares. A branch shown within another branch's view
  is part of its host's point tier (SEED-O63).
- **Each section keeps its own point and its own stack of modes**
  (SEED-D54). The focused section is the one whose point and
  stack receive input; moving the focus away and back resumes both.
- **The arrangement is declared.** A portal declares its sections and their
  arrangement as a small tree of rows and columns, drawn from its layout
  rather than from the geometry of the screen, as SEED-D38 chose for the
  form's tree; the tree's order is the order of the toggle form. Appendix D
  writes one, illustratively, with a `defsections` form. It describes the
  portal's layout, not keys, so it is not one of the keymap's kinds of
  table.
- **Rendering.** The browser medium renders each section as an ARIA landmark
  region, so that assistive technology can move between sections with its
  own keys as well.

**Alternatives:**
- One tier, with the sections as the top levels of a single tree —
  rejected: moving between sections would take many moves up and across,
  and many sections' spaces — text, a grid — are not form trees.
- Geometric movement between sections — rejected, as SEED-D38 rejected it
  for the form's tree: it is browser-only, though sections are few and
  large enough that it would be less arbitrary.

### SEED-D64 — The cross trigger moves between sections, as a plane or a toggle

**Status:** Accepted
**Context:** Many programs use Tab to enter a special mode in which the
movement keys do something different; Ultima VI and the MAME emulator are
among them (raised in review). Some interfaces have many sections,
arranged in two dimensions; others, as MAME's does, have only a few, among
which stepping is enough.
**Decision:** The cross trigger's intention, `:section`, acts in one of two
forms, which the portal chooses for its sections and a person may change:

- **The plane form.** `:section` enters the *section plane*: a mode above
  every section's stack, in which the directions move the focus between
  sections over the declared arrangement, by the movement rules of
  SEED-D38. `:engage`, or `:section` again, returns to the point tier in
  the newly focused section, at its own point and mode; `:cancel` returns
  the focus to the section it came from. The binding is holdable
  (SEED-D55): holding the cross trigger while pressing
  directions moves between sections, and releasing it returns to the point
  tier.
- **The toggle form.** `:section` moves the focus to the next section in the
  arrangement's order, staying in the point tier; with `:alpha`, to the
  previous one. This suits an interface with few sections, as MAME's.

The section plane is a mode table like any other, so its layout serves
every device, and its menu lists the sections by name, so every section is
reachable through the menu too (SEED-D57).
**Alternatives:**
- A modifier slot with the directions for section movement — rejected in
  review: the slot would be spent in every mode, and Tab's role of entering
  an alternate mode of movement is long established.
- The plane form alone — rejected: for a few sections, entering a plane and
  leaving it is more than stepping needs.
- The toggle form alone — rejected: with many sections, stepping through
  them in order is slow, and loses their arrangement.

### SEED-D65 — An editor passes the cross trigger to Seed, and keeps its edit mode

**Status:** Accepted
**Context:** In edit mode only the bindings rendered into an editor's
keymap reach Seed (SEED-D60). CodeMirror leaves Tab unbound
unless `indentWithTab` is added, so without a binding of Seed's, Tab in the
editor would fall through to the browser's own focus order.
**Decision:** The edit mode's layout binds the cross trigger to `:section`,
rendered into the editor at the lowest precedence. Moving to another
section leaves the edit mode on its section's stack; returning restores
the editor's DOM focus, still in edit mode. An editor that binds Tab
itself, as one with `indentWithTab` does, takes it first
(SEED-O68).
**Alternatives:** Requiring `:cancel` before moving to another section —
rejected: two presses for a frequent move, and the place in the text would
be left behind.

### SEED-D66 — Overlays are modes on their section's stack

**Status:** Accepted
**Context:** The mode menu, dialogs, an editor's completion list and
context menus are temporary surfaces that take input while they are open.
Treated as sections, they could be left open behind the focus.
**Decision:** Seed's overlays — the mode menu, dialogs — are modes pushed
onto the stack of the section they belong to. A modal overlay's layout
leaves `:section` unbound, so the focus stays with it until it is closed;
any overlay's `:cancel` closes it, so the keyboard is never trapped. An
editor's own overlays, such as CodeMirror's completion list, belong to the
editor, whose keymaps take keys before Seed's (SEED-D60).
**Alternatives:** Overlays as sections — rejected: an overlay's lifetime is
not a section's, and a dialog could be left unanswered behind the focus.

### SEED-D67 — Modifiers have three planes, and one rule resolves a press

**Status:** Accepted
**Context:** SEED-D46 names a keyboard's modifiers as Emacs
does, for key tables, layer tables and the keyboard's vocabulary;
SEED-D49 gives mode tables abstract slots. Writing keyboard
chords in slots was considered in review and rejected as a false unity:
platform conventions such as Ctrl-S are about particular keys, and would
move with a person's slot assignments. Each plane needs a stated place,
and a press needs one rule saying which plane it is read on.
**Decision:** Modifiers exist on three planes:

Table: The three planes of modifiers.

| Plane | Names | What it abstracts | Used by |
|---|---|---|---|
| Platform | Ctrl, Command, Option, Alt, Windows; the browser's `ctrlKey` and `metaKey`; CodeMirror's `Mod-` | Nothing: what each operating system and medium reports and labels | Renderers, and the display of keys to people |
| Keyboard | `:shift`, `:control`, `:meta`, `:super`, `:hyper` (SEED-D46), and the virtual `:mod` (SEED-D48) | The differences between Mac, Windows and Linux keyboards | Key tables, layer tables, and the keyboard's vocabulary table |
| Abstract | `:alpha` to `:epsilon` (SEED-D49, SEED-D68) | The differences between devices | Mode tables' matrices |

The keyboard's vocabulary table is the only bridge between the keyboard
and abstract planes, through its slots; renderers are the only bridge
between the platform and keyboard planes. A keyboard press is resolved by
one rule:

- **If its key is a vocabulary control in an enabled alias set** — an
  arrow, Enter, Escape, or `h` while `hjkl` is on — it becomes a term, its
  modifiers become slots through the vocabulary, and it goes to the
  matrices of the mode on top of the stack.
- **Otherwise it stays on the keyboard plane,** and goes to the key tables,
  matched by its chord in the keyboard's names.

So Control with Up is always `(:beta :up)`, and Control with `s` is always
`(:control #\s)`; one press is never both. A modifier with no slot assigned
stays on the keyboard plane, where key tables can use it and the matrices
cannot see it. Showing a binding to a person passes back through the planes:
`(:beta :up)` shows as "Ctrl+↑" on a PC and as "⌃↑" on a Mac. A key table
binding a chord on a key that an enabled alias set has made a vocabulary
control — such as `(:control #\h)` while `hjkl` is on — is a conflict, which
SEED-D58's checks report when the alias set is enabled. This
refines SEED-D46, SEED-D49 and
SEED-D58.
**Alternatives:**
- Keyboard chords written in slots — rejected in review: a false unity,
  which would move platform conventions with a person's slots.
- Mode tables written in the keyboard's names — rejected by
  SEED-D49.

### SEED-D68 — A fifth slot, `:epsilon`, stands in for Hyper

**Status:** Accepted
**Context:** SEED-D49 has four slots, and leaves Hyper without
one. Some keyboards and media can issue Hyper: the kitty keyboard protocol
reports it, under the X11 and Wayland keyboard rules that provide it.
**Decision:** A fifth slot, `:epsilon`, ranks below `:delta`. The keyboard's
default vocabulary assigns Hyper to it. A medium that cannot report Hyper —
browsers do not, by MDN's account of Firefox — supplies four slots, so
layouts needing `:epsilon` fall back as SEED-D56 provides.
This refines SEED-D49.
**Alternatives:** Leaving Hyper on the keyboard plane only — rejected: on a
keyboard and medium that issue it, it is a fifth modifier a mode could use.

### SEED-D69 — The client runs each stack from a manifest, through a library of handlers

**Status:** Accepted
**Context:** The server keeps the stacks of modes (SEED-D54),
and the browser binds the tables as data (SEED-D59).
Generating a handler for each mode on the server and sending its code would
put generated script back into the client, which SEED-D27 removed. Some
mode changes — entering a field's edit mode on Enter — must happen at once,
without waiting for the server.
**Decision:**

- **The manifest.** For each section, and for the screen
  (SEED-D71), the server serves a *mode manifest*: the stack's
  modes, bottom to top, each named, with its layout and its device's
  vocabulary as JSON. A change of stack is a new manifest, or an
  instruction to push or pop a mode by name.
- **The library.** The client's code holds a library of mode handlers,
  written once as part of the portal's client (`maple`). A press goes to the
  handler of the mode on top; the handler acts on it or passes it down to
  the next mode's handler.
- **One generic handler** serves most modes: it looks the press up in the
  mode's layout, by its term and slots, and performs the operation if a cell
  names one. Operations are named functions in the same library — the
  walker's `:move`, `:bank`, `:engage` — or requests to the server for
  those that change server state. Only modes that behave otherwise have
  handlers of their own: a field's edit mode, the menu, the section plane,
  and hint mode (SEED-D72).
- **Transparent and opaque modes.** A mode declares whether it passes the
  presses it does not bind down the stack (transparent, the default) or
  swallows them (opaque). A field's edit mode and hint mode are opaque.
- **Local modes.** A mode the manifest marks as local, such as a field's
  edit mode, is pushed and popped by the client at once, and the change is
  reported to the server with the next request, as focus is (SEED-D34); the
  server records it, and restores it after a refresh. Modes that change
  server state are pushed by the server.

This refines SEED-D54 and SEED-D59.
**Alternatives:**
- Handlers generated on the server for each mode and sent as script —
  rejected: generated script in the client, and clumsy to send.
- Every mode change made by the server — rejected: entering and leaving a
  field would wait on a round trip.

### SEED-D70 — A pane's control banks are a row of siblings to its work area

**Status:** Accepted
**Context:** SEED-D61 reaches a primary bank with `:beta` and
Up and a secondary bank with `:beta` and Down, following SEED-D45's two
banks. Raised in review: some configurations have more than two banks, and
some only one; the banks should be a variable number of siblings to the
main work area.
**Decision:** A pane is an ordered row of siblings — any number of control
banks and the work area — in the order the medium places them. `:beta` with
Up moves the point to the previous sibling and `:beta` with Down to the
next, one at a time; returning to the work area restores the point
remembered there (SEED-D71). With one bank, either press may
reach it; with three or more, the row is walked. The operation is `:bank`
with `:previous` or `:next`. This refines SEED-D61; the Plan
for the CMS refines SEED-D45 to match (SEED-D100).
**Alternatives:** A key for each of a fixed set of banks — rejected: the
number of banks varies.

### SEED-D71 — The screen's stack and each pane's place are kept on `#main`

**Status:** Accepted
**Context:** The section plane and hint mode range over the whole screen,
not one section (SEED-D64, SEED-D72). Each pane's
point and last-visited memory (SEED-D34, SEED-D38) are held by the client
between requests. A refresh replaces the contents of the portal's `#main`
element — htmx's default swap — while `#main` itself and its Alpine data
survive (`platform/browser/pla.browser.maple/maple.lisp@887ab7c`, the page
template). Anything kept on an element inside `#main` is lost at every
refresh.
**Decision:**

- **A screen-level stack** sits above the sections' stacks, holding modes
  that range over the whole screen: the section plane and hint mode. The
  browser keeps it in `#main`'s Alpine data.
- **Each pane's place** — its focus, a navigation key, and its visited map,
  from each group's key to its last child's — is kept in `#main`'s Alpine
  data too, keyed by the pane's system and branch, so that a swap does not
  lose it. Each envelope reports the pane's place, and the server keeps it
  so that a reload or a new session can restore it. The visited map is
  pruned to keys present in the page.

**Alternatives:** Each pane's place in its own Alpine data — rejected: it is
inside `#main`, and is lost at every refresh.

### SEED-D72 — Hint mode labels every visible stop

**Status:** Accepted
**Context:** Browser extensions such as Vimium (from general knowledge)
label every link on screen with a short code, typed to follow it, which
makes moving around a page much quicker. Raised in review: in Seed, a
"chord-select" key could label every interactable object on screen, with
letters on a keyboard or sequences such as X, B, Y on a game controller.
Seed's navigation projection (SEED-D38) already lists every stop, so Seed
need not guess what is interactable as such extensions must.
**Decision:**

- **Hint mode** is an opaque mode on the screen-level stack
  (SEED-D71), with a handler of its own
  (SEED-D69). Entering it labels every stop the medium judges
  visible, in every visible section.
- **The hint alphabet.** Each vocabulary table gains a sub-table naming its
  device's hint alphabet: a keyboard's home-row letters; a controller's face
  buttons other than the one that cancels, and perhaps its directional pad.
  Labels are prefix-free sequences in that alphabet, so typing one needs no
  timeout, and they are shown in the device's own glyphs, by the lookups of
  SEED-D58. Labels follow the projection's order, so a view
  gets the same labels each time it is shown.
- **Completing a label moves the point** — and the focused section, if the
  stop is in another — to the stop, and then performs the hint's action:
  `:engage` for a plain hint, or nothing for a hint that only places the
  point. The intentions keep acting at the point (SEED-D51).
- **Rendering.** Labels are drawn in a layer outside the swapped contents,
  hidden from assistive technology, which has its own ways to jump. Hint
  mode is local: the server learns only of the move and the action. Text
  within an editor is not hinted.

Hint mode is not part of the initial implementation.
**Alternatives:** Hints on a section's stack — rejected: they range over
every visible section.

### SEED-D73 — Tentative ARIA roles for navigation

**Status:** Accepted
**Context:** SEED-D38 renders the projection with ARIA roles and a roving
`tabindex` without naming the roles. Which roles serve screen readers best,
and whether arrow navigation reaches the page in a reader's browse mode,
can only be settled by trial (SEED-O60).
**Decision:** The initial implementation uses these roles, to be tried with
NVDA and revised by what the trial shows:

Table: The tentative ARIA roles of the navigation projection.

| What | Role and attributes |
|---|---|
| A section (a branch view) | `region`, labelled by the branch's title; the branch menu and system menu are `navigation` |
| A control bank | `toolbar` (as SEED-D45 has it), labelled, such as "Primary controls" |
| A group of stops | `group`, labelled by its `:label` or name |
| A collection | `form` (as SEED-D35 has it) |
| A control | Its native role, such as `button` |
| A field, in navigation mode | Its wrapper takes focus as a `group`, labelled by the field's label and described with how to edit it, such as "Press Enter to edit" |
| A field, in edit mode | Its native semantics, such as `textbox` or `combobox`; CodeMirror's editor is already a `textbox` |
| A list field | `group`, holding a `list` of `listitem`s (as now) |
| The point | A roving `tabindex`: the stop at the point in each section at `0`, every other stop at `-1` |
| Mode changes, and operations not available | A polite live region, `status`, announcing such things as "Edit mode" and "Not available" |
| Hint labels | `aria-hidden` |

Two alternatives are kept for the trial: `tree` and `treeitem`, which would
bring readers into focus mode but announce the content as a tree; and
WAI-ARIA's grid pattern, in which a cell takes focus and Enter or F2 starts
interacting with its widget (from general knowledge), close to SEED-D39's
edit mode.
**Alternatives:** Choosing the roles after the trial — rejected: the
initial implementation needs roles to try.

### SEED-D120 — Moves are named by intention, not by direction

**Status:** Accepted
**Context:** The form tree's table declares one operation, `:move`, whose
argument is the direction pressed (`keys/standard.lisp:form-tree@d4b69f7`),
and the client's walker gives each direction its meaning: Up to the
parent, Down to a child, Left and Right sideways
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-step@d4b69f7`).
What a direction means is therefore fixed in the walker's code, not in the
table, and a different scheme of movement — depth on controls of its own,
or both axes moving among siblings, as "Depth, under trial" explores —
would mean changing the walker. The carrying mode already names its moves
by intention, `(:seek :previous)` and `(:seek :next)`.
**Decision:** A mode's moves are operations named by what they do, and its
layout assigns them to directions. In the form tree, `:move` takes an
intention, not a direction: `:previous` and `:next` to the previous or
next branch, and `:out` and `:in` to the parent or into a child, by
SEED-D38's rules. The layout gives SEED-D38's scheme:

```lisp
(:directions
 (_    :left             :right        :up          :down)
 (()   (:move :previous) (:move :next) (:move :out) (:move :in)))
```

Description: The form tree's directions matrix under this decision. Left
and Right are bound to moving to the previous and next branch, Up to
moving out to the parent, and Down to moving into a child.

The walker implements the four intentions and reads no direction.
Announcements, help and any keys shown name the intention — "into",
"out of", "next", "previous" — and take the keys from the tables, so that
changing the scheme changes a layout and nothing else. A medium may offer
several layouts, chosen by configuration (SEED-O61), so that schemes can
be tried side by side. This decision changes no key; it moves the meaning
of the keys into the tables, where SEED-D56 puts it.
**Alternatives:** Keeping directions as `:move`'s arguments — rejected: a
change of scheme would be a change to the walker. Four operations, one for
each move — rejected: one operation with an argument is the factoring
SEED-D52 chose, and the carrying mode already follows it.

## The vocabulary

Table: The terms of the vocabulary, and their defaults on a keyboard.

| Family | Terms | Keyboard default | Meaning |
|---|---|---|---|
| Directions | `:left`, `:right` | Left, Right | Move to the previous or next branch of the tree (SEED-D38) |
| | `:up`, `:down` | Up, Down | Change depth |
| Triggers | `:primary` | Enter | `:engage` the node at the point (SEED-D51) |
| | `:secondary` | Space | `:alternate`: act on a cycling control; pick an item up for a move |
| | `:cross` | Tab | `:section`: move between sections (SEED-D64) |
| | `:anti` | Escape | `:cancel`: cancel, or leave the mode on top of the stack |
| Slots | `:alpha`, `:beta`, `:gamma`, `:delta`, `:epsilon` | Shift, Control, Meta, Super, Hyper | Qualify a direction or trigger (SEED-D49, SEED-D68) |
| Commands | `:menu` | Menu key; Shift with F10 | Open the current mode's menu (SEED-D57) |
| | `:exit-mode` | `a` | Return to the default mode (SEED-D54) |

The vocabulary is small enough for any device to supply: a game
controller's directional pad, four face buttons, two grips and two system
buttons supply all of it but `:gamma` and `:delta`.

## The notation

The notation (SEED-D47, SEED-D48) in examples:

Table: Presses written in Seed's notation.

| Press | Notation |
|---|---|
| Left arrow | `:left` |
| The letter h | `#\h` |
| Shift with h | `#\H` |
| Question mark | `#\?` |
| Ctrl with s | `(:control #\s)` |
| Alt (Option) with Up | `(:meta :up)` |
| Windows logo (Command) with k | `(:super #\k)` |
| The platform's command key with s | `(:mod #\s)` |
| Ctrl-x, then s | `#((:control #\x) #\s)` |
| The same presses as terms, on a keyboard | Shift with Up is `(:alpha :up)`; Ctrl with Enter is `(:beta :primary)` |

## The tables

Each kind of table has its own macro (SEED-D97). The names
below are provisional, as the system's name is.

### Vocabulary tables

```lisp
(defvocabulary keyboard
  "A keyboard's vocabulary: the arrows, Seed's trigger keys, the modifiers
   as slots, and the universal commands, with hjkl for those who turn it
   on (SEED-DRAFT-keymaps-D17)."
  (:keys t)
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
   (_          :menu           :exit-mode)
   (:standard  :context-menu   _)
   (:pc        (:shift :f10)   _)
   (:letters   _               #\a)))
```

A named key and a term may share a name, as `:left` does; the header says
which a column holds, and the cells are always controls. A controller's
vocabulary, illustratively:

```lisp
(defvocabulary two-grip-controller
  "Illustrative: a controller with two grips free to act as modifiers."
  (:directions
   (_          :left       :right       :up        :down)
   (:pad       :dpad-left  :dpad-right  :dpad-up   :dpad-down))
  (:triggers
   (_          :primary    :secondary   :cross     :anti)
   (:buttons   :button-a   :button-x    :button-y  :button-b))
  (:slots
   (_          :alpha      :beta)
   (:grips     :grip-left  :grip-right))
  (:commands
   (_          :menu       :exit-mode)
   (:buttons   :start      :select)))
```

### Mode tables

A mode table declares the mode's operations and its layouts
(SEED-D52, SEED-D56). The form-tree mode of step
8, with the bank row of SEED-D61 as SEED-D70
refines it:

```lisp
(defkeymode form-tree
  "Moving the point through the form's tree (SEED-D38)."
  (:operations
   (:move        "Move"        "Move the point through the form's tree."
                 :arguments (:direction))
   (:bank        "Control bank" "Move to the previous or next of the pane's
                                 control banks and work area (SEED-DRAFT-keymaps-D25)."
                 :arguments ((:previous :next)))
   (:engage      "Engage"      "Engage the node at the point.")
   (:alternate   "Alternate"   "Act on the node at the point in its other way.")
   (:section     "Sections"    "Move between sections (SEED-DRAFT-keymaps-D19).")
   (:cancel      "Cancel"      "Cancel, or leave this mode."))
  (:layout 2
   (:directions
    (_         :left  :right  :up                :down)
    (()        :move)
    ((:beta)   _      _       (:bank :previous)  (:bank :next)))
   (:triggers
    (_         :primary  :secondary  :cross     :anti)
    (()        :engage   :alternate  :section   :cancel))))
```

And a text field's edit mode, whose layout SEED-D60 renders
into the editors:

```lisp
(defkeymode field-editing
  "A field in edit mode (SEED-D39): the field holds the keys, and only
   these reach Seed."
  (:operations
   (:submit   "Submit"       "Submit the field, if it submits itself (SEED-D35).")
   (:section  "Sections"     "Move between sections, keeping the field in edit mode.")
   (:cancel   "Leave field"  "Leave edit mode."))
  (:layout 0
   (:triggers
    (_    :primary  :secondary  :cross     :anti)
    (()   :submit   _           :section   :cancel))))
```

### Key tables

```lisp
(defkeytable navigation-keys
  "Keys that enter modes, in every mode but an edit mode
   (SEED-DRAFT-keymaps-D8)."
  (_     :operation               :holdable)
  (#\e   (:enter-mode retrace)    t)
  (#\c   (:enter-mode clipboard)  t)
  (#\H   (:enter-mode history)    _))
```

`:enter-mode` is declared by every mode as a family of operations, one for
each mode that may be entered, so that the menu offers them too.

### Layer tables

A layer table's header names modifier sets; each row is headed by a key,
and each cell is the character that key produces under that layer. Part of
the React-era APL map:

```lisp
(defkeylayer apl
  "APL characters on the Meta layer, after the React-era map."
  (_     (:meta) (:shift :meta))
  (#\`   #\◊     _)
  (#\1   #\¨     #\⌶)
  (#\2   #\¯     #\⍫)
  (#\i   #\⍳     #\⍸)
  (#\r   #\⍴     _))
```

The React-era map had a column for each key's own shifted character, which
it needed to build the browser library's key strings; with the shifted
character left to the medium, that column is not needed, though whether a
row names a key by what it produces or by where it is remains
SEED-O57. Layer tables are keyboard tables, like key tables.

### What the macros expand to

Each macro expands to the definition of a table object
(SEED-D58). Illustrative lookups:

Table: The lookups the tables provide, in both directions.

| Lookup | Example | Answer |
|---|---|---|
| Press to term and slots | `(press-term 'keyboard '(:control :up))` | `(:beta :up)` |
| Term to presses | `(term-presses 'keyboard :up)` | `:up`, `:kp-up`, and `#\k` when `:vi` is on |
| Mode, slots and term to operation | `(mode-operation 'form-tree '(:beta :up) :slots 4)` | `(:bank :previous)` |
| Key to operation | `(key-operation 'navigation-keys #\e)` | `(:enter-mode retrace)` |
| Operation to presses on a device | `(operation-presses 'form-tree '(:bank :previous) 'keyboard)` | `(:control :up)` |

## Modes and modalities

The server owns the stack of modes (SEED-D37, SEED-D54). At
step 8 there are two: the form-tree mode, at the bottom, in which the point
moves through the navigation projection (SEED-D38), and a field's edit
mode, which `:engage` pushes on a text field and `:cancel` pops. The mode on
top selects the layout; the point's modality decides what an intention
does (SEED-D51). Operations are names: the client's walker
performs the moves within the form's tree, and the server the rest, as it
performs actions (SEED-D29); pushing and popping modes are the server's.

In the browser, the stacks reach the client as mode manifests
(SEED-D69): for each section, and for the screen, the modes
bottom to top with their layouts as JSON. A press goes to the handler of
the mode on top, from a library written once in the client; most modes
share one generic handler that looks the press up in the layout, and an
opaque mode swallows what it does not bind where a transparent one passes
it down. A field's edit mode is local: the client pushes it on Enter and
pops it on Escape at once, and tells the server with its next request.

The React-era base spec's specialised behaviour becomes modes entered from
key tables: retracing (`e`), the clipboard (`c`), history (Shift-h), and
later others (Appendix A). Each is a mode table with its own operations and
layouts, reachable on any device through the menu.

## Two tiers of movement

Movement happens at two scales (SEED-D63). In the point tier,
the directions move the point within the focused section, through whatever
space the section's mode on top of its stack defines: a form's tree, a
text editor's text, a spreadsheet's cells, a list of branches. In the
section tier, they move the focus between sections. The cross trigger is
the way between the tiers (SEED-D64).

Table: The two forms of section movement.

| | Plane form | Toggle form |
|---|---|---|
| The cross trigger | Enters the section plane; held, keeps it only while held | Moves the focus to the next section |
| The directions | Move the focus between sections, over their arrangement | Move the point, as always |
| Back to the point tier | `:engage`, the cross trigger again, or releasing it | — (never left) |
| `:alpha` with the cross trigger | — | Moves the focus to the previous section |
| `:cancel` | Returns the focus to the section it came from | As in the point tier |
| Suits | Many sections, in two dimensions | A few sections, as in MAME |

The review's example, in the plane form: a person working in a branch
presses Tab and Left, moving the focus to the branch menu; presses Enter,
returning to the point tier in the branch menu, at the place last left
there; moves the point to another branch and presses Enter to toggle its
display; and presses Tab and Right to return to the branch they were
working in, at its point and in its mode (Appendix D).

Each section keeps its own point and stack, so section movement never loses
work: a field left in edit mode is in edit mode on return
(SEED-D65), while an overlay such as a dialog holds the focus
until it is closed (SEED-D66). The portal declares the
sections and their arrangement, as a small tree from its layout; the
browser renders each section as an ARIA landmark region. F6, which in many
browsers and applications moves between major panes (from general
knowledge), would be a natural alias for the cross trigger in the toggle
form, though browsers use it themselves (SEED-O58).

The tiers do not settle every case. Branches shown within other branches
(SEED-O63), sections with nothing to move to
(SEED-O64), sections hidden or scrolled out of view
(SEED-O65), the control banks (SEED-O66), and
movement that is continuous or made by pointing (SEED-O67)
remain open.

## Depth, under trial

SEED-D38 moves the point among branches with Left and Right and between
levels with Up and Down, and accepts that the next item of a vertical list
is to the right. Early use suggests a subtler problem: Up and Down for
going deeper and climbing back out is less intuitive than it looks,
whatever the layout. This section records the thinking on another scheme.
It decides nothing: with only minutes of use so far, the questions below
are for testing with people to settle (SEED-O91,
SEED-O92, SEED-O93). One decision is taken
meanwhile, so that the scheme can change by editing a table
(SEED-D120).

### Three kinds of input

The thinking separates three kinds of input:

- **Lateral movement:** the four directions, among branches and their
  neighbours (SEED-D38).
- **Depth:** going further in, and pulling back out. It moves the point
  between levels and never commits anything.
- **Commitment:** the triggers. The primary trigger confirms and the
  anti-trigger cancels or leaves a mode (SEED-D51), and `:exit-mode` leaves
  every local mode (SEED-D50).

Its principle would be that **movement never commits.** Depth is not given
to the triggers for that reason: Enter carries the weight of commitment —
a command entered, a form submitted — and Escape of leaving a special mode,
so a person who used them to move would grow wary of every press.

### Depth as a third axis

Depth could be a third axis of the directions, `:in` and `:out`, beside the
four. A mode would give them its meaning, as it gives the other directions
theirs: into and out of the form tree's levels, into and out of a nested
sequence while carrying (SEED-O80), and, in a chart or a drawing, zoom.
SEED-D52's directions matrix would gain two columns, and the vocabulary
(SEED-D50) two terms.

### Candidate controls

Table: Controls that could carry going in and pulling back, by device.

| Device | Go further in | Pull back out | Notes |
|---|---|---|---|
| A keyboard with a keypad | 5 | 0 | 5 at the centre of the keypad's arrows; with Num Lock off they are Begin and Insert, with it on they type digits |
| A keyboard, an optional printable cluster | `u` | `o` | Flanking `i` in an `ijkl` cluster, as Q and E flank W in games' WASD (from general knowledge) |
| | `n` | `/` | Below the `hjkl` cluster; `/` falls to the weaker little finger |
| A game controller | A shoulder button | The other shoulder button | Pressed by the index and middle fingers of one hand |
| Any device, as a fallback | A modifier with Down | A modifier with Up | As desktop file managers open a folder and go to its parent (from general knowledge); for devices lacking the controls above |

On a keyboard, printable keys must remain optional, since a single-character
shortcut must be possible to turn off (SEED-D62), so the printable clusters
would be alias sets, off until a person turns them on, and a cluster chosen
for its position needs keys named by where they are (SEED-O57). A modifier
with a direction makes depth slower to reach than a universal move should
be, so it is a fallback for the narrow cases where nothing else is
available, not the default.

### What the four directions would do

If depth leaves Up and Down, two answers present themselves:

- **Both axes move among branches,** Left and Up to the previous, Right and
  Down to the next. One of the two is intuitive in any layout, and a key's
  meaning never changes as layouts nest. But it spends all four directions,
  the most important inputs of any mode, on one kind of move.
- **One axis moves among branches, the other between a pane's work area
  and its control banks,** or between panes. This keeps two directions for
  other moves, but if the sibling axis followed each pane's layout, the
  banks — laid out side to side in most panes — would take a different axis
  from a vertical work area, and the special cases would compound.

### Keeping the way open

Until testing settles the scheme, work on Seed should keep it possible:

- moves are named by intention in the tables (SEED-D120);
- the candidate controls above are not given other meanings: keypad 5 and
  0, the `u`, `o`, `n` and `/` positions, a controller's shoulder buttons,
  and the `:gamma` row of Up and Down;
- no movement is added to the triggers. One exists: `:engage` on a group
  moves the point into its last-visited child. It would change under the
  principle above;
- the carrying mode keeps Up and Down unbound, as it does;
- announcements, help and documentation describe moves by intention, and
  any keys shown are generated from the tables;
- tests of the client assert the operations a press performs, so that they
  survive a change of layout.

A trial would compare schemes as layouts a person can switch between, on
the tasks of the CMS's and the wiki's checklists and on sorting, observing
errors, hesitations and preferences. Its findings would go to an evaluation,
and only then would a decision refine SEED-D38.

## Media

### Rendering the modifiers

Table: Seed's keyboard modifiers as each medium names them.

| Seed | Default slot | Emacs | Browser event | Mousetrap | CodeMirror and ProseMirror | kitty protocol | Legacy terminal |
|---|---|---|---|---|---|---|---|
| `:shift` | `:alpha` | `S-` | `shiftKey` | `shift` | `Shift-` | shift (1) | The shifted character |
| `:control` | `:beta` | `C-` | `ctrlKey` | `ctrl` | `Ctrl-` | ctrl (4) | A control code, for some keys only |
| `:meta` | `:gamma` | `M-` | `altKey` | `alt` (or `option`) | `Alt-` | alt (2) | An Escape prefix |
| `:super` | `:delta` | `s-` | `metaKey` | `meta` (or `command`) | `Meta-` or `Cmd-` | super (8) | Not reported |
| `:hyper` | `:epsilon` | `H-` | Not reported (Firefox) | None | None | hyper (16) | Not reported |
| `:mod` | — | — | — | `mod` | `Mod-` | — | — |

The kitty protocol's own `meta` (32) is a separate modifier present only
under special X11 and Wayland keyboard rules; Seed's `:meta` is its `alt`.
In a legacy terminal, then, a keyboard has at most three of its slots, and
Control with some keys is indistinguishable from other keys.

### The browser

`maple` renders the tables for Mousetrap (SEED-D59). Mousetrap
binds key strings such as `ctrl+up`, resolves `mod` by platform, ignores
keys in inputs, selects, text areas and contenteditable elements, and can
bind on key down, key up or key press. A holdable binding needs both its
key's going down and its coming up, so the binder listens for both. The
browser itself reserves some chords — the React-era APL map moved its
characters off Meta-N, Meta-T and Meta-W for that reason
(SEED-O58).

### A terminal

A terminal medium reads keys from a terminal and looks them up in the
tables directly. In a terminal's legacy encoding, Ctrl with a letter
arrives as a control code, so that Ctrl-i is Tab and Ctrl-m is Enter; Alt
arrives as an Escape prefix, so that a lone Escape is hard to tell from the
start of an escape code; Super and Hyper are not reported; and no release
is reported, so holdable bindings only latch. Under the kitty keyboard
protocol's progressive enhancement, a program can ask for every modifier,
for Escape distinguished from escape codes, for press, repeat and release
events, and for each key's base-layout key. The kitty documentation lists
xterm.js among the terminals implementing the protocol; Seed already has
an xterm.js interface among its npm interfaces, which could host a terminal
medium inside the browser for testing.

### An aural medium

Raised in review: a medium that renders manifestations as sound, with
the vocabulary as its input, would test Seed's independence of medium more
strongly than any screen, and could make Lisp code unusually readable by
ear. Reading code as a tree of forms, it would preface each item's name
with a short sound effect — an *earcon*, after Blattner and colleagues'
work (from general knowledge) — chosen by the item's IS: a soft click for an
unquoted symbol, a beep for a number, a chime for a quoted symbol, a double
click for a string. A list would be announced with its first item, or its
first two or three if so configured. Movement is the point tier over the
form's tree (SEED-D38): "back up to the list just mentioned, and dive into
it" is Up, then Down with last-visited memory. The axes map onto the
reading: IS chooses the sound, AS what is said of the item's role, and BY
whether a distinct cue marks a form wrapped in `fx`, whose interface the
reader could describe, or offer to spawn, on reaching it. Such a reading
favours a presentation of code without frills.

Emacspeak, T. V. Raman's speech interface to Emacs (from general
knowledge), voices Emacs itself rather than reading its screen, with
auditory icons and changes of voice for syntax, and is the nearest
precedent. Its lessons carry over: a self-voicing medium competes with a
person's own screen reader, so it should be chosen, with the ARIA roles of
SEED-D73 kept for those who use their own; any press must
interrupt speech at once; and a small set of sounds is easier to tell
apart than a large one. In the browser it could use the Web Speech API and
Web Audio; in Lisp, a native speech service. Its design belongs to a
document of its own (SEED-O69).

### Game controllers and other devices

A game controller supplies the vocabulary through its own vocabulary table:
a directional pad, face buttons for the triggers, the grips or shoulder
buttons free to act as slots, and system buttons for the universal
commands. How many slots it has decides which of a mode's layouts it uses
(SEED-D56), and what it cannot reach directly it reaches
through the menu (SEED-D57). Controllers report releases, so
holdable bindings work fully, should a controller layout bind mode entry to
a button. A switch-access device could supply the vocabulary by scanning,
and speech input could name terms and operations directly. None of these
is planned yet; each would be a medium that produces terms.

## Text editors

### CodeMirror

Seed's editor is built on CodeMirror 6, with `minimalSetup`, which installs
`defaultKeymap` and `historyKeymap`
(`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/cm-app.js@80c8cf7`).
CodeMirror's bindings are data: each `KeyBinding` has a `key`, optional
platform-specific `mac`, `win` and `linux` keys, a `run` command that
returns whether it handled the key, a `shift` command for the Shift
variant, a `scope`, and `preventDefault` and `stopPropagation` flags. Key
names are strings such as `Shift-Ctrl-Enter`, with `Mod-` for the
platform's command key, and keys separated by spaces form a multi-stroke
binding. Keymaps are registered through the `keymap` facet, and their
precedence decides which is consulted first. Two bindings matter to Seed's
triggers: `defaultKeymap` binds Escape to `simplifySelection`, which
declines when there is nothing to simplify, and it leaves Tab unbound
unless `indentWithTab` is added, so Tab leaves the editor as the cross
trigger expects. `defaultKeymap` binds Ctrl-m (Alt-Shift-m on macOS) to
toggle a mode in which Tab moves focus.

### ProseMirror

ProseMirror binds keys with the `prosemirror-keymap` package, whose
`keymap` function makes a plugin from an object of key names and commands.
Its key names follow the same form as CodeMirror's (`Shift-`, `Alt-`,
`Ctrl-`, `Cmd-` or `Meta-`, and `Mod-`); two bindings of one key in one
keymap are an error; keymap plugins take precedence in the order they are
given; and when a modifier changes the character a key produces, it falls
back to the key's code. When it was consulted, its GitHub repository was
shown as archived on 1 April 2026.

Seed's ProseMirror interface installs `prosemirror-commands`,
`prosemirror-history`, `prosemirror-schema-basic`, `prosemirror-state` and
`prosemirror-view`, but not `prosemirror-keymap`, and its bootstrap calls
`keymap(baseKeymap)` without importing `keymap`, and calls `EditorState` as
a function rather than `EditorState.create`
(`portals/portal.demo1/ui-browser/npm-interfaces/prosemirror/pm-app.js@80c8cf7`).
It would fail as written; this needs correcting when `:provision-document`
arrives (Roadmap).

### How Seed's keys reach the editors

SEED-D60 keeps each editor's keymaps and renders the edit
mode's layout into them at the lowest precedence. Rendering means
translating presses to the editor's key names, by the table under
"Rendering the modifiers", and operations to commands that report them to
Seed and return true. Since letters are text in an editor, `:exit-mode`'s
`#\a` does not apply there; `:cancel` leaves the editor first. The editors'
own bindings could later be described as Seed tables, for discovery only,
so that a person can ask what a key does in an editor as anywhere else.

## Configuration, discovery and accessibility

- **Configuration.** A person's configuration enables alias sets, reassigns
  slots and extends tables (SEED-D58); where it is kept is
  SEED-O61. Printable bindings can be turned off and remapped
  (SEED-D62).
- **Discovery.** The menu lists every operation of the current mode with
  its keys (SEED-D57), and the lookups from operations to
  presses give every medium the keys for a control and the focused group's
  directions that SEED-D38 asks to be shown, in the medium's own names for
  keys and modifiers.
- **Roles.** The projection is rendered with the tentative roles of
  SEED-D73, to be tried with NVDA.
- **Accessibility.** Taking over Tab for the cross trigger must leave the
  page possible to leave by keyboard (SEED-D39). On Windows, screen readers
  in browse mode keep most keys from reaching the page, passing on only
  keys such as Enter, Space and Tab, unless the content has the role
  `application` or the reader is in focus mode (WCAG's understanding of
  2.1.4); whether Seed's arrow navigation reaches the page in browse mode is
  SEED-O60.

## Open Questions

### SEED-O57 — Keys by what they produce, or by where they are?

The notation names a character key by the character it produces. On a
layout other than QWERTY, `hjkl` are not in a row, and in a layer table the
character a key produces under Shift varies with the layout. Browsers
report both the produced key (`key`) and the physical one (`code`);
ProseMirror falls back to the physical key when a modifier changes the
character; the kitty protocol can report a key's base-layout key. Should
alias sets, key tables and layer tables name physical keys, and the
notation have a form for them?

### SEED-O58 — Controls a medium reserves

Browsers keep some chords for themselves (Ctrl-W, Ctrl-T and Ctrl-N among
them, as the React-era APL map found), operating systems keep others
(often those with Super), terminals may keep Ctrl-C, Ctrl-S and Ctrl-Q, and
consoles keep some controller buttons. Should each medium declare the
presses it cannot deliver, and the keys system warn when a table binds
one?

### SEED-O59 — When a binding fires, and taps from holds

The React-era base spec bound Enter on its key's coming up, because a
binding on its going down fired again in the view swapped in by the first
press. Which event each rendering binds, how key repeat is treated (moving
the point repeatedly is useful; firing a control repeatedly is not), how
long a press must last to count as a hold rather than a tap
(SEED-D55), and what happens to a hold's other presses while
the server has not yet answered its mode change, remain to be settled for
each medium.

### SEED-O60 — Screen readers' browse mode

In browse mode, Windows screen readers keep arrow keys from the page.
Should Seed's views take the role `application`, which WCAG's understanding
of 2.1.4 notes overrides this but which also changes how a screen reader
presents the content, or rely on the tree roles of SEED-D38 to bring the
reader into focus mode? This needs trying with NVDA and JAWS, and the
answer may differ on macOS and Linux, where readers use modifiers instead.

### SEED-O61 — Where configuration lives

A person's enabled alias sets, slot assignments and extended tables could
be kept in the session, with a Classic account, or in a file of Lisp. How
are they written, and how does a medium learn of a change?

### SEED-O62 — How a medium learns its device

A browser has a keyboard and may also have controllers, reported by its
gamepad interface; a person may switch from one to the other mid-session.
Does a medium hold one active vocabulary, chosen by the last device used,
or merge several, and how does a change of device change the layout in
use?

### SEED-O63 — Branches within branches

A branch may be shown inside another branch's view, as a chart inside a
document. SEED-D63 treats it as part of its host's point
tier: the point moves into it as into any part of the host's tree. Does the
inner branch then push its own modes onto the host section's stack, and
where is its own point kept when the point leaves it?

### SEED-O64 — Sections without a point

A status bar, or a read-only preview, has nothing to move the point to.
Should section movement skip such sections, or stop on them so that a
reader can scroll them, with the directions scrolling in the point tier?

### SEED-O65 — Hidden and off-screen sections

Section movement covers the sections on screen; a hidden branch is reached
through the branch menu, as in the review's example. What of a section on
screen but scrolled out of view in a small window, or one the medium has
folded away for lack of space? Does moving to it bring it into view, and
does a medium that shows one section at a time, as a phone's might, use
the toggle form alone?

Progress, from the frame's Plan (SEED-DRAFT-frame-ontology): a layout is
declared in divisions, whose arrangement the medium resolves for the space
each has, and section movement reads the arrangement in effect rather than
a fixed tree of rows and columns (SEED-DRAFT-frame-ontology-D7). A member
may be *brief*, reduced to a strip, or hidden; a brief section stays a
section, to which movement may move, and a hidden one leaves the cycle
(SEED-DRAFT-frame-ontology-D8). A division shown one member at a time is
such a medium's answer within a layout. Whether moving to a hidden member,
or one scrolled out of view, brings it into view, and which forms such a
medium uses, remain open here.

### SEED-O66 — The control banks' tier

SEED-D61 keeps a pane's control banks in its branch's point
tier, reached with `:beta` and Up or Down, since they act on that branch.
A medium that places the banks in a status line, apart from the branch,
may make them seem sections of their own. Should a medium be able to make
them sections, and the `(:beta)` row then move the focus?

### SEED-O67 — Continuous movement and pointing

The vocabulary's directions are discrete. A drawing canvas (SEED-0014) or a
controller's analog stick moves continuously, and a pointer's click sets
both the focused section and the point at once. How does continuous input
enter the vocabulary, and how does a click update the server's sections and
points as moves do?

### SEED-O68 — Editors that bind Tab

An editor that indents with Tab, as a Lisp editor might with CodeMirror's
`indentWithTab`, takes the cross trigger before Seed can
(SEED-D65). CodeMirror's own answer is a mode in which Tab
moves focus, toggled by Ctrl-m (Alt-Shift-m on macOS); it moves the
browser's focus, not Seed's. Should such editors take `:section` from a
modified cross trigger instead, and which?

### SEED-O69 — The aural medium's design

The aural medium (under "Media") needs a document of its own: the set of
earcons and what each marks, including forms wrapped in `fx`; how much of a
list is read on arrival; how verbosity, speed and interruption are
controlled; how nesting depth is conveyed, perhaps by pitch rather than by
more sounds; how a form's interface is described or spawned when the
reader reaches it; and how a self-voicing medium coexists with a person's
own screen reader.

### SEED-O91 — Depth on controls of its own

Should going further in and pulling back out leave Up and Down for a pair
of their own, `:in` and `:out`, a third axis of the directions, apart from
the triggers, so that movement never commits? Early use suggests Up and
Down for depth is subtly counterintuitive; only testing with people can
show whether the pair is better ("Depth, under trial").

### SEED-O92 — The four directions, if depth leaves them

Should all four directions move among branches, Left and Up to the
previous and Right and Down to the next, so that one of the two suits any
layout; or should one axis move among branches and the other between a
pane's work area and its control banks, or between panes, at the cost of
special cases where layouts differ?

### SEED-O93 — The controls for in and out

Which controls carry `:in` and `:out` on each device: a keypad's 5 and 0;
an optional printable cluster, such as `u` and `o` beside `ijkl`, or `n`
and `/` below `hjkl`, named by position (SEED-O57) and optional
(SEED-D62); a controller's shoulder buttons; and, where none of these is
available, a modifier with Up and Down?

## Roadmap

1. **The initial implementation: step 8 of SEED-0015.** Landed at
   `028c690`, in four parts that SEED-0016 records, with its checklist
   run in a browser and the trial with a screen reader shelved. It covers point
   navigation and edit mode, without sorting or section movement:
   - the keys system: reading and canonicalising the notation; the
     keyboard's vocabulary, with five slots; the form-tree and edit modes,
     with their operations and a layout each; the resolution rule of
     SEED-D67; the checks and lookups; and tests;
   - the navigation projection's attributes, with the roles of
     SEED-D73, and the pane's banks as a row of siblings
     (SEED-D70);
   - in the client: Mousetrap bound from the manifest's JSON; the generic
     handler and the edit mode's handler (SEED-D69); the
     walker; each pane's place kept on `#main` and reported
     (SEED-D71);
   - the edit mode's layout rendered into CodeMirror at the lowest
     precedence (SEED-D60), and into native fields by the
     client's own key listener;
   - Space and the Menu key bound to an operation that announces that
     nothing is available yet; `a` bound to `:exit-mode`; Tab left to the
     browser until section movement.
2. **Section movement.** The portal's sections declared, with their
   arrangement; each section's own point and stack; the toggle form, then
   the section plane, on the screen-level stack; sections rendered as
   landmark regions; the edit mode's `:section` binding
   (SEED-D63 to SEED-D65). It needs the whole
   portal's structure in the new vocabulary, so it follows the initial
   implementation.
3. **The menu and discovery.** The XrossMediaBar-style menu
   (SEED-D57), replacing the Menu key's placeholder; showing
   a control's keys and the focused group's directions; describing a key
   and a mode, as Emacs's `describe-key` and `describe-mode` do.
4. **Hint mode** (SEED-D72), with each vocabulary's hint
   alphabet.
5. **Sorting.** The `:sorting` default and the `:move` operation (SEED-D41),
   with Space picking an item up, at a later step of the CMS plan.
6. **Key tables and further modes,** from the React-era base spec — retrace,
   the clipboard, history and others — with holdable bindings, as their
   operations arrive.
7. **Configuration.** Turning alias sets on and off, reassigning slots,
   choosing the form of section movement and extending tables, once
   SEED-O61 is settled.
8. **Other devices.** A game controller through the browser's gamepad
   interface, with a two-slot vocabulary; and a terminal medium, reading
   legacy encodings and the kitty protocol, perhaps first inside the
   browser through xterm.js.
9. **The aural medium,** designed in its own document
   (SEED-O69).
10. **Layer tables.** `defkeylayer`, and the APL map ported, for character
    input.
11. **ProseMirror.** When `:provision-document` arrives:
    `prosemirror-keymap` added and the bootstrap corrected, and the edit
    mode's layout rendered into it.

## Appendices

### Appendix A — The React-era move mode, rewritten

The React-era base spec's navigational section bound letter keys held with
directions: `"e h"` meant `h` pressed while `e` is held. In this design,
those letters enter modes from a key table, holdable, so that holding `e`
and pressing a direction retraces as before, and tapping `e` latches the
retrace mode. The operations are the React-era ones and are illustrative.

```lisp
(defkeytable move-keys
  "Illustrative: the React-era move mode's held letters, as modes."
  (_     :operation               :holdable)
  (#\e   (:enter-mode retrace)    t)
  (#\f   (:enter-mode insert)     t)
  (#\w   (:enter-mode recall)     t)
  (#\c   (:enter-mode clipboard)  t))

(defkeymode retrace
  "Illustrative: retracing the point's path."
  (:operations
   (:retrace "Retrace" "Retrace the point's path." :arguments (:direction)))
  (:layout 0
   (:directions
    (_    :left  :right  :up  :down)
    (()   :retrace))))

(defkeymode recall
  "Illustrative: recalling earlier values, by one or by five."
  (:operations
   (:recall "Recall" "Recall an earlier or later value." :arguments (:integer)))
  (:layout 0
   (:directions
    (_    :left        :right        :up          :down)
    (()   (:recall 1)  (:recall -1)  (:recall 5)  (:recall -5)))))
```

The React-era spec bound `e` with `hjkl` as the strings `"e h"` and so on;
here the mode's columns are terms, so it works with every enabled alias set
and on every device, not only with the keys it was written for.

### Appendix B — Presses, traced

In the browser, with the point on a text field in the form-tree mode:

1. The person presses Control with Up. Mousetrap matches the rendered
   string `ctrl+up`, which `maple` rendered from the keyboard vocabulary
   (Control is `:beta`) and the form-tree layout's `(:beta)` row.
2. The binder reports the operation `(:bank :previous)`.
3. The walker moves the point to the sibling before the work area in the
   pane's row — a control bank placed above it — without a request
   (SEED-D37); the point's new place reaches the server as reported state
   with the next request, where it keeps the last-visited memory
   (SEED-D34).

Then the person holds `e` and presses Left twice:

1. `e` goes down. The binder, which rendered `e` as holdable, reports
   `(:enter-mode retrace)` as held, and the server pushes the retrace mode
   and sends its rendering.
2. Each Left is now `:retrace` with the direction `:left`.
3. `e` comes up. The binder reports the release, and the server pops the
   retrace mode, returning to the form-tree mode.

In a terminal using the kitty protocol, Control with Up arrives as an
escape code for Up with the modifier value 5 (one more than Ctrl's 4). The
medium canonicalises it to `(:control :up)`, translates it by the keyboard
vocabulary to `(:beta :up)`, and performs the same operation. In a legacy
terminal, holding `e` cannot be detected, so `e` latches the retrace mode,
and `:cancel` or `a` leaves it.

### Appendix C — A three-slot mode, reduced for two

A spreadsheet's navigation mode, illustratively, uses three slots on a
keyboard. A controller with two grips gets a layout of its own, which
consolidates some operations under the two slots and leaves the rest to
the menu.

```lisp
(defkeymode spreadsheet
  "Illustrative: moving through and arranging a spreadsheet's cells."
  (:operations
   (:move          "Move"              "Move to the next cell."           :group :navigate)
   (:extend        "Extend"            "Extend the selection by a cell."  :group :navigate)
   (:jump          "Jump"              "Move to the edge of the data."    :group :navigate)
   (:extend-jump   "Extend to edge"    "Extend the selection to the edge of the data." :group :navigate)
   (:shift-cells   "Shift cells"       "Move the selected cells."         :group :cells)
   (:insert-cells  "Insert cells"      "Insert a row or column of cells." :group :cells)
   (:delete-cells  "Delete cells"      "Delete a row or column of cells." :group :cells)
   (:fill          "Fill"              "Fill the selection from its first cell." :group :cells)
   (:engage        "Edit cell"         "Edit the cell at the point.")
   (:alternate     "Select"            "Select the cell at the point.")
   (:section       "Sections"          "Move between sections (SEED-DRAFT-keymaps-D19).")
   (:cancel        "Cancel"            "Cancel, or leave this mode."))
  ;; A keyboard: three slots.
  (:layout 3
   (:directions
    (_                 :left  :right  :up  :down)
    (()                :move)
    ((:alpha)          :extend)
    ((:beta)           :jump)
    ((:alpha :beta)    :extend-jump)
    ((:gamma)          :shift-cells)
    ((:alpha :gamma)   :insert-cells)
    ((:beta :gamma)    :delete-cells))
   (:triggers
    (_                 :primary  :secondary  :cross     :anti)
    (()                :engage   :alternate  :section   :cancel)
    ((:alpha)          :fill     _           _          _)))
  ;; Two grips: shifting cells moves to both slots; extending to the edge,
  ;; inserting and deleting are left to the menu.
  (:layout 2
   (:directions
    (_                 :left  :right  :up  :down)
    (()                :move)
    ((:alpha)          :extend)
    ((:beta)           :jump)
    ((:alpha :beta)    :shift-cells))
   (:triggers
    (_                 :primary  :secondary  :cross     :anti)
    (()                :engage   :alternate  :section   :cancel)
    ((:alpha)          :fill     _           _          _))))
```

On the controller, the menu (SEED-D57) has two sections,
Navigate and Cells, from the operations' groups; Extend to edge, Insert
cells and Delete cells are reached there, and the bound operations are
listed with their buttons. Without the two-slot layout, a two-slot device
would use the three-slot layout without its `:gamma` rows (SEED-D56):
shifting cells would be lost to the menu as well, and extending to the
edge kept, which is the judgment the hand-written layout makes
differently.

### Appendix D — Section movement, traced

A portal, illustratively, with four sections: the system menu across the
top, the branch menu on the left, and two branch views side by side.

```lisp
(defsections portal-sections
  "Illustrative: a portal's sections and their arrangement, a tree of rows
   and columns (SEED-DRAFT-keymaps-D18)."
  (:form :plane)
  (:rows
   (:system-menu)
   (:columns
    (:branch-menu)
    (:branch :cms)
    (:branch :catalog))))
```

In the plane form, with the CMS's point on an article's title, in edit
mode:

1. Tab. The editor declines it, so Seed's binding at the lowest precedence
   reports `:section` (SEED-D65). The server enters the
   section plane, leaving the CMS's stack — the form-tree mode with the edit
   mode above it — as it is.
2. Left. The focus moves to the branch menu, the CMS's neighbour in its row.
   Enter returns to the point tier there, at the branch last visited in the
   list.
3. Down, then Enter. The point moves to the next branch in the menu, and
   `:engage` toggles its display.
4. Tab, then Right. The focus moves back to the CMS; Enter returns to the
   point tier there, and the title's editor has DOM focus again, in edit
   mode, as it was left.

Held, as a quasimode: holding Tab and pressing Left, then releasing Tab,
does what steps 1 and 2 do with one press fewer.

In the toggle form, as a simple interface with a few sections might use
(`(:form :toggle)`), Tab moves the focus straight to the next section in
the arrangement's order — the system menu, the branch menu, the CMS, the
catalog, and round again — and Shift with Tab (`:alpha` with the cross
trigger) to the previous; the directions always move the point.
