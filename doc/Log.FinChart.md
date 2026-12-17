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
decisions:
  - SEED-DRAFT-fin-chart-log-D1
  - SEED-DRAFT-fin-chart-log-D2
  - SEED-DRAFT-fin-chart-log-D3
  - SEED-DRAFT-fin-chart-log-D4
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
SEED-D139). The records below settle questions the Plan leaves open, as
the work met them.

### SEED-DRAFT-fin-chart-log-D1 — A price retracement measures back from the move's end, and its levels run right from the earlier anchor

**Status:** Proposed
**Context:** SEED-D133 names the price and time retracements and their
default levels, and SEED-0012's sketch writes a level `:from a :to b`,
without saying where 0% falls or how far a level runs. KLineChart's own
Fibonacci line puts 100% at the first point and 0% at the second, and
draws its levels across the chart's whole width; Seed's present client
draws the move's segment, puts 0% at the higher of the two prices, and
runs its levels from the earlier anchor to the chart's right edge; its
time retracement runs from the earlier anchor's time, its levels upright
across the chart.
**Decision:** A price retracement of a move from its first anchor to its
second draws the move's segment, and, at each level, a level in value
measured back from the move's end: 0% at the second anchor's value, 100%
at the first's, as KLineChart and traders count it. Each level runs from
the earlier anchor's time to the later's, extended to the right, as Seed's
client draws them, and is labelled at its start with its ratio and value.
A time retracement draws the segment, and at each level a level in time
measured from the first anchor's time, 0% there and 100% at the second's,
upright across every value, labelled with its ratio. In the language,
`(level :value A B)` interpolates from A's value to B's, so the price
retracement writes `(level :value b a)`.
**Alternatives:** Levels across the whole chart, as KLineChart draws them —
rejected for now: Seed's charts have drawn them from the move, and
`:extend :both` on the level gives the other where a figure wants it. 0%
at the higher price, as the present client does — rejected: it depends on
the move's direction, where measuring from the move's end does not.

### SEED-DRAFT-fin-chart-log-D2 — The evaluator derives segments, circles, text and labels, in milliseconds and double floats

**Status:** Proposed
**Context:** The evaluator in Lisp and the templates compiled for a chart
library must derive the same geometry, which the agreement tests of step 4
compare (SEED-D132). Figures store times as ISO 8601 text (SEED-D134);
KLineChart counts time in milliseconds since the Unix epoch, and computes
in JavaScript's double floats.
**Decision:** The evaluator derives three kinds of shape and labels, each
a plist of plain data after its kind: `(:segment :from P :to Q :extend E)`,
`(:circle :centre P :through Q)`, `(:text :at P :text S)`, and
`(:label :at P …)` with the ratio, value and time its form asks for. A
point is a list of a time, in milliseconds since the Unix epoch, and a
value, both double floats. A level is a segment: in value, between the
anchors' times; in time, between their values, extended both ways. An
extension stays symbolic: where a segment ends at the chart's edge is the
provider's to draw.
**Alternatives:** Times as seconds, or as ISO text in the shapes —
rejected: milliseconds are what the chart counts, and text cannot be
interpolated. Levels as a kind of their own — rejected: three kinds map
onto a chart library's lines, circles and text, and a level is a line.

### SEED-DRAFT-fin-chart-log-D3 — A figure's stored form states every parameter

**Status:** Proposed
**Context:** SEED-D135's example states a trend line's extension; it does
not say whether a parameter at its default is written. A preset's defaults
may change: SEED-D133 calls the price retracement's 78.6 a one-number
change from the present client's 76.4.
**Decision:** A figure read from its stored form takes the defaults of the
parameters it does not state, and a figure is written with every
parameter, in its definition's order, so that a saved figure keeps its
meaning when a preset's defaults change.
**Alternatives:** Writing only what differs from the defaults — rejected:
shorter files, but a figure drawn and saved would be redrawn differently
after a change of default.

### SEED-DRAFT-fin-chart-log-D4 — The language's forms are recognised by name, and a family's ratio is 100% outside it

