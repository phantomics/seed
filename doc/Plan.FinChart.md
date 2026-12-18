---
id:            SEED-0029
title:         "Financial Charts with KLineChart: Development Plan"
genre:         Plan
scope:         project
project:       Seed
component:     fin-chart
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-15
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0012
  - SEED-0013
  - SEED-0021
  - SEED-0028
  - SEED-0023
  - SEED-0024
  - SEED-0009
  - SEED-0015
  - SEED-0017
  - SEED-0001
  - SEED-0026
decisions:
  - SEED-D131
  - SEED-D132
  - SEED-D133
  - SEED-D134
  - SEED-D135
  - SEED-D136
  - SEED-D137
  - SEED-D138
  - SEED-D139
  - SEED-D140
  - SEED-D141
  - SEED-D142
  - SEED-D143
open-questions:
  - SEED-O124
  - SEED-O125
  - SEED-O126
  - SEED-O127
  - SEED-O128
  - SEED-O129
  - SEED-O130
  - SEED-DRAFT-finchart-O8
---

# Financial Charts with KLineChart: Development Plan

This Plan builds Seed's charting of financial series, following the chart
editing Survey (SEED-0012) and the choice of KLineChart as its first
provider (SEED-0021). Figures — trend lines, retracements, channels, notes
— are declared once in Lisp, as definitions the server evaluates and
compiles for the chart library; they are stored as plain data in each
analysis's file; and each is edited two ways, by dragging it on the chart
and through a properties form derived from its definition, with both
edits reported as drafts of the same fields. The `abcd` system's chart,
its figure editor and its list of analyses move from the old grammar to
`modulate2` and to KLineChart. The work comes between the two phases of
the form ontology's refactor (SEED-0028), on the classes its Phase A
leaves, and its Log is the evidence that Plan's checkpoint awaits.

## Problem

`abcd`, Seed's financial chart tool, is built entirely in the old grammar,
and the chart editing Survey found its figures in four representations
with converters between them (SEED-0012, "Starting Point"):

- **Analysis files are code.** Each analysis's `chart.lisp` holds its
  figures as old-grammar `fx` forms of positional fields, and is `load`ed
  under the priority reader to build `app.chart` objects
  (`systems/abcd/seed.lisp:init-chart-entities@df8d4d0`), so opening an
  analysis runs whatever its file holds.
- **Figures are stored as bar indices,** not times, and the series' dates
  are rewritten into row indices with regular expressions on every load,
  because dygraphs' axis does not suit bars with gaps.
- **Conversions lose information.** A retracement read from a file arrives
  in the session as a plain line
  (`systems/abcd/seed.lisp:point-from-template@df8d4d0`), and the
  retracement ratios are stated only in the client.
- **Interaction is written by hand** against dygraphs' private internals:
  a mode machine, hit-testing, snapping and a candle plotter, all in the
  client.
- **The figure editor is hand-built.** The `:chentity` branch presents each
  figure's fields as an old-grammar form beside the chart.
- **In `modulate2`, `:provision-chart` is a stub**
  (`modulate2/modulate2.lisp:generate-provisioned@df8d4d0`).

The Survey's answer is a joint between what a figure is and how a library
draws it: figures as geometry in data space, declared in a small Lisp
vocabulary whose universals are anchors, derived geometry and families;
providers that draw series and supply handles, dragging and snapping; and
persistence and editing as Seed's own (SEED-0012, "Finding the Joints",
"The Universals"). KLineChart's overlays are the closest existing match
to that vocabulary (SEED-0012, "Providers"; SEED-0021, "The Expedient
Stack").

Charting is wanted soon, as a product. It also comes at a chosen point in
the form ontology's refactor: after Phase A has made rendering a function
of the tree and the medium, and before Phase B restructures the axes from
what a second use case shows (SEED-0028). A figure edited both on the
canvas and in a form is the same data rendered twice — the critique's
scenario S3 (SEED-0023) — which Phase A makes safe.

## Goals

- `abcd` charts its analyses with KLineChart, and dygraphs leaves it.
- Each figure type is declared once, in Lisp, and from that declaration
  come its drawing, its persistence, its checking, its properties form and
  its evaluation on the server (SEED-0012, "One description, many uses").
- No figure is described in hand-written JavaScript.
- Analyses are data, read and written without running code.
- Figures are stored in time and value, never in pixels or bar indices.
- An analysis can be viewed blind, its dates and name withheld, and
  revealed when useful.
- The properties form is derived, not hand-built, and is an accessible way
  to reach every figure the chart shows.
- The charting work records, for the refactor's checkpoint, what it asked
  of `modulate2`'s classes (SEED-0028, its open question
  SEED-O123).

## Settled Decisions

