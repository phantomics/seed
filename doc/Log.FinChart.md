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
  - SEED-DRAFT-fin-chart-log-D5
  - SEED-DRAFT-fin-chart-log-D6
  - SEED-DRAFT-fin-chart-log-D7
  - SEED-DRAFT-fin-chart-log-D8
  - SEED-DRAFT-fin-chart-log-D9
  - SEED-DRAFT-fin-chart-log-D10
  - SEED-DRAFT-fin-chart-log-D11
  - SEED-DRAFT-fin-chart-log-D12
  - SEED-DRAFT-fin-chart-log-D13
  - SEED-DRAFT-fin-chart-log-D14
  - SEED-DRAFT-fin-chart-log-D15
  - SEED-DRAFT-fin-chart-log-D16
  - SEED-DRAFT-fin-chart-log-D17
  - SEED-DRAFT-fin-chart-log-D18
  - SEED-DRAFT-fin-chart-log-D19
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

**Status:** Accepted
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

### SEED-DRAFT-fin-chart-log-D2 — The evaluator derives segments, circles, rectangles, text and labels, exactly, with values in units of their series' precision

**Status:** Accepted
**Context:** The evaluator in Lisp and the templates compiled for a chart
library must derive the same geometry, which the agreement tests of step 4
compare (SEED-D132). Figures store times as ISO 8601 text (SEED-D134);
KLineChart counts time in milliseconds since the Unix epoch, and computes
in JavaScript's double floats. Prices kept in binary floating point drift:
1.2345 is stored as 1.23449999…, and values carried through repeated
edits, conversions and changes of scale gather error, as retail trading
software shows, where the tools of banks keep prices as integers. A price
belongs to a series, whose instrument fixes its precision: three places
for a pair quoted in yen, five for most others, two for equities, eight
for some currencies.
**Decision:** Prices are integers in units of their series' precision —
1.23456 at five places is 123456 — and times are integers of milliseconds.
A series' precision is given, or found as the fewest places that write
every price; a figure is read at the precision of the series it is drawn
on, and refuses a value with more places. Files write readable decimals,
and a decimal the reader reads as a float is recovered exactly from its
shortest printed form, which is the decimal written, so that 61.8 is
309/5 whatever float it was read as. The evaluator derives four kinds of
shape and labels, each its kind and then a plist of plain data:
`(:segment :from P :to Q :extend E)`, `(:circle :centre P :through Q)`,
`(:rectangle :from P :to Q)`, `(:text :at P :text S)`, and
`(:label :at P …)` with the ratio, value and time its form asks for. A
point is a list of a time and a value, each exact — an integer, or a
rational where a ratio falls between units — and is rounded only where it
is shown or drawn. A level is a segment: in value, between the anchors'
times; in time, between their values, extended both ways. An extension
stays symbolic: where a segment ends at the chart's edge is the provider's
to draw. A value the chart reports, which it converts from pixels, is
rounded to the precision as it becomes a draft (step 5), so that no stored
value passes through floating point.
**Alternatives:** Double floats throughout — rejected: they drift, and a
value dragged and saved would not be the value shown. Exact rationals in
the files — rejected: unreadable. Precision per chart — rejected: a chart
may show series of several precisions. Times as seconds, or as ISO text in
the shapes — rejected: milliseconds are what the chart counts, and text
cannot be interpolated. Levels as a kind of their own — rejected: the four
kinds map onto a chart library's lines, circles, rectangles and text, and
a level is a line.

### SEED-DRAFT-fin-chart-log-D3 — A figure's stored form states every parameter

**Status:** Accepted
**Context:** SEED-D135's example states a trend line's extension; it does
not say whether a parameter at its default is written. A preset's defaults
may change: SEED-D133 calls the price retracement's 78.6 a one-number
change from the present client's 76.4. A set of figures may later share
its parameters through a reference (SEED-O128).
**Decision:** A figure read from its stored form takes the defaults of the
parameters it does not state, and a figure is written with every
parameter, in its definition's order, so that a saved figure keeps its
meaning when a preset's defaults change. When references to shared
parameters are built, a figure taking parameters from one will state only
those it overrides, with its reference, so that the reference keeps its
hold; until then, the key `:parameters` is kept for the reference, and no
parameter may be named `id`, `anchors` or `parameters`.
**Alternatives:** Writing only what differs from the defaults — rejected:
shorter files, but a figure drawn and saved would be redrawn differently
after a change of default.

### SEED-DRAFT-fin-chart-log-D4 — Operators are matched by name, and a family's ratios are a parameter of their own

**Status:** Accepted
**Context:** SEED-D133 lists the primitives — segment, level, parallel,
circle, text and label — and families; SEED-0012's sketch writes a family
as a base, a transform and ratios, the ratios inside the family's clause:
`(:family (level …) :ratios (0 23.6 …))`. A definition may be written in
any package, by an application or another add-on. In Lisp, `segment`
written in an application's package is that package's symbol, not
`seed.app.fin-chart`'s; and the form SEED-D137 derives beside the chart,
of fields that edit a figure's anchors and parameters, can show only what
a definition declares as a parameter.
**Decision:** The checker and the evaluator match an operator by its
symbol's name, `"SEGMENT"`, not by its package, as `loop` matches its
keywords, so that a definition written in any package needs nothing
imported. A family's ratios are a parameter of their own, of the type
`:ratios`, which the family's clause names: `(:family levels FORM …)`
derives its forms once for each ratio of `levels`, written as a
percentage; the transforms — `level`, `parallel`, `circle` and
`rectangle` — take the family's ratio, and outside a family it is 100%.
Being a parameter, a family's ratios are each figure's own, and the
derived form shows them as a list field that can be extended and reduced.
A label is a `:label` on a level, naming what it shows. A definition is
checked when it is made: every anchor and parameter its forms name, every
extension and label, and every parameter's default, with errors naming the
figure.
**Alternatives:** Ratios inside the family's clause, as SEED-0012 sketches
them — rejected: they would be fixed in the definition, so that no figure
could have levels of its own, and no field could show them. Exported
operator symbols — rejected: a definition would have to use the add-on's
package, and names as common as `text` and `level` clash with others.

### SEED-DRAFT-fin-chart-log-D5 — abcd's analyses are a system of their own, abcd/analysis

**Status:** Accepted
**Context:** SEED-0029's table of systems gives `abcd` the reading and
writing of its analyses through Philo, and its tests through
`portal.demo1`. But `abcd` is loaded only when it is chosen in the portal,
under the priority macro reader its `sheet.lisp` needs, and not by ASDF
alone; the portal loads its branches, in `seed.lisp`, by evaluating that
file, before `abcd`'s package exists, so that `seed.lisp` cannot name a
function of `abcd`'s when it is read.
**Decision:** `abcd`'s analyses are a secondary system in `abcd.asd`,
`abcd/analysis`, with a package of its own, `abcd.analysis`, depending on
`seed.generate` for Philo and on `seed.app.fin-chart`, and on nothing of the
old grammar. `abcd` depends on it; `portal.demo1` depends on it, so that
the branches it loads may read analyses; and `seed.fin-chart.test` loads it
with the portal.
**Alternatives:** The functions in `abcd`'s package — rejected: neither the
branches the portal loads nor the tests could reach them. The functions in
`seed.app.fin-chart` — rejected: it would depend on Philo, in
`seed.generate`, Seed's branch system, which SEED-D131 keeps it apart from.

### SEED-DRAFT-fin-chart-log-D6 — A template places a time between bars by interpolation, and extends a segment by the order of its ends in time

**Status:** Accepted
**Context:** A compiled template turns shapes in data space into pixels
through the chart's axes (SEED-D132). KLineChart's public conversion of a
time, `convertTimestampToPixel`, snaps it to a whole bar, while a time
retracement's levels, and a figure's anchors between sessions, fall
between bars (SEED-0029, "Tensions and Risks"). Its x axis also converts a
bar index, fractional or not, to pixels, and the chart gives the times of
its bars. SEED-D133 gives a segment an extension to the left, the right or
both, without saying which end is which.
**Decision:** A template places a time at a fractional bar index: between
two bars, interpolated by time, so that a time in a gap between sessions
falls in the gap in proportion; before the first bar or after the last,
extrapolated by the first or last interval; and then converts the index
with the x axis's `convertToPixel`, both public. A segment's extension is
read by the order of its ends in time: left past the earlier end, right
past the later, each as a ray to the edge of the pane; a segment upright in
time extends left past its first end and right past its second, so that
`:both` runs it the height of the pane, as a level in time is drawn.
**Alternatives:** KLineChart's own conversion of times — rejected: it
snaps, and the helpers that do not are not exported (SEED-0021). Placing
times by a fixed bar interval — rejected: a gap between sessions takes no
space on the chart, so a fixed interval misplaces every time after one.

### SEED-DRAFT-fin-chart-log-D7 — The compiled templates are tested in data space against the evaluator, and in pixels against stub axes

**Status:** Accepted
**Context:** SEED-D132 has the agreement tests run the compiled templates
in Node against stub axes, for the same anchors as the evaluator in Lisp,
comparing the results. A template works in two stages, shapes in data
space and figures in pixels (SEED-DRAFT-fin-chart-log-D6), and only the
first has a counterpart in Lisp.
**Decision:** The agreement tests compare each template's shapes, from a
figure's points and parameters as the client has them, with the shapes the
evaluator derives, within the error of double floats. Separate tests, in
the same run of Node, give each template stub axes and a stub list of bars
whose rule they state, and check its figures in pixels against that rule:
interpolation between bars and across a gap, extrapolation beyond them,
extensions clipped to the pane, circles and rectangles, labels, defaults,
and a figure still being drawn.
**Alternatives:** Comparing only pixels, as SEED-D132 states it — rejected:
the evaluator would need the stub axes too, and a failure would not say
whether the shapes or their placing were wrong.

### SEED-DRAFT-fin-chart-log-D8 — Add-ons declare their client assets, and a portal gathers them into its ext.js

**Status:** Accepted
**Context:** SEED-D131 gives `seed.mod.fin-chart` its own client assets,
KLineChart and its compiled templates, for a portal's build to draw on, and
SEED-O127 asks whether add-ons should declare them for portals to gather,
or each portal name them. The server serves only a portal's `ui-browser/`
directory; a portal's page loads two scripts, `ext.js`, the libraries it
joins, and `int.js`, Seed's own client, which a test of the client compares
with a build made without any add-on.
**Decision:** An add-on declares its client assets with
`declare-client-assets`, in `pla.browser.common`: libraries, as entries of
a list of sources pinned by their digests (SEED-D89), and scripts, as
functions writing their JavaScript. A portal gathers the assets of the
add-ons it has loaded when it builds its client: its `:ext-js` retrieves
their libraries with its own, checked against their digests, and joins
them, then their scripts, into `ext.js`. `int.js` is left to Seed's own
client.
**Alternatives:** The portal naming each add-on's asset, as it names its
other sources — rejected: every portal would repeat what the add-on knows,
and keep it in step by hand. The add-ons' scripts in `int.js` — rejected:
the client's test of `int.js` builds it without the add-ons, and their
scripts need the libraries `ext.js` holds.

### SEED-DRAFT-fin-chart-log-D9 — A chart is sent its series as decimals, with the period of its shortest interval, and its figures as their templates take them

**Status:** Accepted
**Context:** The chart component loads its bars and figures from its
branch by request (SEED-D138). KLineChart takes bars as objects of a
timestamp and prices, a symbol with a precision for its axis, and a
period, which it uses to place times beyond its bars. Prices are kept as
integers at their series' precision (SEED-DRAFT-fin-chart-log-D2).
**Decision:** A branch answers its chart with `chart-data`: the name and
precision of its series; its period, the shortest interval between its
bars in the largest unit that measures it, so that daily bars with
weekends between them are daily; its bars, with their prices as decimals;
and its figures, each its identifier, the name of its template, its points
as times and decimals, and its parameters keyed as its template's defaults
are. The component sets the symbol, the period and a data loader that
gives the bars once, then creates an overlay for each figure, locked until
figures are edited on the chart (step 5).
**Alternatives:** Prices as integers, with the axis formatting them —
rejected: KLineChart's magnet, its crosshair and its axis read prices as
they are given, and decimals for display store nothing. A period stated in
the analysis's file — rejected: the bars already say it.

