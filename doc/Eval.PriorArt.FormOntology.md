---
id:            SEED-0024
title:         "The Form Ontology: Prior Art"
genre:         Eval
subtype:       prior-art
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
  - SEED-0023
  - SEED-0003
  - SEED-0004
  - SEED-0005
  - SEED-0008
  - SEED-0015
  - SEED-0016
  - SEED-0018
  - SEED-0022
cites:
  - title:     "Magritte — Meta-Described Web Application Development"
    locator:   "L. Renggli, master's thesis, University of Bern, June 2006, https://scg.unibe.ch/archive/masters/Reng06a.pdf"
    external:  true
  - title:     "Magritte — A Meta-Driven Approach to Empower Developers and End Users"
    locator:   "L. Renggli, S. Ducasse and A. Kuhn, MODELS 2007, LNCS 4735, pp. 106–120, https://scg.unibe.ch/archive/papers/Reng07aMagritte.pdf"
    external:  true
  - title:     "Magritte"
    locator:   "https://github.com/magritte-metamodel/magritte at commit d67f3186 (2025-04-29)"
    external:  true
  - title:     "Magritte Rendering in Seaside"
    locator:   "L. Renggli, blog post, 12 August 2008, https://www.lukas-renggli.ch/blog/magritte-rendering"
    external:  true
  - title:     "JSON Forms documentation"
    locator:   "https://jsonforms.io/docs/ (What is JSON Forms?, Architecture, UI Schema, Controls, Rules, Renderer sets) and https://jsonforms.io/faq/ (consulted December 2026)"
    external:  true
  - title:     "JSON Forms"
    locator:   "https://github.com/eclipsesource/jsonforms at commit 0f71ad5d (2026-12-08); issues #2571 (2026-05-07) and #2630 (2026-09-28)"
    external:  true
  - title:     "JSON Forms tutorial: Custom Renderers"
    locator:   "https://jsonforms.io/docs/tutorial/custom-renderers (consulted December 2026)"
    external:  true
  - title:     "JSON Forms community forum"
    locator:   "https://jsonforms.discourse.group/, threads 351 (2021-08), 939 (2022-08) and 1262 (2023-01), answered by Stefan Dirix, a maintainer (consulted December 2026)"
    external:  true
  - title:     "react-jsonschema-form"
    locator:   "https://github.com/rjsf-team/react-jsonschema-form at commit 4460ebc7, packages/docs/docs/api-reference/uiSchema.md"
    external:  true
  - title:     "Apache Causeway documentation"
    locator:   "https://causeway.apache.org/userguide/latest/ (Mixins, UI Layout and Hints, Business Rules, Programming Model) and https://causeway.apache.org/vw/latest/extending/replacing-page-elements.html (consulted December 2026)"
    external:  true
  - title:     "Apache Causeway"
    locator:   "https://github.com/apache/causeway at commit 5d55230b (2026-12-08)"
    external:  true
  - title:     "The Cells Manifesto"
    locator:   "K. Tilton, cells-manifesto.txt in https://github.com/kennytilton/cells at commit 64d05c83 (2023-02-10); also http://smuglispweeny.blogspot.com/2008/02/cells-manifesto.html (2008-02-11)"
    external:  true
  - title:     "Cells"
    locator:   "https://github.com/kennytilton/cells at commit 64d05c83 (2023-02-10); Celtk at commit 86301947 (2010-04-10); Matrix, ARCHITECTURE.md, at commit d3392817 (2026-05-24)"
    external:  true
  - title:     "Cells (CLiki)"
    locator:   "https://www.cliki.net/Cells (consulted December 2026)"
    external:  true
  - title:     "K Reference Manual, Version 2.0"
    locator:   "Kx Systems, 1998 (edition 1, revision 4, distributed with K-Lite); copy at ~/Documents/lit/manuals/kreflite.pdf"
    external:  true
  - title:     "K User Manual"
    locator:   "Kx Systems, 1998, https://nsl.com/k/k2/k295/kusrlite.pdf"
    external:  true
  - title:     "A+ Reference Manual: Dependencies; Callback Functions"
    locator:   "Morgan Stanley, GNU FDL; aplusdev.org, APlusRefV2_17 and _18, via the Internet Archive"
    external:  true
  - title:     "kdb+ and q documentation: Views; .z.vs"
    locator:   "https://code.kx.com/q/learn/views/ and https://code.kx.com/q/ref/dotz/ (consulted December 2026)"
    external:  true
  - title:     "Kona"
    locator:   "https://github.com/kevinlawler/kona at commit ac4e4c51 (2023-06-01)"
    external:  true
  - title:     "A Shallow Introduction to the K Programming Language (2002)"
    locator:   "Hacker News discussion, https://news.ycombinator.com/item?id=23048399 (2020)"
    external:  true
---

# The Form Ontology: Prior Art

This evaluation compares the classes that carry Seed's IS/AS/BY ontology
with five systems that model interface forms, or the values behind them:
Magritte, JSON Forms, Apache Causeway, Cells and the dependencies and
triggers of K. It is the companion of the critique of the form ontology
(SEED-0023), and asks of each system the questions the
critique raised: where what is declared is kept apart from what is
derived, how a concern is structured, how a renderer is chosen, how
derived values propagate, and how a component the data does not imply is
attached from outside. Its lessons are to inform the refactor ahead and the
later work on the ontology. It may grow as other systems are examined; the
questions it raises are carried to the critique, so that they are kept in
one place.

