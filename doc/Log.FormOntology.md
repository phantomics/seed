---
id:            SEED-DRAFT-form-ontology-log
title:         "The Form Ontology Refactor: Development Log"
genre:         Log
scope:         project
project:       Seed
component:     modulate2
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0028
  - SEED-0023
  - SEED-0024
---

# The Form Ontology Refactor: Development Log

This document chronicles the refactor of the classes that carry Seed's
IS/AS/BY ontology in `modulate2`, following its Plan (SEED-0028). It grows
with one Update section per step, as the sorting Log (SEED-0027) does.
Phase A comes first, before charting: the second tier put under test, the
path removed, and rendering made a function of the tree and the medium.

## Problem

The critique of the form ontology (SEED-0023) found that rendering writes
into the tree it renders (SEED-O85), that the results of passes are kept on
the nodes (SEED-O86), and that the path is written and never read
(SEED-O90), among findings that Phase B answers after charting. Phase A of
SEED-0028 answers these three: the results of the passes move into tables
kept by each rendering (SEED-D124, SEED-D125, SEED-D126), and the path is
removed (SEED-D127). Every page is to render as it does now (SEED-D129),
and the second tier, which has never run a processor, is put under test
before the class its processors receive changes (SEED-D128).

## Starting Point

Before the first step, every test system was run as `AGENTS.md` gives it,
at `b6bfa02`, to record what the refactor starts from.

Table: The test systems at `b6bfa02`, before Phase A.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 422 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The counts are those the sorting Log recorded at `0c522aa`. Loading the
systems gives style warnings in `systems/demo.sheet/seed.lisp` and in one
test of `seed.generate.test`, none from `modulate2`.

## Design Decisions

The decisions of Phase A are the Plan's (SEED-D124 to SEED-D129). Questions
the work settles that the Plan leaves open will be recorded here.

## Update 2026-12-16 — Step A1: the second tier under test

Step A1 of SEED-0028: tests of what the second tier does, with no change
to the code under test (SEED-D128).

### The tests

A new suite, `m2-adapting`, holds eleven tests in `test/test-adapting.lisp`.
They establish what
`modulate2/modulate2.lisp:apply-named-processors@b6bfa02` and
`modulate2/modulate2.lisp:manifest@b6bfa02` do:

- **Hooks.** The `(:adapting …)` sub-form of a form's BY axis names its
  node's hooks, in the order written, apart from its modalities.
- **Order.** A node's processors run in the order its hooks are declared,
  whatever the order of the lexicon that supplies them; members are
  processed before their parent, and a parent's processor receives its
  members as their own processors replaced them.
- **Skipping.** A hook the lexicon does not answer is skipped, and the
  hooks that are answered still run; with no processors at all, `manifest`
  returns the tree as expressed, its hooks still declared.
- **Replacement.** A processor's result takes its member's place, in the
  same position, and a processor on the root replaces the tree `manifest`
  returns.
- **The upload dialog.** A processor answering a list of pathnames'
  `:upload` hook attaches a dialog at the end of its members: a collection
  holding a field for the file's name and a control that submits it.
  Rendered, the list has three items, the dialog last; its field belongs to
  the `upload` collection, and its control submits it.
- **The bridge.** The old grammar's `express` hands a new-grammar `fx` form
  to `manifest` through the `*express-foreign*` hook, with the processors
  it is given — the path SEED-D128's Context now names
  (`modulate/modulate.lisp:express@b6bfa02`).

### What the tests show

The second tier does what its docstring says. Because processors run when
the tree is built, before any rendering, what they attach takes part in
the passes as any member does: the attached dialog's membership is
resolved, and the navigation projection marks it a group keyed `upload`,
holding the stops `fileName` and `upload`. This is the placement
SEED-0023's Synthesis proposes for the second tier, as the last stage of
construction.

The atoms of a bare list, such as the pathnames, are expressed with no
modality, since the atom branch of
`modulate2/modulate2.lisp:express-new@b6bfa02` sets none, and are rendered
as plain spans. A wrapped form's atom gets `:observing` from
`modulate2/modulate2.lisp:resolve-by@b6bfa02`. The difference is not
Phase A's to change; it is noted for Phase B's structured BY (SEED-0028,
"Phase B").

### Mutants

Run against four mutants of `apply-named-processors`, redefined in the
image and not in the source — the parent's processors run before its
members', the hooks in reverse, processors' results discarded, and the
first hook only — each failed the tests meant for it: the first, the order
and replacement tests of parents and members; the second, the test of
declared order; the third, the three tests of replacement; the fourth, the
tests of declared order and of skipping.

### Verification

Table: The test systems after step A1.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 440 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The new file compiles with no warning.

### Files

Table: Files changed in step A1.

| File | Action | Description |
|---|---|---|
| `test/test-adapting.lisp` | Created | The suite `m2-adapting` |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | Its place in modulate2's tests |
| `doc/Log.FormOntology.md` | Created | This Log |

## Outstanding Work

- Step A2 of SEED-0028: the path removed (SEED-D127), answering SEED-O90.
- Step A3: renderings and their passes (SEED-D124 to SEED-D126,
  SEED-D129), answering SEED-O85 and SEED-O86.
- The `**Resolution:**` of each finding Phase A answers, for the steward to
  write once its step is built (SEED-D130).