### SEED-DRAFT-fin-chart-log-D10 — A figure's form presents values as the chart does, and a field submitted as presented keeps the figure's own

**Status:** Proposed
**Context:** A figure is stored exactly: its times in milliseconds, its
values in units of its series' precision, its ratios as rationals
(SEED-DRAFT-fin-chart-log-D2). Its form shows text, and a blind view shows
times as counts of bars (SEED-D140), which between bars are fractions
such as −5/3 that no decimal writes. A submission carries every field of
the collection, edited or not.
**Decision:** The form presents a time as ISO 8601 text, or in a blind
view as its count, to two decimal places at most; a value with exactly the
places of its precision, as 392.50; and a ratio as the shortest decimal
that writes it exactly, as 23.6. A field submitted with the value it was
presented with keeps the figure's own value; only an edited field is read
back, exactly: a count through the series' bars to the real time it
counts, to the nearest millisecond, and a value at the precision, refused
if it has more places.
**Alternatives:** Reading every field back — rejected: a count rounded for
the form would move an anchor no one edited. Presenting counts exactly, as
fractions — rejected: −5/3 is not a number anyone types, and the chart
writes whole counts.

### SEED-DRAFT-fin-chart-log-D11 — Leaving an analysis discards its figures' drafts and selection

**Status:** Proposed
**Context:** The figures' drafts are kept by field name and by record, the
figure's identifier (SEED-D136), in the session of the `:chentity` branch,
which shows whichever analysis the list of analyses has chosen. Two
analyses may both have a figure `f1`, as the prototypes do. SEED-D141
keeps a figure's drafts while another figure is selected.
**Decision:** The branch remembers which analysis its drafts and selection
were made in. When the analysis chosen is another, its next rendering or
action discards them all, as leaving a CMS form discards its drafts; until
then, the selection holds for no figure, so the view declares no fields,
and a draft sent from a page left behind is refused.
**Alternatives:** Records naming the analysis as well as the figure, so
that drafts outlive leaving it — rejected for now: drafts no one can see
would accumulate in the session, and SEED-D136 keys a figure's record by
its identifier.

### SEED-DRAFT-fin-chart-log-D12 — modulate2 checks times itself, and a choice's options are a sub-form of BY

**Status:** Proposed
**Context:** SEED-D137 gives IS a specializer for times, which a
submission's validation checks. `seed.app.fin-chart` reads ISO 8601 times
(`parse-time`), but it depends on nothing of Seed's interface, and
`modulate2` may not depend on an add-on. `modulate2`'s rendering of a
`:choosing` field reads its options from its modalities, as `:options`
followed by their list, but `parse-by-spec` dropped an `(:options …)`
sub-form, so no choice had ever been given options.
**Decision:** `modulate2` recognises ISO 8601 times on its own, by
`time-text-p`, for fields whose IS is specialized as `(:- :time)`, and
numbers in decimal, by `decimal-number-p`, for fields whose IS is
`:float`; a branch then reads the values it accepts with its own readers,
`parse-time` among them. `parse-by-spec` keeps an `(:options …)`
sub-form among a node's modalities, as its rendering reads it.
**Alternatives:** A generic function of IS specializers, which an add-on
would specialize for times — rejected for now: times are not the charts'
alone, as the CMS's dates show, and one specializer does not yet call for
an extension point. A library of times beneath both systems — deferred:
it would be the first such library, and the check is a few dozen lines.

### SEED-DRAFT-fin-chart-log-D13 — A chart reports to the view whose form declares its figures' fields, and reloads that view alone

**Status:** Proposed
**Context:** The figures' fields are declared by the figures' form, in the
`:chentity` branch (SEED-D136, SEED-D137), and drafts are accepted only
for fields a branch's view declares (SEED-D28). The chart is in the
`:chart` branch, beside it. After a request, the client refreshes the
whole page (SEED-D44), which would start the chart again, losing its
scroll and zoom, after every drag.
**Decision:** The chart's reply names, under `editing`, the system and
branch of the view editing its figures, and the figure that view has
selected. The chart sends its selections, drafts and figures drawn to
that branch, through the client's queue, then reloads that branch's view
alone, through `seed-reload-view`, which reloads the bodies of a branch's
regions and falls back to the page where it finds none. The `:chart`
branch draws the figures from the drafts the session keeps for the
figures' branch, read with `branch-drafts`. A chart whose reply names no
editing view draws its figures locked.
**Alternatives:** The form moved into the chart's branch — rejected: the
pane layout stays in the old grammar until the frame stage (SEED-D139),
and the figures keep their pane. Regions refreshed alone for every
request — deferred: SEED-D44's fallback holds for the CMS's controls, and
the control banks would need refreshing with their regions.

### SEED-DRAFT-fin-chart-log-D14 — A control may run an operation of the client instead of posting an action

