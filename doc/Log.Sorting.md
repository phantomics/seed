---
id:            SEED-DRAFT-sorting-log
title:         "Sorting Development Log"
genre:         Log
scope:         project
project:       Seed
language:      en
status:        Implemented
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-15
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0022
  - SEED-0016
  - SEED-0017
decisions:
  - SEED-DRAFT-sorting-log-D1
  - SEED-DRAFT-sorting-log-D2
  - SEED-DRAFT-sorting-log-D3
---

# Sorting Development Log

This document chronicles the building of sorting in `modulate2`, following
the Plan for sorting (SEED-0022): sequences whose `:by` axis says
`:sorting`, reordered by keyboard and by pointer, with the server making
every move. It grows with one Update section per step, as the Classic CMS
Log (SEED-0016) does. Step 1, the server, is done in two parts: 1a, the
grammar's sorting default and the CMS's Categories list; and 1b, the Philo
catalog's tools.

## Problem

The Tier-1 `:sorting` default was a stub, and no sequence of the new
grammar could be reordered. SEED-0022 sets out how sorting is to work:
moves that name their items by key (SEED-D112, SEED-D113), a drop cursor
that nothing moves until it is placed (SEED-D115), picking up from the
keyboard (SEED-D116), one drag handler (SEED-D117), and two first
applications, a draft list and a stored region (SEED-D111). Building it
settled three questions the plan left open, recorded below.

## Design Decisions

### SEED-DRAFT-sorting-log-D1 — An item of a sortable sequence is a stop, or a group when it holds stops

**Status:** Implemented
**Context:** Picking an item up from the keyboard needs the point on the
item (SEED-D116). Neither first application's items were stops: a list
field's item was not, only its remove control, keyed `item-` and its value;
and the catalog's tools are observed values, which are not stops
(SEED-D38).
**Decision:** The `:sorting` default makes each item of a sortable sequence
a stop, keyed as SEED-D113 keys it, with the role `listitem` in a sequence
whose role is `list`. An item that holds stops of its own is a group
instead, however few they are, never collapsed into the stop it holds: the
point reaches it, Space will pick it up, and Enter moves into it. In a
sortable list field, an item with a remove control is a group keyed `item-`
and its value, and the remove control inside it is keyed `remove`. A list
field that is not sortable keeps its keys.
**Alternatives:** Picking an item up from the stop it already has, a list
item's remove control — rejected: Space on a remove control would pick up
rather than act on it, and the catalog's items have no stop at all.

### SEED-DRAFT-sorting-log-D2 — A move that does not resolve is answered, annotated, and refreshed

**Status:** Implemented
**Context:** SEED-D113 rejects a move that cannot be resolved with a
refresh and an error annotation on the sequence. A list edit that cannot
be applied was rejected as malformed, with an error reply and no refresh,
and error annotations (SEED-D107) were kept only for collections and their
fields, so that a sequence like the catalog's `:tools` could carry none.
**Decision:** A move whose keys do not resolve — an item, or the item it
goes before, that is not in the list or is in it more than once — is not
malformed but stale. It changes nothing, is answered as a request that
succeeded, so that the client refreshes, and is reported as an annotation
that the refreshed view shows, "The list has changed; the item was not
moved." For a list field, the annotation is an error on the field,
cleared by its next move that resolves. A sortable sequence carries
annotations of its own, which a branch reports and clears by the
sequence's name, and which render as an alert in it. A list edit that is
malformed — a field the view does not declare, one that is not `:sorting`,
an item that is not a string — is still rejected.
**Alternatives:** Rejecting a stale move as malformed, as list edits were —
rejected: the view would stay stale, and its next move would fail the same
way.

### SEED-DRAFT-sorting-log-D3 — A sequence laid out in one direction is sortable along it

