---
id:            SEED-DRAFT-sorting-log
title:         "Sorting Development Log"
genre:         Log
scope:         project
project:       Seed
language:      en
status:        Draft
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

**Status:** Proposed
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

**Status:** Proposed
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

**Status:** Proposed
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
for the cursor to follow; a list field's axis is vertical. This reads
SEED-D115's "grid layout" as a layout in two directions.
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


## Outstanding Work

- Step 2, the keyboard; then step 3, drag-and-drop; and step 4, the
  checklist.