**Status:** Proposed
**Context:** A preset is chosen to put the chart into drawing, which
happens in the browser alone until the drawing ends; posting an action
would refresh the page, and the chart with it. The keymapping
architecture runs operations from a library of handlers in the client,
named by mode and operation (SEED-D69), which the chart's keys will bind
in step 6b.
**Decision:** `make-control` takes an `:operation`, a list of a mode, an
operation and its arguments, as a mode's table names one. Such a control
renders `data-seed-operation`, as `chart:draw`, and its arguments as a
JSON array in `data-seed-arguments`, and posts no action; the client runs
the operation from its library, with the control as the point in its
pane. The chart's control bank holds a control for each preset, running
`chart:draw`, which the chart registers when it starts.
**Alternatives:** A toolbar the chart builds above its canvas — rejected
(SEED-0029's Roadmap, step 6a): built in the client, and outside the
keyboard's tree. An action whose reply tells the chart to draw —
rejected: the request and the page's refresh would come between a choice
and the drawing.

### SEED-DRAFT-fin-chart-log-D15 — A drag drafts the anchors it moved, and a figure drawn is created with the next identifier and selected

**Status:** Proposed
**Context:** A drag ends with all of a figure's points, moved or not. A
point the chart reports and the form's presentation of it could differ
in the last place for a time between bars, and a draft differing from
the field's value would be kept, moving an anchor no one moved
(SEED-DRAFT-fin-chart-log-D10). A figure drawn needs an identifier unique
in its analysis.
**Decision:** The chart keeps a figure's points as a drag begins and,
when it ends, drafts the time and value of each anchor whose point
moved, as the form presents them; a drag moving nothing sends nothing.
A figure drawn is sent with its preset's template and its anchors as the
form presents them; the server reads them as the form's fields are read,
gives it `f` and one more than the highest number among the analysis's
identifiers of that form, writes it with its preset's defaults, and
selects it, and the chart shows its figures afresh, without reloading its
bars.
**Alternatives:** Drafting every anchor at a drag's end — rejected, for
the reason given. Identifiers made in the client — rejected: only the
server knows the analysis's.

### SEED-DRAFT-fin-chart-log-D16 — A widget naming a mode enters it when engaged, and the chart's mode binds its operations with Shift for the rest

**Status:** Proposed
**Context:** SEED-D143 makes panning, zooming, choosing a preset and
removing the selected figure operations of the chart's mode. The
keymapping architecture binds directions, triggers, modifier slots and
the universal commands (SEED-0017); a local mode is pushed by the client
(SEED-D69), as carrying an item is (SEED-D116). Engaging a stop clicks a
control, or edits a field or an editor; the chart is a stop of neither
kind. Drawing places anchors with the pointer, which no key does.
**Decision:** A widget whose component names a mode, as its `keymode`,
enters that mode when it is engaged, if the page's manifest has it, and
leaves it when the point leaves the widget, or every local mode is left.
The chart names `chart`: opaque, local and not reported, as carrying is.
Left and Right pan by three bars and Up and Down zoom, as KLineChart's
hotkeys did; `:alpha` — Shift on the keyboard — with Left or Right
chooses the previous or next preset, announced, and Enter draws it;
`:alpha` with Space removes the selected figure, at once; Escape cancels
a drawing under way, or leaves the mode. A preset drawn from its control
becomes the one chosen.
**Alternatives:** Removal on Space alone — rejected: an operation written
at once should not lie under a key pressed in passing. A widget pushing
its own mode — rejected: every widget would repeat what the client's
engagement can do once.

### SEED-DRAFT-fin-chart-log-D17 — An add-on declares its modes with its client assets, and the portal's page carries them

**Status:** Proposed
**Context:** The page's `#main` carries the manifest of modes the client
binds (SEED-D69), built from a fixed list. An add-on declares its client
assets for a portal to gather (SEED-DRAFT-fin-chart-log-D8). The page,
`index.html`, is built by the portal, while `int.js`, Seed's own client,
is tested against a build without add-ons.
**Decision:** `declare-client-assets` takes `:keymodes`, the names of the
modes an add-on defines, and the page's manifest carries them after the
standard modes, with their Mousetrap combos. The page is the portal's:
its test of being current moves from `seed.client.test`, which loads no
add-on, to `seed.fin-chart.test`, which builds it with the portal's
add-ons loaded. Rebuild it with `(portal.demo1::portal-browser-faculties
:index)`.
**Alternatives:** The add-ons' modes sent in `ext.js` and merged by the
client — rejected (SEED-0029's step 6b, at the steward's choice): the
page already names its portal, and the merge would be code for a
boundary the page does not keep.

### SEED-DRAFT-fin-chart-log-D18 — An analysis is named to the page by a digest of its directory's name

**Status:** Proposed
**Context:** The list of analyses chose an analysis by its place among its
directories, unsorted, which a new analysis may shift, so that a page
left open would choose another; Seed addresses data by name or record,
never by position (SEED-D127). An analysis's directory is often named for
its asset, as `usdjpy-proto` is, and a blind analysis's asset is withheld
from the page (SEED-D140).
**Decision:** An analysis's record, which keys its row and which its
control showing it carries, is the first ten hexadecimal digits of the
SHA-256 digest of its directory's name (`analysis-record`); the session
keeps the record of the analysis shown, and the analysis is found by it
(`find-analysis-directory`), the first by name until one is chosen.
**Alternatives:** The directory's name — rejected, at the steward's
choice: a blind analysis's asset would reach the page. Numbered
directories — rejected, at the steward's choice: the names on disk would
say nothing either.

### SEED-DRAFT-fin-chart-log-D19 — An analysis is created as data, in a directory named from its name

**Status:** Proposed
**Context:** An analysis was created by filling the template's text with
quickproject's templates, so that a name holding a quotation mark broke
the file or put other forms in it, in a directory numbered by the count
of analyses. Analyses are data, read and written through Philo
(SEED-D135).
**Decision:** The template is an analysis of plain data, its name empty.
`create-analysis` copies it into a new directory named from the name —
its letters and digits in lower case, joined by hyphens, with `-2`, `-3`
and so on if taken — and writes its properties through Philo: its name,
its description, and `:blind t` if it is viewed blind. The form creating
an analysis asks for those three; its series of bars is put in its
directory by hand, for now.
**Alternatives:** Numbered directories, as before — rejected, at the
steward's choice. Asking for a series in the form — deferred: a file of
bars would have to reach the server, which no form yet sends.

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

Landed at `a4a5bf6`: step 2 of SEED-0029, `define-chart-figure`, the geometry language and its
evaluator in Lisp, the five presets, figures read as data and checked
against their definitions, and the reading of bars (SEED-D132 to
SEED-D134; SEED-0012's step C1), all in `seed.app.fin-chart`.

### Times

Times are read from ISO 8601 text into milliseconds since the Unix epoch,
and written back (SEED-D134):
`mod/seed.app.fin-chart/time.lisp:parse-time@a4a5bf6` reads a date, or a date and time
in UTC with or without seconds, a fraction of a second and a closing Z, and
answers NIL for anything else, including dates that do not exist and other
time zones; `mod/seed.app.fin-chart/time.lisp:format-time@a4a5bf6` writes a date for a time at midnight UTC, as a
daily bar's is, and a date and time otherwise. Dates are converted by the
proleptic Gregorian calendar's arithmetic, not by the image's clock, so
that dates before 1900 and time zones of the machine play no part.

### Definitions

`mod/seed.app.fin-chart/definition.lisp:define-chart-figure@a4a5bf6` makes
a definition, an instance of the class `chart-figure`, through
`mod/seed.app.fin-chart/definition.lisp:make-figure-definition@a4a5bf6`,
from clauses — a documentation string, `(:anchors …)`,
`(:parameters …)`, `(:figures …)`, `(:family RATIOS …)`, `(:role ROLE)` and
`(:magnet MAGNET)` — and registers it under the keyword of its name. Its
parameters are choices among keywords, lists of ratios written as
percentages, and text, each with a default. Its forms are the language of
SEED-DRAFT-fin-chart-log-D4, checked when the definition is made
(`mod/seed.app.fin-chart/definition.lisp:check-form@a4a5bf6`), so that a
definition naming an anchor it does not have, an extension that is not
one, or a default its parameter cannot take signals a `definition-error`
naming the figure. A definition states no magnet unless it wants other
than a weak one.

### The presets

The five presets of SEED-D133 are defined in the vocabulary
(`mod/seed.app.fin-chart/presets.lisp@a4a5bf6`): the trend
line, a segment extended as its `:extend` chooses; the price retracement
and the time retracement, as SEED-DRAFT-fin-chart-log-D1 gives them, with
the levels SEED-D133 states; the channel, the line through its first two
anchors moved toward its third by each of its `:lines`, 0 and 100 by
default, extended as it chooses, and moved along the time axis when its
first two anchors share a time; and the note, text at its anchor.

### Figures read as data

`mod/seed.app.fin-chart/figure.lisp:read-figure@a4a5bf6` reads a figure's
stored form, as SEED-D135 gives it, into a
`figure`: its definition, its identifier, its anchors as milliseconds and
double floats, and every parameter, those it does not state at their
defaults. A form that does not suit its definition signals a
`figure-error` in the figure's terms — "The figure "f1", a trend-line, has
1 anchor where it takes 2 (a, b)." `mod/seed.app.fin-chart/figure.lisp:figure-form@a4a5bf6` writes the
figure back,
with every parameter (SEED-DRAFT-fin-chart-log-D3).

Writing the tests showed what step 3 must keep in mind: the reader reads a
number such as 61.8 as a single float, which is 61.79999923706055 as a
double, so an analysis's file must be read with `*read-default-float-format*`
bound to `double-float`. The presets write their ratios as double floats
for the same reason.

### The evaluator

`mod/seed.app.fin-chart/evaluate.lisp:evaluate-figure@a4a5bf6` derives a
figure's geometry in data space, as
SEED-DRAFT-fin-chart-log-D2 gives it: its definition's forms once, then
each family's forms at each ratio, as segments, circles, text and labels.
It is the server's own reading of a figure, and the oracle the compiled
templates of step 4 will be compared against.

### Bars

`mod/seed.app.fin-chart/bars.lisp:read-bars@a4a5bf6` reads a series of
bars from CSV, by its header's names, in any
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

Table: The add-ons' test systems at `a4a5bf6`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 193 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |

The sources compile with no warning. `seed.app.fin-chart`, loaded alone,
brings in none of Seed's packages, nor Parenscript's.

### Files

Table: Files changed in step 2, at `a4a5bf6`, and this Log at `af208fe`.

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

## Update 2026-12-16 — Step 2, amended: exact values and rectangles

Landed at `c009450`: an amendment to step 2, from the review of its
decisions: prices kept as
integers at their series' precision, and everything derived from them
exact, where step 2 used double floats; a fifth form, the rectangle; and
references to shared parameters left for later, as an open question of
SEED-0029, SEED-O128. SEED-DRAFT-fin-chart-log-D2,
SEED-DRAFT-fin-chart-log-D3 and SEED-DRAFT-fin-chart-log-D4 are revised
accordingly.

### Exact numbers

A new file, `mod/seed.app.fin-chart/number.lisp`, holds exact decimals:
`mod/seed.app.fin-chart/number.lisp:parse-decimal@c009450` reads decimal text, with a sign, a point and an exponent,
into an exact rational; `mod/seed.app.fin-chart/number.lisp:exact-number@c009450` takes a float as the decimal its
shortest printed form writes, so that 61.8 read as a single float, or as a
double, is 309/5; `mod/seed.app.fin-chart/number.lisp:to-units@c009450` converts a number into integer units of a
precision, refusing one with more places; and `mod/seed.app.fin-chart/number.lisp:decimal-number@c009450` turns an
exact rational back into a number that prints as a readable decimal, a
double float of no more than fifteen digits, or leaves it a rational, such
as a third, that no decimal writes.

`mod/seed.app.fin-chart/figure.lisp:read-figure@c009450` now reads a figure
at a precision, which must be given, and
keeps its anchors' values as integers in its units; a value with more
places than the precision signals a `figure-error`. Its ratios are exact
rationals, and the presets write theirs as plain decimals again.
`figure-form` writes values and ratios as numbers that print as readable
decimals when the float format is double-float, as step 3 will print them.
`mod/seed.app.fin-chart/bars.lisp:read-bars@c009450` reads prices from
their decimal text into integers, never
through a float, at a precision given or found, and returns the precision
as its second value; a volume is kept exact. The evaluator computes with
exact rationals: a 61.8% level between 100 and 200 is at 691/5, not
138.2000000000000028.

### Rectangles

`(rectangle A B)` derives `(:rectangle :from A :to B)`; in a family, its
far corner moves toward its first by the ratio, as a circle's radius
scales, so that its copies nest.

### Names kept for references

No parameter may be named `id`, `anchors` or `parameters`: the first two
are keys of every figure's stored form, and the third is kept for the
reference SEED-O128 asks about.

### Tests

The tests of figures, geometry and series compare exact values: the
retracements' levels and labels, the channel's lines, the circles'
radii, all exactly; values in units of a precision; decimals read as single
and double floats kept exactly; and the stored form written with readable
decimals, `(0 61.8 100)` printed as such. New tests: a figure read at a
precision, which must be given; a value with more places than its
precision refused; a family of rectangles; bars at a precision given and
found; and three definitions naming a reserved parameter. The mutants of
step 2 were run again, with two more: floats taken as the binary fractions
they are failed five tests of exact values, and values with too many
places rounded into the precision failed the tests of refusal.

### Verification

Table: The add-ons' test systems at `c009450`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 182 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |

The checks number fewer than step 2's 193 because the tests of geometry now
compare whole lists of exact points, where they compared each number
within a tolerance. The sources compile with no warning.

### Files

Table: Files changed in the amendment: the code at `c009450`, the documents at `d426851`.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.fin-chart/number.lisp` | Created | Exact decimals: parsing, recovery from floats, units of a precision, and readable output |
| `mod/seed.app.fin-chart/definition.lisp` | Modified | The rectangle; ratios kept exact; names reserved |
| `mod/seed.app.fin-chart/figure.lisp` | Modified | Figures read at a precision, in integer units, and written as decimals |
| `mod/seed.app.fin-chart/evaluate.lisp` | Modified | Exact arithmetic; rectangles |
| `mod/seed.app.fin-chart/presets.lisp` | Modified | Ratios as plain decimals |
| `mod/seed.app.fin-chart/bars.lisp` | Modified | Prices read exactly, at a precision given or found |
| `mod/seed.app.fin-chart/package.lisp`, `seed.app.fin-chart.asd` | Modified | `figure-precision`; the new file |
| `mod/seed.app.fin-chart/test/` | Modified | The tests, exact; the new tests |
| `doc/Plan.FinChart.md` | Modified | SEED-O128 |
| `doc/Log.FinChart.md` | Modified | This section; the decisions revised; step 2's commit |

## Update 2026-12-16 — Step 3: analyses as data

Landed at `76a6b60`: step 3 of SEED-0029. An analysis's file is data, read and written through
Philo, and nothing in it is run (SEED-D135; SEED-0012's step C2).

### The analysis's file

Each analysis is a directory under `systems/abcd/analyses/`, holding its
bars and its file, now `analysis.lisp`, of keyed forms of plain data:

```lisp
:properties
(:name "EURCAD Proto" :description "Description of this analysis." :precision 2)

:series
"price.csv"

:figures
(:trend-line :id "f1" :anchors (("2011-12-14" 377.68) ("2012-02-14" 509.56)) :extend :none)
(:price-retracement :id "f2" :anchors (("2011-12-14" 377.68) ("2012-02-14" 509.56)) :levels (0 23.6 38.2 50 61.8 78.6 100))
```

Its properties hold its name, its description, and the precision of its
prices (SEED-DRAFT-fin-chart-log-D2); its series is the path of its bars,
relative to its directory, or `nil`; its figures follow, one form each.

### Reading and writing

The system `abcd/analysis` (SEED-DRAFT-fin-chart-log-D5) reads and writes
analyses through Philo.
`systems/abcd/analysis.lisp:read-analysis@76a6b60` reads an analysis's properties,
its series and its figures, each checked against its definition at the
analysis's precision — the one its properties state, or else the one its
series' prices are written to — and refuses, with an `analysis-error`
naming the analysis, a file it cannot read so: properties not stated as
keywords and values, a series that is not a path or not a file, figures
with no precision to read them at, a figure that does not suit its
definition, and two figures with one identifier. `systems/abcd/analysis.lisp:analysis-bars@76a6b60`
reads its series at its precision.
`systems/abcd/analysis.lisp:write-figure@76a6b60` writes a figure in place of the one
with its identifier, or after the last figure, keeping the rest of the file
as it was, comments included; `systems/abcd/analysis.lisp:remove-figure@76a6b60`
removes one. Philo reads with
`*read-eval*` false, so a form that would run code as it is read is
refused, and not run. Both reading and writing bind
`*read-default-float-format*` to `double-float` and print without the
pretty printer, so that each figure is written on a line of its own, its
values and ratios as the decimals they are — `389.38`, `(0 38.2 61.8 100)`
— and reads back as written.

Philo has no means of removing a form, so `remove-figure` rewrites the run
of figures, through Philo's replacement of a range, without the one
removed; a comment among the figures is lost when one is removed, though
the rest of the file keeps its comments. A removal in Philo itself would
belong with the question of a move in Philo (SEED-O84).

### The prototypes and the template

Both prototypes are rewritten in the new form; neither is converted.
`eurcad-proto` has a trend line and a price retracement over the move from
its bars' lowest low, on 2011-12-14, to their highest high, on 2012-02-14.
`usdjpy-proto` has no figures; its `price.csv`, which the planning of this
step took to be missing, is in the repository, the same 48 bars as
`eurcad-proto`'s, and is its series. The template of new analyses,
`template/analysis.lisp`, is an analysis of the same form with no series
and no figures, its name filled when an analysis is made; one made from it
as `:nav` makes one reads back with the name given. The old files —
both prototypes' `chart.lisp`, the template's, and the unused
`analysis-template.lisp` beside them (SEED-D87) — are removed, and
`sheet.lisp` no longer loads every analysis as code when `abcd` is loaded.

### abcd's branches

The list of analyses, in `:nav`
(`systems/abcd/seed.lisp:manifest-file-listing@76a6b60`), reads each
analysis's properties from its file: in the portal, it lists both prototypes by name. The old chart and
its figure editor, in `:chart` and `:chentity`, read `chart.lisp`, which no
analysis now has: each reading of it is guarded, so that they find nothing
rather than fail (`systems/abcd/seed.lisp:old-chart-file@76a6b60`), and the
chart shows no bars or figures until KLineChart
replaces it in steps 4 and 5. `portal.demo1` depends on `abcd/analysis`.

### Tests

A new test system, `seed.fin-chart.test`, in `test/`, loads `abcd/analysis`
and `portal.demo1`, which loads `abcd`'s branches. Its suite
`fc-analyses` has thirteen tests: both prototypes read as data, with their
figures and their 48 bars; the analyses found in their directory; the
template, an analysis without series or figures; an analysis read from its
file; a precision found in the series; a form that would run code refused
and not run; a figure written in place of its namesake, the file's
properties and comments kept; a new figure written after the last; figures
written in readable decimals and read back; figures removed; a figure at
another precision refused; and analyses that cannot be read refused, in
their terms. Tests that write work on an analysis in a fresh directory of
their own, which the fixture `with-analysis` deletes. `AGENTS.md` lists the
test system and how it is run.

Five mutants were run, redefined in the image and not in the source. Four
failed the tests meant for them: a figure always appended failed the tests
of writing in place and of removal; identifiers never matched failed the
tests of writing in place, of readable decimals and of refusal; the wrong
figure removed failed the test of removal; and figures written with the
reader's default floats failed the test of readable decimals. The fifth,
reading with the reader's default floats, failed nothing, as it should:
`exact-number` recovers a decimal read as a single float as surely as one
read as a double.

### Verification

Table: The test systems at `76a6b60`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 459 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 182 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 1 | All pass |
| `abcd` | `seed.fin-chart.test` | 40 | All pass |

The new sources give no warning; `systems/abcd/seed.lisp` gives the
warnings it gave before the step, the same ones.

### Files

Table: Files changed in step 3: the code at `76a6b60`, this Log at `262ff79`.

| File | Action | Description |
|---|---|---|
| `systems/abcd/analysis.lisp` | Created | The system `abcd/analysis`: analyses read and written through Philo |
| `systems/abcd/abcd.asd` | Modified | `abcd/analysis`, and `abcd`'s dependency on it |
| `systems/abcd/analyses/eurcad-proto/analysis.lisp`, `analyses/usdjpy-proto/analysis.lisp` | Created | The prototypes, as data |
| `systems/abcd/template/analysis.lisp` | Created | The template, as data |
| `systems/abcd/analyses/eurcad-proto/chart.lisp`, `analyses/usdjpy-proto/chart.lisp`, `template/chart.lisp`, `analysis-template.lisp` | Removed | The old files |
| `systems/abcd/sheet.lisp` | Modified | Analyses no longer loaded as code |
| `systems/abcd/seed.lisp` | Modified | The list of analyses read as data; the old chart's readings guarded |
| `portals/portal.demo1/portal.demo1.asd` | Modified | Its dependency on `abcd/analysis` |
| `test/seed.fin-chart.test.asd`, `package-fin-chart.lisp`, `helpers-fin-chart.lisp`, `test-analysis.lisp` | Created | The test system `seed.fin-chart.test` |
| `AGENTS.md` | Modified | The test system and how it is run |
| `doc/Log.FinChart.md` | Modified | This section and SEED-DRAFT-fin-chart-log-D5; the amendment's commits |

## Update 2026-12-17 — Step 4a: the compiler

Landed at `19b2142`: step 4a of SEED-0029, the first half of step 4: definitions compiled to
KLineChart's overlay templates, with the agreement tests in Node
(SEED-D132). Step 4 is done in two parts: 4a, the compiler, needing no
browser; 4b, KLineChart in the portal's client, the chart component, and
`abcd`'s chart.

### The compiler

`mod/seed.mod.fin-chart/compile.lisp:compile-figure@19b2142` is a generic
function
dispatched on the chart library; its method for `:klinechart` compiles a
definition, with Parenscript, into an overlay template: its name,
`seed-` and the definition's; a step for each anchor and one to finish, as
KLineChart counts them; its magnet, as KLineChart names magnets; its
parameters' defaults; its shapes function; and its `createPointFigures`.
`mod/seed.mod.fin-chart/compile.lisp:figure-templates-script@19b2142`
writes the helpers and the templates of any
definitions as one script, the same in any image, keeping the templates
by name in `seedFinChartTemplates`.

A template works in two stages. Its shapes function derives the figure's
shapes in data space from its points and parameters: each form of the
definition becomes a call of a helper that derives what the evaluator
derives for it — a segment, a level in value or in time with its label, a
parallel, a circle, a rectangle, text — once, or for each ratio of a
family (`mod/seed.mod.fin-chart/compile.lisp:compile-form@19b2142`). Its
`createPointFigures` then turns the shapes into KLineChart's
lines, circles, rectangles and text, through the chart's axes, placing
times and extending segments as SEED-DRAFT-fin-chart-log-D6 gives it; a
label shows its value in the series' precision, its ratio as a percentage
and its time as a date, `138.20 (61.8%)`. An overlay's parameters take the
template's defaults where it has none, and an overlay not yet given all
its anchors, while it is drawn, is a line through the points it has.

On the client a point is a time in milliseconds and a value as the decimal
it is, and a choice reaches it as the lowercase name of its keyword
(`mod/seed.mod.fin-chart/compile.lisp:client-parameter-value@19b2142`): what the client computes is drawn, and never
stored (SEED-DRAFT-fin-chart-log-D2).

### Tests

`seed.mod.fin-chart.test` gains the suite `fc-compile` — every preset has
a template, named for it, with its steps and magnet; the script is the
same each time it is made; a library without a compiler is refused; and
parameters reach the client as it takes them — and the slow suite
`fc-node-slow`, which `run-all-tests :skip-slow t` leaves out. Its test
writes two fixtures into `test/node/fixtures/`, which git ignores: the
script of the templates of the presets and of three definitions using what
the presets do not — a family of circles, one of rectangles, and levels
labelled with every part — and fifteen figures with the shapes the
evaluator derives for them, among them anchors in either order, times of
day, precisions of two, three and five places, and ratios beyond 100%. It
then runs `node --test templates.test.js`, ten tests written by hand, as
SEED-DRAFT-fin-chart-log-D7 gives them: every template derives the
evaluator's shapes; a time on a bar, between bars across a gap, and beyond
the bars; extensions to the edges of the pane, rightward, leftward and both;
a level in time the height of the pane; circles and rectangles; labels in
the series' precision; defaults; and a figure still being drawn. The tests
need Node, and no package from npm.

Run against five mutants of the helpers, swapped into the script in the
image, each failed the tests meant for it: levels interpolated from the
wrong anchor failed the agreement and the labels; times snapped to whole
bars, as KLineChart's own conversion snaps them, failed the placing between
bars; rays clipped only at the sides of the pane failed the extensions and
the level in time; defaults dropped failed the test of defaults; and ratios
shown as fractions failed the labels.

### Verification

Table: The add-ons' test systems at `19b2142`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 182 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 13, and 10 tests in Node | All pass |

The sources compile with no warning. No other system loads
`seed.mod.fin-chart` yet.

### Files

Table: Files changed in step 4a: the code at `19b2142`, this Log at `62b2325`.

| File | Action | Description |
|---|---|---|
| `mod/seed.mod.fin-chart/compile.lisp` | Created | The compiler, its helpers in Parenscript, and the script of templates |
| `mod/seed.mod.fin-chart/package.lisp`, `seed.mod.fin-chart.asd` | Modified | Parenscript used; the exports; the file |
| `mod/seed.mod.fin-chart/test/test-compile.lisp` | Created | The suites `fc-compile` and `fc-node-slow` |
| `mod/seed.mod.fin-chart/test/node/templates.test.js` | Created | The tests in Node |
| `mod/seed.mod.fin-chart/test/helpers.lisp`, `package.lisp`, `seed.mod.fin-chart.test.asd` | Modified | The suites, fixtures, Node's running and the runners; the matchers; JSON |
| `.gitignore` | Modified | The Node tests' fixtures |
| `doc/Log.FinChart.md` | Modified | This section and its decisions; step 3's commit |

## Update 2026-12-17 — Step 4b: KLineChart in the portal

Landed at `0ecc93b`: step 4b of SEED-0029, the second half of step 4: KLineChart in the portal's
client, the chart component, and `abcd`'s chart showing its analysis's
bars and saved figures (SEED-D138).

### KLineChart, pinned

KLineChart 10.1.1's UMD build is a library of `seed.mod.fin-chart`,
pinned by its SHA-256 digest at its versioned address on unpkg. The file
there was checked against the npm package: the tarball of klinecharts
10.1.1 matches the registry's sha512 integrity, and its
`dist/umd/klinecharts.min.js` is the file at the address, byte for byte.
It is Apache-2.0, and has no dependencies. The portal keeps it, as it keeps
its other libraries, at `ui-browser/static/klinecharts.min.js`, tracked.

### Client assets, declared and gathered

The add-on declares its client assets — KLineChart, and the scripts of its
templates and of its component — with
`platform/browser/pla.browser.common/common.lisp:declare-client-assets@0ecc93b`,
and the portal gathers them when it builds
its `ext.js`, as SEED-DRAFT-fin-chart-log-D8 gives it, answering SEED-O127.
`portal.demo1` now depends on `seed.mod.fin-chart`, and its `ext.js` is
rebuilt: before the change, a rebuild here reproduced the tracked file
exactly; after it, the file gains KLineChart and the add-on's scripts at
its end, and nothing else.

### The component

`seedChart`, in Parenscript
(`mod/seed.mod.fin-chart/client.lisp:chart-component-script@0ecc93b`),
registers itself with Alpine, as the editor
does. On its element's start it registers the compiled templates with
KLineChart, once for the page; makes a chart on its element; and asks the
branch its parameters name for its data, with `(:chart (0))`, through the
client's `fetchContact`, as the editor asks for its text. Given the reply,
as SEED-DRAFT-fin-chart-log-D9 gives it
(`mod/seed.mod.fin-chart/client.lisp:chart-data@0ecc93b`), it sets the chart's symbol,
period and data loader, which gives the bars once and then creates an
overlay for each figure, locked. When its element leaves the page, it
disposes of its chart.

### The rendering and the branch

`modulate2`'s case renders `:provision-chart`
(`modulate2/modulate2.lisp:generate-provisioned@0ecc93b`), as decided for now, as the
registered component: an element with `x-data` naming `seedChart`, the
system and branch of its value as its parameters, a height to draw in, and
its label as its accessible name. `modulate2` knows nothing of charts but
the component's name; the component is the add-on's.

`abcd`'s `:chart` branch is rewritten: its pane holds a `:provision-chart`
node labelled Chart, naming `abcd`'s chart branch; its banks are empty
until figures are drawn and edited (step 5); and it answers the chart's
request with `chart-data` for the analysis the list of analyses has
chosen, read as data (`systems/abcd/seed.lisp:chart-reply@0ecc93b`). Its old body — the dygraphs chart's data, read from
the old files with their dates rewritten into bar indices, and its handling
of the old client's figures — is gone with it; the client's dygraphs code,
and the old figure editor, `:chentity`, remain until steps 6 and 8.

### Tests

- `seed.modulate2.test` gains `render-provision-chart`: the component,
  its parameters, height and label, and no script.
- `seed.mod.fin-chart.test` gains the suite `fc-client`: KLineChart
  pinned; the add-on's assets declared; the component's script the same
  each time; a series' period, for days with weekends between them, hours,
  minutes, seconds, and a single bar; and a chart's data, as plists and as
  the JSON the branch's reply writes. Its slow suite now runs a second file
  in Node, `component.test.js`, of six tests: the component, against stubs
  of Alpine, KLineChart and the client's functions, registers itself;
  loads its data from the branch its parameters name; registers the
  templates once for any number of charts; asks nothing of a branch it is
  not given; sets the symbol, period and bars from a reply, then the
  figures, locked, and gives no bars beyond the series; and is disposed of
  once.
- `seed.fin-chart.test` gains the suite `fc-chart`, through the portal: the
  chart's pane holds the component naming abcd's chart branch; its request
  is answered with the chosen analysis — `eurcad-proto`'s 48 bars and two
  figures, `usdjpy-proto`'s bars and none; and the portal's client holds
  KLineChart as pinned and the add-on's scripts.

Run against six mutants, each failed the tests meant for it: templates
registered by every chart failed the test of registering once; figures
created before the bars, and figures left unlocked, failed the test of a
reply; every series taken as daily failed the test of periods; prices sent
in units, not decimals, failed the tests of a chart's data, in the add-on
and through the portal; and the chart showing the first analysis whatever
was chosen failed the test of following the choice.

### Verification

Table: The test systems at `0ecc93b`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 464 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 182 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 43, and 16 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 55 | All pass |

The new sources give no warning. Changing `pla.browser.common` recompiles
`pla.browser.maple`, whose warnings — an undefined `*misc-js*` where it is
compiled, unused variables, and Parenscript's `log` redefined — are the
same as a clean worktree at `19b2142` gives.

### The check in a browser

Done by the steward, who found the chart working as listed:

1. With the portal running, choose abcd, then EURCAD Proto in the list of
   analyses: the chart pane shows 48 daily candles, from 2011-12-06 to
   2012-02-14, its price axis to two places.
2. The trend line runs from the low of 2011-12-14, 377.68, to the high of
   2012-02-14, 509.56; the price retracement draws the same move and seven
   levels from 2011-12-14 to the right edge, labelled from `509.56 (0.0%)`
   at the top to `377.68 (100.0%)` at the foot, `428.06 (61.8%)` among
   them.
3. The figures are locked: dragging them moves nothing, while the chart
   still pans and zooms.
4. Choosing USDJPY Proto shows the same bars, and no figures.
5. Seed's keys reach the chart's pane as a stop, and KLineChart's own keys,
   from a listener on the whole document (SEED-O126), are noted for step 5.
6. No error is logged.

### Files

Table: Files changed in step 4b: the code at `0ecc93b`, this Log at `9c80171`.

| File | Action | Description |
|---|---|---|
| `mod/seed.mod.fin-chart/client.lisp` | Created | KLineChart pinned; a chart's data; the component; the add-on's client assets |
| `mod/seed.mod.fin-chart/package.lisp`, `seed.mod.fin-chart.asd` | Modified | The exports and imports; `pla.browser.common`; the file |
| `mod/seed.mod.fin-chart/test/test-client.lisp`, `test/node/component.test.js` | Created | The suite `fc-client`; the component's tests in Node |
| `mod/seed.mod.fin-chart/test/helpers.lisp`, `package.lisp`, `seed.mod.fin-chart.test.asd`, `test-compile.lisp` | Modified | The suite, the component's fixture and Node's second file; matchers; the file; the slow test's docstring |
| `platform/browser/pla.browser.common/common.lisp`, `package.lisp` | Modified | Add-ons' client assets, declared and gathered |
| `modulate2/modulate2.lisp` | Modified | `:provision-chart` rendered as the chart component |
| `test/test-modulate2.lisp` | Modified | `render-provision-chart` |
| `systems/abcd/seed.lisp` | Modified | The `:chart` branch: the component's pane, and the chart's data |
| `portals/portal.demo1/demo1.lisp`, `portal.demo1.asd` | Modified | Add-ons' assets gathered into `ext.js`; `seed.mod.fin-chart` |
| `portals/portal.demo1/ui-browser/static/klinecharts.min.js` | Created | KLineChart 10.1.1, as pinned |
| `portals/portal.demo1/ui-browser/build/ext.js` | Modified | KLineChart and the add-on's scripts joined |
| `test/test-chart.lisp` | Created | The suite `fc-chart` |
| `test/helpers-fin-chart.lisp`, `seed.fin-chart.test.asd` | Modified | The suite; the file |
| `doc/Log.FinChart.md` | Modified | This section and its decisions; step 4a's commit |

## Update 2026-12-17 — Step 4c: the blind view

Landed at `eb96f3f`: step 4c of SEED-0029, an analysis viewed blind, its dates and name
withheld, its data kept whole (SEED-D140; SEED-D134 as amended), before
step 5, so that what the chart reports is converted from its first draft.

### Counted time

`seed.app.fin-chart` counts a time among a series' bars, exactly:
`mod/seed.app.fin-chart/blind.lisp:time-count@eb96f3f` gives the last bar 0 and each bar before it one less, a time
between two bars the fraction of the way between their counts, and a time
beyond them a count by the first or last interval — a day, for a series of
one bar — so that weekends and sessions take no counts, and a count falls
where the chart places its time (SEED-DRAFT-fin-chart-log-D6).
`mod/seed.app.fin-chart/blind.lisp:count-time@eb96f3f` is its inverse,
exact. A count is sent to the chart as a
synthetic timestamp, a count's worth of days from a fixed origin,
2000-01-01, with `count-timestamp`, and converted back with
`timestamp-count`.

### The blind chart

An analysis whose properties say `:blind t` is viewed blind; any other
value but `nil` is refused. `mod/seed.mod.fin-chart/client.lisp:chart-data@eb96f3f`,
given `:blind`, sends no name,
every time of its bars and its figures' points as the synthetic timestamp
of its count, a period of a day, and, under `:blind`, the origin and unit
of the synthetic timestamps. A chart not viewed blind is sent nothing under
`:blind`. The component, given a reply with `:blind`, sets KLineChart's
formatter before its data, so that wherever the chart would write a date —
its time axis, crosshair, tooltip and overlays' labels — it writes the
count, whole, with a true minus sign before a count back from the last bar:
`−47`. Prices are shown as they are (SEED-O130).

The list of analyses shows a blind analysis by its place — Analysis 2 —
without its name or description.
`systems/abcd/analysis.lisp:analysis-time@eb96f3f`, in `abcd/analysis`,
converts a timestamp a blind analysis's chart reports back to the real time
it counts, to the nearest millisecond, ready for step 5's drafts; for an
analysis not viewed blind, a timestamp is its time.

`usdjpy-proto` is now viewed blind, and has a trend line over the same
move as `eurcad-proto`'s, so that the two prototypes show the same bars
sighted and blind. The code's references to the open question of shared
parameters now name it as numbered, SEED-O128.

### Tests

- `seed.app.fin-chart.test` gains the suite `fc-blind`: bars counted back
  from the last, a weekend taking no count; a time between bars, a third of
  the way through a weekend; times beyond the bars; a single bar counted by
  days; a series without bars refused; counts converted back exactly; and
  synthetic timestamps, a day apart and ending at the origin, converted
  back.
- `seed.mod.fin-chart.test` gains tests of a blind chart's data — no name,
  synthetic times for bars and points, the origin and unit — and of a
  sighted chart's, with nothing under `:blind`; and two tests in Node: a
  blind chart sets its formatter before its data and writes `−47`, `0` and
  `3`, rounding to whole counts, and a chart not viewed blind keeps the
  library's dates.
- `seed.fin-chart.test`: the prototypes, the second blind with its trend
  line; a `:blind` neither `t` nor `nil` refused; the chart of the blind
  prototype answered with no name, its last bar at the origin, and its
  figure; a blind analysis listed by its place; and a blind chart's times
  converted back to the anchors' own, among them a time beyond the bars.
  It also gains a test that the portal's tracked `ext.js` ends with the
  scripts the add-ons now declare: the component's change left it
  unbuilt, which nothing had caught, and the test failed until it was
  rebuilt.

Six mutants were run, each failing the tests meant for it: times counted
in days from the last bar, gaps and all, failed the tests of counting and
of a blind chart's data; counts converted back to the bar at or before
them failed the test of converting back; a blind chart sent its name failed
the tests of its data, in the add-on and through the portal; the formatter
set after the data failed its test in Node; a blind analysis listed by its
name failed the test of the list and the others of the blind prototype; and
a blind chart's timestamps taken as real times failed the test of
converting them back.

### Verification

Table: The test systems at `eb96f3f`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 464 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 208 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 52, and 18 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 66 | All pass |

The new sources give no warning.

### The check in a browser

For the steward:

1. In the list of analyses, the first prototype is listed as EURCAD Proto,
   the second as Analysis 2, with no description.
2. Analysis 2's chart shows the same 48 candles as EURCAD Proto's, with no
   gaps for weekends, and its time axis, crosshair and tooltip show counts
   — `−47` at the first bar, `0` at the last — never a date; no ticker or
   name appears.
3. Its trend line runs from the bar counted `−41`, the low of 377.68, to
   the last bar, `0`, at 509.56, and on past the right edge; the prices on
   the axis are as in EURCAD Proto.
4. EURCAD Proto's chart still shows dates, as before.
5. No error is logged.

### Files

Table: Files changed in step 4c: the code at `eb96f3f`, this Log at `beff5c5`.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.fin-chart/blind.lisp` | Created | Counted time: counts of bars, their inverse, and synthetic timestamps |
| `mod/seed.app.fin-chart/package.lisp`, `seed.app.fin-chart.asd`, `definition.lisp` | Modified | The exports; the file; SEED-O128 named as numbered |
| `mod/seed.app.fin-chart/test/test-blind.lisp` | Created | The suite `fc-blind` |
| `mod/seed.app.fin-chart/test/helpers.lisp`, `seed.app.fin-chart.test.asd` | Modified | The suite; the file |
| `mod/seed.mod.fin-chart/client.lisp`, `package.lisp` | Modified | A blind chart's data; the component's formatter of counts; the imports |
| `mod/seed.mod.fin-chart/test/test-client.lisp`, `test/node/component.test.js` | Modified | Blind and sighted data; the formatter in Node |
| `systems/abcd/analysis.lisp` | Modified | `:blind` read and checked; `analysis-time` |
| `systems/abcd/seed.lisp` | Modified | A blind analysis listed by its place; its chart sent blind |
| `systems/abcd/analyses/usdjpy-proto/analysis.lisp` | Modified | Viewed blind, with a trend line |
| `portals/portal.demo1/ui-browser/build/ext.js` | Modified | The component's formatter, rebuilt |
| `test/test-analysis.lisp`, `test/test-chart.lisp` | Modified | The blind prototype; the list, the reply and the conversion back; `ext.js` current |
| `doc/Log.FinChart.md` | Modified | This section; step 4b's commits |

## Update 2026-12-18 — Step 5: the properties form

Landed at `d62a473`, with the fix of the pane's size at `33378a2`: step 5
of SEED-0029, the steps swapped (SEED-0029's Roadmap): the
properties form derived from each figure (SEED-D137), the list of figures
that selects the one it edits, the figure collection's drafts with
envelopes naming their record (SEED-D136, as amended), and Save, which
writes the selected figure alone (SEED-D141). `:chentity`'s old form is
replaced.

### The form

`seed.mod.fin-chart` derives a figure's form from its definition, in a new
file, `form.lisp`: `mod/seed.mod.fin-chart/form.lisp:figure-collection@d62a473`
is the `:figure` collection, whose
record is the figure's identifier, of each anchor's time and value, named
as `:a-time` and `:a-value` and labelled `A: time` and `A: value` — or
`Time` and `Value` for a single anchor, as a note's — then each
parameter: a choice chosen among its options, ratios a list field of
percentages that can be extended and reduced, and text entered. Times and
values are required; a time is text specialized as a `:time`, a value a
`:float`. A blind analysis's times are presented as counts, `:float`s
labelled `A: bar`. `mod/seed.mod.fin-chart/form.lisp:submitted-figure@d62a473`
is its inverse: it reads a
submission back into a figure, checked against its definition, or gives
the errors of the fields it cannot read. What is presented, and what is
read back, follows SEED-DRAFT-fin-chart-log-D10. `seed.app.fin-chart`
gains exact text for decimals, `units-text` and `decimal-text`, and
exports `parse-decimal` and `to-units`.

### The figures' branch

`abcd`'s `:chentity` branch now shows the figures of the analysis the list
of analyses has chosen, in `modulate2`: a row for each, its identifier and
type, as `f1, trend line`, with a control selecting it, a mark of unsaved
changes if it has drafts, and `editing` for the one selected; and the
selected figure's form (`systems/abcd/seed.lisp:figures-view@d62a473`),
with Save, which submits it, and Discard changes.
Until a figure is selected, the pane says so, and its view declares no
fields. The envelope keeps the form's drafts; selecting another figure
keeps them, and selecting the figure again shows them (SEED-D141). Save
(`systems/abcd/seed.lisp:figures-save@d62a473`) checks the submission against the form, reads it back, writes the figure
into the analysis's file through Philo, and clears its drafts; errors are
reported on their fields, and the submitted values kept. A blind
analysis's counts are converted back to its times. JSON that is not an
envelope, such as the size the pane reports when it starts, is read as a
plist, as the CMS reads it; the first version of the branch left it text,
which the steward's check in a browser found signalling, and stalling the
panes' requests, until `33378a2` added the stage. Leaving an analysis
discards its figures' drafts and selection
(SEED-DRAFT-fin-chart-log-D11). The branch finds analyses in
`abcd.analysis:*analyses-directory*`, as the list of analyses now does,
rather than a path of its own, so that a test can give it analyses of
its own. The old form's code — the macros editing `fx` paths, the loading
of old chart files, and the reading of figures as bar indices — is gone.

The chart does not yet draw drafts: a draft made in the form is sent
without refreshing the page, so the chart shows a figure as it is saved
until step 6, which reports drags as drafts of these fields and draws
them.

### What the form asked of `modulate2`

For the form ontology's checkpoint (SEED-0028, SEED-O123), the form asked
three things of `modulate2`, none of its classes:

- **Records named by envelopes** (SEED-D136, as amended): every collection
  with a record names it in its markup, as `data-seed-record`, written as
  a navigation key is; the client's envelope names the record of the
  collection whose fields it carries, for a draft, a submission or a list
  edit; and `modulate2/modulate2.lisp:merge-drafts@d62a473` refuses a draft, a submitted field or a list
  edit whose field is of another record, so that nothing the envelope
  carries is stored. An envelope naming no record is checked as before.
  The CMS's and the wiki's envelopes now name their records too, which
  closes a flaw: drafts typed into an article's form left open in one tab
  were stored against whatever article another tab had opened since.
- **Floats and times validated** (SEED-D137;
  SEED-DRAFT-fin-chart-log-D12): a field whose IS is `:float` must hold a
  number in decimal, and one specialized as a `:time` a time in ISO 8601
  (`modulate2/modulate2.lisp:validate-submission@d62a473`).
- **Options for a choice** (SEED-DRAFT-fin-chart-log-D12): an
  `(:options …)` sub-form of BY, which its rendering already read but its
  parsing dropped.

### Tests

- `seed.modulate2.test`: a collection naming its record in its markup —
  a position, a keyword, a string, inherited by a nested collection, and
  none without one; drafts of the record the envelope names stored, and of
  another refused with all the envelope carries, as are a submission and a
  list edit of another record, and a record that is not text; floats and
  times validated, with the dates the calendar lacks refused; and a
  choice's options kept and rendered, its value selected.
- `seed.client.test`: in jsdom, a field's draft, a submission and a list
  edit name their collection's record, and a field in no collection with a
  record names none.
- `seed.app.fin-chart.test`: decimals written as exact text, and read back.
- `seed.mod.fin-chart.test` gains the suite `fc-form`: the form derived
  from a trend line, a price retracement, a note and a channel — names,
  labels, characters, options, ratios, and values presented with all their
  places; counts presented in a blind view; a submission read back, a
  blind count to its time past a weekend; fields presented and not edited
  keeping a figure's own, a count rounded to two places moving no anchor;
  a family without ratios; errors on the fields that cannot be read back;
  and the form validated by what it declares.
- `seed.fin-chart.test` gains the suite `fc-figures`, over analyses in a
  directory of each test's own: the figures listed, none edited until
  selected; the pane's report of its size answered; a figure's form, its record named; drafts kept for the
  selected figure, refused for another and when none is selected; a figure
  left for another keeping its drafts; Save writing the selected figure
  alone, keeping the other's drafts and the file's comments; a Save that
  cannot be read writing nothing and marking its fields; a Save of a
  figure not selected refused; a blind figure's counts saved as its times;
  Discard clearing drafts; and another analysis chosen discarding drafts
  and selection. The helpers of sessions move from `test-chart.lisp` to the
  helpers file, which both suites share.

Ten mutants were run, each failing the tests meant for it: drafts checked
against no record the envelope names failed the tests of records refused,
in `modulate2` and through `abcd`; a collection naming no record failed
the tests of its markup and of the figure's form; floats unchecked, and
times unchecked, each failed its test of validation and the form's; a
choice's options dropped failed the tests of options, in `modulate2` and
in the form; counts presented unrounded failed the test of a blind form;
every presented field read back as though edited failed the test of
fields kept, and of a note's text, which is not trimmed; a Save leaving
its drafts failed the tests of Save and Discard; drafts kept across
analyses failed the test of choosing another; and, in the client, an
envelope naming no record failed its three tests in jsdom.

### Verification

Table: The test systems at `33378a2`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 514 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 82 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 87, and 18 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 114 | All pass |

The new sources give no warning. The portal's `int.js` is rebuilt.

### The check in a browser

For the steward, after a restart, so that the rebuilt `int.js` is served:

1. With EURCAD Proto chosen, the figures' pane lists `f1, trend line` and
   `f2, price retracement`, each with a select control, and says to select
   a figure.
2. Selecting `f2` shows `Editing f2, price retracement` and its form:
   A: time `2011-12-14`, A: value `377.68`, B: time `2012-02-14`, B: value
   `509.56`, and Levels (%) from 0 to 100, with Save and Discard changes;
   `f2` is marked `editing`.
3. Changing B: value to `500.00`, removing the level 78.6, then selecting
   `f1`: `f2` is marked as having unsaved changes; selecting `f2` again
   shows `500.00` and the levels without 78.6.
4. Save: the chart, refreshed, draws the retracement to 500.00 without the
   78.6 level, and the mark of unsaved changes is gone; the analysis's
   file holds the change. Revert it after, by the form or with git: the
   steward's check of `d62a473` saved its change, which `c01db1f`
   restored.
5. B: time set to `2012-02-30` and Save: the field shows its error in
   red, and nothing is written; Discard changes restores the stored
   values.
6. With Analysis 2 chosen, `f1`'s form shows counts, `-41` and `0`, and no
   date; setting A: bar to `-40` and saving moves the trend line's start
   one bar right on the chart. Revert it after.
7. No error is logged, in the browser or on the server, as each pane
   reports its size when it starts.

### Files

Table: Files changed in step 5: the code at `d62a473` and `33378a2`, this
Log at `37bd832` and `33378a2`.

| File | Action | Description |
|---|---|---|
| `mod/seed.mod.fin-chart/form.lisp` | Created | The form derived from a figure, and the figure a submission gives back |
| `mod/seed.mod.fin-chart/package.lisp`, `seed.mod.fin-chart.asd` | Modified | The form's exports and imports; the file |
| `mod/seed.mod.fin-chart/test/test-form.lisp` | Created | The suite `fc-form` |
| `mod/seed.mod.fin-chart/test/helpers.lisp`, `package.lisp`, `seed.mod.fin-chart.test.asd` | Modified | The suite; an import; the file |
| `mod/seed.app.fin-chart/number.lisp`, `package.lisp` | Modified | Decimals as exact text; the exports |
| `mod/seed.app.fin-chart/test/test-figures.lisp` | Modified | Decimals as exact text |
| `modulate2/modulate2.lisp` | Modified | Records in markup and envelopes; floats and times validated; a choice's options |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | Envelopes naming their collection's record |
| `portals/portal.demo1/ui-browser/build/int.js` | Modified | The client, rebuilt |
| `systems/abcd/seed.lisp` | Modified | The figures' branch; the old form removed; analyses found in `*analyses-directory*` |
| `test/test-figures.lisp` | Created | The suite `fc-figures` |
| `test/helpers-fin-chart.lisp`, `package-fin-chart.lisp`, `seed.fin-chart.test.asd`, `test-chart.lisp` | Modified | The suite, analyses of a test's own, sessions and envelopes; an import; the file; helpers moved |
| `test/test-collections.lisp`, `test-lists.lisp`, `helpers-m2.lisp` | Modified | Records, validation and options; envelopes naming a record |
| `test/client/client.test.js` | Modified | Envelopes naming records, in jsdom |
| `systems/abcd/analyses/eurcad-proto/analysis.lisp` | Modified, then restored | A save from the check in a browser, committed at `d62a473` and restored at `c01db1f` |
| `doc/Plan.FinChart.md` | Modified | SEED-D136's amendment: every collection with a record names it |
| `doc/Log.FinChart.md` | Modified | This section and its decisions |

## Update 2026-12-18 — Step 6a: editing on the chart

Landed at `85b9a17`: step 6a of SEED-0029, figures selected, dragged, drawn and removed on the
chart, reported to the figures' form (SEED-D136, SEED-D142), with
KLineChart's hotkeys disabled (SEED-D143).

### The chart, editable

The chart's reply names the view editing its figures, the figures'
branch, and the figure it has selected
(SEED-DRAFT-fin-chart-log-D13); each figure carries the names of its
form's fields for each point. A chart so answered unlocks its figures:

- **Selection:** a figure pressed is selected for its form, unless it is
  already, through the client's queue, so that a figure dragged before it
  was selected is selected before its drafts are checked (SEED-D142).
- **Dragging:** when a drag ends, the chart
  (`mod/seed.mod.fin-chart/client.lisp:+chart-component+@85b9a17`) drafts the time and value of
  each anchor the drag moved, as the form presents them — ISO 8601 text,
  or a count to two places in a blind view, and the value with all the
  places of its precision — naming the figure as their record
  (SEED-DRAFT-fin-chart-log-D15). KLineChart's magnet places the points.
- **Drawing:** a control in the chart's primary control bank for each
  preset runs the chart's operation `chart:draw`, in the client
  (SEED-DRAFT-fin-chart-log-D14), which puts the chart into drawing a
  figure of it; when the drawing ends, the figure is sent to be created.
- **Reloading:** after each report, the chart reloads the figures' view
  alone, so that the form shows what was done and the chart keeps its
  scroll and zoom; after a figure is created, it shows its figures
  afresh, without reloading its bars.
- **Keys and right-clicks:** KLineChart's hotkeys are disabled when the
  chart starts, and its removal of a figure on a right-click is prevented,
  since the file would keep it.

The `:chart` branch (`systems/abcd/seed.lisp:drafted-figures@85b9a17`)
draws each figure as its drafts in the figures' form
leave it, for the analysis they were made in, so that a figure dragged,
or edited in the form, and left for another is drawn where it was left
(SEED-D141); a figure whose drafts cannot be read is drawn as stored. A
draft typed into the form refreshes nothing, so the chart draws it at
its next reload.

### Creating and removing figures

The figures' branch gains two actions, written at once (SEED-D136).
`create` (`systems/abcd/seed.lisp:figures-create@85b9a17`) reads a figure
drawn on the chart — its preset's template and
its anchors as the form presents them — with
`mod/seed.mod.fin-chart/form.lisp:new-figure@85b9a17`, gives it the next identifier, writes it with its
preset's defaults, and selects it. `remove` (`systems/abcd/seed.lisp:figures-remove@85b9a17`), from Remove
figure in the selected figure's form, clears the figure's drafts, removes it from the
file, and selects none. Creating a figure without a pointer is left open
(SEED-O131).

### What the chart asked of `modulate2` and the client

- **Controls running operations** (SEED-DRAFT-fin-chart-log-D14):
  `modulate2/modulate2.lisp:make-control@85b9a17`'s `:operation`, rendered as `data-seed-operation` and
  `data-seed-arguments`, which the client runs from its library of
  handlers with `seed-run-operation`, posting nothing.
- **Another branch's drafts**:
  `modulate2/modulate2.lisp:branch-drafts@85b9a17`, for a branch that draws
  what another's view declares.
- **A view reloaded alone**: the client's
  `platform/browser/pla.browser.maple/maple.lisp:seed-reload-view@85b9a17`
  (SEED-DRAFT-fin-chart-log-D13).

### Tests

- `seed.modulate2.test`: a control running an operation, rendered with
  its name and arguments and no action; and another branch's drafts read
  from the session.
- `seed.client.test`: in jsdom, a control naming an operation runs it with
  its arguments and posts nothing; one the client lacks is reported; and
  a view is reloaded alone, or the page when the view is not on it.
- `seed.mod.fin-chart.test`: a figure sent with its fields; a chart
  editable only when its reply names an editing view; a control for each
  preset running the chart's drawing; a figure drawn read from what the
  chart presents, dates and counts, and refused when it cannot be read;
  and, in Node, KLineChart's hotkeys disabled, figures unlocked and a
  right-click removing none, a figure pressed selected once with the
  form's view reloaded, a drag sending its selection and then drafts of
  the anchors it moved alone, as the form presents them, a drag moving
  nothing sending nothing, counts drafted in a blind view, a preset's
  operation drawing on the chart in its pane and the figure drawn sent to
  be created and shown afresh, and a chart not editable drawing nothing.
- `seed.fin-chart.test`: the chart's control bank holding a control for
  each preset; the chart naming the view editing its figures, and the
  figure selected; the chart drawing figures as their drafts leave them,
  and as stored when their drafts cannot be read; a figure drawn created
  at once, with the next identifier, and selected, and in a blind view at
  its counts' times; a figure drawn that cannot be read not created; and
  the selected figure removed at once with its drafts, and another not.

Thirteen mutants were run, each failing the tests meant for it: the
chart drawing figures as stored, whatever their drafts; its reply naming
no editing view; every new figure given the identifier f1; a control's
operation without its arguments, in `modulate2` and in the chart's bank;
a figure drawn in a blind view read as dates; removal leaving the
figure's drafts, which failed the tests of Save and Discard too; in the
component, every anchor drafted whether moved or not, drafts sent before
the selection, a right-click's removal left to KLineChart, its hotkeys
left on, times drafted as JavaScript writes them, and the editing view not
reloaded after a report; and, in the client, a view reloaded by reloading
the page.

### Verification

Table: The test systems at `85b9a17`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 520 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 85 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 106, and 26 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 137 | All pass |

The new sources give no warning. The portal's `int.js` and `ext.js` are
rebuilt.

### The check in a browser

For the steward, after a restart; the checks change the prototypes'
files, which `git restore systems/abcd/analyses/` puts back after:

1. EURCAD Proto's chart pane has five controls in its bank: Channel, Note,
   Price retracement, Time retracement and Trend line.
2. With the page anywhere, `Shift+=`, `Shift+-`, `Shift+←` and `Shift+→`
   neither zoom nor scroll the chart; the mouse wheel and dragging the
   background still do.
3. Zoom in, then click the trend line: the figures' pane shows `Editing
   f1, trend line`, and the chart keeps its zoom.
4. Drag the trend line's second point to another bar: the form shows its
   new B: time and B: value, to two places, and the chart does not
   reload.
5. Drag the retracement, not yet selected, by its body: the form changes
   to `f2`, with its moved anchors. Select `f1` in the list: the page
   refreshes, the retracement is still drawn where it was left, and it is
   marked as having unsaved changes.
6. Right-click a figure: nothing is removed.
7. Choose Trend line in the bank, and click two places on the chart: the
   new trend line stays, the form shows `Editing f3, trend line`, and the
   analysis's file holds `f3`.
8. Remove figure, in `f3`'s form: it leaves the chart, the list and the
   file.
9. In Analysis 2, drag a point: its form shows counts, not dates.
10. No error is logged, in the browser or on the server.

### Files

Table: Files changed in step 6a: the code at `85b9a17`, this Log at
`7a65dd9`.

| File | Action | Description |
|---|---|---|
| `mod/seed.mod.fin-chart/client.lisp` | Modified | Figures' fields and the editing view in the chart's data; the preset controls; the component, editable |
| `mod/seed.mod.fin-chart/form.lisp` | Modified | `new-figure`; `preset-label` |
| `mod/seed.mod.fin-chart/package.lisp`, `seed.mod.fin-chart.asd` | Modified | Exports and imports; the form before the client |
| `mod/seed.mod.fin-chart/test/test-client.lisp`, `test-form.lisp`, `test/node/component.test.js` | Modified | The chart's data and controls; figures drawn; the component, editable, in Node |
| `modulate2/modulate2.lisp`, `package.lisp` | Modified | Controls running operations; `branch-drafts` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | `seed-run-operation`, `seed-reload-view` |
| `portals/portal.demo1/ui-browser/build/int.js`, `ext.js` | Modified | The client and the add-ons' scripts, rebuilt |
| `systems/abcd/seed.lisp` | Modified | The chart's bank, drafted figures and editing view; `create`, `remove` and Remove figure |
| `test/test-chart.lisp`, `test-figures.lisp` | Modified | The bank, the editing view, drafted figures; creation and removal |
| `test/test-modulate2.lisp`, `test-collections.lisp` | Modified | Controls running operations; another branch's drafts |
| `test/client/client.test.js`, `test/helpers-client.lisp` | Modified | Operations and views reloaded, in jsdom; the fixture of a control running an operation |
| `doc/Log.FinChart.md` | Modified | This section and its decisions |

## Update 2026-12-18 — Step 6b: the chart's keys

Landed at `f03c0b9`: step 6b of SEED-0029, the chart's mode in the keymapping architecture,
entered by engaging the chart, and an add-on's modes carried by the
page's manifest (SEED-D143).

### The chart's mode

`seed.mod.fin-chart` defines the mode
`mod/seed.mod.fin-chart/keys.lisp:chart@f03c0b9`
(SEED-DRAFT-fin-chart-log-D16): Left and Right pan, Up and Down zoom,
Shift with Left or Right chooses a preset, Enter draws it, Shift with
Space removes the selected figure, and Escape cancels a drawing or
leaves. The chart registers the operations in the client's library of
handlers when it starts, each acting on the chart at the point, or in the
pane of the control that runs it, and announces what it chose, drew and
removed. An editable chart's reply carries its presets, each its
template's name and label, for the mode to choose among. The chart's
component names its mode, as its `keymode`, and announces it when it is
entered.

### Widget modes

The client's engagement of a stop enters the mode the widget there names,
if the manifest has it, and tells the widget; the point leaving the
widget, or the universal command leaving every mode, leaves it
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-enter-widget-mode@f03c0b9`,
`platform/browser/pla.browser.maple/maple.lisp:seed-nav-leave-widget-mode@f03c0b9`).

### The page's manifest

`platform/browser/pla.browser.common/common.lisp:declare-client-assets@f03c0b9`
takes `:keymodes`, and the page's manifest
(`platform/browser/pla.browser.maple/maple.lisp:browser-keys-json@f03c0b9`)
carries the modes of the add-ons loaded after the standard ones, the
chart's among them, with their combos
(SEED-DRAFT-fin-chart-log-D17). The portal's page is rebuilt, its
manifest gaining the chart's mode alone, and the test of its being
current moves to `seed.fin-chart.test`; `seed.client.test`, which loads no
add-on, keeps its test of the manifest a fresh page carries.

### Tests

- `seed.mod.fin-chart.test`: the chart's mode binding its operations, on
  the keyboard removal on Shift with Space; the add-on declaring its mode
  with its client assets; an editable chart sent its presets, and a chart
  not editable none; and, in Node, the chart naming its mode and
  announcing it, the arrows panning by three bars and zooming, presets
  chosen in turn and wrapping, each announced, and the chosen one drawn,
  a preset drawn from its control becoming the one chosen, Escape
  cancelling a drawing and else leaving the mode, the selected figure
  removed at once and the chart's figures shown afresh, and nothing
  removed, with an announcement, when none is selected. The step's own
  fault — a template given to the chart's drawing, but not among its
  presets, drawn as the chosen preset — was caught by step 6a's test.
- `seed.client.test`: in jsdom, engaging a widget that names a mode
  entering it and telling the widget, and the point leaving the widget
  leaving the mode; and a widget naming a mode the manifest lacks
  entering none. Its test of the tracked page moves.
- `seed.fin-chart.test`: the portal's page being the page the current
  sources build, its manifest carrying the chart's mode; it failed
  against the page before the rebuild.

Ten mutants were run, each failing the tests meant for it: the add-ons'
modes left out of the manifest; an editable chart sent no presets;
removal bound to Space alone, which failed the test of the mode and of
the page; in the component, panning one way only, presets chosen without
wrapping, Escape leaving a drawing under way, a preset's control drawing
the chosen preset rather than its own, and the chart naming another mode;
and, in the client, engaging entering no widget's mode, and the point
leaving a widget leaving its mode on.

### Verification

Table: The test systems at `f03c0b9`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 520 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 117, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 139 | All pass |

The new sources give no warning. The portal's `index.html`, `int.js` and
`ext.js` are rebuilt.

### The check in a browser

For the steward, after a restart, with a screen reader's announcements
or the page's live region in view; the checks change the prototypes'
files, which `git restore systems/abcd/analyses/` puts back after:

1. Move the point to the chart and press Enter: "Chart: the arrows pan
   and zoom; Escape leaves" is announced.
2. Left and Right pan the bars, Up and Down zoom; the point stays on the
   chart, and nothing else on the page moves.
3. Shift with Right, then Right again: "Channel", "Note" and so on are
   announced in turn, wrapping at the end.
4. Enter: "Drawing a …: place its anchors on the chart" is announced;
   Escape cancels it, and "Drawing cancelled." is announced. Enter again,
   and click its anchors: the figure is created and selected, as in step
   6a.
5. With a figure selected, Shift with Space: it is removed from the chart,
   the list and the file, and "Removed …" is announced; with none
   selected, "No figure is selected."
6. Escape, with no drawing: "Left the chart."; the arrows move the point
   through the pane again. Engaging the chart and moving the point off it
   with the mouse leaves its mode too.
7. A preset chosen from the chart's bank and then Shift with Right in the
   chart's mode announces the preset after it.
8. No error is logged, in the browser or on the server.

### Files

Table: Files changed in step 6b: the code at `f03c0b9`, this Log at
`2e051da`.

| File | Action | Description |
|---|---|---|
| `mod/seed.mod.fin-chart/keys.lisp` | Created | The chart's mode |
| `mod/seed.mod.fin-chart/client.lisp` | Modified | The presets in an editable chart's data; the mode declared; the component's mode and operations |
| `mod/seed.mod.fin-chart/seed.mod.fin-chart.asd` | Modified | `seed.keys`; the file |
| `mod/seed.mod.fin-chart/test/test-client.lisp`, `test/node/component.test.js` | Modified | The mode, its declaration and the presets; the operations, in Node |
| `platform/browser/pla.browser.common/common.lisp`, `package.lisp` | Modified | `:keymodes` among an add-on's client assets |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | The add-ons' modes in the manifest; widget modes |
| `portals/portal.demo1/ui-browser/index.html`, `build/int.js`, `build/ext.js` | Modified | The page, the client and the add-ons' scripts, rebuilt |
| `test/test-chart.lisp` | Modified | The portal's page current |
| `test/test-client.lisp`, `helpers-client.lisp`, `client/client.test.js` | Modified | The tracked page's test moved; the fixture of a chart's widget; widget modes, in jsdom |
| `doc/Log.FinChart.md` | Modified | This section and its decisions; step 6a's commits |

## Update 2026-12-19 — Step 7: the list of analyses

Landed at `a9d3b7d`: step 7 of SEED-0029, `abcd`'s list of analyses, and the creation of an
analysis, as `modulate2` forms (SEED-D139).

### The list

The `:nav` branch (`systems/abcd/seed.lisp:analysis-list@a9d3b7d`) shows a
row for each analysis, in the order of their
directories: its name and description, or, viewed blind, Analysis and its
place, with nothing of its name, its description or its directory's name
(SEED-D140); the analysis shown marked as showing, and each other with a
control showing it. An analysis is named to the page by its record, a
digest of its directory's name
(`systems/abcd/analysis.lisp:analysis-record@a9d3b7d`;
SEED-DRAFT-fin-chart-log-D18): the
session keeps the record of the analysis shown, which the chart and the
figures' pane follow, and a record no analysis has is refused. Rows
holding controls are keyed by their records in the navigation
projection; a list holding one control alone collapses into it, as the
projection collapses any such group.

### Creating an analysis

New analysis, in the list's control bank, opens the form creating one: a
collection of its required name, its description, and whether it is
viewed blind, with Create and Cancel. Create checks the form, creates the
analysis as data (`systems/abcd/analysis.lisp:create-analysis@a9d3b7d`;
SEED-DRAFT-fin-chart-log-D19), shows it, and closes
the form; a name left blank marks the field and creates nothing. The
template is now plain data, and quickproject's templates are no longer
used to create analyses. The branch reads the pane's report of its size,
as the figures' does.

The old list's code — its old-grammar rows, the positional choice, the
creation through quickproject — is gone; `buttonize-calling`, which only
the old list and the old figure editor used, is left for step 8.

### The prototype restored

The prototype `eurcad-proto` held the figures the steward's check of step
6b drew and moved, committed at `f03c0b9`, which the tests of the
prototypes found; its file is restored to its form at `c01db1f`.

### Tests

- `seed.fin-chart.test`: in `fc-analyses`, an analysis named by a digest,
  stable, apart from the others', and found by it; a new analysis's
  directory named from its name; and an analysis created as data, its
  name holding quotes and parentheses kept as text, numbered when its
  directory is taken, viewed blind when asked, and refused without a
  name. The new suite `fc-nav`: analyses listed by name and blind ones by
  place, nothing of a blind one's names on the page, its control carrying
  its record; rows keyed by records; the analysis shown marked, the first
  by default; an analysis chosen by its record, the chart following, and
  an unknown record refused; the form opened and closed; an analysis
  created, written, shown and listed by its place when blind; one without
  a name not created, its field marked; and the pane's report of its size
  answered. The test of a blind analysis listed by its place moves from
  `fc-chart` to `fc-nav`, and the helper choosing an analysis chooses it
  by its record.

Six mutants were run, each failing the tests meant for it: an analysis
named to the page by its directory's name; a blind analysis listed by its
name; a new analysis's directory taking a name already taken; a name
written into the file as unquoted text; a created analysis not shown; and
the choice ignored, the first analysis always shown, which failed the
chart's test of following the choice too.

### Verification

Table: The test systems at `a9d3b7d`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 520 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 117, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 177 | All pass |

The new sources give no warning; the old list's two are gone with it.

### The check in a browser

For the steward, after a restart; creating an analysis adds a directory
under `systems/abcd/analyses/`, to be deleted after, and the prototypes'
files should be left as they are, or restored with `git restore
systems/abcd/analyses/`:

1. The list shows EURCAD Proto, marked as showing, and Analysis 2, with a
   show control; nothing on the page, its source included, says USDJPY.
2. Show Analysis 2: the page refreshes, and the chart and the figures'
   pane show the blind analysis.
3. New analysis, in the list's bank: the form opens, with Name,
   Description and Viewed blind. Create with no name: the field shows its
   error. Cancel closes the form.
4. New analysis again, named `Gold "spot"`, viewed blind: it is created,
   shown, listed by its place, and its directory, `gold-spot`, holds its
   file with its name as written. The chart shows no bars, since it has no
   series.
5. No error is logged, in the browser or on the server.

### Files

Table: Files changed in step 7: the code at `a9d3b7d`, this Log at
`1001868`.

| File | Action | Description |
|---|---|---|
| `systems/abcd/analysis.lisp` | Modified | `analysis-record`, `find-analysis-directory`, `analysis-slug`, `create-analysis` |
| `systems/abcd/abcd.asd` | Modified | `abcd/analysis` depends on `ironclad` and `babel` |
| `systems/abcd/template/analysis.lisp` | Modified | Plain data, its name empty |
| `systems/abcd/seed.lisp` | Modified | The list of analyses and the form creating one; the analysis shown by its record |
| `systems/abcd/analyses/eurcad-proto/analysis.lisp` | Restored | To its form at `c01db1f` |
| `test/test-nav.lisp` | Created | The suite `fc-nav` |
| `test/test-analysis.lisp` | Modified | Records, directories' names, and creation |
| `test/test-chart.lisp`, `helpers-fin-chart.lisp`, `seed.fin-chart.test.asd` | Modified | A test moved; the suite, the list's helpers, analyses chosen by record; the file |
| `doc/Log.FinChart.md` | Modified | This section and its decisions; step 6b's commits |

## Update 2026-12-19 — Step 8: retirement, and what the checkpoint asks

Landed at `91a75b4`: step 8 of SEED-0029, the last, what remained of `abcd`'s old chart
retired, a checklist in a browser of the whole of charting, and the
answers to the questions the form ontology's checkpoint asks of this Log
(SEED-0028, SEED-O123), after which that Plan's step C begins.

### Retirement

`abcd` (`systems/abcd/abcd.asd:abcd@91a75b4`) no longer depends on
`app.chart`, nor on `cl-csv`, whose reading of
series is `seed.app.fin-chart`'s (SEED-D139). Its chart's pane takes the
role its other panes do, `pro-form`, in place of `pro-chart`, which
furnished it with the dygraphs chart's wiring — its interaction modes, its
link to the old figure editor's pane, and its drawing and retracing
methods. `sheet.lisp` loses its chart styles and the old figure editor's
templates, built with `app.chart`, and the packages their imports of
`app.chart`, `cl-csv` and the old chart's classes and roles, with
`buttonize-calling`, which nothing used. The conversion of dates into bar
indices went with the old figure editor, in step 5. The client's candle
plotter and its interactors, and the old `modulate`'s `uich-candle` and
`pro-chart`, stay for the chart template, `template.charts`, which uses
them, until it is retired with `app.chart`.

The analysis `gold-spot`, which the steward's check of step 7 created and
`a9d3b7d` committed, is removed, as the checklist asked.

### What the checkpoint asks

SEED-O123 asks what charting added to IS, AS and BY, whether anchors
needed a modality, whether derived geometry became a pass, how the chart
and its form shared one tree, whether `:provision-chart`'s renderer
strained the `case` on modalities, and which of these widened the class.

- **IS.** A specializer for times, `(:is :- :time)`, text that is a time
  in ISO 8601, and the validation of fields whose IS is `:float` or a
  `:time`, beside that of `:integer`s (SEED-D137;
  SEED-DRAFT-fin-chart-log-D12). `modulate2` recognises times itself,
  having no time library beneath it, and a branch reads the values it
  accepts with its own readers, so that validation is two stages: the
  form's declaration, then the domain's reading, whose errors are reported
  on the same fields. IS was consulted in validation alone: every field
  renders as text, a date or a number as much as a name, and a blind
  view's times are declared `:float`s, since what the field holds as
  presented is a count — IS describes the presented value, not the stored
  one. A field presents a transformation of what is stored, and one
  submitted as presented keeps the stored value
  (SEED-DRAFT-fin-chart-log-D10); the ontology says nothing of such a
  round trip.
- **AS.** Nothing was added. The views' roles — `:figure-properties`,
  `:figure-row`, `:analysis-row` and the like — are plain names in AS's
  open vocabulary, rendered as classes, and the one sub-form used,
  `(:layout :horizontal :even)`, was there before.
- **BY.** One sub-form: `(:options …)`, which a `:choosing` field's
  rendering read but its parsing dropped, so that no choice had ever had
  options. It is kept among the flat list of modalities, as `:options`
  followed by a list — a structured value carried in a list of keywords,
  the strain step B1 is meant to relieve. A control that runs an operation
  in the client, rather than posting an action
  (SEED-DRAFT-fin-chart-log-D14), is a matter of how a control is
  activated, yet went into the control's value, beside its action and
  arguments, not into BY: evidence for step B2, a concern added without a
  slot, and for a BY that can hold it.
- **A modality for anchors (SEED-O33).** None was needed. Anchors are
  dragged inside the chart's widget, which reports their new positions as
  drafts of ordinary `:entering` fields that the form declares
  (SEED-D136); `:provision-chart` sufficed.
- **Derived geometry as a pass (SEED-O79).** It did not become one.
  Geometry is derived by the add-on — its evaluator in Lisp and its
  templates compiled for KLineChart — and never enters a manifestation
  tree. Nothing needed dependencies or triggers: the chart reads the
  drafts again when it reloads, and the form renders them.
- **One tree.** The chart and its form did not share one tree. They are
  two branches' views, each rendered in its own rendering: the chart's
  `:provision-chart` node in `:chart`, the form in `:chentity`. What they
  share is the form's branch's reported state, its drafts keyed by field
  and by record: the chart reports to the form's branch and reloads its
  view (SEED-DRAFT-fin-chart-log-D13), and the chart's branch draws from
  those drafts (`branch-drafts`). The addition this needed was an
  envelope naming its record, now every collection's (SEED-D136, as
  amended). The critique's scenario of one tree rendered twice (SEED-0023,
  S3), which Phase A made safe, did not arise; in its place came a widget
  of one view feeding another's fields, a question for the branch model
  (SEED-0009) more than for the classes.