**Status:** Implemented
**Context:** SEED-D115 refuses a sequence that runs in two directions,
naming valence groups and "a grid layout", identified by the class
`grid-layout`. `modulate2` gives that class to every sequence with a
layout, and every layout is `:horizontal` or `:vertical`, which run in one
direction; SEED-D115 itself draws the cursor between columns for a
horizontal sequence.
**Decision:** A sortable sequence with valence groups is refused when its
view is built, as is one whose layout runs in neither direction. A
sequence with a horizontal or a vertical layout, or with none, is sortable,
and carries its axis in `data-seed-sort-axis`, `horizontal` or `vertical`,
which draws the cursor across the sequence or down it and gives a drag its
edges; a list field's axis is vertical. The keys that move the cursor are
Left and Right, whatever the axis (SEED-D116). This reads SEED-D115's "grid
layout" as a layout in two directions.
**Alternatives:** Refusing every sequence with a layout, as the class
would have it — rejected: horizontal sequences, which SEED-D115 provides
for, could not be sorted.

## Update 2026-12-10 — Step 1a: the sorting default, list moves, and Categories

Landed at `78dd3bd`: the first part of step 1 of SEED-0022, the server's
side of sorting in the grammar, applied to the CMS's Categories list.

### The sorting default

The Tier-1 `:sorting` default is no longer a stub
(`modulate2/modulate2.lisp:apply-sorting-default@78dd3bd`). For each member of a sortable
sequence it records the key a move names the member by — its name,
camel-cased as navigation keys are; else its record; else, for an atom, its
value as text (`modulate2/modulate2.lisp:sort-member-key@78dd3bd`, SEED-D113) — and whether the
member holds stops of its own, and it injects a drag handle into the
member's header, as the `:reducing` default injects its remove control. The
handle is rendered draggable and hidden from screen readers
(`modulate2/modulate2.lisp:drag-handle-element@78dd3bd`, SEED-D114).

The navigation projection reads these marks
(`modulate2/modulate2.lisp:nav-stop-p@78dd3bd`, SEED-DRAFT-sorting-log-D1): a member that holds
no stops is a stop, and one that holds stops is a group, counted as more
than one stop so that it is never collapsed; each is keyed by its mark, has
the role `listitem`, and is described by the instruction "Press Space to
pick up.", which the sequence holds, hidden from view
(`modulate2/modulate2.lisp:nav-annotate@78dd3bd`). The sequence is a list, marked with its name
in `data-seed-sort` and its axis in `data-seed-sort-axis`
(`modulate2/modulate2.lisp:sort-axis@78dd3bd`, SEED-DRAFT-sorting-log-D3).

A sortable sequence without a name, with a member that has no key, with
two members whose keys are the same, with valence groups, or with a layout
in neither direction, signals `sorting-error` when its view is built.

### Sortable list fields

A list field that is `:sorting` marks its list in the same way, and each of
its items is a stop keyed `item-` and its value, holding a handle; an item
with a remove control is a group, and the control inside it is keyed
`remove` (`modulate2/modulate2.lisp:generate-list-field@78dd3bd`). A list field that is not
sortable is rendered as before.

A move in such a field is a list edit, `reposition`, naming its item and
the item it goes before by their values, or none for the end
(`modulate2/modulate2.lisp:apply-list-edit@78dd3bd`, SEED-D112). It is resolved by
`modulate2/modulate2.lisp:reposition@78dd3bd`, which branches can use for their own moves too:
it compares keys as text, and refuses an item, or a place, that is in the
list never or more than once. A move that does not resolve leaves the draft
as it is, and is answered as one that succeeded, so that the client
refreshes, with an error on the field, "The list has changed; the item was
not moved.", which the next move that resolves clears
(`modulate2/modulate2.lisp:note-unresolved-move@78dd3bd`, SEED-DRAFT-sorting-log-D2). A move in a
field that is not `:sorting`, or of an item that is not a string, is still
rejected.

### Annotations on a sequence

A branch reports an error on a sortable sequence by its name, and clears
it, with `report-sequence-error` and `clear-sequence-errors`
(`modulate2/modulate2.lisp:report-sequence-error@78dd3bd`); the sequence shows its errors as an
alert (`modulate2/modulate2.lisp:sequence-alert@78dd3bd`). The catalog's `:reposition`, in 1b,
is its first user.

### Categories