## Method

**The target** is Seed's form ontology as the critique examined it:
`modulate2/modulate2.lisp` at revision `0e77066`, the class
`manifestation` and its subclasses, and the passes over its trees. The
critique's findings and its class table are taken as given. The decisions
the renditions cite are recorded in the ontology's Log (SEED-0003), the
CMS's Plan and Log (SEED-0015, SEED-0016), the wiki's Plan (SEED-0018) and
the sorting Plan (SEED-0022); the Log of the move of `dx` forms to the
ontology (SEED-0004) records how the model reached its present shape.

**The systems** were chosen for the questions they answer. Magritte and
Apache Causeway describe forms by metadata kept apart from the data, as
Seed's annotations do; JSON Forms keeps a schema for the data apart from
a schema for the interface, as IS is apart from AS; Cells is the
counterexample, keeping derived values on the objects themselves and
maintaining them automatically; and K's dependencies and triggers are the
nearest earlier model of declared derivation, which Seed lacks
(SEED-O79). CLIM, Flutter and the side tables of compilers are cited in
the critique, and are not examined again here.

**What was already known.** The interface-models Survey (SEED-0005)
places Naked Objects, schema-driven forms, and A+ and K in the landscape,
and records K's attributes, its K-tree and the removal of its interface.
The Smalltalk evaluation (SEED-0008) has a rendition of Seaside with
Magritte, at the level of whole systems. This evaluation goes narrower: it
reads each system for the mechanisms the critique's questions concern, and
does not repeat what those documents say.

**The evidence standard.** Each system was read in its primary sources —
its documentation, its papers and its code, pinned at a commit in
"cites" — and quotations were checked against them. Paths in a system's
code are given with the commit they were read at. What could not be
confirmed in a primary source is marked "not confirmed". The mappings to
Seed are the evaluator's reading, not the sources' claims.

**Left unexamined:** CLIM and Flutter, for the reason above; other form
and interface frameworks, which may be added as the document grows;
Magritte's GToolkit integration; Causeway's REST and GraphQL viewers;
the interface of K's later versions, of which no primary source was
found; and performance, beyond what the sources report.

## The Shared Scenario

**S1 — The article form.** The CMS's article form: fields gathered into
collections, one nested in another; list fields edited as drafts until a
collection is submitted; controls that submit a named collection
(SEED-D34, SEED-D35, SEED-D95).

**S2 — Sorting.** A list whose members the user reorders, by keyboard or by
dragging, with the move applied to a draft or to the source (SEED-D112,
SEED-D119).

**S3 — A component attached from outside.** A list of uploaded files, whose
data is a plain list of pathnames, to which one branch attaches a dialog
for uploading another at the end of the list; or a colour specification,
as in LASS compiled to CSS, to which a colour picker is attached — not by
default, and with several kinds of picker on offer. In Seed this is the
work of Tier 2's `:adapting` processors (SEED-D16).

**S4 — A derived value.** A value defined by an expression over others — a
total over a form's fields — shown beside its inputs and kept current as
they change (SEED-O79).

**S5 — Two media.** One description rendered for the browser and for a
second medium, such as a terminal.

## The Rubric

Table: The qualities each system is judged against, and what "strong" means for each.

| Code | Quality | What "strong" means |
|---|---|---|
| G1 | Declared apart from derived | What the author declared is held apart from what is derived from it, and rendering does not write into the declaration |
| G2 | One structured object per concern | Each concern is held in one place, and a new concern needs no new slot on a shared class |
| G3 | Choice of renderer | A renderer is chosen by an open rule, and one description serves several media |
| G4 | Derived values | Values derived from others are declared, kept current, ordered, and checked for cycles |
| G5 | Attachment from outside | A component the data does not imply can be attached by one application, without changing the data's value, and with at most a named point of attachment in its declaration |
| G6 | Identity across rebuilds | Derived state and drafts find their node again when the description is rebuilt or reordered |
| G7 | Cost | The vocabulary is small, and the machinery is no larger than the problem needs |

## Rendition: Magritte

Magritte is a meta-description framework for Smalltalk, by Lukas Renggli,
used with Seaside and by the Pier CMS. Its descriptions are objects that
describe a domain object's fields, and from which editors, reports and
validation are built. It was read in Renggli's thesis (2006), the MODELS
2007 paper, and its source at commit `d67f3186`; paths below are relative
to the repository's `source/` directory.

**G1 — Declared apart from derived: strong.** Three things are kept in
three places. The description holds what was declared. The edits are held
in a *memento*: `MACachedMemento` "cache[s] values being read and written
without touching the model. When committing changes, the modifications
will be propagated to the model all at once"
(`Magritte-Model/MACachedMemento.class.st`), in a dictionary keyed by
description. The editor's state — its child components, errors and
read-only mode — is held by the component that renders the container
(`Magritte-Seaside/MAContainerComponent.class.st`). The default,
`MACheckedMemento`, also keeps the original values, and refuses a commit
when the model has been changed elsewhere meanwhile. Rendering does not
write into the description.

