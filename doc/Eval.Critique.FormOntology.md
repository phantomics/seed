---
id:            SEED-0023
title:         "The Form Ontology: Critique"
genre:         Eval
subtype:       critique
scope:         project
project:       Seed
component:     modulate2
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-12
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0003
  - SEED-0004
  - SEED-0005
  - SEED-0009
  - SEED-0015
  - SEED-0016
  - SEED-0017
  - SEED-0021
  - SEED-0022
  - SEED-0024
  - VOX-DRAFT-vox
cites:
  - title:     "Flutter architectural overview"
    locator:   "https://docs.flutter.dev/resources/architectural-overview (Flutter 3.50; consulted December 2026)"
    external:  true
  - title:     "Inside Flutter"
    locator:   "https://docs.flutter.dev/resources/inside-flutter (Flutter 3.50; consulted December 2026)"
    external:  true
  - title:     "Flutter API: Widget, Widget.canUpdate, InheritedWidget, ParentData, ParentDataWidget"
    locator:   "https://api.flutter.dev/flutter/widgets/ and /rendering/ (consulted December 2026)"
    external:  true
  - title:     "Semantics of context-free languages"
    locator:   "D. E. Knuth, Mathematical Systems Theory 2 (1968) 127–145, doi:10.1007/BF01692511 (abstract consulted)"
    external:  true
  - title:     "Persistence, façades and Roslyn's red-green trees"
    locator:   "Eric Lippert, https://ericlippert.com/2012/06/08/red-green-trees/ (June 2012, with 2020 commentary)"
    external:  true
  - title:     "Work with the .NET Compiler Platform SDK semantic model"
    locator:   "Microsoft Learn, https://learn.microsoft.com/en-us/dotnet/csharp/roslyn-sdk/work-with-semantics (consulted December 2026)"
    external:  true
  - title:     "rust-analyzer: Architecture"
    locator:   "github.com/rust-lang/rust-analyzer, docs/book/src/contributing/architecture.md at commit faf2643b"
    external:  true
  - title:     "Common Lisp Interface Manager CLIM II Specification"
    locator:   "HTML edition by Gilbert Baumann, http://bauhh.dyndns.org:8000/clim-spec/index.html (consulted December 2026); TeX source in McCLIM, Documentation/Specification/ at commit f2230fc6"
    external:  true
  - title:     "McCLIM"
    locator:   "https://codeberg.org/McCLIM/McCLIM at commit f2230fc6 (2026-11-26); the GitHub mirror is frozen at c5bc6cb7 (2023-03-13)"
    external:  true
  - title:     "A Free Implementation of CLIM"
    locator:   "R. Strandh and T. Moore, 2002, https://mcclim.common-lisp.dev/static/documents/clim-paper.pdf"
    external:  true
  - title:     "An Implementation of CLIM Presentation Types"
    locator:   "T. Moore, Journal of Universal Computer Science 14(20), 2008, https://www.jucs.org/jucs_14_20/an_implementation_of_clim/jucs_14_20_3358_3369_moore.pdf"
    external:  true
  - title:     "A Guided Tour of CLIM"
    locator:   "R. Rao, W. M. York and D. Doughty, 1991, updated by C. Fruhwirth, 2006, https://mcclim.common-lisp.dev/static/documents/guided-tour.pdf"
    external:  true
  - title:     "Lisp GUIs"
    locator:   "R. P. Goldman, slides for TC Lispers, 2009-08-18, http://nklein.com/wp-content/uploads/2009/12/lisp-guis.pdf"
    external:  true
  - title:     "McCLIM Demonstration"
    locator:   "D. Kochmański, European Lisp Symposium 2017, https://mcclim.common-lisp.dev/static/documents/mcclim-demo.pdf"
    external:  true
open-questions:
  - SEED-O85
  - SEED-O86
  - SEED-O87
  - SEED-O88
  - SEED-O89
  - SEED-O90
---

# The Form Ontology: Critique

This critique examines the classes that carry Seed's IS/AS/BY ontology in
`modulate2` — chiefly the `manifestation` class, whose slots have grown from
eight to eighteen since it was introduced (SEED-D15) — and asks whether
they can serve as Seed's one model of interface forms. That model must soon
supplant the old `modulate` system, whose own classes give the critique its
comparison. The critique is to inform the refactor immediately ahead and
the continuing work on the ontology; like the other evaluations, it may
grow as the work proceeds and as more prior art is examined.

