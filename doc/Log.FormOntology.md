---
id:            SEED-0031
title:         "The Form Ontology Refactor: Development Log"
genre:         Log
scope:         project
project:       Seed
component:     modulate2
language:      en
status:        Implemented
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-20
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0028
  - SEED-0023
  - SEED-0024
  - SEED-0029
decisions:
  - SEED-D164
  - SEED-D165
  - SEED-D166
  - SEED-D167
  - SEED-D168
  - SEED-D169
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
test of `seed.generate.test`. `modulate2` was loaded from compiled files
here; compiled afresh in step A2, it gives one warning of its own, older
than the refactor: the medium that
`modulate2/modulate2.lisp:generate-provisioned@b6bfa02` takes and does not
use.

## Design Decisions

The decisions of Phase A are the Plan's (SEED-D124 to SEED-D129), and
Phase B's revision is SEED-D144. Questions the work settles that the Plan
leaves open are recorded here.

### SEED-D164 — The axes' readers are kept, over the objects

**Status:** Accepted
**Context:** Step B1 makes AS and BY each one value, its terms and its
typed entries (SEED-D144). About fifty call sites and tests read the axes
through `mfn-as` and `mfn-by`, as lists of terms, and through
`mfn-layout`, `mfn-member`, `mfn-submits`, `mfn-adapting` and
`mfn-valence`, slot readers until now; tests and branches build nodes
with an axis given as a list.
**Decision:** The slots `%as` and `%by` hold the axes, read whole with
`mfn-as-axis` and `mfn-by-axis`. `mfn-as` and `mfn-by` return their terms,
and the other readers become functions reading their entries, with the
same names; `axis-entry` reads any entry. An axis given to a node as a
list is read as the grammar's spec of it. `parse-as-spec` and
`parse-by-spec` keep their values, read from the axis.
**Alternatives:** Every call site reading through the axes — rejected, at
the steward's choice: B1 would rewrite most of `modulate2`'s readers and
their tests at once, and tests that pass unchanged prove that nothing
visible moved.

### SEED-D165 — A sub-form no entry declares is refused