### SEED-D131 — Add-ons live in `mod/`, named by the layer they extend

**Status:** Accepted
**Context:** Seed's systems sit in directories at the top of the
repository — `modulate`, `modulate2`, `generate`, `keys`, `platform`,
`application` — with no convention for add-ons. Seed's sibling projects
keep their add-ons in a `mod/` directory, named with the project's prefix:
Classic's `mod/classic.models.common`, Origin's `mod/origin.tether.nginx`.
The charting work adds two systems, one of server-side analysis and one
of interface, which should be distributable apart from Seed and should
show by their names what they extend. `portal.demo1` is one portal among
many, so assets the add-ons need should not live in it.
**Decision:** Add-ons live in `mod/`, each a self-contained system named
by the layer it extends:

- **`seed.app.*`** — functionality on the server for building Seed
  applications, used through branches and described by forms, as
  `app.chart` was meant to be;
- **`seed.mod.*`** — extensions to the classes of Seed's self-describing
  forms (`modulate2`) and their rendering;
- **`seed.gen.*`** — extensions to the classes and methods that implement
  branches (`generate`), for later work.

Charting adds `mod/seed.app.fin-chart` and `mod/seed.mod.fin-chart`, named
for financial charts: a general-purpose charting module would be a
different concern. Each add-on carries its own tests, as a sibling system
with `.test` in its own `test/` directory, and its own client assets: the
KLineChart interface and the compiled figure templates belong to
`seed.mod.fin-chart`, and a portal's build draws on them. A system that
could fit more than one prefix is named by what it extends. Moving Seed's
existing directories into this layout is left to a Plan of its own.
**Alternatives:**
- `seed.chart` beside `modulate2` at the top of the repository. Rejected:
  it would be moved again when the repository is reorganised, and its
  name would not say what it extends.
- One system holding the vocabulary, the evaluator and the interface.
  Rejected: the evaluator is analysis, not interface; a watcher, or code
  in another image, should evaluate figures without loading the form
  system.
- Tests in the shared `test/` directory, as Seed's other systems keep
  them. Rejected for add-ons: an add-on distributed alone must bring its
  tests with it.

### SEED-D132 — Figure definitions are a datatype on the server, evaluated in Lisp and compiled for each provider

**Status:** Accepted
**Context:** A figure's geometry must run in the browser while the figure
is dragged, since a drag cannot make a round trip for each frame
(SEED-0012, "What is already right"); KLineChart redraws an overlay
through its template's `createPointFigures`, given the anchors as pixels
(SEED-0021, "A Drawable Layer as a Chart Provider"). The Survey left open
whether figures should be compiled to JavaScript or interpreted by an
evaluator on the client (SEED-O31). The server has far better tools for
writing and testing such logic than the client.
**Decision:** `define-chart-figure` builds a figure definition, an
instance of a Lisp class in `seed.app.fin-chart`: its anchors, its derived
geometry in a small expression language, its family and ratios, its
labels, its magnet, and its parameters. The definition has two back ends:

- **an evaluator in Lisp**, in `seed.app.fin-chart`, computing a figure's
  geometry from its anchors, for the server's own use and for tests;
- **compilers for providers**, in `seed.mod.fin-chart`: a generic
  function dispatched on the provider, whose method for KLineChart emits
  an overlay template for each definition, generated with Parenscript,
  with the few geometric helpers the templates share generated the same
  way.

A compiled template turns its anchors back into data coordinates through
the chart's axes, computes as the definition states, and converts the
results to pixels, so that a figure means the same in Lisp and in the
browser on any axis. Tests evaluate each preset in Lisp and through its
compiled template, in Node, for the same anchors, and compare the results.
KLineChart draws on a canvas, which the client's tests in Node do not
have, so these tests run the compiled templates against stub axes —
objects converting between data and pixels by a linear rule, standing in
for the chart's — without loading KLineChart itself. A second provider is
a second method. This answers SEED-O31, and for now
SEED-O29: one provider.
**Alternatives:**
- An evaluator on the client, interpreting definitions sent as data.
  Rejected: it puts the vocabulary's semantics in hand-written
  JavaScript, a second implementation of the evaluator to keep in step.
- Templates written by hand for each figure type. Rejected: the figures
  would be described twice, as now.
- Computing in pixels, as KLineChart's own templates do. Rejected:
  interpolation in pixels agrees with interpolation in data only while
  both axes are linear in the same terms as the definition.

### SEED-D133 — The vocabulary holds what five presets need