A lens property may say `:sorting t`, which makes a writable list field
`:sorting` besides `:extending` and `:reducing`
(`bridge.classic/bridge.lisp:slot-field@78dd3bd`); Classic keeps a
property's other keys as it normalises it. The CMS's metadata lens says it
of the categories (`systems/demo.access/seed.lisp@78dd3bd`), so that they
can be reordered in the panel's draft, which Update or Save submits as
before.

### Verification

`test/test-sorting.lisp@78dd3bd` holds the suite `m2-sorting` of
`seed.modulate2.test`: 22 tests, 61 checks — the sequence's marks and axis;
members keyed by name, record and value; a member holding stops a group;
the handles and the instruction; a sequence that is not sortable
unchanged; the four refusals; a sortable list field's marks, and its items
with remove controls as groups; a list field that is not sortable keeping
its keys; `reposition`, by key, and its refusals; a list move kept as a
draft; a move that does not resolve, annotated and later cleared,
including one of a value the draft holds twice; a move refused where the
field is not `:sorting`; and a sequence's errors, shown, replaced, cleared
and kept apart from others'. `test/test-bridge.lisp@78dd3bd` adds a test of
the lens's `:sorting`, and `test/test-cms.lisp@78dd3bd` three of the
Categories: sortable, moved as drafts and saved by Update, and a stale move
shown. The CMS's tests read the view the branch renders, with the
session's drafts and errors, which the edit view's own tree does not show.

Run against fourteen mutants — no name required; repeated keys allowed;
members holding stops not groups; no handles; atoms not keyed by value; a
key found more than once accepted; a move placed one too far; moves allowed
in fields that are not `:sorting`; stale moves not annotated, or never
cleared; remove controls keyed as before in sortable fields; valence groups
allowed; a sequence's errors not shown; the bridge ignoring `:sorting`; and
the CMS's lens without it — each failed the test meant for it. Two tests
were corrected on their first run: one expected a draft after a move that
restored the stored order, which, like any edit that does, leaves none;
the other built a malformed specification.

Table: The test systems at `78dd3bd`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 262 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 50 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

No test's name repeats another's in its package. Compiled beside their
versions before the change, the changed sources give no new warning. The
client is unchanged.

Against a running server, an article was written with three categories,
and its edit view opened, by keyboard, in jsdom: the categories' list was
marked sortable and vertical, each category a group with a handle,
described by the instruction; Right and Left moved among them, Enter moved
into one to its remove control, and Up out again; Space still announced
that nothing is available, until step 2. A move posted over HTTP reordered
the draft, and a stale one left it as it was and showed its error. No error
was logged.

### Files