**Status:** Accepted
**Context:** `parse-by-spec` dropped a sub-form it did not know, silently,
so that a choice's `(:options …)`, which its rendering read, was lost for
as long as it went unnoticed (SEED-0029's step 5). With entries declared
in a registry, the axes know every sub-form they may hold.
**Decision:** Reading an axis refuses, with an `axis-error` naming it, a
sub-form no entry of the axis declares, anything neither a term nor a
sub-form, an entry written twice that may not be, and a value its entry's
check refuses. Nothing written in the codebase was refused.
**Alternatives:** Ignoring an unknown sub-form, as before — rejected, at
the steward's choice: a form carrying another image's entries would build
here, but the next lost sub-form would go unnoticed again.

### SEED-D166 — A renderer returns a node's body, chosen by rank, the latest registered among equals

**Status:** Accepted
**Context:** Step B4 replaces the atom's `case` on its first modality, and
the provisioning clauses, with renderers registered per medium and chosen
by tests over the axes (SEED-D144). JSON Forms ranks its testers by
number; Causeway chains its factories in order (SEED-0024). An add-on
must be able to add a renderer, as the chart's does, or to override one
of `modulate2`'s, without editing it. What every node of a class takes —
an atom's header of the controls its rendering gave it — is not a
renderer's choice.
**Decision:** A renderer is registered by name for a class of media, with
a test of a node and a numeric rank; of those registered for the medium's
class whose tests a node passes, the one of highest rank renders it, the
latest registered among equals, and one registered again under its name
replaces itself. A renderer returns the node's body; the generate
methods add what their class takes, as an atom's header. The renderers of
a provision rank 20, the generic provision 15, an atom's modalities 10,
and the last resort 0; a drag handle, marked by its AS, ranks 30.
**Alternatives:** Ties broken by the earliest registered — rejected: an
add-on could not override a renderer of equal rank without knowing the
order systems load in. A renderer returning the node with its header —
rejected: every renderer would repeat what its class takes.

### SEED-D167 — Times and exact decimals are utility libraries of the layer of applications, beneath the form system

**Status:** Accepted
**Context:** Step B6 presents and reads times and decimals in `modulate2`
(SEED-D144). `seed.app.fin-chart` read and wrote both — ISO 8601 times in
milliseconds (SEED-D134) and exact decimals (SEED-D146) — but depends on
nothing of Seed's interface, and `modulate2` may not depend on it; so
`modulate2` had its own near copy of the reading of times (SEED-D156).
SEED-D131 names `seed.app.*` add-ons for functionality building Seed's
applications.
**Decision:** Times are `mod/seed.app.time`'s, and exact decimals
`mod/seed.app.decimal`'s: utility libraries of the layer of
applications, which any application may use, and which depend on no other
system, each with its tests in its own `test/` directory. The code moves
from `seed.app.fin-chart` as it was, which builds on both and exports
again what its users read; `modulate2` builds on both too, and its copy of
the reading of times goes. A `seed.app.*` system is not only an end-user
application's, but any library for building applications.
**Alternatives:** The add-on registering the presentation of times with
its own parser — rejected, at the steward's choice: forms without the
add-on would have no times. One library for both — rejected: times and
decimals are used apart.

### SEED-D168 — A presentation reads what IS cannot carry from a context its branch supplies

**Status:** Accepted
**Context:** Step B6's presentations are chosen by IS, whose contents stay
plain data, so that a tree can cross between images (SEED-D144). A blind
view presents a time as its count of bars (SEED-D140), which needs the
series' bars, which are no plain data an IS should carry. The envelope
stage compares drafts with fields' presented values before a branch's own
code runs; the branch then renders its view and reads a submission back.
**Decision:** IS is an axis, as AS and BY are, its entries the plain
parameters of its value's presentation, such as `(:places 2)`, or
`(:counted :bars)`, which names the key of what a presentation reads. A
branch gives `adapt-envelope` a `:context`, a function of its state
returning a plist, kept with its reported state for the rest of its call;
`with-presentation-context` binds one explicitly, as code outside a
branch's call does; and `presentation-context` reads a key from either,
signalling if it is absent.
**Alternatives:** The bars in the IS — rejected: thousands of times in
every field's IS, written back with its spec. Leaving the count to the
add-on — rejected, at the steward's choice: the round trip of a presented
value would then be written by hand again for it.

### SEED-D169 — A node declares its affordances in BY, and they outrank what is inferred

**Status:** Accepted
**Context:** Step B3 reads the Tier-1 defaults as inferred affordances,
ranked below what a form declares and what the second tier attaches, as
Causeway holds an inferred facet and a declared one together, ranked
(SEED-0024; SEED-O85). Phase A took the flag away, and a rendering already
keeps what the defaults give (SEED-D124 to SEED-D126); a form had no way
to declare an affordance at all. A `:sorting` sequence's marks make every
member movable (SEED-D113), and the client's moves assume it. Attachment
by the second tier, with a placement, is step B5's.
**Decision:** A node declares its affordances in its BY's entry
`:affording`, a verb as BY's entries are: plain data, a plist of actions,
each the control for the node's header — a `:label`, and any of `:args`,
`:submitting` and `:operation` — or `NIL`, withholding the action. Only
the node concerned declares; a sequence does not declare for its members.
A rendering holds every affordance of a node by its action and its
source, ranked inferred, attached, declared; for each action the one of
highest rank, the latest held among equals, is in effect, shown in the
place the action was first held, or not at all where it withholds the
action. What is outranked is kept, not overwritten. A sortable sequence's
marks and drag handles are not declared, and whether an item is a group
is decided from the controls in effect. The attached rank is reserved:
nothing attaches until step B5 is weighed.
**Alternatives:** The form's own controls, recognised by their actions,
outranking the inferred — rejected: nothing could be withheld. A
sequence declaring for all its members — rejected, at the steward's
choice: nothing yet needs it. A Tier-2 function attaching affordances now —
rejected: it is B5's question, with placement. The entry named
`:affords` — rejected, at the steward's choice: BY's entries are verbs in
*-ing*.

## Update 2026-12-16 — Step A1: the second tier under test

Landed at `b995b36`: step A1 of SEED-0028, tests of what the second tier
does, with no change to the code under test (SEED-D128).

### The tests

A new suite, `m2-adapting`, holds eleven tests in `test/test-adapting.lisp`.
They establish what
`modulate2/modulate2.lisp:apply-named-processors@b995b36` and
`modulate2/modulate2.lisp:manifest@b995b36` do:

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
  (`modulate/modulate.lisp:express@b995b36`).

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
`modulate2/modulate2.lisp:express-new@b995b36` sets none, and are rendered
as plain spans. A wrapped form's atom gets `:observing` from
`modulate2/modulate2.lisp:resolve-by@b995b36`. The difference is not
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

Table: The test systems at `b995b36`.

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

Table: Files changed in step A1, at `b995b36`.

| File | Action | Description |
|---|---|---|
| `test/test-adapting.lisp` | Created | The suite `m2-adapting` |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | Its place in modulate2's tests |
| `doc/Log.FormOntology.md` | Created | This Log |

## Update 2026-12-16 — Step A2: the path removed

Landed at `e12e953`: step A2 of SEED-0028. The path that
`modulate2/modulate2.lisp:express-new@b995b36` recorded on every node, and
that nothing read, is gone (SEED-D127), answering SEED-O90.

### The class and expression

The `%path` slot leaves `manifestation`, with its accessor `mfn-path` and
its export, so that the base class holds seventeen slots where it held
eighteen. `express-new` and `manifest` lose their `path` arguments, and
`express-new` no longer counts its members' positions to build one. Its
docstring now says that a node's data address is its name or record, never
its position.

The hook through which the old grammar's `express` delegates a new-grammar
`fx` form still receives the path `seed.modulate` tracks for its own
components, and ignores it, with a comment saying why. `seed.modulate`
is unchanged: its own components keep their paths.

### Tests

`reducing-targets-navigation-keys` no longer builds its atoms with a path,
and keeps the first half of its invariant, as SEED-D129 provides: a remove
control targets its member by name, or by position when it has none. The
second half, never by path, now holds by construction. Two tests witness
the removal: `manifestations-carry-no-path`, in `m2-expression`, shows
that neither a manifestation nor `express-new` accepts a path; and
`bridge-express-ignores-the-path`, in `m2-bridge`, shows that `express`,
given a path for a new-grammar form, hands it to `modulate2`, which
expresses it as it would without one.

### Verification

Table: The test systems at `e12e953`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 443 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The changed sources give no new warning; the one `modulate2` gives is
older, as "Starting Point" records. Recompiled after the change to
`modulate2`, the portal's own files, `portals/portal.demo1/seed.lisp` and
`demo1.lisp`, give twenty warnings older than the refactor — variables
unused, and functions and a variable of the old grammar undefined where
they are compiled, such as `*contacts*` — none of which concerns the path.

### Files

Table: Files changed in step A2, at `e12e953`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | The `%path` slot removed; `express-new`, `manifest` and the `*express-foreign*` hook without a path |
| `modulate2/package.lisp` | Modified | `mfn-path` no longer exported |
| `test/test-modulate2.lisp` | Modified | `reducing-targets-navigation-keys` without paths; two tests of the removal |
| `doc/Log.FormOntology.md` | Modified | This section; step A1's commit |

## Update 2026-12-16 — Step A3: renderings and their passes

Landed at `9209af1`: step A3 of SEED-0028. A rendering runs the passes over a tree and keeps
their results beside it, so that rendering reads the tree and writes
nothing into it (SEED-D124 to SEED-D126), answering SEED-O85 and SEED-O86.
Phase A is complete with it.

### The rendering

A `rendering` (`modulate2/modulate2.lisp:rendering@9209af1`) is a
structure holding its medium and four tables keyed by
node, compared with `eq`: the membership of fields, collections and
submitting nodes; the controls generated for each node's header; the marks
of each item of a sortable sequence; and each node's count of stops. The
around-method on `generate` makes one with `make-rendering` when it meets a
root with no rendering current
(`modulate2/modulate2.lisp:make-rendering@9209af1`), and binds it to `*rendering*` for the call;
the catch-all method for old-grammar components binds none, so that a
manifestation inside one begins a rendering of its own, as it began a
resolution of membership of its own before (SEED-O122). `render` reaches
the same around-method, and needs nothing more.

Functions of a node read the tables in place of the slots:
`rendered-collections`, `rendered-record`, `rendered-submits-to`,
`rendered-controls`, `rendered-sorting` and `rendered-stop-count`
(`modulate2/modulate2.lisp:rendered-stop-count@9209af1`), each
reading the current rendering or one it is given, and signalling an error
with none current, since the results of the passes exist only while their
tree is rendered. `with-rendering` makes a rendering current, and
`modulate2/modulate2.lisp:add-rendered-controls@9209af1` gives a node
controls in one. The six slots of
pass results leave `manifestation` with their accessors and exports —
`%collections`, `%field-record`, `%submits-to`, `%controls`, `%sorting` and
the flag `%defaults-applied` — and the base class holds eleven slots, where
it held eighteen before Phase A.

### The passes

**Membership.** `modulate2/modulate2.lisp:resolve-membership@9209af1` now
returns, as a second value, the membership as a table, and writes nothing
into the tree; its first value, the field descriptors, is as it was, so
that `view-fields` and the validation of a submission are unchanged. The
variable that kept it from running twice in a rendering,
`*membership-resolved*`, is gone.

**Affordances and stops.** The Tier-1 defaults return what they make.
`modulate2/modulate2.lisp:apply-modality-defaults@9209af1` returns a list
of entries, each a node and the
`:controls` and `:sorting` marks the defaults give it, and its method for
sequences merges what its defaults return, a later default's controls
shown before an earlier's, as headers have shown them
(`modulate2/modulate2.lisp:merge-affordances@9209af1`). The remove controls
and drag handles are built with their member's context, which
`modulate2/modulate2.lisp:make-control@9209af1` and
`modulate2/modulate2.lisp:make-drag-handle@9209af1` now take as an
argument (SEED-D126). The pass
(`modulate2/modulate2.lisp:run-affordance-pass@9209af1`) walks the tree
from its leaves, keeping each node's affordances, then counting the stops
of each of its members. The flag that guarded the defaults,
`modulate2/modulate2.lisp:ensure-defaults@e12e953`, and the recursive
count, `modulate2/modulate2.lisp:nav-stop-count@e12e953`, are gone; the
navigation projection reads the counts, and its `nav-kind` no longer takes
the medium.

**Generation** reads the tree, the medium and the tables. A lookup of the
stops of a manifestation the passes did not visit signals an error; the
other tables answer NIL for a node with no entry (SEED-D125).

### How stops are counted

A member's count depends on what its parent's defaults give it: a remove
control is a stop of the member it is given to, and the sorting default's
mark makes an item that holds no stops a stop, and one that holds stops a
group, counted as two. So each node's count is recorded once, by its
parent, after the parent's defaults have given it its controls and marks;
the root's count is recorded last
(`modulate2/modulate2.lisp:record-stop-count@9209af1`). The sorting
default (`modulate2/modulate2.lisp:apply-sorting-default@9209af1`) decides whether an
item is a group from what the item counts before it is marked, counting the
controls the sequence's other defaults have given it
(`modulate2/modulate2.lisp:tally-stops@9209af1`), without recording it,
as SEED-D125 now describes; the counts are those the old recursive count
gave.

Writing the tests showed that the reducing and sorting defaults never give
controls to the same members. Sorting requires a name (SEED-D113), and a
named sequence that is `:reducing` is a list field, whose remove controls
are rendered with it and which the defaults skip; through the defaults, an
item of a sortable sequence becomes a group only by holding stops of its
own. The merging of the defaults' results, and the sorting default's
counting of earlier controls, keep the old behaviour should either rule
change.

### Tests

The tests SEED-D129 names are rewritten, each keeping the invariant its
docstring states. In `test/test-collections.lisp`, the three submission
tests read what the membership pass returns. In `test/test-modulate2.lisp`,
the tests of the reducing default and of `:bare` read what the defaults
return; `render-with-controls` gives its control to a rendering with
`add-rendered-controls`, and generates the atom within it; and
`context-injected-controls-take-member-context` reads the controls from
the rendering that generated its markup.

A new suite, `m2-renderings`, in `test/test-rendering.lisp`, proves the
goals with eight tests: the base class holds eleven slots, none of them a
pass's result; rendering a view leaves every node as it was, and no node
gains a member; two renderings of one tree produce the same markup, with
only the controls their defaults generate; a tree whose stops a rendering
has counted renders as one never rendered; the controls one rendering holds
are not seen by the next, which builds its own; a member's count is what
its parent's defaults give it, as a remove control's member, a stop and a
group; a node the passes did not visit signals an error when generated
within a rendering; and the passes' results are read only within one. The
view these tests render holds the article form's collections and
submitting controls, a sortable sequence whose items hold stops, a
`:reducing` sequence and a sortable list field.

Run against four mutants, redefined in the image and not in the source,
each failed the tests meant for it: controls written into the tree failed
the test of an unchanged tree; controls kept in one table for every
rendering failed the tests of two renderings, of counting first, and of
controls not seen by the next; counts made before the parent's defaults
failed the test of members' counts, and an existing test of the
navigation projection, `tier-one-controls-are-counted`; and a missed node
counted as holding none failed the test of the error.

### Verification

Table: The test systems at `9209af1`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 459 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 74, and 78 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The markup is unchanged. Every test of rendered output in the CMS, the
wiki, sorting and the keyboard's projection passes as it did, and so do the
jsdom tests, which drive the client over views the server renders when the
tests run. Those twelve views — among them the article form, a login, the
control banks, sortable sequences, rows and tags, and links — were rendered
at `e12e953`, in a worktree of its own, and with this step's code: the two
renderings are identical, byte for byte. The changed sources give no new
warning; the one `modulate2` gives is older, as "Starting Point" records.

### Files

Table: Files changed in step A3, at `9209af1`, and this Log at `d504aa2`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | The rendering and its passes; the defaults returning what they make; the six slots removed |
| `modulate2/package.lisp` | Modified | The removed accessors' exports replaced by the rendering's |
| `test/test-rendering.lisp` | Created | The suite `m2-renderings` |
| `test/test-collections.lisp`, `test/test-modulate2.lisp` | Modified | The tests that read removed slots, rewritten |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | The new suite's place in modulate2's tests |
| `doc/Log.FormOntology.md` | Modified | This section; step A2's commit |

## Update 2026-12-19 — Step C: Phase B revised

Step C of SEED-0028, the checkpoint, after charting (SEED-0029) was built
on the classes as Phase A left them. No code changed; Phase B is revised
in the Plan from charting's Log (SEED-D144),
before any of its steps is built.

### What charting showed

Charting's Log answers the questions SEED-O123 asked, in its last section
(SEED-0030, "Step 8: retirement, and what the checkpoint
asks"). In brief:

- **The class did not widen.** Charting added no slot; it added functions,
  a parsed sub-form, a key of a control's value, an envelope's `record`
  and an attribute of a collection's markup.
- **Its concerns found ad hoc homes.** A choice's options are carried in
  BY's flat list of modalities, as `:options` followed by a list; a
  control that runs an operation in the client carries it in its value;
  and `dx`'s spec reads `:name` where a field's name belongs, so the
  analysis's name is the field `:analysis-name`. These are what B1's
  structured axes, with B2's typed entries, would hold.
- **The `case` on modalities did not grow, but it holds an add-on's
  name.** `:provision-chart`'s clause names `seedChart` inside
  `modulate2`, and IS is never consulted in rendering, every value
  rendered as text: evidence for B4, and for IS among its tests.
- **Presented values were read back by hand.** The chart's form presents
  stored values transformed — dates, counts, fixed places — and reads a
  submission back, keeping what was not edited: a round trip the
  ontology does not describe.
- **No modality for anchors, no pass for geometry, no shared tree.**
  Anchors are dragged inside the widget and reported as drafts of
  ordinary fields (SEED-O33); geometry is the add-on's and never enters a
  tree (SEED-O79); and the chart and its form are two branches' views,
  sharing the form's branch's reported state, so that the scenario of one
  tree rendered twice, which Phase A made safe, did not arise.
- **Nothing exercised B3 or B5.** Neither the Tier-1 defaults nor the
  second tier was touched.
- **Two questions lie beyond the classes:** reporting across branches,
  and the client's points of extension for an add-on.

### Phase B revised

The Plan's Phase B is revised (SEED-D144),
its steps' labels kept, since charting's Log cites them:

Table: Phase B's steps before and after the checkpoint.

| Step | Before | After |
|---|---|---|
| B1 | Structured AS and BY (SEED-O87) | Structured axes with typed entries, B2 merged into it; the `dx` grammar's identity keywords read as such alone (SEED-O87, SEED-O89) |
| B2 | Concerns without slots (SEED-O89) | Merged into B1 |
| B4 | A table of renderers per medium | Built second; chosen by tests over IS, AS and BY; extended by add-ons, the chart's renderer moved into its add-on |
| B6 | — | New, built third: presented values read back, through B4's table, the chart's form its first use |
| B3 | Defaults as inferred affordances | Built fourth; unexercised, weighed again before it is built |
| B5 | The second tier as the last stage of construction | Built last; unexercised, weighed again before it is built |

Reporting across branches and the client's points of extension are asked
about in a new open question, for the Plans they belong to
(SEED-O132). The Plan's introduction, its
staging and its scope are brought into line, and its Roadmap lists Phase
B in the order to be built.

### Verification

No code changed, and no test system was run; `compass check` passes.

### Files

Table: Files changed in step C.

| File | Action | Description |
|---|---|---|
| `doc/Plan.FormOntology.md` | Modified | Phase B revised; SEED-D144 and SEED-O132; the introduction, the staging, the scope and the Roadmap |
| `doc/Log.FormOntology.md` | Modified | This section |

## Update 2026-12-20 — Step B1: structured axes with typed entries

Landed at `fc9660a`: step B1 of SEED-0028, as step C revised it (SEED-D144): AS and BY each
one value, holding its terms and its typed entries, B2 merged into it.
Answers SEED-O87 and SEED-O89.

### The axes

An axis is a structure of plain data: its name, `:as` or `:by`; its
terms, the flat keywords it is written with — AS's roles, BY's
modalities; and its entries, a plist of typed values. An entry is declared
once, with `modulate2/modulate2.lisp:define-axis-entry@fc9660a`: the
sub-form the grammar writes it as, how
the rest of that sub-form is read, a check of the values it may take, its
default, the term its sub-form asserts and the value that term implies
written alone, whether it may be repeated, and how it is written back.
The entries declared now are those the forms written so far use:

- AS: `:layout`, and `:member`, repeated sub-forms appended;
- BY: `:submits`, written `(:submitting …)`, asserting the term
  `:submitting` and implied by it alone; `:adapting`; `:valence`; a
  choice's `:options`, which were carried in BY's list of modalities as
  `:options` followed by a list; a cycle's `:display`, which its rendering
  read but nothing wrote; and a control's `:operation` in the client
  (SEED-D158), which was carried in the control's
  value.

`modulate2/modulate2.lisp:parse-axis@fc9660a` reads a spec, refusing what no entry declares
(SEED-D165); `axis-entry` reads an entry, or its
default, and refuses a key its axis declares none of; `modulate2/modulate2.lisp:axis-spec@fc9660a`
writes an axis back as the grammar's spec, which reads as the same axis. A
feature adds an entry, not a slot: a test declares one, writes it, reads
it, and finds the class's slots as they were.

### The class

The base class (`modulate2/modulate2.lisp:manifestation@fc9660a`) loses
`%member`, `%submits` and `%adapting`, and its
subclasses `%valence` and `%layout`, all now entries: eight slots in the
base class, from eleven, and the members alone in a sequence or a
container. The readers are kept, over the axes
(SEED-D164). `express-new`, `construct` and
`make-control` build axes; the renderings of a choice, a cycle and a
control read their entries.

### The grammar

`modulate2/modulate2.lisp:parse-dx-spec@fc9660a` reads the value after `:name`, `:label` or `:record` as
that value, whatever it is, so that a field may be named `:name`, as the
charting work found it could not (SEED-0029, step 7).

### Tests

- `seed.modulate2.test` gains the suite `m2-axes`: each axis one value, read
  through the axis and the node's readers; an entry not written taking its
  default, and an undeclared key refused; a term an entry asserts
  implying it; sub-forms no entry declares, items neither term nor
  sub-form, entries written twice and values their checks refuse, all
  refused, repeated `:member`s appended; a feature adding an entry
  without a slot, in a registry of the test's own
  (`with-clean-axis-entries`); axes written back and read as the same; a
  choice's options and a control's operation as entries; a field named
  `:name`; and an axis given as a list read as its spec. The test of the
  class's slots counts eight; the state compared before and after
  rendering holds the axes as their specs; the second tier's tests give
  their hooks as BY's sub-form; and the test of a choice's options reads
  its entry.
- `seed.mod.fin-chart.test`: a choice's options, and a preset's operation,
  read as entries.

Every other test passes unchanged, the client's in jsdom among them, so
that no page renders otherwise.

Six mutants were run, each failing the tests meant for it: entries'
values unchecked; an axis written back without its entries; a term
written alone implying nothing, which failed `parse-by-spec`'s own test
too; unknown sub-forms dropped, as they were; the identity keywords read
as switches, as they were; and a control's operation not kept on its BY,
which failed the test of its rendering.

### Verification

Table: The test systems at `fc9660a`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 561 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 118, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 184 | All pass |

The sources give no new warning.

### Files

Table: Files changed in step B1: the code at `fc9660a`, this Log last at
`8de24cf`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | The axes and their entries; the class narrowed; expression, construction, controls and rendering over the axes; the grammar's identity keywords |
| `modulate2/package.lisp` | Modified | The axes' exports |
| `test/test-axes.lisp` | Created | The suite `m2-axes` |
| `test/helpers-m2.lisp`, `seed.modulate2.test.asd` | Modified | The suite and `with-clean-axis-entries`; the file |
| `test/test-rendering.lisp`, `test-adapting.lisp`, `test-lists.lisp` | Modified | Eight slots; axes compared as specs; hooks as sub-forms; options as an entry |
| `mod/seed.mod.fin-chart/test/test-form.lisp`, `test-client.lisp` | Modified | Options and operations as entries |
| `doc/Log.FormOntology.md` | Modified | This section and its decisions |

## Update 2026-12-20 — Step B4: a table of renderers per medium

Landed at `2965267`: step B4 of SEED-0028, as step C revised it (SEED-D144): renderers
registered per medium and chosen by tests over the axes, IS among them,
in place of the atom's `case` on its first modality and the provisioning
modalities' clauses; the chart's renderer moved into its add-on. Answers
the part of SEED-O88 that concerns choosing renderers.

### The table

`modulate2/modulate2.lisp:define-renderer@2965267` registers a renderer by
name for a class of media: a
test of a node, over its IS, AS and BY, a rank, and a body returning the
node's body. `modulate2/modulate2.lisp:select-renderer@2965267` chooses, of those registered for the
medium's class whose tests the node passes, the one of highest rank, the
latest registered among equals (SEED-D166), and
`render-body` renders with it. The atom's generate method asks the table
for its body and adds its header, as it did; a provisioned sequence asks
it too.

Each branch of the old `case` is a renderer of its own, moved as it was:
the control, entering, choosing, cycling, linking and observing, by the
atom's first modality, at rank 10; the last resort, at 0; and the drag
handle, by its AS, at 30. The provisions rank above the modalities: the
text editor at 20, and, at 15, a generic provision — an element marked
with its kind and named for its node — which renders the sheet's and the
graph's stubs as their clauses did, and any provision no renderer of its
own renders.

### The chart's renderer, in its add-on

`modulate2` no longer names `seedChart`: `seed.mod.fin-chart` registers
the renderer of `:provision-chart`, at rank 20, with the markup it had,
so that the chart renders as before wherever the add-on is loaded, and
as a generic provision where it is not. The client's tests, which load no
add-on, render their fixture of a chart's widget with a stand-in renderer
of their own.

### What did not change

Nothing renders otherwise: every test of rendering passes as it was, the
client's in jsdom among them, and the portal's built client is unchanged.
No renderer yet reads IS in production; a test shows one doing so, and
step B6 is its first use.

### Tests

- `seed.modulate2.test` gains the suite `m2-renderers`: each kind of atom
  rendered by its modality's renderer, provisions above them, a drag
  handle by its own and any other atom by the last resort; the highest
  rank chosen, the latest registered among equals, overriding one of
  `modulate2`'s, and a renderer registered again replacing itself; a
  renderer chosen by IS, rendering a field specialized as a `:time`, and
  other fields as before; a renderer rendering for its medium's class
  alone; and an add-on's renderer of a provision rendering atoms and
  sequences in place of the generic provision — each in a table of its
  own (`with-clean-renderers`). The test of the chart's rendering moves to
  the add-on, and in its place a provision without a renderer of its own
  renders as the generic provision.
- `seed.mod.fin-chart.test`: the add-on renders the chart's node, through
  its renderer in modulate2's table.
- `seed.client.test`: its fixture of a chart's widget renders through a
  stand-in renderer.

Five mutants were run, each failing the tests meant for it: ranks ignored,
the first applicable renderer chosen, which failed nearly every test of
rendering; ties going to the earliest registered; the medium's class
ignored; a renderer registered again kept beside its namesake; and the
chart's renderer unregistered, which failed the add-on's test of it.

### Verification

Table: The test systems at `2965267`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 574 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 215 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 123, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 184 | All pass |

The sources give no warning; `generate-provisioned`'s, of a medium it did
not use, is gone with it.

### Files

Table: Files changed in step B4: the code at `2965267`, this Log at
`8d99da8`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | The table of renderers; each branch of the atom's `case` and each provision a renderer; the chart's clause removed |
| `modulate2/package.lisp` | Modified | The table's exports |
| `mod/seed.mod.fin-chart/client.lisp` | Modified | The chart's renderer |
| `test/test-renderers.lisp` | Created | The suite `m2-renderers` |
| `test/helpers-m2.lisp`, `seed.modulate2.test.asd`, `test-modulate2.lisp` | Modified | The suite and `with-clean-renderers`; the file; the chart's test replaced by the generic provision's |
| `mod/seed.mod.fin-chart/test/test-client.lisp` | Modified | The chart's rendering, through its renderer |
| `test/helpers-client.lisp` | Modified | A stand-in renderer for the fixture of a chart's widget |
| The code citing the Logs' decisions — 15 files | Modified | Their provisional identifiers replaced by their numbers |
| `doc/Log.FormOntology.md` | Modified | This section and its decision; step B1's commits |

## Update 2026-12-20 — Step B6: presented values read back

Landed at `903c339`: step B6 of SEED-0028, as step C revised it (SEED-D144): a field holds what
is stored, its IS chooses how it is presented and read back, through a
table of presentations, and a value submitted as it was presented keeps
the stored one (SEED-D154). The chart's form is its first use.

### Times and decimals beneath the form system

Times and exact decimals become utility libraries of the layer of
applications (SEED-D167): `mod/seed.app.time`, ISO
8601 times read into milliseconds and written back, and
`mod/seed.app.decimal`, exact decimals read from text and written with the
fewest places or a number of them. Each depends on no other system, and
carries its tests in its own `test/` directory: those of times and of
decimals move with their code from `seed.app.fin-chart`, which builds on
both, and exports again what its users read. `modulate2` builds on both,
and its own reading of times goes. `AGENTS.md` names the two test systems.

### IS as an axis

IS is an axis, as AS and BY are (step B1): its terms, read through
`mfn-is` as before, and its entries, the plain parameters of its value's
presentation: `:places`, a decimal's places, and `:items`, the IS of a
list field's items. An add-on declares its own: the charts' `:counted`.

### The presentations

`modulate2/modulate2.lisp:define-presentation@903c339` registers a
presentation: a test over an IS axis, a
rank, a function presenting a value as text, and one reading text back,
giving the value or a message saying what is required. `select-presentation`
chooses as `select-renderer` does, by rank, the latest registered among
equals. `modulate2` registers those of the values its forms hold:

- **text**, at rank 0: text as it is, any other value as it prints;
- **a whole number**, read by its digits;
- **a decimal**, held exactly, presented with all its IS's `:places` and
  read with no more, or else with the fewest places that write it; a
  decimal held as text is presented as it is;
- **a time**, held in milliseconds, presented as ISO 8601 and read back;
- **a keyword**, presented by its name in lower case and read back as one
  of its node's `:options`, so that no name from a client is interned.

The renderers of entered, chosen and observed fields present their values
through them, a choice's options too, and a list field's items through its
items' IS. `presented-value` is what the envelope compares a draft with.
`validate-submission` reads each field submitted otherwise than as it was
presented, and refuses what its presentation cannot read, every error at
once: a decimal's places are now checked with its form's, where the chart's
form had checked them only after. `modulate2/modulate2.lisp:read-submission@903c339` gives the values a
submission's text reads back into, a field not submitted, or submitted as
it was presented, keeping what it holds.

### The presentation context

What IS cannot carry as plain data a presentation reads from the
presentation context (SEED-D168): a branch gives
`adapt-envelope` a `:context`, kept with its reported state for its call,
and code outside a branch's call binds one with
`with-presentation-context`.

### The chart's form, the first use

The chart's form holds what a figure stores: its anchors' times in
milliseconds, `(:- :time)`, or in a blind view `(:- :time (:counted
:bars))`; their values as exact rationals, `(:float (:places p))`; a choice
as its keyword among its keywords; its ratios as rationals, `(:- (:items
:float))`; and a note's text. The add-on declares IS's `:counted` and
registers the presentation of a counted time, at rank 20, reading the
bars from the context. `mod/seed.mod.fin-chart/form.lisp:submitted-figure@903c339` reads its
submission with `read-submission`, within a context holding its bars, and assembles the
figure; `new-figure` reads the anchors the chart presents with `read-as`.
The hand-written presenters and readers — of times, counts, choices and
ratios — are gone, and the figures' branch gives its envelope stage the
context of a blind analysis's bars.

### Tests

- `seed.app.time.test` and `seed.app.decimal.test`, new: each library
  depending on no system; and the tests of times and of decimals moved from
  `seed.app.fin-chart.test`, with decimals read, recovered from floats and
  held in units of their places.
- `seed.modulate2.test` gains the suite `m2-presentations`: IS an axis of
  terms and entries; a stored value presented by its IS — a decimal with
  its places, a time, a choice and its options, a list's items, text; a
  decimal rounded for its places, and one no decimal writes to six; a
  submission read back into what is stored; a field submitted as
  presented keeping it; what cannot be read an error on its field,
  validation finding the same; a presentation added and chosen by rank,
  and one of lower rank, registered later, not; a presentation reading its
  context, bound or kept by the envelope stage, and an error without it;
  and the envelope comparing drafts with what is presented, and keeping
  its branch's context.
- `seed.mod.fin-chart.test`: the form's fields holding what the figure
  stores, their IS, and their presented text, counts in the context.
- `seed.fin-chart.test`: a Save that cannot be read reporting both its
  errors at once.

Six mutants were run, each failing the tests meant for it: every
submitted field read back, presented or not; a decimal's places ignored;
a choice read as any keyword; the envelope stage's context forgotten;
ranks ignored, which first survived, the presentations being registered
the most specific last, until the test of rank gained one of lower rank
registered later; and the count of bars unregistered.

### Verification

Table: The test systems at `903c339`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.time` | `seed.app.time.test` | 41 | All pass |
| `seed.app.decimal` | `seed.app.decimal.test` | 25 | All pass |
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 605 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 168 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 128, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 184 | All pass |

The sources give no new warning. The page, its client and the add-ons'
scripts are unchanged.

### The check in a browser

For the steward, after a restart, since the figures' form now presents
what a figure stores; restore the prototypes with `git restore
systems/abcd/analyses/` after:

1. EURCAD Proto's `f2`: its form shows `2011-12-14`, `377.68`,
   `2012-02-14`, `509.56`, and its levels from 0 to 100, as before.
2. B: value set to `396.255` and the date to `2012-02-30`, then Save: both
   fields show their errors at once.
3. Analysis 2's `f1`: its form shows counts, `-41` and `0`; Save with
   nothing changed writes the same anchors as before.
4. A trend line's Extend chosen as `right`, then Save: the line extends.
5. No error is logged.

### Files

Table: Files changed in step B6: the code at `903c339`, this Log at
`e063063`.

| File | Action | Description |
|---|---|---|
| `mod/seed.app.time/` | Created | The library of times, and its tests |
| `mod/seed.app.decimal/` | Created | The library of exact decimals, and its tests |
| `mod/seed.app.fin-chart/time.lisp`, `number.lisp`, `test/test-time.lisp` | Deleted | Moved into the libraries |
| `mod/seed.app.fin-chart/package.lisp`, `seed.app.fin-chart.asd`, `test/helpers.lisp`, `test/seed.app.fin-chart.test.asd`, `test/test-figures.lisp` | Modified | Built on the libraries; the moved tests gone |
| `modulate2/modulate2.lisp`, `package.lisp`, `seed.modulate2.asd` | Modified | IS an axis; the presentations; renderers, drafts, validation and reading through them; the libraries |
| `mod/seed.mod.fin-chart/form.lisp` | Modified | The form holding what is stored; the count of bars a presentation; reading through `read-submission` |
| `systems/abcd/seed.lisp` | Modified | The figures' presentation context |
| `test/test-presentations.lisp` | Created | The suite `m2-presentations` |
| `test/helpers-m2.lisp`, `package-m2.lisp`, `seed.modulate2.test.asd` | Modified | The suite and `with-clean-presentations`; `parse-time`; the file |
| `mod/seed.mod.fin-chart/test/test-form.lisp`, `test/test-figures.lisp` | Modified | Stored values and their text; both errors at once |
| `AGENTS.md` | Modified | The two test systems |
| `doc/Log.FormOntology.md` | Modified | This section and its decisions; step B4's commits |

## Update 2026-12-20 — Step B3: defaults as inferred affordances

Landed at `15e4580`: step B3 of SEED-0028, as step C revised it (SEED-D144): the Tier-1
defaults are read as affordances inferred from a sequence's modalities,
held beside what a node declares and ranked below it, as Causeway ranks
an inferred facet below a declared one (SEED-0024; SEED-O85, its Seed).
Phase A had already taken away the flag the finding named; what this step
adds is the declaration and the ranking
(SEED-D169). Neither forms nor charts use it yet.

### The declaration

BY gains the entry `:affording`: a plist of actions, each the control the
node declares for its header — a `:label`, and any of `:args`,
`:submitting` and `:operation`, as `make-control` takes them — or `NIL`,
withholding the action. Only the node concerned declares. A sortable
sequence's drag handle belongs to its marks (SEED-D113), and declaring it
is refused, as is anything else the entry may not hold:

```lisp
(dx (:by :reducing)
    (dx (:by :observing (:affording :remove (:label "Delete tool")) :name :hammer) "Hammer")
    (dx (:by :observing (:affording :remove nil :archive (:label "Archive")) :name :anvil) "Anvil")
    "Wrench")
```

Here the hammer is given "Delete tool" in place of the ×, the anvil no
remove control and an Archive control, and the wrench the ×.

### The ranking

A rendering holds every affordance of a node
(`modulate2/modulate2.lisp:hold-affordance@15e4580`), each by its action and its
source — inferred, attached or declared, the lowest first — and the
controls its header shows are those in effect
(`modulate2/modulate2.lisp:controls-in-effect@15e4580`): for each action, in the
order it was first held, the control of highest rank, the latest held
among equals, unless it withholds the action. What is outranked stays
held, and `rendered-affordances` gives it all. The affordance pass holds
the defaults' controls as inferred, then, for each member, those it
declares, targeting it by its navigation key and acting in its context,
before its controls and stops are settled; the root declares for itself.
The attached rank has no producer until step B5 is weighed.

Whether an item of a sortable sequence is a group is now decided from the
controls in effect, declared ones among them, rather than by the sorting
default from the controls the reducing default gave. Since a named
`:reducing` sequence is a list field, which takes no Tier-1 controls, the
two defaults never met, and nothing rendered before changes.

### Tests

`seed.modulate2.test` gains the suite `m2-affordances`: `:affording` an
entry of BY, refusing a control without a label, keys `make-control`
does not take, an action not a keyword, and the drag handle; a declared
control in place of the inferred, both held, its siblings keeping theirs,
and rendered as a button; a withheld control, its stops counted without
it; an action nothing infers added, by position for a nameless member,
on the root, and on a node in no modality sequence; a declared control
making a sort item a group, its marks and handle the sequence's; ranking
by source and not order, the latest among equals, and a source outside
the ranking refused; and declared controls each rendering's own, the
tree unchanged.

Seven mutants were run, each failing the tests meant for it:
declarations ignored; every affordance shown, none outranked; the first
held in effect, whatever its source; the earliest among equals; a sort
item's group decided from the inferred controls alone; declared controls
targeting nothing; and the entry's check accepting anything.

### Verification

Table: The test systems at `15e4580`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.app.time` | `seed.app.time.test` | 41 | All pass |
| `seed.app.decimal` | `seed.app.decimal.test` | 25 | All pass |
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 635 | All pass |
| `seed.keys` | `seed.keys.test` | 133 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 34 | All pass |
| `portal.demo1` | `seed.cms.test` | 299 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 87 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |
| `seed.app.fin-chart` | `seed.app.fin-chart.test` | 168 | All pass |
| `seed.mod.fin-chart` | `seed.mod.fin-chart.test` | 128, and 33 tests in Node | All pass |
| `abcd` | `seed.fin-chart.test` | 184 | All pass |

The sources give no new warning. The page, its client and the add-ons'
scripts are unchanged.

### The check in a browser

No view declares an affordance, so the check is that nothing has
changed, after a restart:

1. The catalog's Tools: each tool is picked up with Space and moved with
   the arrows, and dragged by its handle, as before.
2. A list field of a Classic record: an item is removed with its ×, and
   one added.
3. The chart's figures: a figure's form shows, and Save writes it.
4. No error is logged.

### Files

Table: Files changed in step B3: the code at `15e4580`, this Log at
`21d2cfe`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | BY's entry `:affording`; affordances held by source and ranked; the pass resolving each member; a sort item's group from the controls in effect |
| `modulate2/package.lisp` | Modified | `rendered-affordances` |
| `test/test-affordances.lisp` | Created | The suite `m2-affordances` |
| `test/helpers-m2.lisp`, `seed.modulate2.test.asd` | Modified | The suite; the file |
| `doc/Log.FormOntology.md` | Modified | This section and its decision; step B6's commits |

## Update 2026-12-21 — Phase B closed

Step B5 was weighed again, as SEED-D144 asks, and deferred: Phase B closes
with B3 (SEED-D170, in SEED-0028). No code
changed.

### B5 weighed

- **Nothing reaches the second tier.** Processors run only through
  `manifest`, from the old grammar's forms; every branch builds its view
  with `dx` or `construct`, and no branch names a processor.
- **Its purpose needs a placement and a use.** The critique's uses — an
  upload component at the end of a list of files, a colour picker for a
  colour specification — would need uploads through the HTTP service and
  the client, or a picker in the client.
- **Two questions wait on it:** the producer of B3's attached rank, and
  SEED-O5, on whether processors should depend on their order, which
  stays open.

### Phase B, as built

Table: Phase B's steps and what they answered.

| Step | Built | Answers |
|---|---|---|
| B1 — Structured axes with typed entries, B2 within it | `fc9660a` | SEED-O87, SEED-O89 |
| B4 — A table of renderers per medium | `2965267` | SEED-O88, in its choice of renderers |
| B6 — Presented values read back | `903c339` | The checkpoint's finding of values presented by hand (SEED-D144) |
| B3 — Defaults as inferred affordances | `15e4580` | SEED-O85's lesson from Causeway, the flag already gone at step A3 |
| B5 — The second tier as the last stage of construction | Deferred | SEED-O5 left open |

### Files

Table: Files changed in closing Phase B.

| File | Action | Description |
|---|---|---|
| `doc/Plan.FormOntology.md` | Modified | The decision closing Phase B; B5 deferred in Phase B and the Roadmap |
| `doc/Log.FormOntology.md` | Modified | This section; step B3's commits |

## Outstanding Work

- The `**Resolution:**` of SEED-O87 and SEED-O89, which step B1 answers,
  for the steward to write.
- The `**Resolution:**` of SEED-O88, in part: step B4 answers its choice of
  renderers, and the frame stage its medium classes.
- Step B5, deferred until a use exercises the second tier, with the
  attached rank of affordances and SEED-O5
  (SEED-D170).
- The frame stage and the retirement of `modulate`, each in a Plan of its
  own.
- SEED-O121 and SEED-O122 remain open: whether a request should keep the
  rendering of its view, and whether a rendering should pass through
  old-grammar components.