**G2 — One structured object per concern: partial.** A description is an
object, of a class per kind of field — string, number, date, file, colour,
relations to one or many — and containers hold them. `MADescription`
declares one instance variable, its accessor; everything else, from label
and priority to conditions and error messages, is kept in a dictionary of
properties, with a default on the class side
(`Magritte-Model/MADescription.class.st`). The class comment of `MAObject`
gives the reason: "I implement a dictionary of properties, so that
extensions can easily store additional data". A package for a medium adds
its own keys by extension methods — the Seaside package adds
`componentClass` and `cssClasses`, the Morphic package `morphicClass` —
without changing the class. A new concern widens nothing. But the
dictionary is flat and untyped: every concern shares it, and nothing
groups the keys that belong together.

**G3 — Choice of renderer: partial.** Each medium has a property naming its
component class, with a list of defaults on the description's class: a
single option defaults to a select list, then a radio group. Layout is
chosen apart from widgets, by the container's `componentRenderer` — a
table or CSS. Renggli describes "a 3 step process: a renderer defines the
markup surrounding the form elements; a view component defines the visual
appearance of every form element, and decorations surround the generated
form" (blog, 2008). One description serves the web and Morphic, which the
MODELS paper shows side by side. But the description itself carries the
names of its renderers, medium by medium.

**G4 — Derived values: weak.** A field can be computed on demand by a
pluggable accessor and marked read-only; a condition can hold between
fields; choices can be computed by a block. There is no dependency or
propagation: visibility is fixed when the editor's children are built, and
a list is refreshed by an explicit call.

**G5 — Attachment from outside: partial.** Descriptions are built afresh
from methods marked with a pragma, and an *extension* method, marked
`<magritteDescription: #descriptionPlace>`, refines a named description
after it is built — making it required, hiding it, or giving it another
component — or removes it by returning nil
(`Magritte-Model/MAPragmaBuilder.class.st`). Magritte has a file
description, whose comment says "My visual representation could be a
file-upload dialog", and a colour description, "My visual representation
could be a color-chooser", for which no medium supplies a component by
default. But an extension applies to every user of the class, not to one
application, and a plain list of pathnames gets an upload dialog only if
it is declared as a file description to begin with.

**G6 — Identity across rebuilds: partial.** A rebuilt description finds its
entries in the memento's dictionaries by equality, which compares the
description's class and accessor; two fields with the same accessor would
collide.

**G7 — Cost: partial.** The authors name the cost, citing Ralph Johnson: "a
metamodel introduces additional complexity… inexperienced developers might
have conceptual problems. Another problem might be a reduced execution
speed" (MODELS 2007, §6). They measured it: over 100 pages and 100
queries, SmallWiki's hard-coded text search took 2,456 ms in all, and
Pier's, driven by descriptions, 8,190 ms. The paper calls this "about 30%
slower"; the figures show Pier taking about 3.3 times as long. They count
among Magritte's limits that its metamodel is bound to the class: "It should be possible to exchange the metamodel on
the fly, and even use multiple metamodels at the same time for the same
underlying domain object" (§6.1). Seed's annotations, attached to values,
avoid that limit.

**Scenario walk-through.** S1: strong for fields, but lists and children
escape the draft. A memento's cache holds the model's own collection, not
a copy; the comment in `MACheckedMemento` explains that copying it "proved
too dangerous", since a model may require a field to point to a
particular collection, and accepts the cost: "Now, outside changes also
'bleed' into caches, but it seems not to matter. If a user was worried
about outside changes, they would use an MACheckedMemento which would flag
the problem during validation". Moving an item up or down changes that
collection in place (`MAOneToManyComponent>>up:`, `self value moveUp:
anElement`), and editing an item opens a form of its own, which commits
to the item when answered (`MAOneToManyComponent>>edit:`). S2: reordering
moves the model's collection directly, as above. S3: by extension,
class-wide. S4: on demand, not kept current. S5: strong.

**Steal:** A dictionary of properties with defaults on the class, as the
storage inside each structured axis. Extensions that refine or remove a
named description after it is built. Drafts in a table keyed by
description, with the original kept to detect conflicts. Layout chosen
apart from widgets.

**Reject:** Renderer classes named on the description. Collections and
nested editors that escape the draft. Identity by equality of accessor.

## Rendition: JSON Forms

JSON Forms, from EclipseSource, renders forms from two JSON documents: a
JSON Schema for the data and a UI schema for the form. It was read in its
documentation, its source at commit `0f71ad5d`, and its issue tracker,
with react-jsonschema-form (rjsf) as a contrast.

**G1 — Declared apart from derived: strong, with exceptions.** "The
data/JSON schema defines the underlying data to be shown in the UI
(objects, properties, and their types); the UI schema defines how this
data is rendered as a form, e.g. the order of controls, their visibility,
and the layout" (What is JSON Forms?). The core state holds the data, the
two schemas and the errors (`packages/core/src/reducers/core.ts`); errors
are one list beside the schemas, which each control filters by its path,
and the schemas are not annotated. The exceptions are instructive. Rule
results are not kept at all but recomputed whenever a control's
properties are mapped. Defaults are written into the data. And the
Angular renderers wrote `readonly` into the UI schema: the maintainers'
own issue #2630 objects that "Toggling the enabled state produces a
different UI schema … it destroys and re-creates the whole detail, losing
any view state", and that "Nested and custom renderers receive a UI
schema containing `readonly` options the user never wrote" — the
critique's finding SEED-O85, reached independently. The
issue records that "The other renderer sets never modify a given schema
or UI schema."