- **The `case` on modalities.** `:provision-chart`'s clause did not grow
  after step 4: it renders one element naming the chart's component and
  its branch, and the chart's behaviour lives in the client. But the
  clause names `seedChart`, an add-on's component, inside `modulate2`:
  evidence for step B4, renderers registered per medium, which an add-on
  could extend.
- **The class.** Nothing widened it. No slot was added to a manifestation
  class; what charting added to `modulate2` is functions —
  `record-key`, `branch-drafts`, `operation-attributes`, `time-text-p`,
  `decimal-number-p` — a parsed sub-form, a key of a control's value, an
  envelope's `record`, and an attribute of a collection's markup,
  `data-seed-record`.

The questions were mostly the right ones. Charting raised three more for
the checkpoint to weigh:

- **Reporting across branches.** How a widget in one branch's view feeds
  the fields another's declares — here, a chart and its figures' form —
  and reloads that view alone; the client's whole-page refresh
  (SEED-D44) could not serve it.
- **A presentation's round trip.** How a field presenting a
  transformation of what is stored — a date, a count, a fixed number of
  places — is read back without moving what was not edited; IS consulted
  in rendering, which Phase B lists as a candidate, is half of it.
- **The client's points of extension.** What an add-on must add to the
  client: its assets (SEED-DRAFT-fin-chart-log-D8), its operations, run by
  controls (SEED-DRAFT-fin-chart-log-D14), the modes its widgets enter
  (SEED-DRAFT-fin-chart-log-D16), and their place in the page's manifest
  (SEED-DRAFT-fin-chart-log-D17).