## Method

**The target.** `modulate2/modulate2.lisp` at revision `0e77066`: the class
`manifestation` and its subclasses `mfn-atom`, `mfn-sequence` and
`mfn-container`; construction by
`modulate2/modulate2.lisp:express-new@0e77066` and
`modulate2/modulate2.lisp:construct@0e77066`, with the axes parsed by
`modulate2/modulate2.lisp:parse-as-spec@0e77066` and
`modulate2/modulate2.lisp:parse-by-spec@0e77066`; the passes over the tree;
and rendering by `generate`. The decisions behind them are in the Logs of
the ontology (SEED-0003, SEED-0004) and of the CMS (SEED-0016), the CMS's
Plan (SEED-0015) and the sorting Plan (SEED-0022). The old system is
`modulate/modulate.lisp` at the same revision.

**The stance** is a pre-mortem: suppose that, as Seed grows — sheets,
charts, drawing, a terminal medium, branches in other images — the class
has become unmanageable; what in its present shape would have caused that?

**Independence.** The critic is not independent: this critique was
written by an assistant in conversation with the system's author, whose
own remark that the class was "approaching god-struct status" prompted it,
and who proposed the treatment of its slots that the Synthesis develops.

**The evidence standard.** Each finding rests on pinned code references or
decision records, and on counts of where each slot is read and written,
made by searching the code at the target revision. Prior art is cited:
CLIM, the Common Lisp Interface Manager, read in its specification and in
McCLIM's source; Flutter's three trees; and the practice in compilers of
keeping analysis beside a syntax tree rather than in it. Quotations were
checked against the sources. Section numbers of the CLIM specification in
chapter 23 were confirmed against its HTML edition; those in chapters 21,
26, 27 and 28 follow the order of its TeX source and are not confirmed.

**Left unexamined:** the internals of the `generate` methods beyond where
they touch the tree's slots; the `:adapting` processors branches supply,
of which none exist yet; the old grammar's views, beyond the old system's
classes; performance; and the browser client.

## The Shared Scenario

**S1 — The CMS's article form.** A collection of fields with a nested
metadata panel, list fields edited as drafts, errors annotated, labels, and
controls that submit (SEED-D35, SEED-D95, SEED-D96, SEED-D107).

**S2 — Sorting.** The catalog's tools and the Categories list made
sortable: keys, records, drag handles (SEED-D111–SEED-D119).

**S3 — One tree, rendered twice.** The same tree counted and then rendered,
as the navigation projection does (SEED-D38), on which the keymapping
architecture builds (SEED-0017), or rendered for two media — the browser
and a terminal, for which the old system already defines a medium class.

**S4 — A new modality or sub-form.** The wiki's links, a modality
(SEED-D81), and sorting's keys and handles, a sub-form and an affordance,
added to the ontology.

**S5 — A form sent to another image.** A form crossing between images, as
data or as instances (SEED-O17, VOX-DRAFT-vox).

**S6 — Retiring the old system.** The portal's frame and the remaining
systems in the old grammar moved to the new one, and `modulate` removed.

## The Rubric

Table: The qualities the class structure is judged against, and what holding up means for each.

| Code | Quality | Holding up means |
|---|---|---|
| C1 | Declaration apart from derivation | What the author wrote can be told from what passes derived, and the first does not change once built |
| C2 | One value per axis | Each of IS, AS and BY is held in one place, with its sub-forms |
| C3 | Rendering as a function | Rendering reads the tree and the medium, and writes nothing into the tree |
| C4 | Independence of medium | The tree holds nothing that depends on the medium it is rendered for |
| C5 | Growth without widening | A new modality, role or affordance needs no new slot on the base class |
| C6 | Explicit passes | Each pass, its order and its results are named, and can be checked |
| C7 | Standing alone | The ontology needs nothing from the old system |

## The Class Today

Table: The slots of `manifestation` and its subclasses at `0e77066`, by what kind of thing each holds, where it is set and where it is read.

