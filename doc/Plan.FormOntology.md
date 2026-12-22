---
id:            SEED-0028
title:         "The Form Ontology Refactor: Development Plan"
genre:         Plan
scope:         project
project:       Seed
component:     modulate2
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-15
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0023
  - SEED-0024
  - SEED-0026
  - SEED-0003
  - SEED-0004
  - SEED-0009
  - SEED-0012
  - SEED-0015
  - SEED-0016
  - SEED-0017
  - SEED-0021
  - SEED-0022
decisions:
  - SEED-D124
  - SEED-D125
  - SEED-D126
  - SEED-D127
  - SEED-D128
  - SEED-D129
  - SEED-D130
  - SEED-D144
  - SEED-DRAFT-formontology-refactor-D9
open-questions:
  - SEED-O121
  - SEED-O122
  - SEED-O123
  - SEED-O132
---

# The Form Ontology Refactor: Development Plan

This Plan reshapes the classes that carry Seed's IS/AS/BY ontology in
`modulate2`, in answer to the findings of its critique (SEED-0023) and
with the lessons of the prior-art evaluation that accompanies it
(SEED-0024). It works in two phases around the charting module. Phase A,
before charting, makes rendering a function of the tree and the medium:
the results of the passes over a tree move out of its nodes into tables
kept by each rendering, the flag that guarded the defaults goes with
them, and the path that nothing reads is removed. Phase B, after charting,
restructures the axes themselves — AS and BY as structured objects whose
concerns are typed entries, renderers chosen from a table, and the round
trip of presented values — as revised at the checkpoint, after charting's
Log showed what a second use case asked of the classes
(SEED-D144).

## Problem

The `manifestation` class has grown from the eight slots its first
decision gave it (SEED-D15) to eighteen, and its critique found six
weaknesses (SEED-0023):

- **Rendering writes into the tree (SEED-O85, high).** The around-method
  on `generate` resolves membership into the nodes and runs the Tier-1
  defaults, which push controls and drag handles into them; a flag stops
  a second rendering from adding them again. A tree rendered once for one
  medium holds that medium's results, and a second rendering — for
  another medium, or for another view of the same data — finds them
  already in place.
- **The results of passes are kept on the nodes (SEED-O86).** Six of the
  base class's slots hold a pass's results or guard a pass, valid only
  after passes whose order nothing declares.
- **Each axis is split across slots (SEED-O87), and each feature has
  widened the class (SEED-O89).**
- **The ontology takes its medium and rendering from the old system
  (SEED-O88).**
- **The path is written and never read (SEED-O90).**

The decisions this Plan revisits are recorded in the ontology's Logs
(SEED-0003, SEED-0004), the CMS's Plan and Log (SEED-0015, SEED-0016),
the branch Survey, for the second tier's place among a branch's stages
(SEED-0009), and the sorting Plan (SEED-0022).

These findings do not all wait on the same evidence. SEED-O85, SEED-O86
and SEED-O90 concern how the classes are used, not what they describe;
the critique's evidence and four systems of prior art agree on their
direction (SEED-0024, "Synthesis"). SEED-O87 and SEED-O89 concern what
the axes hold, and all the critique's scenarios are forms, lists, links
and sorting (SEED-0023, "The Shared Scenario"); designed from those alone,
the axes risk being generalised along the wrong lines. Charting supplies
the second use case: spatial values moved by dragging (SEED-O33),
geometry derived from anchors, a medium that does much of its interaction
on the client, and a figure edited "geometrically on the canvas and
numerically in the form" (SEED-0012) — the same data rendered twice, which
is the critique's scenario S3 and exactly what SEED-O85 makes unsafe.

So the work is staged:

1. **Phase A of this Plan:** rendering as a function, pass results beside
   the tree, the dead path removed, the second tier put under test.