Smaller findings: a field cannot be named `:name`, `:label` or `:record`,
which a `dx` spec reads as its identity's keywords, so the analysis's name
is `:analysis-name`; and the navigation projection collapses a group
holding a single stop into it, so that a list of records with one control
among them keys that control by the list's place, not its record.

### Tests

- `seed.fin-chart.test`: `abcd` depending on neither `app.chart` nor
  `cl-csv`, its packages taking nothing from `app.chart`; and the chart's
  pane carrying none of the dygraphs wiring. The latter failed against the
  pane's old role.

### Verification

Table: The test systems at `91a75b4`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 520 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 117, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 184 | All pass |

The sources give no new warning.

### The check in a browser

For the steward, of the whole of charting, after a restart. The checks
change the prototypes' files, and creating an analysis adds a directory;
afterwards, restore them with `git restore systems/abcd/analyses/`, and
delete the new directory, before committing anything.

1. **The page.** It loads with three panes — the list of analyses, the
   chart, the figures — and no error, in the browser or on the server.
2. **The list.** EURCAD Proto is shown, and Analysis 2 is listed by its
   place; nothing on the page, its source included, says USDJPY.
3. **The chart.** EURCAD Proto's 48 candles, with dates, its trend line
   and its price retracement; the chart's bank holds five presets.