**Status:** Accepted
**Context:** The geometry language's size was left open (SEED-O30), as was
whether the ruler is a figure (SEED-O34). Its universals are anchors,
derived geometry and families of a base, a transform and ratios
(SEED-0012, "The Universals").
**Decision:** The first vocabulary holds anchors; the primitives segment
(with extension to the left, the right or both), level (on the value or
the time axis), parallel, circle, text and label; and families, with
ratios written as traders write them, as percentages. The presets are
trend line, price retracement, time retracement, channel and note. The
price retracement's default levels are 0, 23.6, 38.2, 50, 61.8, 78.6 and
100, as SEED-0012's sketch gives them; 76.4, which the present client
uses, is a one-number change. The ruler is left out, and with it the
question of whether it is a figure.
**Alternatives:**
- The full sketch of SEED-0012 at once, ruler included. Rejected: each
  primitive is a compiler and an evaluator case, and five presets test
  the universals enough to show whether they hold.

### SEED-D134 — Figures are stored by time and value

**Status:** Accepted
**Context:** Anchors could record time, bar index, or both (SEED-O32).
Time is what traders read and what survives a change of data range;
KLineChart reports both. The present files hold bar indices into data
files that are not part of the repository.
**Decision:** An anchor is stored as a time and a value. A time is written
as ISO 8601 text, a date for daily bars and a date and time otherwise, in
UTC. The bar index is derived when a series is loaded and never stored.
Stored times are always the series' own: a blind view of an analysis
(SEED-D140) presents counts of bars, converting times on the
way to the chart and back, and stores no count. (Amended 2026-12-17.)
**Alternatives:**
- Bar indices, as now. Rejected: they go stale when data is added before
  the first bar, and mean nothing without the file they index.
- Both, as KLineChart keeps them. Rejected: two records of one position
  can disagree.

### SEED-D135 — An analysis is a file of data, read and written by Philo

**Status:** Accepted
**Context:** Analyses are `load`ed as code (SEED-0012, "Honest Limits"),
and their figures are old-grammar forms. Philo reads a file's forms as
data with `*read-eval*` false and rewrites ranges of it in place
(SEED-0001; `generate/philo.lisp:philo-parse-segments@df8d4d0`). The
interchange Survey's security considerations name reading files as data
as Philo reads them (SEED-0026, "Security Considerations").
**Decision:** An analysis's file holds keyed forms of plain data: its
properties (name, description), its series (the path of its bars, relative
to the analysis), and its figures, each a list of the definition's name,
an identifier, its anchors and its parameters — for instance
`(:trend-line :id "f1" :anchors (("2011-12-06" 392.54) ("2012-01-17" 401.2)) :extend :right)`.
`seed.app.fin-chart` validates a figure read from a file against its
definition — the number of anchors, the types of the parameters — and
reports errors in the figure's terms. `abcd` reads and writes the file
through Philo; nothing is `load`ed. The two prototype analyses are
rewritten, not converted, since their figures index bars of data files
kept outside the repository; the template for new analyses is rewritten
in the same form, and `sheet.lisp`'s loading of every analysis as code
goes.
**Alternatives:**
- Keep `fx` forms of fields as the stored form. Rejected: the stored form
  is the figure; its fields are derived from the definition (SEED-0012,
  "One description, many uses").
- Convert the prototypes. Rejected: their data is not in the repository.

### SEED-D136 — An edit on the canvas is a draft of the figure's fields

**Status:** Accepted
**Context:** A figure is edited geometrically on the canvas and
numerically in the form. Seed's forms keep unsaved edits as drafts, owned
by the server, keyed by field name and record (SEED-D34), and a
submission is validated against what the view declares (SEED-D28). Field
names must be unique within a branch's view (SEED-D35).
**Decision:** The figure selected on the chart is the record of the
view's figure collection, keyed by its identifier, and the form declares
that figure's fields. When a drag of the selected figure ends, the chart
reports its new anchors as drafts of those fields, through the envelope,
as a field reports its draft; the form, re-rendered, shows them. Each
draft the chart reports names the record it belongs to, the figure's
identifier. The envelope now reports a draft by field name alone, and
takes its record from the field the view declares under that name
(`modulate2/modulate2.lisp:merge-drafts@df8d4d0`); since every figure of a
preset has fields of the same names, a draft for a figure the view does
not declare would be stored as a draft of the selected one. So a draft
may carry its record, the envelope checks it against the declared
field's, and a draft whose record differs is refused, never attributed to
another figure: every collection with a record names it in its markup,
the client's envelope names, as its `record`, the record of the
collection whose fields it carries, the CMS's and the wiki's as much as
the figures', and an envelope that names none is checked as before
(amended 2026-12-18). The chart
draws each figure from its drafted anchors where it has drafts, so that a
figure dragged and then deselected stays where it was left. Save submits
the figure's collection: the branch validates it and writes the figure
into the analysis's file through Philo. Creating a figure, when its
drawing ends, and removing one are actions, written at once.
**Alternatives:**
- Commit a drag to a working copy held in the session, and let the form
  keep drafts beside it, as `abcd` does now. Rejected: two stores of one
  figure's unsaved state, which can disagree.