Table: Files changed in step 1a, at `78dd3bd`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp`, `modulate2/package.lisp` | Modified | The sorting default; keys, stops and groups; list moves; `reposition`; a sequence's errors |
| `bridge.classic/bridge.lisp` | Modified | A lens property's `:sorting` |
| `systems/demo.access/seed.lisp` | Modified | Categories sortable |
| `test/test-sorting.lisp` | Created | The suite `m2-sorting` |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | Its place in modulate2's tests |
| `test/test-bridge.lisp` | Modified | The lens's `:sorting` |
| `test/test-cms.lisp`, `test/seed.cms.test.asd` | Modified | Categories sorted; depends on `cl-ppcre` |


## Update 2026-12-10 — Step 1b: the catalog's tools

Landed at `3f280ff`, completing step 1 of SEED-0022: the Philo catalog's
`:tools` region, sortable, with each move written back to the catalog
file.

### The working copy

The `:catalog` branch reads and writes a working copy of the catalog, kept
under the user's data directory, rather than the tracked
`systems/demo.access/catalog.lisp`, so that a move never changes the source
tree. The copy is made from the tracked file when first needed, and kept
afterwards with the moves made in it (`systems/demo.access/seed.lisp:ensure-catalog-copy@3f280ff`);
nothing is written when the system loads, and the tests bind the branch to
a temporary copy of their own (`systems/demo.access/seed.lisp:catalog-path@3f280ff`).

### The sortable tools

Beside Philo's four readings, which are rendered as before, the catalog's
view holds the `:tools` region as a sortable sequence named `tools`, each
tool a stop keyed by its name, `tool1` to `tool4`
(`systems/demo.access/seed.lisp:catalog-tools-view@3f280ff`). The branch gains the envelope stage and
a closed set of actions, `:reposition` alone, whose handler refuses a move
of another sequence, or one whose keys are not strings, and reports a move
that does not resolve on the sequence, clearing that report when one does
(`systems/demo.access/seed.lisp:catalog-reposition@3f280ff`, SEED-DRAFT-sorting-log-D2).

The move reads the region as data, and resolves its keys against those the
view gives its members, through `sort-member-key`, which `modulate2` now
exports with the message for a move that does not resolve. It then reads
each form's text by itself, reorders the texts, and writes them back as one
string over the range of the region's forms, with Philo's atomic rename;
each form keeps its text as written, and a move that leaves the order as it
is writes nothing (`systems/demo.access/seed.lisp:move-catalog-tool@3f280ff`, SEED-D119).

### Verification

`test/test-catalog.lisp@3f280ff` holds the suite `cms-catalog` of
`seed.cms.test`: 10 tests, 37 checks — the four demonstrations kept; the
tools sortable, in the file's order; a move reordering the region, each
form's text and the text around the region kept, and the view refreshed in
the new order; a move to the end; a move that changes nothing writing
nothing; a stale move leaving the file as it was, annotated, and cleared by
the next move; malformed moves refused; a comment between two tools lost
by a move, while one before the first is kept, as SEED-0022 records the
risk; and the working copy made once and kept. Run against seven mutants —
the forms printed afresh rather than their texts kept, a move that changes
nothing written, a stale move not reported, another sequence's move
accepted, the working copy overwritten, tools keyed by position, and the
tools not sortable — each failed the test meant for it. One test was
corrected on its first run: the view quotes its attributes.

Table: The test systems at `3f280ff`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 50 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

No test's name repeats another's in its package, and the branch's file
gives no new warning beside its version before the change. No working copy
was written by loading the system or by the tests.

Against a running server, in jsdom, the catalog's tab showed the four
readings and the tools as a vertical sortable list, each tool a stop with
a handle, which the keyboard moved among. A move posted over HTTP
reordered the working copy, each line keeping its spacing, and a stale one
showed its error; the tracked catalog was unchanged, and no error was
logged. The working copy the check made was then removed.

### Files

Table: Files changed in step 1b, at `3f280ff`.

| File | Action | Description |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | The working copy; the sortable tools; the envelope stage and `:reposition`; the move |
| `modulate2/package.lisp` | Modified | Exports `sort-member-key` and the message for a move that does not resolve |
| `test/test-catalog.lisp` | Created | The suite `cms-catalog` |
| `test/helpers-cms.lisp`, `test/seed.cms.test.asd` | Modified | Its place in the CMS's tests |


## Update 2026-12-10 — Step 2: sorting by keyboard

Landed at `e24fa08`: step 2 of SEED-0022, picking an item up, carrying it
to a new place and placing it, from the keyboard, in both first
applications.

### The carrying mode

The keys system gains a clause, `(:reported nil)`, for a local mode the
client keeps to itself: reported to the server with no request, and so not
restored after a reload (`keys/modes.lisp:keymode-reported-p@e24fa08`).
Only a local mode may go unreported; a mode the server pushes that says it
is not is an error when it is defined. A manifest carries each mode's
`reported`. The carrying mode is declared as SEED-0022's Design gives it,
with that clause (`keys/standard.lisp@e24fa08`, SEED-D116), and is in the
browser's manifest beside the form tree's and a field's edit mode.

### Picking up, seeking, placing

At an item of a sortable sequence the secondary trigger, Space, picks the
item up: the client pushes the carrying mode, highlights the item, draws
the drop cursor in its gap, and announces "Picked up Wrench, 3 of 4."
(`platform/browser/pla.browser.maple/maple.lisp:seed-sort-pick-up@e24fa08`); anywhere else, Space still announces
that nothing else is available. The directions along the sequence's axis,
as `data-seed-sort-axis` gives it, move the cursor to the previous or next
gap, skipping the one just after the item, which, like the one before it,
leaves it where it is; each is announced, "Before Wrench.", "At the end."
or "In its place."; the directions across the axis are taken, and do
nothing. Nothing in the page moves (SEED-D115).

The primary or the secondary trigger places the item
(`platform/browser/pla.browser.maple/maple.lisp:seed-sort-send@e24fa08`): one move, a list edit for a list field and
the action `reposition` for any other sequence, announced "Placed."; a gap
that leaves the item where it is sends nothing, and announces "Put back.".
Once the server accepts the move, the place is recorded at the moved item,
whose key a move does not change, so that the refresh restores the point to
it; a move the server rejects is reported, refreshes nothing, and leaves
the place as it was (SEED-D118). No item is picked up in a pane while its
last move awaits its refresh, which keeps one person's moves from crossing.

The anti-trigger puts the item back, as do focus moved off it and the
universal command that leaves every local mode. A refresh that lands while
an item is carried ends the carrying, with "The list was refreshed; the
item was put back." (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-settle@e24fa08`). The local modes a
request reports leave out those the manifest says go unreported
(`platform/browser/pla.browser.maple/maple.lisp:seed-reported-modes@e24fa08`).