4. **Keys off.** `Shift+=` and `Shift+←` neither zoom nor scroll the chart.
5. **The form.** Select `f2` in the figures' pane: its form shows its
   anchors, to two places, and its levels; change B: value, select `f1`
   and `f2` again: the draft is kept, and marked in the list.
6. **Save.** Save `f2`: the chart draws the change, and the file holds it.
   A date such as `2012-02-30` is refused on its field; Discard changes
   restores the stored values.
7. **Dragging.** Click the trend line, then drag its second point: the
   form follows, and the chart keeps its zoom.
8. **Drawing.** Choose Trend line in the chart's bank and click two
   places: the new figure is written, selected, and drawn. Remove figure,
   in its form, removes it.
9. **The chart's mode.** Engage the chart from the keyboard: the arrows pan
   and zoom; Shift with Right chooses a preset; Enter draws it, Escape
   cancels; Shift with Space removes the selected figure; Escape leaves.
10. **Blind.** Show Analysis 2: no name, counts in place of dates, from
    −47 to 0; its figures' times shown as counts in their form.
11. **Creating.** New analysis, named and viewed blind: it is created,
    shown, and listed by its place. Cancel closes the form.
12. **Other systems.** The CMS and the wiki edit and save as before; a
    draft typed in an article's form in one tab is refused once another
    tab opens another article.