2. **Charting,** in a Plan of its own, built with the classes as Phase A
   leaves them; the structures of the `abcd` system reimplemented as
   `modulate2` forms, with KLineChart as the first provider (SEED-0012;
   SEED-0021, "The Expedient Stack: KLineChart, with Atrament for
   Drawing").
3. **A checkpoint** at which Phase B is revised from charting's Log.
4. **Phase B of this Plan:** structured axes with typed entries, a table
   of renderers, and presented values read back, as the checkpoint
   revised it.
5. **The frame,** in a later Plan: the portal's screen frame, its list of
   branches and its pane layouts moved into `modulate2`, with the medium
   classes and `render` moved out of `modulate` (SEED-O88). That stage
   gives keymapping the whole portal in the new vocabulary, which its
   section movement awaits (SEED-0017, "Roadmap").
6. **The retirement of `modulate`:** whatever still uses it moved over, or
   the demonstration system it belongs to retired.

## Goals

- Rendering reads the tree and the medium, and writes nothing into the
  tree (SEED-0023, criterion C3).
- The tree holds nothing that depends on the medium it was rendered for
  (C4).
- Each pass is named, runs in a declared order, and keeps its results in
  a place of its own (C1, C6).
- The base class loses the six slots of pass results and the path, from
  eighteen to eleven, with no new ones (C5).
- Phase A changes no rendered output: every page renders as it does now.
- The second tier of processing, never yet run (SEED-0023, "Synthesis"),
  is under test before Phase B restructures it.
- Phase B is designed from two use cases, forms and charts.

## Settled Decisions

### SEED-D124 — A rendering keeps the results of its passes in tables beside the tree

**Status:** Accepted
**Context:** Six slots of `manifestation` hold the results of passes or
guard them: `%collections`, `%field-record` and `%submits-to`, written by
`modulate2/modulate2.lisp:resolve-membership@678cd08`; `%controls` and
`%sorting`, written by
`modulate2/modulate2.lisp:apply-reducing-default@678cd08` and
`modulate2/modulate2.lisp:apply-sorting-default@678cd08`; and
`%defaults-applied`, the flag
`modulate2/modulate2.lisp:ensure-defaults@678cd08` sets (SEED-O86). They
are read about thirty times, all in `modulate2/modulate2.lisp`, and in
two test files. A result kept on a node outlives the rendering that made
it and is seen by the next.
**Decision:** A *rendering* is an object made for one call of `render`,
or for the root of one call of `generate`, and bound to a special
variable for the length of the call. It holds the results of the passes
in tables keyed by node, compared with `eq`:

- the membership of each field — its collections and the record it
  edits — and what each submitting node submits;
- the controls the Tier-1 defaults generate for each node, and the
  marks of each item of a sortable sequence;
- the number of stops each node holds.

The six slots are removed from the class, and their accessors become
functions of the node that read the current rendering's tables. A
manifestation rendered within an old-grammar component, which the
catch-all method on `generate` hands to `seed.modulate`, begins a
rendering of its own, as it now resolves its own membership.
**Alternatives:**
- Keep the slots, and clear them at the start of each rendering.
  Rejected: rendering would still write into the tree, two renderings
  could not share it, and which slots are valid when would stay
  invisible.
- Keep the results in a table that outlives renderings, keyed weakly by
  node. Rejected: results made for one medium would be found by a
  rendering for another, which is SEED-O85 again.
- A tree of render objects beside the tree, as Flutter keeps (SEED-0023,
  "Synthesis"). Not now: tables answer the findings with a smaller
  change, and Phase B may revisit the shape of what renderings keep.

### SEED-D125 — A rendering runs its passes in a declared order, and generation only reads

**Status:** Accepted
**Context:** Today the order of the passes is fixed only by the code that
calls them (SEED-O86): membership is resolved when the around-method on
`generate` first meets a root; the Tier-1 defaults run when generation,
or the counting of stops, first reaches a node, guarded by a flag; and
`modulate2/modulate2.lisp:nav-stop-count@678cd08` recounts a node's
stops, running defaults as it goes, each time it is asked. The sorting
default needs the stop counts of the items it marks, so the defaults of a
sequence's members must have run before its own.
**Decision:** A rendering runs three passes over the tree, in order:

1. **Membership,** from the root down: the collections of each field,
   its record, and what each submitting node submits. Collections and
   records are inherited, in the terms of attribute grammars (SEED-0023,
   "Synthesis"): they flow down.
2. **Affordances and stops,** from the leaves up, for the rendering's
   medium: each node's Tier-1 controls and sorting marks, then the number
   of stops it holds, counting its controls and its members'. The
   controls the pass generates are recorded too, with stop counts of their
   own — a remove control is a stop, a drag handle is not — since
   generation marks each of them for the navigation projection as it does
   any node. Stop counts are synthesised: a node's count is recorded once,
   by its parent, after the parent's defaults have given it its controls
   and marks; the root's last. A sequence's sorting default marks its
   members as sortable items, and the mark changes what a member counts:
   an item that holds no stops becomes a stop, counted as one, and an item
   that holds stops but is not itself a stop or a list field becomes a group,
   counted as two, so that it is never collapsed. The sorting default decides
   whether an item is a group from what the item would count before it is
   marked, counting any controls the sequence's other defaults give it; that
   count is computed for the decision and not recorded.
3. **Generation,** which reads the tree, the medium and the two passes'
   tables, and writes nothing but markup.

Every manifestation generation reaches has been visited by the passes:
generation builds no manifestations of its own, the defaults' controls
being the only ones made after construction, and those the second pass
makes and records. Every node the passes visit therefore has a stop
count, even of zero, while only fields, collections, submitting nodes and
the items of sortable sequences have entries of membership or marks. A
node with no stop count means a pass skipped it, and looking one up
signals an error rather than computing the count on demand, which would
hide the skip; the other tables answer NIL for a node with no entry.

The Tier-1 defaults keep their dispatch on the medium
(`modulate2/modulate2.lisp:apply-modality-defaults@678cd08`), but return
what they make rather than pushing it into nodes, and their docstrings,
which now say they mutate the node, change with them. The flag that
guarded them is removed: a rendering runs each pass once, and has nothing
to guard against. `modulate2/modulate2.lisp:resolve-membership@678cd08`
returns its results as well as the field descriptors it already returns,
so that the validation of a submission
(`modulate2/modulate2.lisp:view-fields@678cd08`,
`modulate2/modulate2.lisp:validate-submission@678cd08`), which resolves a
view's membership without rendering it, is unchanged.
**Alternatives:**
- Run the defaults lazily, once per node within a rendering, as
  generation reaches it. Rejected: a smaller change, but the order of the
  passes would stay hidden in the order of the calls, and a pass's
  results would still be made in the middle of another's.
- Count stops on demand, as now. Rejected: each node's count recurses
  through its descendants, and the count is asked for at every level.

### SEED-D126 — Controls the defaults generate belong to the rendering, not the tree

**Status:** Accepted
**Context:** The Tier-1 defaults build controls — a remove control for
each member of a reducing sequence, a drag handle for each item of a
sortable one — and push them into the member's `%controls`, setting each
control's context to its member's, because the control is built during
the rendering of another branch's view
(`modulate2/modulate2.lisp:apply-reducing-default@678cd08`; SEED-D43).
The critique's proposal is "controls as generated children of a
rendering, not of the tree" (SEED-O85).
**Decision:** A generated control is a manifestation made for one
rendering. It is kept in the rendering's table under the node it serves,
given that node's context when it is built
(`modulate2/modulate2.lisp:make-control@678cd08` gains the context as an
argument), and generated into its node's header
(`modulate2/modulate2.lisp:emit-header@678cd08`) as now. It never becomes
a member of the node, and the next rendering builds its own.
**Alternatives:**
- Make generated controls members of a copy of the tree. Rejected:
  copying the tree for each rendering costs more than the tables, and
  the copy's identity would differ from the tree's, which the tables
  key on.

### SEED-D127 — The path is removed, and data addresses are names and records

**Status:** Accepted
**Context:** SEED-D40 decided that "`mfn-path`, the source position
`express-new` records, stays a server-side data address for write-back
and is not rendered". `modulate2/modulate2.lisp:express-new@678cd08`
writes it, and nothing reads it (SEED-O90): write-back has come to rest
on names and records — drafts keyed by field name and record (SEED-D34,
SEED-D102), sortable items by name, record or value (SEED-D113), the
catalog's moves resolved against the forms they read (SEED-D119). A
positional path goes stale after an insert or a sort, as SEED-O55
observed.
**Decision:** Remove the `%path` slot, its accessor and its export, and
the `path` argument of `express-new` and of
`modulate2/modulate2.lisp:manifest@678cd08`; the hook through which
`seed.modulate` delegates expression accepts the path it is given and
ignores it. This supersedes SEED-D40's clause on `mfn-path`, and keeps
the rest of SEED-D40: data addresses stay apart from navigation keys, and
are the names and records above.
**Alternatives:**
- Keep the path for a write-back yet to come. Rejected: every write-back
  built since SEED-D40 has used names and records, which survive inserts
  and sorts as a path does not.

### SEED-D128 — The second tier is put under test before anything restructures it

**Status:** Accepted
**Context:** The second tier — processors a branch supplies, answering
the `:adapting` hooks a form names (SEED-D16) — has never run. Its
entry point is reached: `modulate/modulate.lisp:express@678cd08` hands a
new-grammar `fx` form to `modulate2/modulate2.lisp:manifest@678cd08`
through the `*express-foreign*` hook, as the catalog's view does
(`systems/demo.access/seed.lisp:catalog-view@678cd08`). But the hook passes
on the processors it is given, and no caller gives any: no branch supplies
a processor, and no test calls `manifest`. SEED-0023's "Synthesis" says
that nothing calls `manifest`; what holds is that nothing has run a
processor through it. Its purpose is real: attaching a component the
data does not imply, such as a dialog for uploading a file at the end of
a list of pathnames, or one of several colour pickers for a colour
specification. Phase B will restructure the axes it reads.
**Decision:** Before Phase A changes the classes, tests establish what
`modulate2/modulate2.lisp:apply-named-processors@678cd08` and `manifest`
do: processors are applied to members before their parents, in the order
the hooks are declared; a hook no processor answers is skipped; a
processor may return the node or a replacement; and a processor attaching
an upload dialog to the end of a list of pathnames is expressed and
rendered as any other member.
**Alternatives:**
- Leave the second tier untested until Phase B. Rejected: Phase A changes
  the class the processors receive, and Phase B the axes they read; code
  that has never run would be restructured twice without a witness.

### SEED-D129 — Phase A changes no rendered output, and the tests prove it

**Status:** Accepted
**Context:** Phase A is a change of structure. The forms, the CMS, the
wiki, sorting and the keyboard's projection all render through the code
it changes, and their test systems guard the markup they produce.
**Decision:** Every existing test passes after Phase A. Tests that depend
on what Phase A removes are rewritten, keeping the invariants their
docstrings state:

- in `test-collections.lisp`, the submission tests, which read
  `mfn-submits-to` after resolving membership, read what the membership
  pass returns;
- in `test-modulate2.lisp`, the tests of the reducing default and of
  `:bare` (`reducing-injects-controls`, `reducing-targets-navigation-keys`,
  `bare-suppresses-defaults`), which call `apply-modality-defaults` and
  read the members' `mfn-controls`, read what the defaults return;
- `render-with-controls`, which pushes a control onto `mfn-controls`
  before generating, gives the control to a rendering instead;
- `context-injected-controls-take-member-context`, which reads a member's
  controls after rendering, captures them within the rendering, since they
  no longer outlast it;
- `reducing-targets-navigation-keys` also builds its atoms with the `:path`
  initarg, which Step A2 removes; the invariant it states, that a control
  targets its member by navigation key and never by path, then holds by
  construction, and the test keeps the first half. New
tests prove the goals: a tree is unchanged by rendering it; two
renderings of one tree produce the same markup; a tree whose stops have
been counted renders as one that has not; and a tree rendered with one
rendering's controls shows none of them in the next.
**Alternatives:**
- Allow small changes of markup where the new structure makes them
  natural. Rejected: a change of structure that also changes output is
  harder to verify, and the clients in the browser, which read the
  markup's attributes, would need checking too.

### SEED-D130 — One Plan for both phases, with Phase B revised at a checkpoint after charting

**Status:** Accepted
**Context:** The refactor is split around charting so that its deeper
phase is designed from two use cases. Splitting it across two Plans would
separate Phase B from the reasoning and evidence that place it.
**Decision:** This Plan holds both phases. Phase A is specified in full.
Phase B's steps are provisional: when charting's Log is written, a
checkpoint revises them — in this Plan, before any is built — from what
charting asked of the classes. The critique's findings are answered step
by step; the `**Resolution:**` of each is written by the steward once the
step that answers it is built.
**Alternatives:**
- A Plan for Phase A now and another for Phase B after charting.
  Rejected: the staging, the evidence and the questions Phase B must
  answer would be split between two documents.

### SEED-D144 — Phase B revised from charting's evidence

**Status:** Accepted
**Context:** SEED-D130 left Phase B's steps provisional, to be revised
when charting's Log was written, and SEED-O123 asked what the checkpoint
should learn from it. Charting's Log (SEED-0030, "Step 8:
retirement, and what the checkpoint asks") answers: charting added no
slot to the class; its concerns found ad hoc homes — a choice's options
carried in BY's flat list of modalities, a control's client operation in
its value, a record in markup — and `dx`'s spec reads its identity's
keywords where a value belongs, so that no field can be named `:name`;
`:provision-chart`'s clause names an add-on's component inside
`modulate2`, and IS is never consulted in rendering; the add-on presented
and read back stored values by hand, keeping what was not edited; no
modality for anchors was needed (SEED-O33), nor did derived geometry
become a pass (SEED-O79); the chart and its form shared no tree, but the
form's branch's reported state; and nothing exercised the Tier-1
defaults or the second tier. It raised two questions beyond the classes:
how a widget of one branch's view reports into another's, and what an
add-on must extend in the client.
**Decision:** Phase B is revised, its steps' labels kept so that what
cites them still holds:

- **B1 absorbs B2.** The axes as structured objects and concerns as typed
  entries on them are one move: a BY's options and a control's operation,
  as much as membership, submission, layout and valence, become entries
  with defaults; and the `dx` grammar reads the value after an identity
  keyword as a value. It answers SEED-O87 and SEED-O89.
- **B4 follows B1,** strengthened: renderers registered per medium,
  chosen by tests over IS as well as AS and BY, which an add-on extends,
  so that the chart's renderer moves into `seed.mod.fin-chart`.
- **B6 is new:** the round trip of presented values — IS consulted in
  presenting a value, reading it back and validating it, through B4's
  table, a value submitted as presented keeping the one stored — with the
  chart's form's presenters and readers its first use.
- **B3 and B5 come last,** unexercised by either use case, to be weighed
  again before they are built.

Reporting across branches, and the client's points of extension, are left
to the Plans they belong to (SEED-O132). This
answers SEED-O123.
**Alternatives:**
- B1 and B2 kept apart — rejected: charting shows a typed entry is what a
  structured axis holds, and building the container before its contents
  would restructure the axes twice.
- The round trip folded into B4 — rejected: B4's table is its means, and
  one step would carry both the table and its first demanding use.
- B3 and B5 deferred past Phase B — rejected: they answer the critique's
  findings, and weighing them again before they are built costs nothing.

## Phase A: Renderings and Their Passes

**What a rendering holds.** A rendering is made by `render`, or by the
around-method on `generate` when it meets a root with no rendering
current, and lasts for that call. It holds the medium, and three tables:

Table: What a rendering keeps, by pass, and which slot each replaces.

| Pass | What it keeps, for each node | Replaces |
|---|---|---|
| 1. Membership | A field's collections and record; a collection's record; what a submitting node submits | `%collections`, `%field-record`, `%submits-to` |
| 2. Affordances and stops | The controls the Tier-1 defaults generate; an item's sorting marks (its key, its sequence, whether it is a group); the number of stops it holds | `%controls`, `%sorting`, `%defaults-applied` |
| 3. Generation | Nothing: it reads the tree and the tables | — |

**What reads them.** The functions that now read the slots read the
current rendering instead: a field's attributes and draft, its error
messages and its collection's alert; a control's target; the header that
shows a node's controls; whether a node is an item of a sortable
sequence, and its key; the kind of a node in the navigation projection.
Their callers within the rendering code do not change; the defaults
themselves change their contract, from mutating nodes to returning what
they make (SEED-D125). Outside a rendering, as when a submission is
validated, membership is resolved and returned without one.

**How passes run.** The membership pass is the present
`resolve-membership`, returning its results instead of setting slots. The
affordance pass walks the tree from its leaves, calling
`apply-modality-defaults` for each node and recording what it returns,
with a stop count for each control it generates, revising the counts of
the members a sorting default marks, then recording the node's count of
stops from its own kind, its generated controls' counts and its members'
counts (SEED-D125). Generation is the
present `generate` methods, with the around-method reduced to beginning a
rendering at a root and marking each node for the navigation projection
from the tables.

**What the class keeps.** After Phase A the base class holds what the
author declared — value, IS, AS, BY, name, label, record — the parts of
axes that Phase B will restructure (`%member`, `%submits`, `%adapting`),
and the context the node was built in (SEED-D43); its subclasses keep
their members, layout and valence. Eleven slots on the base class, where
there were eighteen.

**What the package exports.** The accessors of the removed slots leave
the package's exports, and the functions that read a rendering's tables
take their place where tests or other systems need them.

### SEED-DRAFT-formontology-refactor-D9 — Phase B closes with B3, and B5 waits for a use

**Status:** Accepted
**Context:** SEED-D144 put B3 and B5 last, unexercised, each to be weighed
again before it was built. B3 was built (SEED-D169), leaving an attached
rank of affordances that nothing produces. Weighed, B5 has no use to
build against: the second tier runs only through `manifest`, which builds
a tree from the old grammar's forms, while every branch builds its view
with `dx` or `construct`, so no branch could name a processor; none has
been written; the critique's uses for it — an upload component at the end
of a list of files, one of several colour pickers for a colour
specification (SEED-0023, "Synthesis") — would need uploads through the
HTTP service and the client, or a picker in the client; and SEED-O5, on
whether processors should depend on their order, is open.
**Decision:** Phase B closes with B3. B5 is deferred until a use
exercises the second tier, and is planned then with it: how a view built
with `dx` reaches the stage, the placement of what a processor attaches,
and the producer of the attached rank. SEED-O5 stays open, to be answered
with B5. The second tier stays as it is, under step A1's tests
(SEED-D128). The frame stage and the retirement of `modulate` follow, each
in a Plan of its own.
**Alternatives:**
- B5 built without a first use — rejected, at the steward's choice:
  placement and the stage's order would be designed with nothing to test
  them against.
- B5 built with the upload list as its first use — rejected: a step far
  larger than the refactor, needing uploads through the HTTP service and
  the client.

## Phase B: The Axes

These steps were revised at the checkpoint after charting (SEED-D130;
SEED-D144), from charting's Log, and are built in
the order given: B1, B4, B6, then B3 and B5. Phase B closed with B3, and
B5 waits for a use (SEED-DRAFT-formontology-refactor-D9). Each draws on the critique's
findings, the prior art's lessons, and what charting asked of the
classes.

- **B1 — Structured axes with typed entries (SEED-O87, SEED-O89).** Each
  axis one value: an AS holding roles, membership and layout; a BY holding
  modalities and, as typed entries with defaults, submission, the second
  tier's hooks, valence, a choice's options, and how a control is
  activated — posting an action or running an operation in the client
  (SEED-D158). A feature adds an entry to an axis, as
  Causeway adds a facet and Magritte a property (SEED-0024), and not a
  slot to the class; charting, which added none, found its concerns homes
  only in a control's value, BY's flat list and markup. The `dx` grammar
  reads the value after `:name`, `:label` or `:record` as that value, so
  that a field may be named `:name`. The objects' contents stay plain
  data, so that a tree, or the forms that build it, can cross between
  images and be rebuilt there — a candidate constraint the interchange
  Survey proposes (SEED-0026, "Between Images: Vox").
- **B4 — A table of renderers per medium (SEED-O88, in part).** The `case`
  on an atom's first modality, and the provisioning modalities' clauses,
  replaced by renderers registered per medium and chosen by tests over
  the axes — IS among them, as K chooses a default display by what the
  data is (SEED-0024, "Rendition: K's Dependencies and Triggers") — as
  JSON Forms ranks testers and Causeway chains factories (SEED-0024). An
  add-on registers its own: the chart's renderer, whose clause now names
  `seedChart` inside `modulate2`, moves into `seed.mod.fin-chart`. The
  medium classes themselves move in the frame stage.
- **B6 — Presented values read back.** A field presents a transformation
  of what is stored — a time as a date, or as a count in a blind view, a
  price with its precision's places — and a submission is read back from
  it. IS, through B4's table, chooses how a value is presented, read and
  validated, and a value submitted as it was presented keeps the stored
  one, as the chart's form does by hand
  (SEED-D154, SEED-D156); that form's
  presenters and readers are its first use.
- **B3 — Defaults as inferred affordances.** The Tier-1 defaults read as
  affordances inferred from the modalities, ranked below what a form
  declares and what the second tier attaches, as Causeway ranks inferred
  facets below declared ones (SEED-0024; SEED-O85, its Seed). Neither
  forms nor charts exercised it; it is weighed again before it is built.
- **B5 — The second tier as the last stage of construction,** with a
  placement for what it attaches, as Causeway's layout places a
  contributed action beside the member it concerns (SEED-0023,
  "Synthesis"; SEED-0024). No processor has yet been used, by forms or
  charts; weighed again, it is deferred until a use exercises it
  (SEED-DRAFT-formontology-refactor-D9).

A branch's declared input shape, which the interchange Survey asks about
(SEED-O118), remains a candidate for the checkpoint after Phase B, or for
the branch model.

## Scope and Non-Goals

- **In Phase A:** the seven slots, the flag among them, and the code that
  sets them; the passes;
  the tests of the second tier and of rendering's invariants.
- **Not in Phase A:** any change to the `fx` and `dx` grammars, to
  rendered markup, or to the client; the axes' structure (Phase B); the
  medium classes and `render`, which move in the frame stage
  (SEED-O88); the order of the second tier's processors (SEED-O5).
- **Not in this Plan:** charting, the frame and the retirement of
  `modulate`, each in a Plan of its own; the interchange formats
  (SEED-0026); and the two questions charting raised beyond the classes,
  reporting across branches and the client's points of extension
  (SEED-O132).

## Tensions and Risks

- **Identity.** The tables key on nodes by `eq`. A tree is built for each
  request and rendered within it, and the second tier replaces nodes
  before rendering begins, so the keys hold for a rendering's life.
  Generated controls are made by the rendering itself.
- **Partial renderings.** A region refreshed on its own (SEED-D33) is
  rendered from its own root, and resolves membership from there, as now;
  a field whose collection lies outside the region is no worse placed
  than today.
- **Embedded old-grammar components.** A manifestation inside an
  old-grammar component begins a rendering of its own, as it now resolves
  its own membership; its stops and collections are those of its own
  subtree (SEED-O122).
- **Tests rewritten.** Tests that read removed slots must change; the
  risk is that a rewritten test proves less than the one it replaces. Each
  keeps the invariant its docstring states, and is reviewed against it.
- **A node the passes missed.** Generation builds no manifestations of
  its own, so every node it reaches has a stop count (SEED-D125). A
  missed node signals an error when its count is looked up:
  if a future generate method builds a manifestation, the error shows at
  once that it must be built in a pass instead.
- **Cost.** Lookups in tables replace slot reads, and stops are counted
  once rather than at every level; the second should outweigh the
  first, but neither has been measured.

## Open Questions

### SEED-O121 — Should a request keep the rendering of its view?

A branch's envelope stage rebuilds the view and resolves its membership to
validate a submission (SEED-D28), and the view is then rendered, which
resolves it again. A rendering kept for the request could serve both. Is
the saving worth binding a rendering's life to a request's rather than a
call's, and would anything then see a rendering's results that should not?

### SEED-O122 — Should a rendering pass through old-grammar components?

A manifestation inside an old-grammar component now begins a rendering of
its own, so that its membership and stops are those of its subtree. The
frame stage will move the components that enclose manifestations into
`modulate2`. Until then, should the enclosing rendering pass through
them, so that a field inside one could belong to a collection outside it?

### SEED-O123 — What must the checkpoint learn from charting?

Phase B's steps are provisional. The checkpoint should know, from
charting's Log: what charting added to IS, such as a specializer for times
and the validation of floats and times (SEED-D137); which sub-forms it
added to AS and BY, and whether
a modality for positioning anchors was needed (SEED-O33); whether derived
geometry became a pass with results of its own (SEED-O79); how the chart
and its properties form shared one tree; whether `:provision-chart`'s
renderer strained the `case` on modalities; and which of these widened
the class, and why. Are these the right questions, and how should the
charting Log record the answers?

**Resolution:** 2026-12-19 — resolved: answered by SEED-D144, in
SEED-0028, at its checkpoint (step C), from charting's Log (SEED-0029).
The questions were mostly the right ones; charting's Log answers each in
its last section, and raises two the classes do not hold, reporting across
branches and the client's points of extension, asked in SEED-O<m>. Phase B
is revised: B1 absorbs B2, B4 follows it with IS among its tests, B6 is
new, and B3 and B5 come last.

### SEED-O132 — Where do reporting across branches and the client's points of extension belong?

Charting's chart reports its drafts into the figures' form, another
branch's view, and reloads that view alone (SEED-D157),
where the client's fallback refreshes the whole page (SEED-D44); and its
add-on extends the client with its assets, the operations its controls
run, the modes its widgets enter, and their place in the page's manifest
(SEED-D152, SEED-D158,
SEED-D160, SEED-D161). Neither is a
matter of the classes Phase B restructures. Does reporting across
branches belong to the branch model (SEED-0009), and the client's points
of extension to the frame stage, or to a Plan of the client's own?

## Prior Art

Table: Prior systems and what this Plan draws from each.

| System | What to draw from |
|---|---|
| Flutter | Declarations immutable, what is derived for drawing kept in a separate tree (SEED-0023, "Synthesis") |
| Roslyn and rust-analyzer | Analysis kept beside a syntax tree, never in it (SEED-0023) |
| Knuth's attribute grammars | Inherited results flow down (membership), synthesised ones up (stop counts) (SEED-0023) |
| CLIM | Affordances found when needed, never stored on the object (SEED-0023) |
| JSON Forms | Its maintainers' objection to renderers that wrote into the UI schema (issue #2630), and their proposed tree of presentation nodes (issue #2571) (SEED-0024) |
| Apache Causeway | Results of an interaction kept in a model made for it (Phase A); concerns as typed facets and inferred facets ranked below declared ones (Phase B) (SEED-0024) |
| Magritte | A description's properties in a dictionary with defaults, extensible without new slots (Phase B) (SEED-0024) |
| Cells | A pass's results declared as its outputs and assigned by nothing else; effects deferred until values are consistent (SEED-0024) |

## Roadmap

Each step ends with the test systems passing as `AGENTS.md` runs them —
`seed.modulate2.test`, `seed.cms.test` (through `portal.demo1`),
`seed.keys.test`, `seed.client.test` (through `pla.browser.maple`) and
`seed.bridge.classic.test` — is committed on its own, and is recorded in a
Log accompanying this Plan. The steward writes the `**Resolution:**` of
each finding a step answers once it is built.

**Phase A**

1. **Step A1 — The second tier under test.** Tests of
   `apply-named-processors` and `manifest`: order, skipping, replacement,
   and the upload dialog (SEED-D128). No change
   to the code under test.
2. **Step A2 — The path removed.** The slot, its accessor, its export and
   the `path` arguments, with the hook ignoring the path it is given
   (SEED-D127); `reducing-targets-navigation-keys`
   no longer builds its atoms with a path
   (SEED-D129). Answers SEED-O90.
3. **Step A3 — Renderings and their passes.** The rendering and its
   tables; membership returned rather than written; the affordance pass,
   with stops counted from the leaves; generated controls kept by the
   rendering; the six slots and the flag removed; the tests that read
   them rewritten; the new tests of rendering's invariants
   (SEED-D124 to
   SEED-D126,
   SEED-D129). Answers SEED-O85 and SEED-O86.

**Charting** — in its own Plan, on the classes as Phase A leaves them.

**Checkpoint**

4. **Step C — Phase B revised.** From charting's Log, Phase B's steps are
   revised in this Plan, and SEED-O123
   answered, before any of them is built.

**Phase B** (revised at the checkpoint,
SEED-D144)

5. **Step B1 — Structured axes with typed entries.** B2 merged into it:
   AS and BY as objects whose concerns are typed entries, a choice's
   options and a control's activation among them; the `dx` grammar's
   identity keywords read as such alone. Answers SEED-O87 and SEED-O89.
6. **Step B4 — A table of renderers per medium,** chosen by tests over IS,
   AS and BY, extended by add-ons, the chart's renderer moved into its
   add-on. Answers the part of SEED-O88 that concerns choosing renderers;
   the medium classes move in the frame stage.
7. **Step B6 — Presented values read back,** through B4's table, the
   chart's form its first use.
8. **Step B3 — Defaults as inferred affordances.** Unexercised; weighed
   again before it is built.
9. **Step B5 — The second tier as the last stage of construction.**
   Deferred until a use exercises it, Phase B closing with B3
   (SEED-DRAFT-formontology-refactor-D9).

**The frame and the retirement of `modulate`** — each in a Plan of its
own, after Phase B.