| Slot | Kind | Set by | Read by |
|---|---|---|---|
| `%value` | Declared | Construction | Rendering throughout |
| `%is` | Declared | Construction, via `resolve-is`, inferred when absent | `validate-submission` |
| `%as` | Declared: the flat roles only | Construction, via `parse-as-spec` | Rendering, the projection |
| `%by` | Declared: the flat modalities only | Construction, via `parse-by-spec` | Throughout |
| `%name` | Declared | Construction | Throughout |
| `%label` | Declared (SEED-D96) | Construction | Fields, groups |
| `%record` | Declared (SEED-D102) | Construction | Membership, keys |
| `%member` | Part of AS: `(:member …)` | `parse-as-spec` | `resolve-membership` |
| `%submits` | Part of BY: `(:submitting …)` | `parse-by-spec` | `resolve-membership`, rendering |
| `%adapting` | Part of BY: `(:adapting …)` | `parse-by-spec` | `apply-named-processors` |
| `%valence` (sequences) | Part of BY: `(:valence …)` | `parse-by-spec` | Rendering, sorting |
| `%layout` (sequences, containers) | Part of AS: `(:layout …)` | `parse-as-spec` | Rendering |
| `%members` (sequences, containers) | Structure | Construction; rewritten by Tier-2 processors | Throughout |
| `%path` | Position at construction | `express-new` | Nothing |
| `%collections` | Result of the membership pass | `resolve-membership` | Field rendering |
| `%field-record` | Result of the membership pass | `resolve-membership` | Field rendering, drafts |
| `%submits-to` | Result of the membership pass | `resolve-membership` | Control rendering |
| `%controls` | Result of the Tier-1 pass: injected children | `apply-reducing-default`, `apply-sorting-default` | Rendering, the projection |
| `%defaults-applied` | Guard on the Tier-1 pass | `ensure-defaults` | `ensure-defaults` |
| `%sorting` | Result of the Tier-1 pass | `apply-sorting-default` | Rendering, the projection |
| `%context` | The branch it was built in (SEED-D43) | Construction, from `*branch-context*` | Rendering (SEED-D101) |

Of the eighteen slots of the base class, seven hold what the author
declared (value, is, as, by, name, label, record); three hold parts of an
axis, joined on the subclasses by two more; six hold the results of passes
or guard them; one holds a position nothing reads; and one holds the
context in which the node was built.

## Findings

### SEED-O85 — Rendering writes into the tree, and keeps the medium's results there