### Files

Table: Files changed in step 8: the code at `91a75b4`, this Log at
`bc5b22f`.

| File | Action | Description |
|---|---|---|
| `systems/abcd/seed.lisp` | Modified | The chart's pane a form's; the old chart's imports and `buttonize-calling` removed |
| `systems/abcd/sheet.lisp`, `package.lisp` | Modified | `app.chart`'s styles, templates and imports removed |
| `systems/abcd/abcd.asd` | Modified | `app.chart` and `cl-csv` dropped; the description |
| `systems/abcd/analyses/gold-spot/analysis.lisp` | Deleted | The analysis step 7's check created |
| `test/test-chart.lisp` | Modified | `app.chart` gone; the pane's wiring gone |
| `doc/Log.FinChart.md` | Modified | This section; step 7's commits |

## Outstanding Work

- The form ontology's step C (SEED-0028), which revises Phase B from
  this Log's answers to SEED-O123, and weighs the three questions charting
  raised.
- The chart template, `template.charts`, with `app.chart`, the client's
  candle plotter and its interactors, and the old `modulate`'s
  `uich-candle` and `pro-chart`, which only it now uses, to be retired
  together.
- Creating a figure without a pointer is open (SEED-O131); and a new
  analysis's series of bars is put in its directory by hand, which a form
  could send when forms send files.
- Later: references to shared parameters (SEED-O128); counts
  of calendar units and prices rescaled in a blind view
  (SEED-O129, SEED-O130); and a format for
  regular data in files of fixed-width fields on lines of one width, as
  mainframes keep it, read faster than CSV, a structured data tool that
  series of bars could use.
