---
id:            SEED-DRAFT-fin-chart-log
title:         "Financial Charts with KLineChart: Development Log"
genre:         Log
scope:         project
project:       Seed
component:     fin-chart
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0029
  - SEED-0028
  - SEED-0012
  - SEED-0021
---

# Financial Charts with KLineChart: Development Log

This document chronicles the building of Seed's financial charts,
following their Plan (SEED-0029): figures declared once in Lisp, stored as
data in each analysis, drawn by KLineChart, and edited both on the chart
and in a properties form derived from their definitions, with `abcd`'s
chart, figure editor and list of analyses moved to `modulate2`. It grows
with one Update section per step, as the form ontology's Log
(SEED-DRAFT-form-ontology-log) does, and it is the evidence that the form
ontology refactor's checkpoint awaits (SEED-0028, its open question
SEED-O123).

## Problem

`abcd`, Seed's financial chart tool, is built in the old grammar: its
analyses are files of code, its figures are stored as bar indices and held
in four representations with converters between them, its interaction with
dygraphs is written by hand, and its figure editor is a hand-built form
(SEED-0012, "Starting Point"; SEED-0029, "Problem"). SEED-0029 answers with
two add-ons — `seed.app.fin-chart`, for figure definitions and their
evaluation on the server, and `seed.mod.fin-chart`, for the chart and the
forms in `modulate2` — on the classes as Phase A of the form ontology's
refactor leaves them (SEED-0028).

## Starting Point

Phase A of SEED-0028 is complete at `9209af1`, the prerequisite of
SEED-0029's step 4, with every test system passing: `seed.generate.test`
65 checks, `seed.modulate2.test` 459, `seed.keys.test` 133,
`seed.bridge.classic.test` 34, `seed.cms.test` 299, `seed.client.test` 74
and 78 jsdom tests, and `seed.contact.http.test` 39
(SEED-DRAFT-form-ontology-log, "Step A3").

## Design Decisions

The decisions of the charting work are the Plan's (SEED-D131 to
SEED-D139). Questions the work settles that the Plan leaves open will be
recorded here.

## Update 2026-12-16 — Step 1: the systems

Step 1 of SEED-0029: the two add-ons, each with its test system in its own
`test/` directory, in the layout SEED-D131 sets out.

### The add-ons

`mod/seed.app.fin-chart` and `mod/seed.mod.fin-chart` are the first
directories of `mod/`, each holding its system definition, its package,
and a `test/` directory with its test system. Their packages have
docstrings and nothing yet to export: step 2 brings the vocabulary.

- **`seed.app.fin-chart`** depends on no other system. Loaded alone in a
  fresh image, it brings in none of Seed's packages, nor Parenscript's.
- **`seed.mod.fin-chart`** depends on Parenscript, `seed.modulate2` and
  `seed.app.fin-chart`, as "The Two Systems" gives.

Both are licensed under GPL-3.0, as most of Seed's systems are; the
licence of Seed as a whole remains open (SEED-O75). Each main system names
its test system for `test-op`, so `(asdf:test-system :seed.app.fin-chart)`
and `(asdf:test-system :seed.mod.fin-chart)` run them.

### The test systems

`seed.app.fin-chart.test` and `seed.mod.fin-chart.test` follow the shape
of Seed's other test systems — a package, a helpers file holding the suite
hierarchy and the runners, and a file of tests — with a root suite for
each, `app.fin-chart` and `mod.fin-chart`, and a child suite, `fc-system`,
for each system's place among Seed's layers. Their tests read ASDF's
definitions and load nothing:

- `app-depends-on-no-interface-or-branch-system` follows
  `seed.app.fin-chart`'s dependencies through every system they depend on,
  and finds none of `seed.generate`, `seed.modulate`, `seed.modulate2`, the
  browser platform's systems, or `seed.mod.fin-chart`;
- `mod-builds-on-the-app-and-the-forms` finds `seed.app.fin-chart`,
  `seed.modulate2` and Parenscript among `seed.mod.fin-chart`'s direct
  dependencies.

Run with each system's dependencies changed in the image — `seed.generate`
added to the first's, Parenscript removed from the second's — each test
failed.

### Finding the systems

Quicklisp finds Seed's systems through the index of
`~/quicklisp/local-projects`, which a new system definition deep in the
tree does not update. After `(ql:register-local-projects)`, run once, ASDF
finds the four new systems. `AGENTS.md` now says so, and lists the two test
systems, their directories, and their run commands.

### Verification

Table: The add-ons' test systems after step 1.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 1 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |

The new sources compile with no warning. No existing system changes.

### Files

Table: Files changed in step 1.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.fin-chart/seed.app.fin-chart.asd`, `package.lisp` | Created | The analysis add-on |
| `mod/seed.app.fin-chart/test/` | Created | Its test system: `seed.app.fin-chart.test.asd`, `package.lisp`, `helpers.lisp`, `test-system.lisp` |
| `mod/seed.mod.fin-chart/seed.mod.fin-chart.asd`, `package.lisp` | Created | The interface add-on |
| `mod/seed.mod.fin-chart/test/` | Created | Its test system, in the same four files |
| `AGENTS.md` | Modified | The add-ons' test systems, their directory and run commands; registering new systems |
| `doc/Log.FinChart.md` | Created | This Log |

## Outstanding Work

- Step 2 of SEED-0029: the vocabulary — `define-chart-figure`, the geometry
  language and its evaluator, the five presets, the validation of figures
  read as data, and the reading of bars (SEED-D132 to SEED-D134).
- Steps 3 to 8, as SEED-0029's Roadmap gives them.