- Commit a drag straight to the file. Rejected: every adjustment would be
  written, and there would be nothing to cancel.

### SEED-D137 — The properties form is derived from the figure's definition

**Status:** Accepted
**Context:** The `:chentity` branch is a hand-built form of each figure's
fields. A figure's parameters fit the ontology directly (SEED-0012,
"Figures in IS/AS/BY"). KLineChart renders no ARIA, so the chart itself
is not accessible (SEED-0021, "The Expedient Stack").
**Decision:** `seed.mod.fin-chart` derives, from a figure's definition and
instance, a collection of fields:

- each anchor's time and value, entered;
- a family's ratios, as a list field that can be extended and reduced;
- a segment's extension, chosen from its options;
- a note's text, entered.

Beside it, a list of the analysis's figures selects the figure the form
edits, so that every figure is reached without the chart. IS gains a
specializer for times, and the validation of a submission checks values
whose IS is `:float` and times as it now checks integers
(`modulate2/modulate2.lisp:validate-submission@df8d4d0`). The derived form
replaces `:chentity`.
**Alternatives:**
- Port `:chentity`'s form to `modulate2` as written. Rejected: it would be
  hand-built again, and would drift from the definitions.

### SEED-D138 — The chart is a registered component that loads its bars from its branch

**Status:** Accepted
**Context:** Widgets in the browser are registered components given data
parameters (SEED-D32), and the editor loads its content from the branch
its parameters name, through that branch's text protocol. The chart
branch's operations — `describe`, `series`, `figures`, `commit`, `create`,
`remove`, `save` — are proposed for the branch-object model (SEED-0012,
"The Chart as Branch Operations"), which is to come after Vox's in-image
stage.
**Decision:** `:provision-chart` renders a registered component whose
parameters name its system and branch. The component loads the bars and
the figures from the branch by request, as the editor loads its text,
with the figures' drafts applied; registers the compiled templates;
creates an overlay for each figure; and reports edits as SEED-D136 describes. The
branch answers these requests in its present form, with its operations
named as SEED-0012 names them, so that moving it to the branch-object
model is a change of form, not of meaning. KLineChart supplies the
handles, the dragging and the magnet.
**Alternatives:**
- The bars and figures in the page, as data parameters. Rejected: a series
  of thousands of bars would be sent with every rendering of the pane.
- The branch-object model now. Rejected: it is not built, and SEED-0012
  placed the chart's move to it after the branch model settles.

### SEED-D139 — `abcd` moves to KLineChart outright, one layer at a time

**Status:** Accepted
**Context:** SEED-0012 proposed keeping dygraphs selectable beside the new
provider until it proved itself. `abcd`'s analyses are prototypes. The
CMS moved the contents of its panes to `modulate2` while its pane layout
stayed in the old grammar.
**Decision:** `abcd` switches to KLineChart, and its dygraphs code is
retired; dygraphs stays in the client for `demo.sheet` alone. The contents
of `abcd`'s `:chart`, `:chentity` and `:nav` branches move to `modulate2`,
as the CMS's did; its `:summary` layout and `:view` stay in the old grammar
until the frame stage (SEED-0028, "Problem"). `abcd` no longer depends on
`app.chart`, which stays for `demo.sheet` and the chart template until
they are retired: the new vocabulary does not build on it (SEED-O36).
**Alternatives:**
- Both providers, selectable per analysis. Rejected: twice the client
  code for prototypes, and the old path's internals are the problem.

### SEED-D140 — An analysis may be viewed blind, its bars counted back from its last and its name withheld

**Status:** Accepted
**Context:** Obscuring a chart's dates and the identity of its asset is a
tool for unbiased trading: an analyst reads the movement without the
history and expectations its name and timeline bring. The data should stay
real, so that the analysis can be revealed when useful. Figures are stored
by time (SEED-D134), and the chart places a time at a fractional bar index,
interpolated between bars (SEED-DRAFT-fin-chart-log-D6). KLineChart writes
dates on its time axis, its crosshair, its tooltip and its overlays' labels
on the axis, all through one formatter, `formatDate`, which `setFormatter`
replaces.
**Decision:** An analysis's properties may say `:blind t`. A blind
analysis is presented without its dates or its name, while its file, its
bars and its figures stay real; revealing it is setting `:blind` false.

- **Times are counts of bars**, back from the last: the last bar is 0, the
  one before it −1. A time between two bars is the fraction of the way
  between their counts, and a time beyond the last bar is counted by its
  last interval, as the chart places times. Weekends and sessions take no
  counts.