**Status:** Proposed
**Context:** SEED-D133 lists the primitives — segment, level, parallel,
circle, text and label — and families; SEED-0012's sketch writes families
as a base, a transform and ratios. A definition may be written in any
package, by an application or another add-on.
**Decision:** A definition's forms are recognised by their operators'
names, not their packages. A family is a clause, `(:family RATIOS FORM …)`,
naming a parameter of ratios, written as percentages, and deriving its
forms once for each; the transforms — `level`, `parallel` and `circle` —
take the family's ratio, and outside a family it is 100%. A label is a
`:label` on a level, naming what it shows. A definition is checked when it
is made: every anchor and parameter its forms name, every extension and
label, and every parameter's default, with errors naming the figure.
**Alternatives:** A family as SEED-0012 sketches it, `(:family BASE :ratios
…)`, with the transform implied by the base — rejected: the ratios are a
parameter the properties form edits (SEED-D137), so they are named as one,
and stating the transform in the form keeps one meaning for each operator.
Exported operator symbols — rejected: a definition would have to use the
add-on's package to be written.

## Update 2026-12-16 — Step 1: the systems

Landed at `df4385c`: step 1 of SEED-0029, the two add-ons, each with its
test system in its own `test/` directory, in the layout SEED-D131 sets out.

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

Table: The add-ons' test systems at `df4385c`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 1 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |

The new sources compile with no warning. No existing system changes.

### Files