**Rationale:** SEED-D16 splits expression into two tiers, and the file's
header gives the Tier-1 defaults their place: they are "injected at
generate time when the medium is known" (`modulate2/modulate2.lisp@0e77066`,
its opening comment). What a modality affords depends on the medium, so
the defaults are applied when the medium is in hand. And "the server
resolves membership when it renders" (SEED-D35), once at the root of each
rendering, so that every field and control finds its collection before it
is drawn.
**Objection:** `generate` is not a function of the tree and the medium. Its
around-method resolves membership, writing `%collections`, `%field-record`
and `%submits-to` into the nodes, and runs the Tier-1 defaults, which push
controls and drag handles into `%controls` and write `%sorting` (S2); a flag,
`%defaults-applied`, stops a second rendering from adding them again.
Counting a node's stops for the navigation projection runs the defaults
too. So the tree, built to be independent of the medium, holds after its
first rendering what that medium's defaults made of it, and a second
rendering for another medium — a terminal, say (S3) — would find the first
medium's controls already in place, and the flag set (C3, C4).
**Evidence:** `modulate2/modulate2.lisp:generate@0e77066` (the around-method
on `manifestation`), `modulate2/modulate2.lisp:ensure-defaults@0e77066`,
`modulate2/modulate2.lisp:nav-stop-count@0e77066`,
`modulate2/modulate2.lisp:apply-modality-defaults@0e77066` (dispatched on
the medium); shown by reading which slots each writes.
**Severity:** high
**Seed:** Derive the Tier-1 affordances in a pass for a given medium whose
results are kept beside the tree — controls as generated children of a
rendering, not of the tree — so that rendering reads and does not write,
and the flag has nothing to guard. Flutter keeps what is declared in
immutable widgets and what is derived for drawing in a separate tree of
render objects (Inside Flutter, cited). CLIM goes further for interaction:
what a displayed object affords is never stored, on the object or on its
presentation. Presentation translators are defined in command tables,
keyed by the type presented, the type wanted and the gesture, and the
applicable ones are found anew each time input is awaited, from the
presentation's type, the input context and the command table in force
(CLIM II §23.5, §23.7.1, §23.7.4; McCLIM
`Toolkits/CLIM/presentations/translators.lisp` at `f2230fc6`, cited). Seed's
Tier-1 defaults are already rules of this kind — a modality and a medium
determine an affordance — and their results need not outlive a rendering.
Two lessons from the prior-art evaluation
(SEED-0024) bear on this finding. JSON Forms'
maintainers reached it independently: renderers that wrote `readonly`
into the UI schema lost view state and showed nested renderers options no
one wrote (issue #2630). And Apache Causeway holds an inferred facet and a
declared one together, ranked by precedence, so that the declared one
wins without overwriting the other: read the same way, the Tier-1
defaults would be inferred affordances, ranked below what a form declares
and what Tier 2 attaches, and the flag would have nothing to guard.

**Resolution:** 2026-12-16 — accepted: answered by SEED-D124, SEED-D125
and SEED-D126, in the Plan for the form ontology's refactor (SEED-0028).
A rendering, made for the root of each call of `generate`, runs the passes
over the tree and keeps their results in tables of its own; the Tier-1
defaults return what they make, and the controls they generate belong to
the rendering, not the tree; generation reads the tree and writes nothing
into it, and the flag that guarded the defaults is gone. Built at step A3
of SEED-0028 (`9209af1`), where tests show a tree unchanged by rendering it
and two renderings of one tree agreeing. A second medium can now render a
tree a first has rendered; none yet does, since the defaults and `generate`
are defined for the web alone.

### SEED-O86 — The results of passes are kept on the nodes

**Rationale:** SEED-D15 placed `controls` on the class from the start, and
SEED-D35 decided that "manifestations gain slots for membership and the
collection a control submits". Keeping each pass's results on the node it
concerns lets rendering read them where it already is, with no lookup.
**Objection:** Six of the base class's eighteen slots hold a pass's results
or guard a pass, and nothing in the class says which slots are valid before
which pass. In the article form (S1), a field's `%collections` and
`%field-record` are empty, and a control's `%submits-to`, until membership
has been resolved; a sequence's members have no `%sorting` until the
defaults have run (S2); and the order of the passes is fixed only by the
code that calls them (C1, C6). Every pass added widens the base class, and every node
carries every pass's slots, though most apply to fields, submitting
controls or sortable items alone (C5). SEED-O5's question of order among
the Tier-2 processors is harder to answer while passes see each other's
writes in the nodes themselves.
**Evidence:** "The Class Today"; `modulate2/modulate2.lisp:resolve-membership@0e77066`,
`modulate2/modulate2.lisp:apply-reducing-default@0e77066`,
`modulate2/modulate2.lisp:apply-sorting-default@0e77066`; SEED-D15,
SEED-D35, SEED-O5.
**Severity:** medium
**Seed:** Keep each pass's results in a table of its own, keyed by node,
beside a tree the passes do not change. Compilers keep semantic analysis
apart from the syntax tree for the same reasons: rust-analyzer's
architecture states that its "syntax tree is a value type … doesn't store
semantic info", and Roslyn answers semantic questions from a separate
semantic model (cited). Knuth's attribute grammars give a vocabulary for
the results: inherited ones flow down, as a field's collection and record
do; synthesized ones flow up, as a group's count of stops does. CLIM, the
nearest prior art in Lisp, keeps the same division between the object and
its display: a presentation is an output record created when an object is
displayed, holding the object, its presentation type, the view and little
else (CLIM II §23.2; McCLIM's `presentation-mixin` in
`Toolkits/CLIM/presentations/presentation-types.lisp` at `f2230fc6`), and the
state of incremental redisplay — each record's `unique-id`, its cached
value, whether it has changed — is kept in updating output records in the
output tree, never on the application's objects (CLIM II §21.2, not
confirmed; McCLIM's `standard-updating-output-record` in
`Toolkits/CLIM/extended-output/output-record.lisp` at `f2230fc6`).
Causeway keeps what an interaction derives in a model made for that
interaction, and Magritte keeps edits in mementos keyed by description;
Cells, the counterexample, keeps derived values on the nodes and makes
that safe by telling inputs from derived values, recording dependencies,
and deferring effects until values are consistent — a discipline worth
keeping with the storage beside the tree, each pass's results declared as
its outputs and assigned by nothing else
(SEED-0024).