- **The chart is sent synthetic timestamps**, a count's worth of days from
  a fixed origin, never the series' own, and the component's formatter
  writes counts, such as −47, wherever KLineChart would write a date.
- **The name is withheld**: the chart is sent no name or ticker, and the
  list of analyses shows a blind analysis by its place, not by its name or
  description.
- **What the chart reports is converted back**: a time it reports, as a
  drag's draft in step 6, is a synthetic timestamp, converted on the server
  to the real time of its count before it is checked and stored.
- **Prices are shown as they are** for now; their rescaling into units from
  a baseline is open (SEED-O130), as are counts of calendar
  units (SEED-O129).

**Alternatives:**
- Counted series, with no dates in their files — rejected for now: a blind
  view keeps the data whole, so that an analysis can be revealed, and the
  stored form needs no second kind of time.
- Withholding dates in the client alone, from real timestamps — rejected:
  the dates would still reach the browser, a look at its requests away.
- Counts of calendar units — deferred (SEED-O129): the first
  need is bars, so that weekends and sessions vanish.

### SEED-D141 — Save writes the selected figure alone

**Status:** Accepted
**Context:** Save submits the selected figure's collection (SEED-D136).
Drafts of figures dragged and then deselected stay drafts, drawn where
they were left. SEED-O124 asks whether Save should also write them, which
would declare every figure's fields in one view, and so need names unique
across figures (SEED-D35).
**Decision:** Save writes the selected figure alone, from its drafts and
the values its form shows. A figure's drafts are kept, and drawn, until its
own Save writes them or they are discarded, whichever figure is selected in
between; selecting the figure again shows them in its form. This answers
SEED-O124.
**Alternatives:**
- A Save of the whole analysis, through a collection enclosing every
  figure's — rejected: every figure's fields declared at once, named apart
  from each other's, for a convenience the selection already gives.

### SEED-D142 — A selection and its drafts go out in order, through the client's queue

**Status:** Accepted
**Context:** Dragging a figure that is not selected selects it and drafts
its anchors; the drafts are accepted only for fields the view declares,
and the view declares the selected figure's (SEED-D136). SEED-O125 asks
whether the selection and the drafts go in one envelope, or the drafts
wait for the view. The client already sends its requests one at a time,
each after the last is answered (SEED-D105).
**Decision:** The chart sends the selection, then the drafts, as two
requests through the client's queue, so that the selection is applied on
the server before the drafts are checked, without waiting for the view to
render. The drafts' envelope names its figure as its `record` (SEED-D136,
as amended), so that drafts that reached the server before their figure
was selected would be refused, never attributed to another. This answers
SEED-O125.
**Alternatives:**
- The selection and the drafts in one envelope, the selection applied
  first — rejected: the envelope would carry an action and drafts for
  fields the view does not yet declare, an exception to SEED-D28.
- Waiting for the view to render before sending the drafts — rejected: a
  round trip the queue's order makes unneeded.

### SEED-D143 — KLineChart's hotkeys are disabled; Seed's keymaps drive the chart

**Status:** Accepted
**Context:** KLineChart handles its hotkeys — zooming with `Shift+=` and
`Shift+-`, scrolling with `Shift+←` and `Shift+→` — with a listener on the
whole document, so that every chart on a page reacts to them, focused or
not, and they compete with Seed's binder (SEED-D59). Its `hotKey` setting
can disable them. SEED-O126 asks which keys drive the chart.
**Decision:** The chart component disables KLineChart's hotkeys when it
makes its chart. Panning, zooming, choosing a preset to draw, and removing
the selected figure are operations of the chart's modes in the keymapping
architecture (SEED-0017), bound in its tables and carried out through the
chart's methods — `scrollByDistance`, `zoomAtCoordinate`,
`createOverlay` — by the client's library of handlers (SEED-D69), so that
they reach only the chart that has the point. This answers SEED-O126.
**Alternatives:**
- Keeping KLineChart's hotkeys — rejected: every chart would answer them,
  and Seed's keys would be shadowed where they coincide.

## The Two Systems

Table: The fin-chart systems, what each holds, and what each depends on.

| System | Holds | Depends on |
|---|---|---|
| `seed.app.fin-chart` | `define-chart-figure` and the definition class; the geometry language and its Lisp evaluator; the five presets; validation of figures read as data; reading a series of bars from CSV | Nothing of Seed's interface or branch system |
| `seed.mod.fin-chart` | The properties form derived from a figure; the renderer of `:provision-chart`; the compiler to KLineChart and its shared helpers; the KLineChart interface and its build | `seed.app.fin-chart`, `seed.modulate2`, Parenscript |
| `abcd` (in `systems/`) | Its branches: analyses read and written through Philo, the figure collection and its drafts, Save, creation and removal, the list of analyses | Both, and `seed.generate` |