**G2 — One structured object per concern: weak.** The UI schema is a tree
of layouts and controls; a control binds to the data by a `scope`, a JSON
pointer such as `#/properties/name`, and carries a `label` and `options`.
The options are a bag, "often renderer specific and hence need to be
looked up" (UI Schema): sorting buttons, the detail of an array's items
and much else are keys among them. Every concern beyond layout is another
key in one untyped object.

**G3 — Choice of renderer: strong.** A renderer is registered with a
*tester*, a function of the UI-schema element, the data schema and a
context that returns a rank; testers are composed from predicates such as
`isControl`, `formatIs`, `optionIs` and `scopeEndsWith` with `and` and
`or`, and the highest rank wins (`packages/core/src/testers/testers.ts`;
`packages/react/src/JsonForms.tsx`). The shipped renderers rank from 1,
for text, to 4, for dates, and the tutorial ranks a custom renderer at 3
"because the default renderer sets provide a rank with a value of 2".
"The core package is independent of
any UI technology" (Architecture): renderer sets for React Material,
React Vanilla, Angular Material and Vue are separate lists over the same
two schemas, though their coverage differs.

**G4 — Derived values: absent.** "JSON Forms does not offer this
functionality out of the box", Stefan Dirix, a maintainer, answers a
question about computed fields (forum, thread 351); and to another, "Our
rules only have an effect on the UI, they don't modify data" (thread 939).
The FAQ
offers middleware, an `onChange` handler — "only create a new object when
necessary to avoid infinite loops" — or a custom renderer, each of which
writes the derived value back into the data.

**G5 — Attachment from outside: strong.** An application passes its list
of renderers to the form; adding a renderer with a tester on an option in
the UI schema attaches a component to one field without touching the data
schema, and several kinds of colour picker can coexist, each chosen by an
option's value. The point of attachment is named in the UI schema, the
interface's declaration, not in the data's. There is no upload control:
"such a file renderer can be implemented in many different ways, e.g.
storing a path in the data, storing the file encoded in base64 in the
data, uploading the file to a 3rd party service", and "implementing a
custom renderer is not meant to be an escape hatch for the exceptional
case, it's rather a fundamental feature" (Dirix, forum, thread 1262). A tester
keyed on `format` depends on the data schema instead. rjsf, by contrast,
ties colour and file widgets to formats of the data schema by default.

**G6 — Identity across rebuilds: weak.** Controls are identified by data
path, and array items by index (`MaterialArrayLayout.tsx`): moving an item
changes which component shows it.

**G7 — Cost: partial.** A UI schema is generated when none is given, so
the cost of entry is low. The maintainers' own critique, issue #2571, is
that "each renderer derives its own props on every render … Logic leaks
into the 'UI' layer", that changing the label's computation means
overriding every renderer, and that "Every form change re-runs all
mappers". It proposes a tree of "Presentation Nodes that mirrors the
rendered form", built by the core and updated "making sure to keep object
identities for unchanged nodes" — a derived tree beside the declaration,
with stable identity.

**Scenario walk-through.** S1: one data object, edited in place; no drafts
and no submission by collection. S2: one-step moves, as typed actions
(`MOVE`, with from and to), with items keyed by index. S3: strong, by the
renderer registry. S4: by hand, written into the data. S5: strong.

**Steal:** Renderers chosen by ranked tests over the declaration, from a
list each application can extend. Errors and other results in a table
keyed by path, beside the schemas. A layout tree that refers into the data
rather than copying its shape. List operations as typed actions.

**Reject:** Untyped options as the home of every feature. Rule results
recomputed inside each renderer. Identity by index. Derived values
written into the data.

## Rendition: Apache Causeway

Apache Causeway, formerly Apache Isis, is a Java framework in the Naked
Objects tradition: it builds a metamodel of the domain classes and
generates the interface from it. It was read in its documentation and its
source at commit `5d55230b`; paths below are relative to
`core/metamodel/src/main/java/org/apache/causeway/core/metamodel/` unless
given in full.

**G1 — Declared apart from derived: strong.** The metamodel — a
specification per type, with its properties, collections and actions — is
built at startup from the classes, their annotations and their supporting
methods. What an interaction derives from it is kept elsewhere: whether a
member is visible or usable is computed for each call, as a fresh
*consent* (`spec/impl/ObjectMemberAbstract.java`), and a dialog's
parameters, choices and validation are held by a model made for that
interaction, a "Model used to negotiate the parameter values of an action
by means of an UI dialog" (`interactions/managed/ParameterNegotiationModel.java`).
Semantics and layout are declared apart: "Apache Causeway defines its own
@Property annotation for capturing domain semantics. It also provides a
@PropertyLayout for UI hints" (user guide), and a layout file per class,
"Xxx.layout.xml", holds the grid.

**G2 — One structured object per concern: strong.** Each concern is a
*facet*, an object of its own type, and a holder keeps its facets in a map
keyed by facet type (`facetapi/FacetHolderSimple.java`). The javadoc of
`Facet.facetType()` gives the reason: "This therefore allows the (rules of
the) programming model to be varied without impacting the rest of the
framework." Facets of one type are ranked by precedence — fallback,
inferred, low, default, high and others — and "Facets with higher
precedence override facets with lower precedence"
(`facetapi/FacetRanking.java`), so a value inferred and a value declared
are both held, and the declared one wins without overwriting the other.
An extension adds a concern without changing a class: the PDF.js viewer
brings its own annotation, facet and facet factory, and its component
asks whether the facet is present.