### The cursor

The highlight and the drop cursor are classes the client sets,
`seed-carried`, and `seed-drop-before` on the item after the gap or
`seed-drop-after` on the last, which the portal's stylesheet draws: the
line with a circular end of Seed's old indicator and Pragmatic's, across a
vertical sequence and down a horizontal one, positioned so that nothing
around it moves. The tracked `int.js`, `int.css` and `index.html`, which
carries the manifest, were rebuilt.

### Two faults on the way

The client's first build failed to load in jsdom: the function that
settles the page after a swap, which runs as the page loads, read the
carrying state before the later block of sorting functions had defined
it. The two variables were moved into the navigation's own block. And
lass writes CSS's `content: ""` only when given `"''"`.

### Verification

`test/test-keys.lisp@e24fa08` adds tests of a mode going unreported, and
its refusal for a mode the server pushes, of the carrying mode's table,
and of the manifest's `reported`: 14 checks. `test/client/client.test.js@e24fa08`
adds 14 jsdom tests, against three new views — a vertical and a horizontal
sortable sequence, and a form with a sortable list field: picking up, with
its highlight, cursor and announcement; seeking, skipping the gap that
changes nothing, and the directions across the axis doing nothing; the
horizontal axis; placing by Enter and by Space, the move's envelope, the
mode left, the refresh and the place at the moved item; placing where the
item was, sending nothing; Escape; a list field's move as a list edit;
carrying not reported while a draft is sent; a refresh ending carrying;
focus moved off the item; a move rejected; no pick-up while a move awaits
its refresh; and Space elsewhere. The test of the page's manifest now
expects the carrying mode.

Run against thirteen mutants — modes all reported; Space never picking up;
the gap after the item not skipped; the axis ignored; a move sent from the
item's own place; a list field's move sent as an action; a rejected move
refreshed; no wait for a move's refresh; a refresh not ending carrying;
focus moved off not ending it; the place before the wrong item; the
carrying mode reported; and an unreported mode the server pushes allowed —
each failed the test meant for it.

Table: The test systems at `e24fa08`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 131 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 64 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

No test's name repeats another's in its package, and the changed sources
give no new warning beside their versions before the change.

Against a running server, driven by keyboard in jsdom with the page's own
scripts: in the catalog, Space on Hammer announced it picked up, 1 of 4;
Down twice brought the cursor before Pliers; Enter posted the move, with no
modes reported; and the refreshed view showed the new order, the point on
Hammer, the working copy rewritten with each line's spacing kept. In the
CMS, a category was picked up, moved before another and placed with Space,
as a list edit, and the panel showed the new order, the point on it. No
error was logged; the tracked catalog was unchanged, and the working copy
was removed.

### Files

Table: Files changed in step 2, at `e24fa08`.