Each add-on's test system sits in its own `test/` directory:
`seed.app.fin-chart.test` and `seed.mod.fin-chart.test`. The second runs
the agreement tests in Node, as `seed.client.test` runs the client's
tests. `abcd`'s branches are tested through `portal.demo1` in a test
system of their own beside `seed.cms.test`. `AGENTS.md`'s list of test
systems gains all three.

## A Figure's Life

1. **Declared** once in `seed.app.fin-chart`, by `define-chart-figure`.
2. **Stored** in an analysis's file as its definition's name, its
   identifier, its anchors in time and value, and its parameters (SEED-D135).
3. **Read** through Philo, and validated against its definition.
4. **Drawn** by the chart component, from the template compiled for its
   definition, with any drafted anchors in place of the stored ones (SEED-D132,
   SEED-D138).
5. **Edited** by dragging, which reports drafts of its anchors, or in the
   derived form, which edits drafts of any of its fields (SEED-D136, SEED-D137).
6. **Saved** when its collection is submitted: validated, and written
   into the file through Philo (SEED-D136).
7. **Evaluated** on the server whenever Lisp asks what it derives — later,
   by watchers (SEED-0013).

## Scope and Non-Goals

- **In scope:** the two systems; the five presets; analyses as data; the
  KLineChart provider; the blind view; editing by drafts; the derived form;
  `abcd`'s chart, figure editor and list of analyses in `modulate2`.
- **Not in scope:**
  - a second provider (SEED-0012's step C6; SEED-0021's sequence);
  - charts of general series, a different module;
  - markup with KLineChart's `brush` overlay, and the ruler;
  - watchers and alerts, which come after branch objects (SEED-0013);
  - the chart branch in the branch-object model (SEED-0009);
  - `abcd`'s `:summary` and `:view`, and its pane layout (the frame stage);
  - styling of figures beyond each preset's defaults;
  - prices rescaled in a blind view, and counts of calendar units
    (SEED-O130, SEED-O129);
  - moving Seed's existing directories into the layout of SEED-D131.

## Tensions and Risks

- **Two back ends can diverge.** The evaluator and the compiled templates
  implement one language twice; the agreement tests are what keeps them
  one (SEED-D132).
- **Positions between bars.** KLineChart's public conversion from pixels
  snaps to whole bars, and positions within a bar use helpers the package
  does not export (SEED-0021). A time retracement's levels fall between
  bars; how a compiled template converts them is to be tried early.
- **Selection and drafts in order.** A drag on a figure not yet selected
  must select it before its drafts are validated against the view's
  fields. Because each draft names its record
  (SEED-D136), drafts that arrive before the selection is
  applied are refused rather than attached to the wrong figure; the order
  decides only whether they are accepted (SEED-O125). Step 6a's tests
  include dragging a figure that is not selected.
- **Keys.** KLineChart's hotkeys listen on the whole document, and would
  compete with Seed's binder (SEED-D59; SEED-O126).
- **Accessibility.** The chart reaches no screen reader; the list of
  figures and the derived form are the accessible path, and should be
  tried as such.
- **The refactor's Phase A comes first.** The chart and the form render
  one figure twice; before Phase A, the first rendering's results would be
  found by the second (SEED-0023, its finding SEED-O85).
- **KLineChart's version.** The Plan relies on the overlay API of version
  10.1, read at 10.1.1 (SEED-0021); the interface pins it.

## Open Questions

### SEED-O124 — Should Save write every figure's drafts, or only the selected figure's?

Save submits the selected figure's collection. Drafts of figures dragged
and then deselected stay drafts, drawn where they were left. Should Save
also write them — a Save of the analysis — and if so, is that a
submission of an enclosing collection of every figure, which would declare
every figure's fields in one view and so need names unique across figures
(SEED-D35)?

**Resolution:** 2026-12-18 — accepted: answered by SEED-D141, in SEED-0029:
Save writes the selected figure alone, from its drafts and the values its
form shows. Other figures' drafts are kept and drawn until their own Save
writes them or they are discarded, and selecting a figure again shows its
drafts in its form. No enclosing collection of every figure is declared, so
field names need not be unique across figures (SEED-D35). To be built at
step 5.

### SEED-O125 — How do a selection and its drafts arrive in order?

Dragging a figure that is not selected selects it and drafts its anchors.
The drafts are accepted only for fields the view declares (SEED-D28), and
the view declares the selected figure's fields; a draft naming another
figure's record is refused (SEED-D136). Should the client send the
selection and the drafts in one envelope, applying the selection first, or
send the selection and wait for the view before sending the drafts?