**Resolution:** 2026-12-16 — accepted: answered by SEED-D124 andSEED-D125,
in SEED-0028. The six slots holding a pass's results or guarding one —
`%collections`, `%field-record`, `%submits-to`, `%controls`, `%sorting` and
`%defaults-applied` — leave the class for the tables of a rendering, and the
passes run in a declared order: membership from the root down, affordances
and stops from the leaves up, then generation. A pass added later adds a
table, not a slot. Built at step A3 of SEED-0028 (`9209af1`). The order
among the second tier's processors remains open (SEED-O5).

### SEED-O87 — Each axis is split across slots

**Rationale:** Layout is "a structured AS sub-form" (SEED-D21), and
membership, submission, processors and grouping are written as sub-forms of
AS and BY in the forms themselves. `parse-as-spec` and `parse-by-spec`
separate the flat keywords from the sub-forms, so that rendering can test a
modality with `member` and reach a sub-form by its accessor.
**Objection:** The AS and BY slots hold only flat keywords; the rest of each
axis is spread over `%member`, `%layout`, `%submits`, `%adapting` and
`%valence`, two of them on the subclasses alone. An axis is therefore not
one value: to know a node's BY, one reads four slots (C2). Each new sub-form
has so far meant a new slot, and the parsing functions must learn each
(C5). Of the additions in S4, the `:linking` modality needed nothing, but
sorting's keys brought one more slot, `%sorting`, holding what the
default derives for each item. SEED-D15 made the axes slot data rather than classes; the data has
become several slots per axis.
**Evidence:** `modulate2/modulate2.lisp:parse-by-spec@0e77066` (its
docstring: "returns four values: the modality keyword list, the valence
spec …, the list of :adapting hook keywords …, and … what it submits");
`modulate2/modulate2.lisp:parse-as-spec@0e77066`; SEED-D15, SEED-D21.
**Severity:** medium
**Seed:** Make AS and BY structured objects, each holding its flat terms and
its sub-forms — an AS holding roles, membership and layout; a BY holding
modalities, submission, processors, valence and, in time, sorting's
parameters — with the manifestation holding one of each. The old system
already kept roles as objects of their own, instances of `uir-*` classes in
a list on the component (`modulate/modulate.lisp:has-role@0e77066`), though
as classes per role, which SEED-D15 rightly rejected as combinatorial.
CLIM's presentation type specifiers show one shape such an object can take:
a name, parameters and options in one value, `((name parameters…)
options…)`, where the parameters narrow which objects belong to the type
and the options "affect the use or appearance of the presentation, but not
its semantic meaning" (CLIM II §23.3, cited) — the place Seed's layout
would take in a structured AS. Causeway holds each concern as a facet in a
map keyed by its type, and Magritte keeps a description's properties in a
dictionary with defaults on the class; JSON Forms shows the risk of the
untyped alternative, its `options` having become the home of every
feature (SEED-0024). An axis object holding its
sub-forms as typed entries would take the middle course.

**Resolution:** 2026-12-21 — accepted: answered by SEED-D144, in
SEED-0028, and SEED-D164 and SEED-D165, in SEED-0031. Built at step B1
(`fc9660a`). Each axis is one value, a structure of plain data holding its
terms and its typed entries: AS its roles, layout and membership; BY its
modalities, submission, the second tier's hooks, valence, a choice's
options, a cycle's display and a control's operation in the client. An
entry is declared once with `define-axis-entry` — how it is read, checked,
defaulted and written back — and a sub-form no entry declares is refused.
`%member`, `%submits`, `%adapting`, `%valence` and `%layout` left the
classes for entries, and their readers are kept over the axes. Step B6
(`903c339`) made IS an axis too, and steps B6 and B3 (`15e4580`) added
entries, not slots: IS's `:places` and `:items`, an add-on's `:counted`,
and BY's `:affording`.

### SEED-O88 — The ontology takes its medium and rendering from the old system

**Rationale:** SEED-D17 kept the dependency between the systems acyclic —
`modulate2` depends on `modulate`, never the reverse — with hooks through
which `modulate` delegates the new grammar, so that forms could move to the
new grammar one at a time while both systems ran.
**Objection:** The medium classes (`ui-medium`, `uim-web`, `uim-terminal`)
and `render` are defined in `modulate`, and `modulate2` imports them; its
`generate` methods are specialised on `seed.modulate::uim-web`. The
ontology cannot stand alone, and `modulate` cannot be removed until they
move (C7, S6).
**Evidence:** `modulate2/package.lisp@0e77066` (its
`shadowing-import-from #:seed.modulate #:uim-web #:render`);
`modulate/modulate.lisp:ui-medium@0e77066`; SEED-D17.
**Severity:** medium
**Seed:** Move the medium classes and `render` into `modulate2`, or into a
small system of their own that both depend on, as the first step of
retiring `modulate`; the hooks of SEED-D17 then run the other way until the
old grammar's last views are gone. In CLIM the counterpart of the medium,
the view (`textual-view`, `gadget-view` and others), belongs to the core
of the presentation model, and presentation methods dispatch on the
presentation type and the view together (CLIM II §23.3.3, §23.6, cited), as
Seed's `generate` dispatches on the medium and the class. Within an atom,
though, the choice is a closed `case` on the first modality, so a new
modality needs a new branch in that method. JSON Forms chooses renderers
by ranked tests over the declaration, and Causeway by a chain of
factories; in both an application extends the choice by adding to a list
(SEED-0024). A table of renderers per medium,
keyed by tests over the axes, would make a new modality an entry rather
than an edit, and would give the medium classes a home once they move.

### SEED-O89 — Each feature has widened the base class

**Rationale:** Each slot was added for a feature that needed it: labels
(SEED-D96), records (SEED-D102), membership and submission (SEED-D35), the
membership pass's results, the branch context (SEED-D43), and sorting's keys
(SEED-D113, SEED-D114).
**Objection:** The base class has grown from the eight slots SEED-D15 gave
it to eighteen, at about one slot per feature, and every node carries every
slot whether or not the feature applies to it. Sheets, charts and drawing
(SEED-0021) and branches in other images (S5) are still to come. The wiki's
links (S4) show the alternative: the `:linking` modality (SEED-D81) needed
no slot, because the value and the modality said enough (C5).
**Evidence:** SEED-D15's list of slots against "The Class Today"; the
`:linking` modality in `modulate2/modulate2.lisp:generate@0e77066`.
**Severity:** medium
**Seed:** With declared data kept to a few slots, the axes as objects
(SEED-O87) and pass results beside the tree
(SEED-O86), a feature adds a sub-form to an axis or a
table to a pass, and the class stays as it is. Causeway's facets and
Magritte's properties both let a feature add a concern without widening a
class (SEED-0024).

**Resolution:** 2026-12-21 — accepted: answered by SEED-D124 to
SEED-D127 and SEED-D144, in SEED-0028, and SEED-D164, in SEED-0031. The
base class holds eight slots again, as SEED-D15 gave it, all of them
declared: the value, the three axes, the name, the label, the record and
the context. Phase A (`9209af1`) moved the passes' results into the tables
of a rendering and removed the path; step B1 (`fc9660a`) moved the axes'
parts into entries. Since then a feature adds an entry to an axis, or a
table to a rendering: B6's presentations and B3's declared affordances
added entries and widened no class, and a test proves a declared entry
leaves the class's slots as they were.

### SEED-O90 — The path is written and never read

**Rationale:** SEED-D40, answering the conflation SEED-O55 found in the old
system's `:meta-path`, separated data addresses from navigation keys, and
decided that "`mfn-path`, the source position `express-new` records, stays
a server-side data address for write-back and is not rendered". The slot's
documentation agrees: a "path from root to this element, for addressing
within a tree".
**Objection:** `express-new` writes `%path`, and nothing reads it. The
write-back it was kept for has come to rest on other keys: drafts are kept
by field name and by the record a collection edits (SEED-D34, SEED-D102),
a sortable item is named by its name, record or value (SEED-D113), and the
catalog's moves resolve those keys against the forms they read
(SEED-D119). A positional path goes stale after an insert or a sort, as
SEED-O55 observed, and none of these paths uses it. The slot is dead
weight on every node (C5).
**Evidence:** `modulate2/modulate2.lisp:express-new@0e77066` writes it;
`mfn-path` occurs elsewhere only in `modulate2/package.lisp@0e77066`'s
exports; SEED-D34, SEED-D40, SEED-D102, SEED-D113, SEED-D119, SEED-O55.
**Severity:** low
**Seed:** Remove the slot and its export. This would supersede SEED-D40's
clause on `mfn-path`, keeping its separation of data addresses from
navigation keys: the data addresses are the names and records above.

**Resolution:** 2026-12-16 — accepted: answered by SEED-D127, in SEED-0028,
which supersedes SEED-D40's clause on `mfn-path`: data addresses are names
and records. The `%path` slot, its accessor and export, and the `path`
arguments of `express-new` and `manifest` are removed; the old grammar's
hook accepts the path it is given and ignores it. Built at step A2 of
SEED-0028 (`e12e953`).

## What Held Up

- **The axes as data, not classes.** SEED-D15's choice against a class for
  each combination of axes holds: the old system's catalogue of component
  and role classes shows the combinatorial cost it avoided, and the wiki's
  `:linking` modality (SEED-D81) was added without a class or a slot.
- **What the data is, apart from the role it plays.** SEED-0005 traces IS
  to CLIM's lattice of presentation types. A presentation type, though,
  answers two questions at once: it says what objects belong to it, and it
  distinguishes, in the Guided Tour's example, an integer 72 shown as a
  heart rate from one shown as a temperature; what an object is beyond
  that is left to its Lisp type. The specification itself leaves open "How
  do they relate to CL types and CLOS classes?" (CLIM II §23.1, cited).
  Seed's IS and AS keep the two questions apart, and neither depends on the
  value's Lisp type alone. The separation holds as declared but is barely
  exercised yet: at `0e77066` only `validate-submission` reads IS, and
  rendering never does. CLIM's types drive both how a value
  is shown and how it is read (SEED-0005), and IS is likely to find more
  uses in rendering — the choice of an input for a field, for one.
- **The declared slots.** Value, IS, AS, BY, name, label and record are what
  an author writes, and they serve every pass; name and record give the
  stable keys sorting relies on (SEED-D113).
- **The context, recorded at construction.** Controls rendered after their
  branch's call has returned need the context they were built in
  (SEED-D43), and a manifestation declares it only where it changes
  (SEED-D101). It belongs with the node.
- **A small structural spine.** Three subclasses — atom, sequence,
  container — and two entry points, `express-new` for `fx` forms and
  `construct` for `dx` forms.

## Synthesis

The findings share one theme: the class holds three kinds of thing at once
— what the author declared, how the axes are structured, and what passes
derived — and the third has grown fastest. The system's author has proposed
a treatment that separates them, which the findings support:

Table: The treatment proposed for the slots, by kind.

| Kind | Slots | Treatment |
|---|---|---|
| Declared | value, is, as, by, name, label, record | Stay on the class |
| Parts of an axis | member (AS); submits, adapting (BY); layout (AS) and valence (BY) on the subclasses | Held by structured AS and BY objects (SEED-O87) |
| Results of passes | collections, field-record, submits-to, controls, defaults-applied, sorting; and path | Kept in tables beside the tree, which stays free of them; controls as generated children; the flag and the path removed (SEED-O85, SEED-O86, SEED-O90) |
| Structure | members, on the subclasses | Stays on the subclasses; Tier 2's rewrite counted as a stage of construction |
| Environment | context | Stays on the class (SEED-D43) |

Tier 2's `:adapting` processors do write into the tree: they may replace
any node, and `map-members` sets a node's `%members` to the results
(`modulate2/modulate2.lisp:apply-named-processors@0e77066`). This is
taken here as the last stage of construction, not as a pass of the kind
the findings object to. `manifest` runs it directly after `express-new`
and returns "a tree ready to render"
(`modulate2/modulate2.lisp:manifest@0e77066`); it is independent of the
medium (SEED-D16), and nothing reads the tree before it finishes. C1's
"once built" is counted from there. The tree is still built afresh for
each request, so a user's change — a sort, say — does not rewrite
`%members` in place: a move is applied to a draft or to the source
(SEED-D112, SEED-D119), and the next tree is built with the members in
their new order. No branch supplies processors at `0e77066`, and nothing
yet calls `manifest`, not even the tests, so the stage has not been
exercised.

Its purpose, though, is one no other part of the model serves: attaching
an ancillary component that is not a natural part of the data it
accompanies. Its first intended use is a list of uploaded files. The data
is a plain list of Lisp pathnames, and nothing in it implies a dialog for
uploading another, but a branch that accepts uploads would attach one, at
the end of the list, by a processor named in the list's `:adapting`
hooks. A colour picker for code that generates colour specifications —
LASS, say, compiled to CSS — is another: a complex construct that should
not be attached by default to every colour specification, the more so
since several kinds of picker could be offered, each by its own
processor. The refactor should keep the stage, and the Plan should place
it among the passes as the last stage of construction. The prior art
supports the design (SEED-0024): Causeway's mixins
and Magritte's extensions attach to every instance of a type or every
user of a class, where `:adapting`, like JSON Forms' renderer list, lets a
declaration name where a component may be attached and the application
decide what is attached. JSON Forms names that point in its UI schema,
apart from the data's schema; Seed names it in the annotation on the data
zitself, leaving the data's value untouched. What the others add is a placement for what is attached, as
Causeway's layout places a contributed action beside the member it
concerns.

Flutter offers a close working model of the result, and Apache Causeway
another, its concerns held as typed facets and each interaction's results
in a model made for it (SEED-0024). Flutter's
widgets are
immutable descriptions — "all their fields must be final" — and cheap to
rebuild; its elements give each placement of a widget an identity and keep
its state; its render objects hold the geometry derived for drawing;
context flows down through a table kept at each element, not through walks
up the tree; and data a parent computes about a child is kept in
`ParentData`, a slot the parent owns, set by an explicit step (Inside
Flutter; Flutter API, cited). In Seed's terms: the manifestation tree would
be the description, the passes' tables the derived layers, and a
rendering's generated children the render tree.

CLIM is the precedent in Lisp, and it puts each kind of thing in its own
place. The application's objects carry nothing about the interface. What
binds an object to a type and a view is a presentation, an output record
made when the object is displayed (§23.2). What a type means and how it is
shown or read are presentation methods, defined once per type and view
(§23.3.3). What a presentation affords is found at interaction time, from
translators kept in command tables (§23.7). And what redisplay must
remember lives in the output tree (§21.2, not confirmed). Its command
tables, which "mediate between an application frame, a set of commands,
and the four interaction styles" (§27.2, not confirmed), gather what Seed
spreads over control banks and branch operations; its dialogs, built by
`accepting-values` (§26, not confirmed), are forms in which each `accept`
presents its current value, as a Seed field shows what it edits.

CLIM also gives a warning. Its specification leaves its own foundations
open, with notes such as "Describe exactly what a presentation is" (§23.2);
its users report a "Huge learning curve" and that "The API is huge"
(Goldman 2009, cited); and one of McCLIM's maintainers names, as "One of the most
discouraging parts of using CLIM", "the software complexity with little
material that helps to understand how to use it" (Kochmański 2017, cited). McCLIM still does not check that
an object belongs to the type it is presented as: the check is commented
out, lest enforcing it break existing programs
(`Toolkits/CLIM/presentations/presentation-types.lisp` at `f2230fc6`). A
separation is worth only as much as its rules are kept, and Seed's should
be small enough to check — a few kinds of thing, each with a named place.

**Themes, by severity.**

- **High:** rendering is not a function (SEED-O85). It
  blocks independence of medium, which the terminal medium and Lexter
  (SEED-0021) will need.
- **Medium:** pass results on the nodes, axes split across slots, growth by
  slot, and the dependence on the old system (SEED-O86 to
  SEED-O89).
- **Low:** the dead path (SEED-O90).

**Seeds for the Plan ahead.**

- **Identity for the tables.** Tables keyed by node need nodes that keep
  their identity for as long as the tables do. A tree is built for each
  request, so tables could live for one rendering, keyed by `eq`; keys that
  outlast a request — for drafts, the visited memory, sorting — are already
  names and records (SEED-D40, SEED-D113), and Flutter's rule, type and key,
  is the same idea. CLIM's `unique-id` is the program's to supply too, and
  is looked up first within the enclosing updating record (§21.2, not
  confirmed; McCLIM's `standard-updating-output-record`), much as Seed's
  navigation keys, which repeat across sequences, are told apart by the
  sequence that holds them (SEED-D113).
- **The order of passes.** Named passes with declared inputs and outputs
  would make the order checkable, which bears on SEED-O5.
- **What crosses between images.** A tree holding only declared data and
  structured axes is what a Datum or Instances payload would carry; the
  passes' tables would be recomputed on arrival (SEED-O17).
- **Retiring `modulate`.** Moving the medium classes and `render` first
  (SEED-O88), then the portal's frame and the systems
  still in the old grammar — the portal, `abcd` and `demo.sheet` — which
  use some thirty of its symbols.

**Not examined:** see "Method". An inventory of the old grammar's
constructs and their equivalents in the new, and further prior art, could
be added as the critique grows.