| File | Action | Description |
|---|---|---|
| `keys/modes.lisp`, `keys/manifest.lisp`, `keys/package.lisp` | Modified | `(:reported nil)`; the manifest's `reported` |
| `keys/standard.lisp` | Modified | The carrying mode |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | Picking up, seeking, placing and putting back; the move; reported modes; the cursor's styles; the manifest's modes |
| `portals/portal.demo1/ui-browser/build/int.js`, `portals/portal.demo1/ui-browser/build/int.css`, `portals/portal.demo1/ui-browser/index.html` | Modified | Rebuilt |
| `test/test-keys.lisp` | Modified | The carrying mode; modes unreported |
| `test/client/client.test.js`, `test/helpers-client.lisp`, `test/test-client.lisp` | Modified | Sorting by keyboard; its views; the page's manifest |


## Update 2026-12-10 — Step 3: sorting by pointer

Landed at `85e5c0f`: step 3 of SEED-0022, drag-and-drop with Pragmatic,
through the cursor and the move of step 2.

### One handler

Each time the page settles, one handler binds Pragmatic to each sortable
sequence that has entered the page, and releases the bindings of each that
has left it, with the functions Pragmatic returns, combined
(`platform/browser/pla.browser.maple/maple.lisp:seed-sort-bind-all@85e5c0f`, SEED-D117); without Pragmatic loaded it
does nothing. Each item is draggable from its handle alone, and a drop
target at the edges of the sequence's axis — top and bottom, or left and
right — that accepts only the items of its own sequence
(`platform/browser/pla.browser.maple/maple.lisp:seed-sort-bind@85e5c0f`). While an item is dragged it is highlighted,
and the cursor of step 2 follows the edge of the item under the pointer;
starting a drag puts back an item carried by keyboard. A drop sends the
move the keyboard's place sends, through the same function, so that the
point follows a dropped item once its move is accepted, even from
elsewhere in the pane, and stays where it was if the move is rejected
(SEED-D118); a drop that leaves the item where it is sends nothing
(`platform/browser/pla.browser.maple/maple.lisp:seed-sort-dropped@85e5c0f`). No drag begins while a move awaits its
refresh. Pragmatic's bundle, in the tracked `ext.js`, already gave the five
functions the handler uses, and was not rebuilt; `int.js` was.

### The handle, corrected

Step 1a rendered the drag handle with `draggable="true"`. Pragmatic finds
the element dragged by the drag's own target, and makes the element it
registers draggable itself, so that a draggable handle would have been
dragged in its item's place, and the drag ignored. The handle is no longer
draggable (`modulate2/modulate2.lisp:drag-handle-element@85e5c0f`): the
item is, from its handle, as SEED-D117 has it; the two tests of step 1a
that checked the attribute now check its absence.

### Verification

`test/client/client.test.js@85e5c0f` adds 13 jsdom tests. jsdom has no
native drag events, so the tests stand in for Pragmatic's five functions,
record the bindings the handler makes, and call their callbacks as
Pragmatic would: each item bound once, from its handle, with the edges of
a vertical and of a horizontal sequence; bindings released and remade as a
view is replaced; the highlight and the cursor during a drag; a drop at
the end, and at an item's leading edge; a drop that changes nothing; a
drop from outside the sequence refused; a list field's drop as a list
edit; the point following an accepted move from elsewhere, and staying
after a rejected one; no drag while a move awaits its refresh; and a drag
putting back an item carried by keyboard. Arrays from jsdom's realm are
compared with the file's `plain`. Run against nine mutants — the edge
ignored, drops from any sequence accepted, bindings never released, a drop
just after the item sent, drags during a move's wait, keyboard carrying
not put back, the horizontal axis ignored, no handle, and the place not
recorded at the moved item — each failed the test meant for it.

Table: The test systems at `85e5c0f`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 131 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 77 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The changed sources give no new warning. Against a running server, with the
page's own Pragmatic, each tool of the catalog was made draggable and no
handle was, and the tools were bound again after a refresh.