**G3 — Choice of renderer: strong.** The Wicket viewer chooses a component
by a chain of factories, each answering whether it applies, applies
exclusively, or does not apply to a kind of component and a model
(`viewers/wicket/ui/.../ComponentFactory.java`, "at the very heart of the
Wicket Objects' model, being an usage of the chain-of-responsibility design
pattern"). The same metamodel serves the Wicket viewer, a REST API and a
GraphQL viewer.

**G4 — Derived values: partial.** A property without a setter is derived,
computed when it is read, and not persisted. Hiding, disabling and
validation are evaluated on demand, in the order "see it, use it, do it"
(user guide, Business Rules). There is no graph of dependencies to keep a
shown value current.

**G5 — Attachment from outside: strong for members.** A *mixin* "acts like
a trait or extension method, allowing one module to contribute behaviour
or derived state to another object", and "the domain object _appears_ in
the UI to have the behaviour, but the underlying domain class being
contributed to does not 'know' this is happening" (user guide, Mixins). A
mixin is a class whose one-argument constructor names the type it
contributes to — a class, an interface, or `Object` — and a contributed
property "should have no side-effects; otherwise the very act of rendering
the domain object would change state". An upload dialog becomes a mixin
action taking a file, placed beside the list of files by its layout. A
widget alone, such as a colour picker for an existing property, still
needs an annotation on the property and a component factory. Contributed
members are shared among the types they are contributed to, with facets
for each target kept in a layer of their own; the class that layers them
"was introduced in response to a couple of bugs originating from having
both the Member and its Peer maintaining their own list of Facet(s), that
may run out of sync" (`facetapi/FacetHolderLayered.java`).

**G6 — Identity across rebuilds: strong.** Every feature has an identifier,
its type and member, and every instance an identifier of its type and key.

**G7 — Cost: weak.** The metamodel is built in many ordered phases, with
facet factories, post-processors and validators, each with an order of its
own. Its documentation names the layout file's weaknesses: "file-based
layouts are not typesafe", and "an invalid XML document could result in no
metadata for the entire class". Ties between facets of equal precedence
are left "unspecified".

**Scenario walk-through.** S1: dialogs negotiate their parameters in a
model of their own; an entity's properties are edited one at a time, and
the framework has no collection drafts. S2: not examined. S3: strong for an
action, by a mixin; weaker for a widget alone. S4: derived on read, not
kept current. S5: strong.

**Steal:** Concerns as typed objects in a map keyed by type. Precedence
between an inferred value and a declared one, in place of a flag. Results
of an interaction in a model made for it. Members contributed to a type
from outside it. Placement apart from semantics: `@ActionLayout`'s
`associateWith` places an action beside a member, while `choicesFrom`
also takes its choices from it.

**Reject:** Contributed members shared among targets with overlays for
each. A metamodel built in many phases. Ties left unspecified.

## Rendition: Cells

Cells, by Kenny Tilton, extends CLOS with dataflow: a slot's value can be
given by a rule over other slots, kept current as they change, and
observed by functions that act on the world. It is the counterexample to
the critique's direction, keeping derived values on the objects
themselves, and was read in the Cells Manifesto, its source at commit
`64d05c83`, the Celtk interface to Tk, and the architecture of its
successor, Matrix.

**G1 — Declared apart from derived: partial.** Each slot is an input, a
ruled cell or a constant, and the difference is enforced: a slot that is
not an input "cannot be SETFed because it is not mediated by a Cell with
:inputp t" (`md-slot-value.lisp`). But rule, input and derived value all
live on the instance — the rules in a slot of their own, the values in the
ordinary slots (`model-object.lisp`). Matrix's guidance points the same
way, within an application built on it: "Do not maintain hidden parallel caches of derived Matrix
state in ordinary mutable fields. If a value is derived from Matrix state
… express it as a formula cell" (`ARCHITECTURE.md`). The claim for the
design is consistency without effort: "Program state guaranteed to be
self-consistent, without programmer effort. Dependencies are identified by
the engine" (Manifesto).

**G2 — One structured object per concern: weak.** A model is a class
defined with `defmodel`, "exactly like DEFCLASS" with options for cells;
each derived value is another slot. Rules can differ by instance — "at and
only at instance initialization time different instances can have
different Cell types and rules specified to mediate the same slot" — but
not the set of slots.

**G3 — Choice of renderer: weak.** The interface is driven by observers,
generic functions run when a slot changes, and each toolkit has its own
classes: Celtk's widget classes create Tk widgets when they awaken
(`tk-object.lisp` in Celtk), Cello draws with OpenGL, and Cells-GTK is a
project of its own. Only the application's model is shared between them;
Matrix likewise has separate wrappers for HTML, React and Flutter.

**G4 — Derived values: strong.** Dependencies are recorded while a rule
runs — "any dynamic read … of a slot of any instance mediated by a Cell …
establishes a runtime dependency" — and dropped when a rule no longer
reads them. The Manifesto states what propagation guarantees:
"recomputation exactly once of all and only state affected by the change
to X", seen by observers only when current. Order is kept by a counter of
"pulses", not a sort, since "conditional branching means newly travelled
paths may emerge on the latest change" (Tilton, slides, 2018). Effects on
the world are deferred until the values are consistent: Celtk sends its
Tk commands through a queue for that reason. Cycles are found only at run
time, and an error stops the engine until it is reset
(`md-slot-value.lisp`, `cells.lisp`).

**G5 — Attachment from outside: partial.** A parent can install rules on
its children's slots, but only on slots their class declares.

**G6 — Identity across rebuilds: partial.** A parent's children are a
ruled slot, and children dropped from it are destroyed
(`propagate.lisp`). To keep a child, a rule must find it again by key,
as `family-values` does (`family-values.lisp`); sorting children uses an
observer, "cellular trick to avoid cyclicity".

**G7 — Cost: weak.** "No documentation other than the test suite"
(README); the Manifesto quotes Peter Seibel: "I couldn't find anything
that explained what [Cells] was and why I should care". A dependency read
through a local binding is recorded whether or not the branch taking it
runs, "which is a lie" (CLiki), and a change inside a hash table is not
seen at all.

**Scenario walk-through.** S1: collection membership, the record a field
edits and the collection a control submits would each be a rule on the
node, and the critique's flag would go, since the engine orders
evaluation; but each would still be a slot. S2: by key and an observer.
S3: by slots the class declares. S4: strong — a total is a rule over its
inputs. S5: a second set of observers or classes.

**Steal:** Inputs told apart from derived values, and enforced.
Dependencies recorded as rules run. A counter by which "current" can be
checked. Effects on the world, rendering among them, deferred until the
values are consistent. Children found again by key.

**Reject:** Derived values stored on the nodes, under one engine's global
state. Rendering as observers on model classes, which binds a tree to one
toolkit. Cycles found only at run time, stopping everything.

## Rendition: K's Dependencies and Triggers

K 2.0, from Kx Systems, attached interfaces to variables through
*attributes*; SEED-0005 describes the model. This rendition reads the
mechanics of its dependencies and triggers, and of the screens built on
them, in the K Reference Manual for version 2.0 (1998; page numbers below
are the manual's unless the K User Manual is named), with the A+ Reference
Manual and the documentation of kdb+'s views for comparison. The K User
Manual's guide to building screens is its third chapter, "Preparing the
Sample Application", which builds a cash machine's list of transactions
from buttons (pp. 29–51).

**G1 — Declared apart from derived: partial.** All that is declared — a
variable, its dependency, its trigger, its display class and the rest of
its attributes — is on the K-tree, the one namespace of the program;
"all screen objects… are global variables in the name space, as are all
their attributes" (p. 15). Where the interface's own state is kept,
neither manual says (not confirmed): the User Manual's appendices cover
only running and configuring K — X fonts and colours on Unix, Windows NT
natively, with a runtime for end users and an option for an HTTP port
(pp. 77–81) — and describe nothing of how the screens were built.
Defaults are implicit: primitive
attributes "have implicit default values, but not explicit ones" (p. 159),
and cannot be read back.

**G2 — One structured object per concern: partial.** A variable's
attributes are a dictionary of their own, open to attributes a user
defines (p. 159), and attributes are variables, with attributes in turn.
But they are flat: format, validation and update are three unrelated
entries, and an attribute belongs to the name, not the value — after
`y: x`, `y` "has not inherited the attributes of x" (User Manual, p. 45).
Layout, though, is kept apart from what it lays out: a form's arrangement,
`..a`, is an attribute of the dictionary, naming its entries in nested
lists whose levels alternate between vertical and horizontal (p. 160), and
it chooses as well as places them — "Which entries are shown and how they
are arranged is controlled by the arrangement attribute" (User Manual,
p. 46). Without it, every entry is shown in a vertical list, in the order
the entries were created (p. 160). The arrangement refers to the entries
by name, as JSON Forms' layout refers into its data and Seed's layout is
a sub-form of AS (SEED-D21).

**G3 — Choice of renderer: weak, with strong defaults.** The display
class, `..c`, is one of a closed list — form, data, chart, plot, button,
check, radio (p. 162) — and the interface was bound to one medium. Within
that list, the defaults follow what the data is: "Every atomic K data
type has a default display", functions among them, with character
strings counted as atoms, and lists and dictionaries of them are shown as
columns, a table in effect (pp. 230–231). A button's value is its action:
"any character vector can be displayed as a button", holding a K
expression "executed whenever the button is pressed" (p. 233). A
container's class shapes the whole: a dictionary whose class is `button`
and whose entries are buttons becomes a pulldown menu, "`button is the
class of the dictionary, but not necessarily the class of the entries"
(pp. 233–234), and a dictionary becomes a form once any entry's class is
set (p. 162; User Manual, p. 46). A radio button takes its choices from
an attribute, the option list `..o`, of which its value must be one
(p. 233), as Seed's `:choosing` takes them from a sub-form of BY.
Presentation can be computed per item: colours and editability may be
functions of an item, which "cannot modify the value of v"
(pp. 161–163).

**G4 — Derived values: strong.** A dependency is "a global variable with an
associated expression… automatically evaluated whenever the variable is
referenced and any of the global variables in the expression have changed
value since the last time the variable was referenced" (p. 35); on a
change, dependents "are marked invalid (and automatically re-evaluated if
displayed on the screen…)" (p. 229). A dependent variable can be assigned,
and keeps the value until an input changes (p. 36). "Cycles in dependency
relations are not permitted" (p. 162), though when they are found is not
stated. Dependencies cover "entire fields — not just … individual cells"
(p. 12). A trigger is "executed immediately whenever the value of the
variable is set or modified" (p. 45), and a set made while it runs does
not run it again (p. 164). An edit on the screen passes through a
pipeline: validation, `..g`, "essentially an inverse to" the format
(p. 165), turns text into a value or signals an error; the update
attribute, `..u`, of the old value and the new, applies it; then,
presumably, the trigger fires (not confirmed: the manual gives no order
between them, nor between a trigger and the invalidation of dependents).
In A+, by contrast, dependencies can be computed item by item, and a
cyclic one "will be satisfied with the previously saved
value", so its result depends on the order of reference. In kdb+, a view
is recomputed only when its inputs have changed, and a loop among views is
"checked during the view recalc".