Table: Files changed in step 1, at `df4385c`, and this Log at `a7d6cc1`.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.fin-chart/seed.app.fin-chart.asd`, `package.lisp` | Created | The analysis add-on |
| `mod/seed.app.fin-chart/test/` | Created | Its test system: `seed.app.fin-chart.test.asd`, `package.lisp`, `helpers.lisp`, `test-system.lisp` |
| `mod/seed.mod.fin-chart/seed.mod.fin-chart.asd`, `package.lisp` | Created | The interface add-on |
| `mod/seed.mod.fin-chart/test/` | Created | Its test system, in the same four files |
| `AGENTS.md` | Modified | The add-ons' test systems, their directory and run commands; registering new systems |
| `doc/Log.FinChart.md` | Created | This Log |

## Update 2026-12-16 — Step 2: the vocabulary

Step 2 of SEED-0029: `define-chart-figure`, the geometry language and its
evaluator in Lisp, the five presets, figures read as data and checked
against their definitions, and the reading of bars (SEED-D132 to
SEED-D134; SEED-0012's step C1), all in `seed.app.fin-chart`.

### Times

Times are read from ISO 8601 text into milliseconds since the Unix epoch,
and written back (SEED-D134): `parse-time` reads a date, or a date and time
in UTC with or without seconds, a fraction of a second and a closing Z, and
answers NIL for anything else, including dates that do not exist and other
time zones; `format-time` writes a date for a time at midnight UTC, as a
daily bar's is, and a date and time otherwise. Dates are converted by the
proleptic Gregorian calendar's arithmetic, not by the image's clock, so
that dates before 1900 and time zones of the machine play no part.

### Definitions

`define-chart-figure` makes a definition, an instance of the class
`chart-figure`, from clauses — a documentation string, `(:anchors …)`,
`(:parameters …)`, `(:figures …)`, `(:family RATIOS …)`, `(:role ROLE)` and
`(:magnet MAGNET)` — and registers it under the keyword of its name. Its
parameters are choices among keywords, lists of ratios written as
percentages, and text, each with a default. Its forms are the language of
SEED-DRAFT-fin-chart-log-D4, checked when the definition is made, so that a
definition naming an anchor it does not have, an extension that is not
one, or a default its parameter cannot take signals a `definition-error`
naming the figure. A definition states no magnet unless it wants other
than a weak one.

### The presets

The five presets of SEED-D133 are defined in the vocabulary: the trend
line, a segment extended as its `:extend` chooses; the price retracement
and the time retracement, as SEED-DRAFT-fin-chart-log-D1 gives them, with
the levels SEED-D133 states; the channel, the line through its first two
anchors moved toward its third by each of its `:lines`, 0 and 100 by
default, extended as it chooses, and moved along the time axis when its
first two anchors share a time; and the note, text at its anchor.

### Figures read as data

`read-figure` reads a figure's stored form, as SEED-D135 gives it, into a
`figure`: its definition, its identifier, its anchors as milliseconds and
double floats, and every parameter, those it does not state at their
defaults. A form that does not suit its definition signals a
`figure-error` in the figure's terms — "The figure "f1", a trend-line, has
1 anchor where it takes 2 (a, b)." `figure-form` writes the figure back,
with every parameter (SEED-DRAFT-fin-chart-log-D3).

Writing the tests showed what step 3 must keep in mind: the reader reads a
number such as 61.8 as a single float, which is 61.79999923706055 as a
double, so an analysis's file must be read with `*read-default-float-format*`
bound to `double-float`. The presets write their ratios as double floats
for the same reason.

### The evaluator

`evaluate-figure` derives a figure's geometry in data space, as
SEED-DRAFT-fin-chart-log-D2 gives it: its definition's forms once, then
each family's forms at each ratio, as segments, circles, text and labels.
It is the server's own reading of a figure, and the oracle the compiled
templates of step 4 will be compared against.

### Bars

`read-bars` reads a series of bars from CSV, by its header's names, in any
order and case — a column of times named date, time or timestamp, the four
prices, and a volume if there is one — into a vector of bars ordered by
time, so that a bar's index is its place in the vector. A series lacking a
column, with a time or a number it cannot read, or with two bars at one
time, signals a `series-error`. `seed.app.fin-chart` now depends on
`cl-csv`, and still on nothing of Seed's.

### Tests

`seed.app.fin-chart.test` gains five suites:

- `fc-time`: dates read against Common Lisp's own clock in UTC, across leap
  days and the epoch; dates and times; nineteen texts that are not times;
  and times written and read back.
- `fc-definitions`: the presets and their levels; what a definition holds;
  a definition written in another package; a name defined again; thirty-two
  definitions that cannot be derived; and the error's terms.
- `fc-figures`: SEED-D135's example read; defaults; the stored form written
  and read back; twenty forms that do not suit their definitions; and the
  error's terms.
- `fc-geometry`: each preset's geometry, computed by hand from its
  documented meaning — the price retracement's levels measured back from
  the move's end and starting at the earlier anchor, the time
  retracement's from the first anchor, the channel's lines toward its third
  anchor and along time, the note — a family of circles, and every number a
  double float.
- `fc-series`: abcd's columns read by name; bars ordered by time; headers in
  any case and order, with volume and times of day; blank rows; and six
  series that cannot be read.

Definitions made in tests are made in a registry of their own, which the
fixture `with-clean-figures` binds. Run against five mutants, redefined in
the image and not in the source, each failed the tests meant for it:
months without leap years failed the tests of reading dates; parameters
left unchecked, the tests of definitions and figures refused; levels
interpolated from the wrong anchor, the tests of the retracements and the
circles; families ignoring their ratios, the four tests of families; and
bars left unordered, the test of their order.

### Verification

Table: The add-ons' test systems after step 2.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 193 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |

The sources compile with no warning. `seed.app.fin-chart`, loaded alone,
brings in none of Seed's packages, nor Parenscript's.

### Files

Table: Files changed in step 2.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.fin-chart/time.lisp` | Created | ISO 8601 times, read and written |
| `mod/seed.app.fin-chart/definition.lisp` | Created | Parameters, definitions, the language's checks, the registry and `define-chart-figure` |
| `mod/seed.app.fin-chart/figure.lisp` | Created | Figures read as data, checked, and written |
| `mod/seed.app.fin-chart/evaluate.lisp` | Created | The evaluator |
| `mod/seed.app.fin-chart/presets.lisp` | Created | The five presets |
| `mod/seed.app.fin-chart/bars.lisp` | Created | Series of bars read from CSV |
| `mod/seed.app.fin-chart/package.lisp`, `seed.app.fin-chart.asd` | Modified | The exports; the files and `cl-csv` |
| `mod/seed.app.fin-chart/test/test-time.lisp`, `test-definitions.lisp`, `test-figures.lisp`, `test-geometry.lisp`, `test-series.lisp` | Created | The five suites |
| `mod/seed.app.fin-chart/test/package.lisp`, `helpers.lisp`, `seed.app.fin-chart.test.asd` | Modified | The matchers, the suites, `with-clean-figures` and helpers, and the files |
| `doc/Log.FinChart.md` | Modified | This section and its decisions; step 1's commit |

## Outstanding Work

- The decisions of this Log — SEED-DRAFT-fin-chart-log-D1 to
  SEED-DRAFT-fin-chart-log-D4 — are Proposed, for review.
- Step 3 of SEED-0029: analyses as data — the analysis file's new form,
  read and written through Philo with floats read as double floats; the
  prototypes and the template rewritten; `sheet.lisp`'s loading of
  analyses removed (SEED-D135).
- Steps 4 to 8, as SEED-0029's Roadmap gives them.