In a browser, the person who asked for sorting dragged the catalog's tools
and the CMS's categories to new places, and a tool back to its own, which
changed nothing; dragging a tool over the categories could not be tried,
as they are on different screens. The drop cursor did not show while
dragging. Driven headless through Firefox's Marionette protocol, with
drag events at the page's own coordinates, the page set the cursor's
classes and drew the cursor; the browser had kept a stylesheet from before
step 2, which the portal's static files, served with `Last-Modified` and no
`Cache-Control`, let it reuse, and after a hard reload the cursor showed.

### Files

Table: Files changed in step 3, at `85e5c0f`.

| File | Action | Description |
|---|---|---|
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | The handler: bindings made and released; drags, the cursor and drops |
| `portals/portal.demo1/ui-browser/build/int.js` | Modified | Rebuilt |
| `modulate2/modulate2.lisp`, `test/test-sorting.lisp` | Modified | The handle no longer draggable |
| `test/client/client.test.js` | Modified | Sorting by pointer, with Pragmatic stood in for |


## Update 2026-12-11 — Step 4: the checklist

Step 4 of SEED-0022 adds no code: it is the checklist in a browser, run
against `85e5c0f`, both applications by mouse and by keyboard.

### In a browser

The person who asked for sorting, after a hard reload, sorted the catalog's
tools and the CMS's categories by mouse and by keyboard, and saw the
highlight and the drop cursor on both paths. Dragging a tool over the
categories, or a category over the tools, could not be tried, as they are on
different screens; jsdom's tests show such a drop refused.

### Driven in Firefox

The rest of the checklist was run in Firefox, headless, driven through its
Marionette protocol with real key presses, against a running server:

- **The catalog by keyboard, and a reload.** Pliers was picked up, announced
  as 4 of 4, carried before Screwdriver and placed; the refreshed view
  showed the new order, the point on Pliers, and a reload kept it.
- **A stale catalog.** With the view open, a tool was renamed in the
  catalog's working copy; a move of that tool from the stale view changed
  nothing, and the refreshed view showed the file as it now was, with "The
  list has changed; the item was not moved."
- **Categories, with Update and Save.** A category moved by keyboard was a
  draft, which Update saved, kept after a reload; a second move was saved
  by Save, kept after a reload.
- **A stale move from a second tab.** In a second tab of the same session,
  a category was removed from the draft; in the first, which still showed
  it, a move of that category changed nothing, and the refreshed panel
  showed the list as it now was, with the error on the field.