**G5 — Attachment from outside: partial.** Since attributes are global
variables, any program can set a click or a trigger on a variable another
defined; but each is one string in one slot, which a second program
replaces, and a new kind of component cannot be added to the closed list
of classes.

**G6 — Identity across rebuilds: weak.** Identity is the name.
Reassigning a directory "has the effect of invalidating any
spreadsheet-like relationships involving its entries" (User Manual,
p. 42).

**G7 — Cost: strong.** The whole model is a handful of attributes; its
costs are code held in strings, and whole fields recomputed for a change
to one item.

**Scenario walk-through.** S1: a form is a dictionary of variables shown
together, edited in place, with no drafts or submission; data of the
wrong type typed into a widget gives the widget the title "Error", which
the Escape key clears (User Manual, p. 81) — an error shown by the medium,
as Seed's are (SEED-D107). S2: not supported as such. S3: a
trigger or a click from outside, but no new component. S4: strong — a
dependency shown beside its inputs. S5: no; one medium. Kona, an
open-source K3, parses attributes but implements neither dependencies nor
triggers (tested at commit `ac4e4c51`).

**Steal:** A dependency invalidated on change and recomputed lazily when
referenced or shown. Assignment that overrides a dependency until an input
changes. Validation as the inverse of format, refusing by signal. An
update hook given the old value and the new. Presentation computed per
item and unable to change the value. A layout on the container that names
the entries it shows. Default displays chosen by what the data is — the
use of IS in rendering that Seed has yet to make.