**Resolution:** 2026-12-18 — accepted: answered by SEED-D142, in SEED-0029,
with SEED-D136 as amended: neither choice offered. The chart sends the
selection, then the drafts, as two requests through the client's queue
(SEED-D105). The selection is therefore applied on the server before the
drafts are checked, without waiting for the view. The drafts' envelope
names its figure as its `record`, so drafts that arrived out of order would
be refused, never attributed to another figure. The envelope's `record` is
to be built at step 5, and the order of selection and drafts at step 6.

### SEED-O126 — Which keys drive the chart?

KLineChart handles hotkeys with a listener on the whole document
(SEED-0021). Can they be turned off, and which of the chart's actions —
panning, zooming, choosing a preset to draw, removing a figure — should
Seed's binder drive through the chart's methods (SEED-D59), and with which
bindings in the keymapping architecture (SEED-0017)?

**Resolution:** 2026-12-18 — accepted: answered by SEED-D143, in SEED-0029:
KLineChart's hotkeys can be turned off, through its `hotKey` setting, and
the chart component disables them when it makes its chart. Panning,
zooming, choosing a preset to draw and removing the selected figure become
operations of the chart's modes in the keymapping architecture (SEED-0017).
They are bound in its tables and carried out through the chart's methods,
`scrollByDistance`, `zoomAtCoordinate` and `createOverlay`, so that only
the chart that has the point reacts (SEED-D59). To be built at step 6.

### SEED-O127 — How does a portal gather the add-ons' client assets?

`seed.mod.fin-chart` carries the KLineChart interface and the compiled
templates, and a portal's build must include them. `portal.demo1` lists
its client's sources by hand. Should add-ons declare their assets, and
portals gather what the add-ons they load declare — or should a portal
name each add-on's asset, as it names its other sources now?

### SEED-O128 — How may figures share their parameters?

A set of figures — the retracements of one analysis, say — may want the
same levels, changed together. A figure could take its parameters from a
reference: a named set of parameters that is not drawn, or a figure of the
same fundamental class as the drawn ones, lacking only anchors. The figure
would state only what it overrides, so that the reference keeps its hold
(SEED-DRAFT-fin-chart-log-D3). Which is the reference — a set, or a figure
without anchors? Is it kept in the analysis's file, or in a library shared
by analyses? May a reference serve figures of other definitions with
parameters of the same names, refer to another reference, or be removed
while in use? And does the properties form (SEED-D137) edit the figure's
own value or the reference's, and show which a value is? Until it is
answered, the key `:parameters` is kept from use in figures' stored forms.

### SEED-O129 — Should a blind view count calendar units?

A blind view counts bars, so that weekends and sessions take no counts
(SEED-D140). Counting units of time — days, hours or
minutes — would keep the gaps between sessions, as the chart places times
between bars. Should a blind analysis choose between bars and calendar
units, which unit, and from what end?

### SEED-O130 — Should a blind view rescale prices?

A price level can identify an asset as surely as its name. A blind view
could show prices as units from a baseline — the first bar's close at 100,
say — which keeps every figure's meaning: retracements' ratios, channels'
proportions, and, on a log scale, every distance. What baseline, how is it
chosen, how are the units shown, and does a price the chart reports convert
back as its times do?

### SEED-DRAFT-finchart-O8 — How is a figure created without a pointer?

A figure is created by drawing it on the chart, placing its anchors with a
pointer (SEED-D136); KLineChart places no point from the keyboard, so the
keyboard alone cannot create one, though the derived form reaches every
figure once it exists (SEED-D137). Should the list of figures offer a
control creating a figure from a preset, its anchors placed by default —
at the last bars, say — for the form to edit; and if so, where are a
preset's anchors placed, and how is the preset chosen?

## Prior Art

Table: Prior systems and what this Plan draws from each.

| System | What to draw from |
|---|---|
| KLineChart | Overlay templates given points, with handles, dragging and magnets supplied; actions reporting points by timestamp and value (SEED-0012; SEED-0021) |
| Highcharts Stock | Retracements and channels as annotation types with control points: the same shape of definition, behind a licence Seed cannot assume (SEED-0012) |
| Plotly.js | Editable shapes reported by coordinates, and the adapter a family would need: the shape of a second provider (SEED-0012) |
| MotiveWave and TradingView | The breadth of figures analysts draw, and server-side evaluation of conditions on them (SEED-0013) |
| Exact's principles | Universals over presets; one description with many uses; checks implied by the description (SEED-0012) |
| `app.chart` | `enspan-retrace` pairs an axis with a list of ratios (`application/app.chart/chart.lisp:enspan-retrace@df8d4d0`): the seed of families |
| Seed's CMS | Drafts owned by the server and keyed by field and record, submissions validated against the view, and a panel whose Update and Save submit collections (SEED-0015; SEED-D28, SEED-D34, SEED-D35): the model SEED-D136's drafts follow |
| JSON Forms | Renderers registered as a list each application extends, rather than named by hand in one place (SEED-0024): a model for how add-ons could declare their client assets for a portal to gather (SEED-O127) |

