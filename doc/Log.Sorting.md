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

## Outstanding Work

- Step 1a's entry, pinned to its commit.
- Step 1b: the catalog's sortable `:tools`, read from a working copy of the
  catalog file rather than the tracked one, its envelope stage with Philo's
  demonstrations kept, its `:reposition`, and its rewriting of the region
  form by form (SEED-D119).
- Then step 2, the keyboard; step 3, drag-and-drop; and step 4, the
  checklist.