**Reject:** Code in strings, one slot per hook. A closed list of display
classes. Defaults that cannot be read. Identity by name alone.

## Rendition: Seed

Seed as the critique found it at `0e77066`, scored on the same rubric.

**G1 — Declared apart from derived: weak.** Rendering resolves membership
and applies the Tier-1 defaults, writing their results into the nodes
(SEED-O85, SEED-O86). Drafts, though,
are kept apart, as reported state owned by the server (SEED-D34), and
errors beside them (SEED-D107).

**G2 — One structured object per concern: weak.** The axes are data, not
classes (SEED-D15), but each is spread over several slots, and features
have widened the base class from eight slots to eighteen
(SEED-O87, SEED-O89).

**G3 — Choice of renderer: partial.** `generate` dispatches on the medium
and the structural class, and the medium classes come from the old system
(SEED-O88). Within an atom, the method chooses by a
`case` on the first modality
(`modulate2/modulate2.lisp:generate@0e77066`, the method on `mfn-atom`),
so a new modality, such as `:linking` (SEED-D81), needs no slot but does
need a new branch in that method.

**G4 — Derived values: absent.** Derived values are computed by branch
code, and propagation is written by hand (SEED-O79).

**G5 — Attachment from outside: strong in design, unexercised.** A form
names the hooks a node is receptive to in its BY, as
`(:adapting :upload-spec)`, and a branch supplies the processors that
answer them (SEED-D16); a hook no processor answers is skipped. The hook
is the named point of attachment G5 allows, and it is written in the
annotation on the data itself, where JSON Forms names its option in the
UI schema; the data's value is untouched. The data says only where it may
be adapted; what is attached belongs to the branch. No branch supplies a
processor yet.

**G6 — Identity across rebuilds: strong for named members, positional for
anonymous ones (SEED-D40).** A tree is rebuilt for each request, and what
outlasts one is keyed by name, record or value: drafts (SEED-D34,
SEED-D102), navigation keys (SEED-D40) and the keys of sortable items
(SEED-D113). A member with neither a name nor a record takes its position
as its navigation key, as JSON Forms' items do; only sortable sequences
key such members by value.

**G7 — Cost: partial.** The vocabulary of the three axes is small, and one
class serves every node; but that class's size is the critique's subject.

**Scenario walk-through.** S1: strong, with drafts of list fields
(SEED-D95). S2: strong (SEED-0022). S3: by design. S4: absent. S5: the
terminal medium is defined but not rendered for.

## Comparison

Table: The five systems and Seed against the rubric, in brief.