## Roadmap

Each step ends with its test systems passing, is committed on its own, and
is recorded in a Log accompanying this Plan; from step 4, it also ends
with a check in a browser.

0. **Prerequisite — the refactor's Phase A** (SEED-0028, steps A1 to A3),
   before step 4. Steps 1 to 3 do not touch `modulate2`'s rendering, and
   may proceed before Phase A or alongside it; from step 4, the chart and
   the form render one figure twice, which Phase A makes safe.
1. **Step 1 — The systems.** `mod/seed.app.fin-chart` and
   `mod/seed.mod.fin-chart`, each with its test system in its own `test/`
   directory; `AGENTS.md`'s list of test systems updated (SEED-D131).
2. **Step 2 — The vocabulary.** `define-chart-figure`, the geometry
   language, the evaluator, the five presets, validation of figures read
   as data, and the reading of bars (SEED-D132, SEED-D133, SEED-D134; SEED-0012's step C1).
3. **Step 3 — Analyses as data.** The analysis file's new form, read and
   written through Philo; the prototypes and the template rewritten;
   `sheet.lisp`'s loading of analyses removed (SEED-D135; C2).
4. **Step 4 — The provider.** The KLineChart interface in
   `seed.mod.fin-chart`; the compiler to overlay templates and its
   agreement tests; the renderer of `:provision-chart` and the component;
   the portal's build drawing on the add-on's assets
   (SEED-O127). The chart shows an analysis's bars and saved
   figures (SEED-D132, SEED-D138; C3).
5. **Step 4c — The blind view.** `:blind` among an analysis's
   properties; times converted to counts of bars, back from the last, and
   sent as synthetic timestamps; the component's formatter writing counts
   wherever the chart writes dates; the name withheld from the chart and
   the list of analyses; and the conversion of a synthetic timestamp back
   to its real time, ready for the drafts of steps 5 and 6 (SEED-D140;
   SEED-D134 as amended). It comes before them, so that every draft is
   converted from the first.
6. **Step 5 — The properties form.** The form derived from each figure,
   its fields presented as the chart presents them — times as dates, or as
   counts in a blind view, and values to the series' precision; the list of
   figures, which selects the one the form edits; the figure collection's
   drafts, with an envelope naming its record (SEED-D136, as amended);
   Save, writing the selected figure through Philo
   (SEED-D141); the IS specializer for times and the
   validation of floats and times; `:chentity` replaced (SEED-D137; C7).
   It comes before editing on the chart, because drafts are accepted only
   for fields the view declares (SEED-D28), and the form declares them.
7. **Step 6a — Editing on the chart.** The chart reporting to the
   figures' branch, whose view declares the fields, and reloading only the
   figures' pane, so that it keeps its scroll and zoom: selection on the
   chart, sent before its drafts (SEED-D142); dragging, with the magnet,
   which drafts the figure's anchors as the form presents them, rounded to
   the series' precision; figures drawn from their drafts; drawing a figure
   from a preset, chosen among controls in the chart's control bank that
   run the chart's operations in the client, which creates it at once;
   removal from the selected figure's form; KLineChart's removal of a
   figure on a right-click prevented; and its hotkeys disabled (SEED-D136,
   SEED-D143; the interaction half of C4). Creating a figure without a
   pointer is left open (SEED-DRAFT-finchart-O8).
8. **Step 6b — The chart's keys.** A mode of the chart in the keymapping
   architecture, entered by engaging the chart: panning, zooming, choosing
   a preset to draw and removing the selected figure, through the
   operations step 6a's controls run (SEED-D143); and an add-on's modes
   declared for the page's manifest, as its client assets are
   (SEED-O127).
9. **Step 7 — The list of analyses.** `:nav`'s list and creation of
   analyses as `modulate2` forms (SEED-D139).
10. **Step 8 — Retirement and the Log.** `abcd`'s dygraphs code and its
    conversion of dates into indices removed; its dependency on
    `app.chart` dropped; a checklist in the browser; and the Log's answers
    to what the refactor's checkpoint asks (SEED-O123), among them what
    charting added to IS — the specializer for times, and the validation of
    floats and times (SEED-D137) — as well as to AS and BY, after which
    SEED-0028's step C begins.