No error was logged, and the working copy of the catalog was removed
afterwards. The trial with a screen reader joins the one SEED-O60 awaits
(SEED-0016's Outstanding Work), as SEED-0022's Roadmap has it.

### A question the checklist raised

Carrying an item, its gap was sought with the directions along the
sequence's axis, Up and Down in a vertical sequence, while the point moves
from one item to the next with Right: one relation, with two keys. Seed
moves the point through the projection's tree, Left and Right among
siblings and Up and Down between levels (SEED-D38), and seeking is a move
among siblings. SEED-D116 was amended so that Left and Right seek, whatever
the layout, and Up and Down, kept for moves between levels, do nothing;
SEED-DRAFT-sorting-log-D3 was narrowed to match, the axis drawing the
cursor and giving a drag its edges. The change follows in its own entry.


## Update 2026-12-11 — Seeking among siblings

Landed at `0c522aa`: the carrying mode seeks with Left and Right, as
SEED-D116, amended after step 4's checklist, has it.

### The keys

The carrying mode's directions are Left, `(:seek :previous)`, and Right,
`(:seek :next)`, and Up and Down have no cell; `:seek` takes `:previous` or
`:next`, as the form tree's `:bank` does (`keys/standard.lisp@0c522aa`). The
client's seek moves the cursor to the previous or next gap as the cell's
argument says, and no longer reads the sequence's axis, which still draws
the cursor across the sequence or down it, and gives a drag its edges
(`platform/browser/pla.browser.maple/maple.lisp@0c522aa`). The tracked `int.js`, and `index.html`, which carries the
manifest, were rebuilt.

### Swallowed presses

With Up and Down unbound in an opaque mode, the client passed them by, as it
passes by any press an opaque mode swallows, and the browser's own meaning
of the arrows, scrolling the page, would have run while an item was
carried; the new test of Up and Down caught it. A swallowed press is now
left to the browser only where the point is in a field or an editor, which
holds the keys, as in a field's edit mode, and is taken anywhere else
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-press@0c522aa`). A field's edit mode is as it was: its
tests pass, and a mutant that took every swallowed press failed them.

### Verification

`test/test-keys.lisp@0c522aa` checks the carrying mode's Left and Right,
and Up and Down without cells. In `test/client/client.test.js@0c522aa` the
tests of seeking press Left and Right; a new test shows Up and Down taken,
doing nothing, the item still carried; and the horizontal sequence's test
shows that the layout does not change the keys. Run against five mutants —
Up still seeking, the previous and next gaps swapped, a seek ignoring its
argument, swallowed presses never taken, and every swallowed press taken —
each failed the test meant for it.

Table: The test systems at `0c522aa`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The changed sources give no new warning. In Firefox, driven with real key
presses: in the catalog, Right brought the cursor before Wrench; Down, Down
and Up changed nothing, scrolled nothing, and left the item carried; a
second Right and Enter placed Hammer before Pliers, the point on it, and a
reload kept the order; in the CMS, Right and Space moved a category before
another. No error was logged.

### Sorting, complete

SEED-0022's Roadmap is complete. Its work landed in six commits, each
logged here: the sorting default, list moves and Categories, at `78dd3bd`;
the catalog's tools, at `3f280ff`; sorting by keyboard, at `e24fa08`;
sorting by pointer, at `85e5c0f`; the checklist, against it; and seeking
among siblings, at `0c522aa`.

Any sequence of the new grammar whose `:by` says `:sorting` can now be
reordered, with no code written for it beyond its branch's handling of the
move. A sortable list field's moves edit its draft, as its other edits do
(SEED-D112); any other sortable sequence is named, its members keyed by
name, record or value, and its moves reach the branch as `reposition`
(SEED-D113). Moves name items by key, never by position, and one that no
longer resolves changes nothing and says so, on the field or the sequence.
From the keyboard, Space picks an item up, Left and Right seek its gap,
Enter or Space places it and Escape puts it back, each step announced; by
pointer, an item is dragged by its handle with Pragmatic, under the same
highlight and cursor, and dropped with the same move. Nothing moves in the
page until the server has made the move, and the point follows the moved
item. The CMS's Categories and the Philo catalog's tools are the first two
applications, a draft list and a stored region, the catalog's moves
written back to a working copy of its file, each form keeping its text.

Along the way, the keys system gained modes that are not reported, and the
client's opaque modes now keep the browser from acting on a press they
swallow away from a field. What the work leaves is in Outstanding Work.


## Outstanding Work

- The trial with a screen reader, with SEED-O60's (SEED-0016): picking up,
  seeking, placing and putting back, as heard.
- The decisions of this Log — SEED-DRAFT-sorting-log-D1,
  SEED-DRAFT-sorting-log-D2 and SEED-DRAFT-sorting-log-D3 — are Proposed,
  and SEED-D116, as amended, is Draft, for review.
- SEED-0022's open questions: moving between sequences (SEED-O80), picking
  up from the mode menu (SEED-O81), undoing a move (SEED-O82), sorting
  beyond lists (SEED-O83), a move in Philo (SEED-O84), and members only
  their positions tell apart (SEED-O94). Up and Down, left free
  in carrying mode, are kept for the first of these, and for moves into and
  out of nested sequences.
- A development option for a portal's generator, proposed for a later
  stage, to be discussed before it is built: static files served with
  `Cache-Control: no-cache`, for a portal under active development, so that
  a browser asks for each file again on every load and finds a rebuilt
  client or stylesheet at once, as a stale stylesheet hid the drop cursor
  in step 3. Not for every portal: a portal in use keeps the caching it has.
- The controls' appearance, in a session of its own: the handles, the
  cursor's circle at an item's edge, and the controls built so far, likely
  as segmented controls of Bulma's buttons and fields with `has-addons`, as
  earlier versions of Seed made them.
- The old grammar's sort, its drag handler and its view, which SEED-D117
  leaves in place until those views migrate.