| System | G1 Declared apart | G2 Concerns | G3 Renderer | G4 Derived values | G5 From outside | G6 Identity | G7 Cost |
|---|---|---|---|---|---|---|---|
| Magritte | Strong: description, memento, component | Partial: a flat dictionary of properties | Partial: a renderer named per medium | Weak: on demand | Partial: extensions, class-wide | Partial: by equality | Partial |
| JSON Forms | Strong, with exceptions | Weak: untyped options | Strong: ranked testers | Absent | Strong: the renderer list | Weak: by index | Partial |
| Causeway | Strong: models per interaction | Strong: facets keyed by type | Strong: a chain of factories | Partial: on read | Strong for members: mixins | Strong | Weak |
| Cells | Partial: on the node, enforced | Weak: a slot each | Weak: observers per toolkit | Strong | Partial | Partial: by key, by hand | Weak |
| K | Partial: all on the K-tree | Partial: a flat dictionary; layout on the container | Weak: a closed list, with defaults by type of data | Strong | Partial: one slot per hook | Weak: by name | Strong |
| Seed at `0e77066` | Weak | Weak | Partial | Absent | Strong in design: a hook named in the annotation | Strong for named members, positional for anonymous ones | Partial |

## Synthesis

No system examined is strong on every quality, but the strongest answer
to each of the critique's questions is found in one of them, and the
answers fit together.

**Concerns as typed objects.** Causeway holds each concern as a facet in a
map keyed by its type, and Magritte keeps the properties of a description
in a dictionary with defaults on the class; both let a feature add a
concern without widening a class, which is the answer to
SEED-O89. JSON Forms shows what happens when the
dictionary is untyped and shared: its options became the home of every
feature. Structured AS and BY objects (SEED-O87) would
take the middle course: an object per axis, holding its sub-forms as typed
entries, with room for entries a feature adds.

**Precedence in place of a flag.** Causeway holds an inferred facet and a
declared one together, ranked, and the declared one wins. The Tier-1
defaults could be read the same way — affordances inferred from the
modalities, ranked below what a form declares and what Tier 2 attaches —
and `%defaults-applied` would have nothing to guard
(SEED-O85).

**Results beside the declaration.** Causeway keeps what an interaction
derives in a model made for it; JSON Forms keeps errors beside its
schemas, and its maintainers propose a tree of presentation nodes beside
the declaration, keeping identity for unchanged nodes (issue #2571);
Magritte keeps edits in mementos keyed by description. Each supports
SEED-O86's direction. JSON Forms' issue #2630 is
SEED-O85 found independently: renderers that wrote into
the UI schema lost view state and showed nested renderers options no one
wrote.

**The counterexample.** Cells keeps derived values on the nodes and makes
that safe: inputs are told apart from derived values and the difference
enforced, dependencies are recorded as rules run, and effects are deferred
until values are consistent. It would remove the critique's flag, but not
the widening of the class, and its rendering by observers binds a tree to
one toolkit. Its discipline is worth adopting with the storage beside the
tree: a pass's results declared as its outputs, never assigned by other
code, and rendering run only once they are complete.

**Choosing renderers.** JSON Forms chooses by ranked tests over the
declaration, and Causeway by a chain of factories that may claim a case
exclusively; in both, an application extends the choice by adding to a
list. Seed's generic functions are open to new classes and media, but
within an atom the choice is a closed `case` on the first modality. A
table of renderers per medium, keyed by tests over the axes, would make a
new modality an entry rather than an edit, and would give the medium
classes a natural home once they leave the old system
(SEED-O88). Magritte's renderer names on the description
are the thing to avoid.

**Attaching from outside.** Seed's design holds up against the others.
Causeway's mixins attach a member to every instance of a type; Magritte's
extensions refine a description for every user of a class; JSON Forms'
renderer list is the application's, keyed by an option in the UI schema.
Seed's `:adapting` divides the decision as JSON Forms does, between a
declaration that names where a component may be attached and an
application that decides what is attached. The difference is where the
name is written: JSON Forms writes its option in the UI schema, apart
from the data's schema, where Seed writes the hook in the annotation on
the data itself, its one declaration. The branch decides what is
attached — an upload
dialog, or one of several colour pickers — so the same data expresses
differently in different branches. What the others add is a placement for
what is attached: Causeway's layout places a contributed action beside the
member it concerns.

**Drafts.** Magritte's mementos confirm SEED-D34's design — edits in a
table keyed by field, apart from the data, committed together, checked for
conflicts — and show what it already avoids: Magritte's lists and nested
editors escape the draft, where Seed drafts list fields (SEED-D95).

**Derived values.** K and Cells answer SEED-O79 from two sides. K declares
a dependency as an attribute of a variable, invalidated on change and
recomputed when referenced or shown; Cells records dependencies as rules
run and propagates each change once. In the refactored model a
dependency's value would be one more result beside the tree, computed by a
pass with declared inputs. This is for the later work on the ontology,
not the refactor.

**Identity.** Seed's keys — names, records, and values for sortable items —
are stronger than JSON Forms' indices or Magritte's equality of accessor,
and match Causeway's identifiers. Tables beside the tree can be keyed by
them, except for anonymous members, which are keyed by position
(SEED-D40) as JSON Forms' items are; a table that must outlast a reorder
needs those members named, or keyed by value as sortable items are.

**Cost.** Causeway's many phases, Magritte's measured slowdown (a search
driven by descriptions taking about 3.3 times as long as a hard-coded
one), the
documentation of Cells and CLIM's warning in the critique all point the
same way: the separation should come with few kinds of thing, each with a
named place. K's handful of attributes is the measure of how small the
vocabulary can be.

**Carried to the critique.** The lessons bearing on each finding are
recorded in the Seeds of SEED-O85 to
SEED-O89 and in the critique's Synthesis, so that the
questions for the refactor Plan are kept in one place.
