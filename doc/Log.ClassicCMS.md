---
id:            SEED-0016
title:         "Classic CMS Development Log"
genre:         Log
scope:         project
project:       Seed
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-03
provenance:
  assistant:   claude-opus-4-6
relates-to:
  - SEED-0015
  - SEED-0011
  - SEED-0003
  - SEED-0004
  - SEED-0017
decisions:
  - SEED-D42
  - SEED-D43
  - SEED-D44
  - SEED-D101
  - SEED-D102
  - SEED-D103
  - SEED-D104
  - SEED-D105
  - SEED-D106
  - SEED-D107
  - SEED-D108
  - SEED-D109
  - SEED-D110
open-questions:
  - SEED-O55
---

# Classic CMS Development Log

This document chronicles the implementation of the Classic CMS interface in
the IS/AS/BY grammar, following the Plan (SEED-0015). It grows
with one Update section per step, as the SpecOps Manifest Log does.

The initial entry records step 0 (diagnosis of the Create failure) and
step 1 (the modulate2 test suite and the `construct` fix). Later steps are
recorded in Update sections as they land: step 2 (working controls),
step 3 (collections), the client test harness, step 4 (the create view)
step 5 (the article list) and step 6 (the edit view) in the updates of
2026-11-20; step 7, the metadata panel, in three parts, in the updates of
2026-11-22 and 2026-11-26; and the preparation of step 8, keyboard
navigation, in the updates of 2026-11-28 and 2026-12-04; and step 8's
parts in the updates that follow them.


## Problem

The CMS's Create button did nothing. The Plan identified three candidates
but had not diagnosed the failure. The old grammar was scheduled for
replacement (SEED-D25), but shared code that the new form
also uses — `fetchContact`, the refresh mechanism, Classic's checks — could
carry the same fault.


## Step 0 — Diagnosis

### The cause

The browser console reported:

```
Alpine Expression Error: Unexpected token 'var'

Expression: "var f=$event.target.closest('.series');if(f){var ti=f.querySelector
('[name=title]');var bo=f.querySelector('[name=body]');fetchContact($event.target,
mode,{action:'create',title:ti?ti.value:'',body:bo?bo.value:''},{next:'refresh'})}"
```

Alpine 3 evaluates an `x-on:` attribute as an expression. It accepts
multi-statement text only when the first token is `let`, `const` or `if`;
otherwise the text is compiled as `result = <text>`, and `var` is not valid
in expression position. The handler began `var f=…`, producing a syntax
error before any code ran. The button silently did nothing.

**Fix:** changing `var` to `let` in the Create script's first declaration
(`systems/demo.access/seed.lisp:render-cms-create@bdf7f99`) caused Alpine
to compile the text as a function body, making the remaining `var`
declarations legal. Create then worked: the article appeared in the list.

The edit view's Save script had the same `var` start. This Log first said
it was fixed in the same commit; it was not. It was fixed at `f55f092`
(`systems/demo.access/seed.lisp:render-cms-edit@f55f092`), and the fix has
not yet been checked in the browser.

### Hypotheses ruled out

Two hypotheses proposed during diagnosis were wrong and are corrected here:

1. **Nested `x-data` scope isolation.** The initial diagnosis proposed that
   the dual-bank-pane's inner `x-data` cut off access to the parent series's
   `mode`. This is incorrect: Alpine 3 nested components can read ancestor
   data. `mode` is in scope inside the frame's swapped content.

2. **`$el` vs `$event.target`.** An earlier change replaced `$el` with
   `$event.target` in the click handler, based on a belief that `$el` in
   Alpine 3 refers to the component root rather than the current element.
   In Alpine 3, `$el` inside an `x-on:` handler is the element the handler
   is on. The change was harmless but unnecessary.

### Server-side findings

Classic's `write-article` was tested with three payload shapes:

- Normal string arguments: succeeds.
- Empty title (`""`): succeeds — Classic creates an article titled `""`.
- Nil title: signals a type error (`NIL is not of type STRING`).

The CMS branch's guard (`(when (and title (plusp (length title))))`) rejects
nil and empty titles, so Classic's type error is not reached in practice.
However, Classic does not enforce "required" on its own: a title of `""`
passes through to the persistence layer. This confirms that "required" must
come from the form's description, bearing on SEED-D28 and
SEED-O46.

### The `form-input` / `field-in` key collision

Both `form-input` and `field-in` are registered in
`platform/browser/pla.browser.maple/maple.lisp@bdf7f99` under the same key,
`:form-input-def`, in `enter-js-element`. The macro uses `setf getf`, so
the second registration overwrites the first. The built client (`int.js`)
contains `fieldIn` and no `formInput`. SEED-D26's claim to
"extend the existing `form-input` function" was corrected in the Plan
revision at `1a8135c`: step 3 writes the form gathering fresh.


## Step 1 — Test suite and construct fix

Landed at `7564294`.

### The test suite

A `seed.modulate2.test` system was created beside the existing
`seed.generate.test`, following the Square standard (FiveAM, wired to
ASDF's `test-op`). It covers six suites:

| Suite | What it tests |
|---|---|
| `m2-is` | `infer-data-character` and `resolve-is`, including the `:-` sentinel |
| `m2-expression` | `express-new`: atoms, sequences, IS sentinel, named forms |
| `m2-construct` | `construct`: atoms, sequences, layout, valence, IS resolution, mixed children |
| `m2-controls` | `make-control` structure, `:reducing` default, `:bare` suppression |
| `m2-rendering` | `generate` for `uim-web`: each modality, provisioning, controls wrapping |
| `m2-bridge` | The three hook variables and round-trip through `dx` |

41 tests, 81 checks, all passing. Tests check manifestation trees and
Spinneret HTML trees, not rendered strings, so they survive markup changes.

The suite uses FiveAM's own assertions only. The Square standard, and the
Plan's description of the suite, also call for cl-hamcrest's matchers;
adopting them is outstanding.

### The construct fix

`modulate2/modulate2.lisp:construct@7564294` was fixed to call `resolve-is`
rather than using the explicit IS directly. Before the fix, the `:-`
sentinel (meaning "inferred type plus asserted specializers") worked in
stored `fx` forms but not in `dx` specs:

```lisp
;; Before: IS used as given — (:- :pathname) stays as (:- :pathname)
:is (or is-spec (list (infer-data-character children)))

;; After: IS resolved — (:- :pathname) becomes (:string :pathname)
:is (resolve-is children is-spec)
```

`resolve-is` was exported from `seed.modulate2` for the tests.


## Design Decisions

### SEED-D42 — Generated handler attributes are a single function call

**Status:** Accepted
**Context:** The Create failure was caused by Alpine 3 rejecting `var` at
the start of an `x-on:` attribute. The inline scripts in the CMS views
are multi-statement JavaScript strings assembled by `format`, which is
fragile, hard to test, and duplicates logic that should live in one place.
**Decision:** A generated `x-on:` attribute contains exactly one function
call, such as `seedSubmit($el, mode)` or `seedActivate($el, mode)`. All
logic lives in named functions defined once in `maple.lisp`. This prevents
the Alpine expression error from recurring and keeps generated markup free
of JavaScript beyond the call.
**Alternatives:** Wrapping statements in an IIFE — works but does not
address the duplication. Using Alpine's `x-on:click="$dispatch('action',
{...})"` — adds an Alpine dependency to the protocol.

The Plan's revision of 2026-11-18 folds this decision into
SEED-D27, which goes further: one delegated listener
handles every control, so generated markup carries no handler code at all,
and any `x-on:` attribute that must still be generated holds a single call.
When that revision is accepted, this record can be marked superseded by it.

### SEED-D43 — The branch context is bound dynamically and recorded when a manifestation is built

**Status:** Accepted
**Context:** SEED-D31 left open where `modulate2` learns the system and
branch when it renders a branch view's root. The `branch` macro builds each
branch's function through `generate/generate.lisp:channel-fns@0478c2e`,
which knows both names when it expands. Some manifestations are built
during one branch's call and rendered during another's: the controls in a
control bank are built by the CMS branch answering
`(:uimod :cbank-primary)`, and rendered by the `:view` branch's render
(SEED-D45). A context read when rendering would label them
with the wrong branch.
**Decision:** `channel-fns` wraps each branch function — both forms it
produces, the composed pipeline and the single function it otherwise
returns as it is — so that a call binds a special variable to the system
and branch. `construct` and `express-new` record the binding in the
manifestations they build, and the web rendering emits the recorded
context on a subtree root. A branch called from another through `grow`
binds its own context for the duration of its call, so nested calls need
no further mechanism.
**Alternatives:**
- Carrying the address on the medium — rejected: a manifestation rendered
  by another branch's render, as bank controls are, would be rendered with
  that branch's medium, so the context would still have to be recorded
  when the manifestation is built.
- Reading the binding when rendering — rejected for the reason in the
  context.

### SEED-D44 — At step 2, regions fall back to a refresh of the whole page

**Status:** Accepted
**Context:** SEED-D33 names the regions a response refreshes but does not
say how a region re-renders. Today `#main` re-renders the whole page on a
`refresh` event, by posting to `/render/`
(`platform/browser/pla.browser.maple/maple.lisp:build-static-page@0478c2e`),
and a branch's frame re-renders its content on `reload`. The control banks
and the content are rendered by separate requests
(SEED-D45).
**Decision:** At step 2 the dispatcher's `seed:refresh` on any region falls
back to triggering `refresh` on `#main`, which re-renders the whole page,
banks included — the effect of today's `{next: 'refresh'}`. Region names
are still rendered and returned, so the protocol does not change when
regions learn to re-render themselves.
**Alternatives:**
- Re-rendering each region by its own request now — deferred until a view
  needs it; while the banks and the content are separate renders,
  refreshing one alone could leave the other stale.
- Triggering the frame's `reload` — rejected: it re-renders the content but
  not the banks.


### SEED-D101 — A manifestation declares its context only where it changes

**Status:** Implemented
**Context:** SEED-D31 puts the address on a branch view's root, but a
manifestation does not know whether it is a root: the same control may be
rendered alone in a frame's request, inside a dual-bank pane that already
declares its branch, or inside another branch's tree. Some manifestations
are built in one branch and rendered by another (SEED-D43).
**Decision:** Both grammars bind `*rendered-context*` to the context of
the innermost root being rendered. A manifestation whose recorded context
is not that context declares its own, with the address and region
attributes, and its members are rendered within it. A manifestation with
no recorded context declares none.
**Alternatives:**
- Every manifestation declaring its context — rejected: the attributes
  would be repeated on every element of a view.
- Only explicitly marked roots declaring it — rejected: the code building
  a manifestation cannot always know where it will be rendered, as the
  bank controls show.

### SEED-D102 — A collection states its record with :record, beside :name

**Status:** Implemented
**Context:** SEED-D34 keys drafts by the record a collection edits — an
article's index, later its URI — but the Plan did not say how a
collection states it. Settled in discussion before step 3.
**Decision:** A collection carries its record as `:record`, beside
`:name`: `(:by :collecting :name :article :record 3)` in a `dx` form, or
`(:record . 3)` in a stored `fx` form. Like `:name`, it identifies rather
than describes, so it sits outside the three axes. A nested collection
without one inherits its parent's; a collection with none, and none
above it, gives its fields no record.
**Alternatives:**
- A relational AS role, `(:as (:edits 3))` — rejected: SEED-D36's
  relational roles name other nodes, and a record is data, not a node.
- A compound name, `:name (:article 3)` — rejected: it complicates every
  place that matches by name.

### SEED-D103 — A self-submitting field names its action in the :submitting sub-form

**Status:** Implemented
**Context:** SEED-D35 says a field that submits itself "names its action
as a control does", but a control's action is in its value, and a field's
value is its datum. Settled in discussion before step 3.
**Decision:** The action is written in the `:submitting` sub-form:
`(:by :entering (:submitting :action :login))`, or
`(:submitting :article :action :save)` when the sub-form also names a
collection. A field that submits but names no action signals a
membership error.
**Alternatives:** The field's name as its action — rejected: it would tie
the branch's actions to its field names.

### SEED-D104 — The envelope is read by a stage that takes the view's forms

**Status:** Implemented
**Context:** `adapt-from-json` keeps only the keys a branch declares,
nested ones included, so a branch reading submissions through it would
list every field name twice: in its forms and in its adapter. Drafts and
focus must also be kept in the session for every branch that has forms
(SEED-D34). Settled in discussion before step 3.
**Decision:** `adapt-envelope` is a stage of a branch's pipeline that
takes a function returning the branch's current view forms. It loads the
branch's drafts and focus into `*reported-state*`, which each branch's
function binds afresh for its call, so that rendering within the call
uses them; accepts drafts and submitted fields only where those forms
declare them (SEED-D28); stores what an envelope reports; answers a
request that only sends drafts itself; and passes a submission to the
branch as a plist. A rejected envelope ends the pipeline with a reply of
`(:error MESSAGE)`. Input that is not an envelope passes through, so
`adapt-from-json` still reads old-style payloads after it.
**Alternatives:** Keeping `adapt-from-json`, with the field names listed
as strong parameters and drafts stored by branch code — rejected: the
field list would be written twice, and every branch would repeat the
draft handling.

### SEED-D105 — The client's requests go out one at a time

**Status:** Implemented
**Context:** Leaving a field sends its draft on `change`, and the click
that caused it sends a submission at once. Both read and write the
branch's drafts in the session, and the server handles requests in
parallel, so one could overwrite the other's change.
**Decision:** The dispatcher's requests — drafts and activations — are
queued on one promise chain, each sent when the one before it has
completed. A failed request is logged and does not stop the queue.
**Alternatives:**
- Making the session's drafts safe for parallel requests on the server —
  deferred: the session store has no locking, and a single user's
  requests rarely need to run in parallel.
- Folding a pending draft into the next submission instead of sending
  it on `change` — rejected as the only means: a draft must also reach
  the server when no submission follows.

### SEED-D106 — Constraints on entry are written on the BY axis

**Status:** Implemented
**Context:** SEED-O46 asks how a constraint such as "required" is written.
The Plan's sketch wrote `(:is :- :required)`, but SEED-D19 confines IS's
second stratum to properties Common Lisp itself has vocabulary for —
plists, alists, pathnames — and "required" is not one. Settled in
discussion before step 4.
**Decision:** A constraint is a property of entry, written on the BY axis:
a required title is `(:by :entering :required)`. Later constraints —
lengths, ranges, formats — follow as BY sub-forms, such as
`(:length 1 200)`. A field's IS still gives the character its value must
have, so a field whose IS is `:integer` must hold a whole number. The web
medium marks a required field `aria-required`. This answers SEED-O46.
**Alternatives:**
- `(:is :- :required)`, as the sketch wrote it — rejected: it would
  stretch SEED-D19, since "required" is not a structural property of the
  data.
- A `(:constraints …)` sub-form grouping every constraint — not chosen:
  it adds a level the common case does not need.

### SEED-D107 — Errors are annotations the medium renders

**Status:** Implemented
**Context:** SEED-O47 asks how errors are represented, and where errors of
a whole form, such as a refused write, are shown. Settled in discussion
before step 4.
**Decision:** Errors are kept in the reported state beside the drafts,
per collection and record, and are not part of the manifestation tree.
The web medium marks an invalid field `aria-invalid`, with its message in
an element `aria-describedby` names, and shows an error of the whole
collection as an element with the role `alert` at the top of the
collection. A successful submit of a collection, clearing its drafts,
clears its errors; discarding a view's drafts discards its errors. This
answers SEED-O47.
**Alternatives:** Error manifestations, with an AS role such as `:error`,
injected beside the fields — rejected: they would change the tree, which
membership and, later, navigation read; as annotations, a terminal can
render the same errors its own way.

### SEED-D108 — A submission's fields are kept as drafts

**Status:** Implemented
**Context:** SEED-D28 keeps a failed submission's values, so that the form
re-renders with them, and SEED-D34 says drafts provide this. Someone has
to store them. Settled in discussion before step 4.
**Decision:** `adapt-envelope` stores a submission's fields as drafts,
like any other value the client reports. A branch whose submission
succeeds calls `clear-drafts`, as it already must; when the submission
fails, the values are already there.
**Alternatives:** The branch storing the submitted values itself, through
a helper, when its validation fails — rejected: every branch would repeat
it, and a branch that forgot would lose the user's input.

### SEED-D109 — The values after :name and :record in a dx form are evaluated

**Status:** Implemented
**Context:** The `dx` macro quotes every list in a new-grammar spec, so
that structured sub-forms such as `(:layout …)` are not evaluated as
calls. The CMS's article form writes its record as `:record (or index
:new)`, so the record stored was the form itself, unevaluated. Drafts
appeared to work, because rendering compared the same unevaluated form;
the text protocol, which asks for the record `:new`, found none.
**Decision:** The value after `:name` or `:record` identifies the node and
may be computed, so `dx` evaluates it whatever its form. Lists elsewhere
in the spec are AS, BY and IS sub-forms, and are still quoted.
**Alternatives:** Requiring computed values to be bound to a variable
first — rejected: the macro would silently store a form whenever the
binding was forgotten, as it did here.

### SEED-D110 — The client builds the same in any image

**Status:** Implemented
**Context:** Parenscript numbers the variables it renames, such as `args1`,
from a global counter, so the same source built different text depending
on what the image had compiled before. The check that the tracked
`int.js` is current then failed in some runs and passed in others.
**Decision:** `build-script-misc` builds the client with Parenscript's
counter starting at zero, so that the same source builds the same script
in any image, and the check compares the tracked client with a fresh
build exactly. A test confirms that compiling other Parenscript first
does not change the build.
**Alternatives:** Making the comparison ignore numbered names — rejected:
it would also hide real changes to names that end in digits.

## Open Questions

### SEED-O55 — Navigation model

The old grammar's `:meta-path` conflates data addresses (positions in the
`fx` source, used for write-back) with interface navigation. It is set
only by `express`, so `dx`-built components get no path, and positional
indices go stale after inserts or sorts. These should be separated: a
data address for write-back (opaque, branch-interpreted, possibly a URI
per SEED-O51) and a navigation model for keyboard focus
(derived from the manifestation tree's AS roles and BY modalities, rendered
as ARIA roles and a roving tabindex, computed from the DOM at key-press
time so it cannot go stale). The navigation model is discussed but not yet
decided; it will be recorded in a Plan revision when settled.

The Plan's revision of 2026-11-18 proposes answers. Data addresses stay on
the server and navigation keys are rendered separately
(SEED-D40). The navigation model is a projection of the
manifestation tree, computed on the server and rendered as markers, with
movement over the tree of forms rather than the page
(SEED-D38) and focus owned by the server
(SEED-D34). The resolution is recorded when the revision
is accepted.

**Resolution:** 2026-12-07 — accepted: answered by the Plan's revision of
2026-11-18 (SEED-0015): data addresses stay on the server, apart from
navigation keys (SEED-D40); the navigation model is a projection of the
manifestation tree, moved through as the tree of forms (SEED-D38); and focus
and drafts are reported state, owned by the server (SEED-D34), each pane's
place kept by the client between requests (SEED-D71). Built at step 8, the
projection at `133ace4` and the client at `028c690`.

## Files

Table: Files added or changed in steps 0–1.

| File | Status | Notes |
|---|---|---|
| `test/seed.modulate2.test.asd` | **New** | ASDF system for the modulate2 test suite |
| `test/package-m2.lisp` | **New** | Test package |
| `test/helpers-m2.lisp` | **New** | Suite hierarchy, web-medium factory, runners |
| `test/test-modulate2.lisp` | **New** | 41 tests across 6 suites |
| `modulate2/modulate2.lisp` | Modified | `construct` calls `resolve-is` |
| `modulate2/package.lisp` | Modified | Exports `resolve-is` |
| `systems/demo.access/seed.lisp` | Modified | `var` → `let` in the Create script (`bdf7f99`) and the Save script (`f55f092`) |
| `doc/Plan.ClassicCMS.md` | Modified | Three corrections (see step 0) |


## Update 2026-11-18 — The client protocol amendment

Before step 2, the redesign of the old grammar's `mode`, `methods` and
`patch`, and the navigation model, were settled in discussion and recorded
as a revision of the Plan. The revision's records are Proposed:

- **Context, widget state and refresh** (SEED-D31 to
  SEED-D33). `mode`'s address becomes `data-` attributes
  on each branch view's root; widget behaviour is written once and
  registered as Alpine components with JSON parameters; the server names
  the regions a response refreshes, replacing `patch`.
- **Reported state** (SEED-D34). Focus and the drafts of
  changed fields travel with every request and are kept by the server, so
  that a partial submit loses no unsaved edits and a terminal medium can
  share the model. Keeping the rendered tree in the session was considered
  and deferred to increment E.
- **Forms as collections** (SEED-D35,
  SEED-D36). `(:by :collecting)` replaces
  `:provision-form`; membership comes from nesting, plus
  `(:as (:member …))`, which adds to it; `(:by :submitting)` controls are
  the only ones that gather fields. AS roles may now name other nodes,
  refining SEED-D19.
- **Revisions of the payload and the dispatcher**
  (SEED-D26, SEED-D27). An envelope
  replaces the flat payload; no HTML `<form>` element; one delegated
  listener replaces per-control handlers, absorbing
  SEED-D42.
- **Step 8, navigation and sorting** (SEED-D37 to
  SEED-D41). Movement through spaces chosen by mode, the
  first space being the tree of forms; triggers mapped to BY modalities;
  data addresses separate from navigation keys; sorting as a `:move`
  operation, by drag-and-drop or by keyboard.

Two new open questions record what was deferred: exclusive or subtractive
membership (SEED-O53) and the naming of the `:provision-*`
modalities (SEED-O54).

While checking this Log against the code, the edit view's Save script was
found still to begin with `var` (see step 0) and was fixed at `f55f092`.

A review of the revised Plan found gaps in the draft rules, the editor's
loading of its text and the envelope, among others; they were fixed, and
the revision's records were accepted at `d217a77`.


## Update 2026-11-19 — Preparing step 2

Planning step 2 settled two questions the Plan had left to it, and raised a
third about the control banks.

**Where a root learns its context.** Each branch's function binds the
system and branch, and a manifestation records the binding when it is
built (SEED-D43). The control banks showed why the
binding must be recorded at construction: bank controls are built in the
CMS branch's call but rendered during the `:view` branch's render.

**How a region refreshes.** At step 2, every region falls back to a refresh
of the whole page (SEED-D44).

**The control banks.** The dual-bank pane (`modulate/modulate.lisp:amake@0478c2e`,
the method on `uia-primal-dual-bank-pane`) renders two banks of controls
around a frame that loads the branch's content in its own request. The
banks are outside the content in the page, but inside the pane, whose
`:join` root is where the old grammar places a branch's address. Making
that root render the context and region attributes makes the pane the
branch view's root, so a bank control can submit a collection in the
content by name. The banks were made the standard place for a view's
controls that are not tied to a part of it, as a revision of the Plan
(SEED-D45):

- `:header-controls` and `:footer-controls`, which named one layout, become
  `:cbank-primary` and `:cbank-secondary`. The primary bank holds the
  controls most used and the secondary the rest; where they appear is the
  medium's choice. Where space is scarce, for example, a medium may show
  the primary bank alone, with a hint that brings up the secondary. The
  names are used in `systems/abcd`, `systems/demo.access`,
  `systems/demo.sheet` and `modulate/modulate.lisp`; step 2 renames them in
  all four.
- Banks hold controls only, since name uniqueness cannot be checked across
  the separate renders of banks and content.
- How the banks are reached by keyboard is left to step 8
  (SEED-O56).

The "new" button in the CMS's primary bank moves to the new grammar at
step 2, beside Back in the edit view: Back tests a control inside the
content, and "new" a control outside it.


## Update 2026-11-20 — Step 2: controls that work

Landed at `d4ae092`. New-grammar controls now work in the CMS: the "new"
button in the primary control bank and Back in the edit view are
`modulate2` controls, handled by one listener in the client, and the old
grammar's inline scripts are no longer involved in either.

### The branch context

Each branch's function binds the branch context while it runs
(SEED-D43): `generate/generate.lisp:channel-fns@d4ae092` now wraps both
forms it produces — the composed pipeline and the single function — in a
function that binds `generate/generate.lisp:*branch-context*@d4ae092` to
`(:system SYSTEM :branch BRANCH)`. The variable is exported from
`seed.generate`, and `seed.modulate2` now names `seed.generate` among its
dependencies.

Every manifestation records the binding when it is built, through the
initform of a new `%context` slot (`mfn-context`,
`modulate2/modulate2.lisp:manifestation@d4ae092`), so `construct`,
`express-new`, `ensure-manifestation` and `make-control` all record it
without further code. Controls the Tier-1 defaults inject are the
exception: they are built while rendering, when another branch's context
may be bound, so `modulate2/modulate2.lisp:apply-reducing-default@d4ae092`
gives each remove control the context of the member it acts on.

### Declaring the context

A branch view's root declares its context with `data-seed-system`,
`data-seed-branch` and `data-seed-region`, built by
`modulate/modulate.lisp:context-attributes@d4ae092`. Two kinds of root
declare it:

- **The old grammar's `:join` root.** The `:around` method of
  `modulate/modulate.lisp:generate@d4ae092` on `(uim-web ui-component)`
  renders the attributes for a component with a `:join`. In the dual-bank
  pane that is the pane itself, which encloses both control banks and the
  frame holding the content (SEED-D45).
- **A manifestation whose context differs from the one around it.** The
  `:around` method of `modulate2/modulate2.lisp:generate@d4ae092` on
  manifestations adds the attributes, through
  `modulate2/modulate2.lisp:declare-context@d4ae092`, to a node whose
  recorded context is not the one being rendered around it.

Both grammars bind `modulate/modulate.lisp:*rendered-context*@d4ae092`
while rendering a root, so what is rendered inside does not repeat the
same context (SEED-D101). In the served page, the CMS
pane declares `demo.access`/`cms` and its primary bank does not repeat it;
the edit view's Back control, rendered in the frame's own request,
declares it itself.

### Controls

`modulate2/modulate2.lisp:make-control@d4ae092` now takes
`(action label &key target args)`. The target was a required positional
argument holding a path; it is now a navigation key (SEED-D40), and
`modulate2/modulate2.lisp:navigation-key@d4ae092` gives the `:reducing`
default a member's name, or its position when it has none. The button
renders `data-args` as JSON, with camel-cased keys, and `data-target`
through `modulate2/modulate2.lisp:navigation-key-string@d4ae092`, which
signals an error for a path rather than let one reach the markup.

A sequence whose AS role is `:controls` renders with the ARIA role
`toolbar` (SEED-D45), and so does an old-grammar series of type
`:controls`, which is what the systems not yet migrated return for their
banks. A sequence's AS roles also now appear in its class list, as an
`:observing` atom's already did: without the `controls` class, a
new-grammar bank lost the banks' styles. One style rule was added in
`platform/browser/pla.browser.maple/maple.lisp:build-styles@d4ae092`, so
that a bank's `mfn-item` children sit inline as the old `item` children
do.

### The client

The `:seed-dispatch-defs` element of `maple.lisp` adds the client side of
the protocol (SEED-D27):

- `platform/browser/pla.browser.maple/maple.lisp:seed-context@d4ae092`
  reads the address from the nearest element declaring a branch.
- `platform/browser/pla.browser.maple/maple.lisp:seed-envelope@d4ae092`
  builds the envelope (SEED-D26). Until forms arrive, `collection` and
  `focus` are `null` and `fields`, `drafts` and `state` are empty.
- `platform/browser/pla.browser.maple/maple.lisp:seed-activate@d4ae092`
  posts it through `fetch-contact`, and
  `platform/browser/pla.browser.maple/maple.lisp:seed-refresh@d4ae092`
  refreshes the regions the response names, or else the one containing
  the control, falling back to a refresh of `#main` (SEED-D44).
- One `click` listener on the document handles every element with a
  `data-action`; generated markup carries no handler code.

The CMS branch reads `action` from the envelope unchanged:
`adapt-from-json` drops the keys a branch does not declare and normalises
nested ones, so the envelope's other keys pass without effect.

`field-in` was registered under its own key, `:field-in-def`, ending the
collision with `form-input` recorded at step 0, so `formInput` now reaches
the built client. The portal's template "create" button, which calls it
(`portals/portal.demo1/seed.lisp:manifest-template-interface@d4ae092`),
has therefore changed behaviour and has not been checked.

### The control banks and the CMS

`:header-controls` and `:footer-controls` were renamed `:cbank-primary`
and `:cbank-secondary` (SEED-D45) in `systems/abcd`,
`systems/demo.access`, `systems/demo.sheet` and `modulate/modulate.lisp`,
with the local names that hold the calls. Both other systems load and
render their banks under the new names.

In `systems/demo.access/seed.lisp`, the CMS branch answers
`:cbank-primary` with `(dx (:as :controls) (list (make-control :new "new")))`,
and `systems/demo.access/seed.lisp:render-cms-edit@d4ae092` uses
`(make-control :back "back")` in place of the old-grammar button. The
create view's Back button stays old grammar until step 4 replaces the
view.

`int.js` and `int.css` were regenerated with the portal's build
expressions. Apart from the new code and `formInput`, `int.js` differs
from the previous build only in the names Parenscript generates for
temporary variables.

### Verification

Table: Test results at `d4ae092`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 63 (22 new) | 123 (42 new) | All pass |
| `seed.generate.test` | 38 (6 new) | 66 (8 new) | All pass |

Run with `(asdf:test-system :seed.modulate2.test)` and
`(asdf:test-system :seed.generate.test)`. The new tests cover:

- the binding, through `channel-fns`, for a single function and a
  pipeline, its end with the call, nested calls and multiple values
  (`test/test-branch.lisp`, in a new `branch-context` suite under a new
  `generate` root suite);
- the context recorded by `make-control`, `dx` and `express-new`, kept
  when rendered under another branch's binding, declared on roots, not
  repeated by members, declared where it changes, and taken by injected
  controls (a new `m2-context` suite);
- control arguments as JSON, targets as navigation keys, a path refused,
  the toolbar role and the role classes;
- a `:join` root's attributes, a manifestation inside one not repeating
  them, and the old grammar's `:controls` series as a toolbar.

The build adds no compiler warnings: 29 before and after, all of them
already present.

With the portal loaded, a server started on a spare port was driven with
the requests a browser makes. The served page showed the CMS pane's root
declaring its context and the primary bank as a toolbar; the envelope
from "new" opened the create view, and the envelope from Back returned to
the list from both the create and the edit views.

In the browser, the checklist passed: "new" and Back each post one
envelope to `/contact/` and refresh the page; Create, edit and Save work,
including the Save fix at `f55f092`; the console shows no Alpine errors;
and the bank looks as it did.

### Files

Table: Files added or changed in step 2, at `d4ae092`.

| File | Status | Notes |
|---|---|---|
| `generate/generate.lisp` | Modified | `*branch-context*`; `channel-fns` binds it |
| `generate/package.lisp` | Modified | Exports `*branch-context*` |
| `modulate/modulate.lisp` | Modified | `*rendered-context*`, `context-attributes`; `:join` roots declare their context; `:controls` series as toolbars; banks renamed |
| `modulate2/modulate2.lisp` | Modified | `%context` slot; `make-control` with `:target` and `:args`; navigation keys; context declared where it changes; toolbar role and role classes |
| `modulate2/package.lisp` | Modified | Exports `mfn-context` |
| `modulate2/seed.modulate2.asd` | Modified | Depends on `seed.generate` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | The dispatcher and listener; `field-in`'s own key; bank style for `mfn-item` |
| `portals/portal.demo1/ui-browser/build/int.js` | Modified | Regenerated |
| `portals/portal.demo1/ui-browser/build/int.css` | Modified | Regenerated |
| `systems/demo.access/seed.lisp` | Modified | "new" and Back as new-grammar controls; banks renamed |
| `systems/abcd/seed.lisp` | Modified | Banks renamed |
| `systems/demo.sheet/seed.lisp` | Modified | Banks renamed |
| `test/test-branch.lisp` | **New** | Tests of the branch context |
| `test/test-modulate2.lisp` | Modified | 22 new tests |
| `test/helpers.lisp` | Modified | `generate` root suite and `branch-context` suite |
| `test/helpers-m2.lisp` | Modified | `m2-context` suite; `find-tree` |
| `test/seed.generate.test.asd` | Modified | Adds `test-branch` |
| `test/seed.modulate2.test.asd` | Modified | Depends on `com.inuoe.jzon` |


## Update 2026-11-20 — Step 3: collections

Landed at `86ed9a0`. `modulate2` now has collections (SEED-D35,
SEED-D36): the grammar, membership resolved on the server, the attributes
the client gathers by, drafts and focus kept in the session (SEED-D34),
and the client side of all of it. Nothing in the CMS uses them yet; the
article form arrives at step 4.

### Before the step

Three choices the Plan had left open were settled first: how a collection
states its record (SEED-D102), where a self-submitting
field names its action (SEED-D103), and how a branch
reads the envelope (SEED-D104).

The open item from step 2 was settled by reading the built client. The
Alpine build in `ext.js` starts Alpine in a microtask queued as its script
ends, which runs before `int.js` does, so `alpine:init` has already fired
when `int.js` runs. `Alpine.data` only records a component, which Alpine
looks up when it initialises an element, and every element that uses a
component arrives in a later htmx swap. Components are therefore
registered directly when `int.js` runs, not on `alpine:init`.

### The grammar

- `modulate2/modulate2.lisp:parse-as-spec@86ed9a0` returns a third value,
  the collections a `(:member …)` sub-form names.
- `modulate2/modulate2.lisp:parse-by-spec@86ed9a0` returns a fourth, what
  a `:submitting` node submits, as a plist `(:collection NAME :action
  ACTION)`; `modulate2/modulate2.lisp:parse-submitting@86ed9a0` reads the
  sub-form, and a bare `:submitting` submits the nearest collection.
- `:collecting` and `:submitting` join `+by-modalities+`, and
  `:provision-form` and its stub leave it.
- `:record` is read by `modulate2/modulate2.lisp:parse-dx-spec@86ed9a0`
  and `modulate2/modulate2.lisp:parse-fx-metadata@86ed9a0`, and
  `modulate2/modulate2.lisp:express-new@86ed9a0` and
  `modulate2/modulate2.lisp:construct@86ed9a0` carry the new values into
  new slots of `modulate2/modulate2.lisp:manifestation@86ed9a0`.
- `modulate2/modulate2.lisp:make-control@86ed9a0` gains `:submitting`:
  `t` for the nearest collection, or a collection's name.
- `construct` now builds a sequence of one from a single manifestation
  child, where it built an atom wrapping it, so `(dx (:as :controls)
  (make-control …))` no longer needs a `list`.

### Membership

`modulate2/modulate2.lisp:resolve-membership@86ed9a0` walks a tree and
sets, for each field, every collection it belongs to (innermost first),
its own collection and its record; and, for each `:submitting` node, the
collection it submits. A field is a named node of `:entering`, `:choosing`
or `:choosing-multiple`, or of a provisioning modality, per
`modulate2/modulate2.lisp:field-node-p@86ed9a0`; its members are its
value, so the body editor, whose value `(system branch)` is expressed as a
sequence, is one field. A field outside every collection is a collection
of one. Ambiguous names, a membership naming no collection, a collection
without a name, a control submitting its nearest collection with none
around it, and a self-submitting field with no action each signal a
`membership-error`. `modulate2/modulate2.lisp:view-fields@86ed9a0` returns
the descriptors, for one tree or a list of them.

The `:around` method of `modulate2/modulate2.lisp:generate@86ed9a0` on
manifestations resolves the membership of each rendered tree once, at its
root. Membership is not resolved through old-grammar components, so
manifestations inside one resolve their own trees; and the uniqueness of
names is checked within one rendered tree, so not across the separate
renders of a pane's banks and content (SEED-D45).

### Rendering

- A collection renders with the role `form`, its name as accessible name
  and as `data-seed-collection`, through
  `modulate2/modulate2.lisp:collection-attributes@86ed9a0`; never as an
  HTML `<form>`.
- `modulate2/modulate2.lisp:field-attributes@86ed9a0` gives the element
  whose value is read `data-seed-field` and `data-seed-in`, a submitting
  node `data-seed-submits`, a self-submitting field `data-action`, and the
  field the server holds the focus on `data-seed-focus`.
- Fields render their drafts for their record.
- The editor, in `modulate2/modulate2.lisp:generate-provisioned@86ed9a0`,
  is the `seedEditor` component: server-fetched content names its branch
  in `data-seed-params`, direct content stays in `data-content`, and the
  script its markup carried is gone.

### The envelope adapter

`modulate2/modulate2.lisp:adapt-envelope@86ed9a0`
(SEED-D104) loads the branch's drafts and focus, kept
in the session under `:seed-reported` by branch, into
`generate/generate.lisp:*reported-state*@86ed9a0`, which
`generate/generate.lisp:channel-fns@86ed9a0` now binds afresh for each
call beside the branch context. On an envelope,
`modulate2/modulate2.lisp:receive-envelope@86ed9a0`:

- merges its drafts through `modulate2/modulate2.lisp:merge-drafts@86ed9a0`,
  keyed by field and record, dropping one equal to the value its field
  renders with, and rejecting one for an undeclared field;
- accepts only the declared fields of the submitted collection, through
  `modulate2/modulate2.lisp:submitted-fields@86ed9a0`;
- keeps only argument names the image already has, through
  `modulate2/modulate2.lisp:known-keyword@86ed9a0`, so nothing the client
  sends is interned;
- stores nothing if any part is rejected, and otherwise saves the drafts
  and focus;
- answers a request with no action `(:ok t)`, ending the pipeline, and
  passes any other to the branch as `(:action :args :target :collection
  :fields)`.

A branch uses `modulate2/modulate2.lisp:field-draft@86ed9a0` where a
widget loads its own value, `modulate2/modulate2.lisp:clear-drafts@86ed9a0`
after a successful submit, and
`modulate2/modulate2.lisp:discard-drafts@86ed9a0` on leaving a view.

### The client

The `:seed-dispatch-defs` element of `maple.lisp` was extended:

- `platform/browser/pla.browser.maple/maple.lisp:seed-view-root@86ed9a0`
  finds the outermost element declaring a control's branch — for the old
  panes, the pane — and
  `platform/browser/pla.browser.maple/maple.lisp:seed-gather@86ed9a0`
  gathers a collection's fields there, an editor's through its component's
  accessor (`platform/browser/pla.browser.maple/maple.lisp:seed-field-value@86ed9a0`).
  A control whose collection has no fields here posts nothing.
- Drafts are kept pending by branch and sent by
  `platform/browser/pla.browser.maple/maple.lisp:seed-send-draft@86ed9a0`
  on a field's `change`, or after a pause of 800 ms in an editor; a
  request carries any still pending, except those it submits.
- `platform/browser/pla.browser.maple/maple.lisp:seed-post@86ed9a0`
  queues every request (SEED-D105).
- A click activates a control but not a field; Enter in a field with
  `data-seed-submits` activates it; after an htmx swap, the field marked
  `data-seed-focus` is focused; every request reports the field holding
  the focus.
- A reply of `(:error …)` is logged and refreshes nothing. How errors are
  shown is still open (SEED-O47).

The new `:seed-component-defs` element registers `seedEditor`: it loads
its text through its branch's text protocol, or from `data-content`,
keeps the CodeMirror view out of Alpine's reactive state, and exposes
`editor.value()`.

`platform/browser/pla.browser.maple/maple.lisp:build-script-misc@86ed9a0`
passed the generated script to `format` as a control string, so any `~`
broke the build — as the selector `[data-seed-in~="…"]` did. It now
writes the script as it is. The previous client contained no `~`, so
nothing else changed. `int.js` was regenerated.

### Verification

Table: Test results at `86ed9a0`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 114 (51 new) | 239 (116 new) | All pass |
| `seed.generate.test` | 39 (1 new) | 69 (3 new) | All pass |

The new tests, in `test/test-collections.lisp` (suites `m2-collections`
and `m2-envelope`), cover the grammar; membership by nesting, by
`:member` and by inclusion, a field outside every collection, the
ambiguous and invalid cases, records, and what each submitting node
submits; the rendered attributes, the editor component and the focus
mark; and the adapter's handling of other input, draft-only requests,
persistence, records, branches, unchanged and undeclared drafts,
submissions, arguments, focus, clearing and discarding, and rendering
from drafts. `test/test-branch.lisp` gains a test of `*reported-state*`'s
binding. The two tests that described the editor's old markup and the
`:provision-form` stub were rewritten. The build adds no compiler
warnings.

The client was tested in jsdom: the built `int.js`, with the portal's own
htmx and Alpine and with `fetch` stubbed, loaded in the browser's order
and driven against views rendered by `modulate2`. Twelve checks pass:

- the editor registers after Alpine has started and loads its text;
- a draft is sent on change, and an editor's after a pause, refreshing
  nothing;
- a nested collection, the outer one, and a bank control outside the
  content each submit the right fields;
- a plain control submits none;
- pending drafts travel with the next request;
- Enter submits a self-submitting field and a click does not;
- a control with nothing to gather posts nothing;
- focus is restored after a swap, and every request reports it.

The harness was then outside the repository; it was added under
`test/client` at `2233850` (see the update on the client test harness). Against a running server, the CMS's "new", Back and
old-style edit flows still work. The step has no browser checklist of its
own, since nothing in the CMS uses collections until step 4.

### Limits

- `:cycling` and `:choosing-multiple` fields are not gathered yet, and a
  `:choosing` field's options are still not read from a sub-form, as
  before this step.
- Uniqueness is checked per rendered tree (see Membership).

### Files

Table: Files added or changed in step 3, at `86ed9a0`.

| File | Status | Notes |
|---|---|---|
| `generate/generate.lisp` | Modified | `*reported-state*`, bound by `channel-fns` |
| `generate/package.lisp` | Modified | Exports `*reported-state*` |
| `modulate2/modulate2.lisp` | Modified | Collections grammar, membership, rendering, the editor component, the envelope adapter and draft functions |
| `modulate2/package.lisp` | Modified | Exports the new accessors and functions |
| `modulate2/seed.modulate2.asd` | Modified | Depends on `com.inuoe.jzon` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | Gathering, drafts, the request queue, Enter and focus; `seedEditor`; `build-script-misc` |
| `portals/portal.demo1/ui-browser/build/int.js` | Modified | Regenerated |
| `test/test-collections.lisp` | **New** | 51 tests |
| `test/test-modulate2.lisp` | Modified | Two tests rewritten |
| `test/test-branch.lisp` | Modified | One new test |
| `test/helpers-m2.lisp` | Modified | Two suites; tree, session and envelope helpers |
| `test/seed.modulate2.test.asd` | Modified | Adds `test-collections` |


## Update 2026-11-20 — The client test harness

Landed at `2233850`. The jsdom harness used to test step 3's client
became a test system, `seed.client.test`, so that the client code the
Plan had left to a manual checklist is now tested automatically.

### The test system

`test/seed.client.test.asd` follows the Square standard's layout, with
`test/package-client.lisp`, `test/helpers-client.lisp` and
`test/test-client.lisp`, under a root suite `client`:

- `client-build` checks, in the image, that the portal's tracked `int.js`
  is the client the current source builds, so that a change to the
  client's source cannot be committed without a rebuild.
- `client-dom-slow` renders the views the tests need with `modulate2`, in
  the CMS branch's context, and builds the client, both into
  `test/client/fixtures/` (ignored by git), through
  `test/helpers-client.lisp:write-fixtures@2233850`; then runs
  `node --test` in `test/client` and fails with Node's report. It fails
  with an explanation when Node or jsdom is missing. Spawning Node makes
  it slow, so `(seed.client.test:run-all-tests :skip-slow t)` runs only
  the first suite.

`test/client/client.test.js` holds the tests themselves, on Node's
built-in runner. Each loads a fresh jsdom page with the portal's own
htmx and Alpine, lets Alpine start, then loads the client, as the browser
does, and swaps in the rendered views; `fetch` is stubbed, so the tests
read the envelopes the client posts. The editor's pause in typing is
shortened through `seedDraftDelay`, and what the tests wait for they poll
for, with a timeout. jsdom 22.1.0 is pinned by `test/client/package.json`
and its lock file; `npm install` in `test/client` is needed once, and a
new image needs `(ql:register-local-projects)` to find the system.

The fifteen tests cover the twelve checks of step 3's run, split so that
each is independent, and add two: a reply rejecting a request is
reported and refreshes nothing, and requests go out one at a time, a
submission waiting while the draft before it is unanswered.

### A fault the harness found

On its first run the harness found that
`platform/browser/pla.browser.maple/maple.lisp:seed-take-drafts@86ed9a0`
left a pending draft in place when the same field was being submitted.
The submission carries the field's value, so the draft was stale; once
the submit succeeded and the server cleared the drafts, the next request
would have sent the stale draft back. At `2233850`,
`platform/browser/pla.browser.maple/maple.lisp:seed-take-drafts@2233850`
drops the pending drafts of the fields a request submits.

htmx's start-up uses XPath, which jsdom lacks; the harness drops that one
expected error and reports any other.


## Update 2026-11-20 — Step 4: the create view

Landed at `0c00316`. The CMS's create view is the article form in the new
grammar: Create works through a collection, its body edited in Markdown,
its submission validated, and its errors and unsaved values kept across
the refresh. `render-cms-create`'s inline script is gone. (This entry
first said the function was gone too; at `0c00316` it remained, with a
new-grammar body, and was removed at step 5.)

### Before the step

Three choices were settled first: constraints are written on the BY axis
(SEED-D106, answering SEED-O46); errors are annotations
the medium renders (SEED-D107, answering SEED-O47);
and the adapter keeps a submission's fields as drafts
(SEED-D108).

### Validation and errors

- `:required` joins `+by-modalities+`, and
  `modulate2/modulate2.lisp:field-attributes@0c00316` marks a required
  field `aria-required`.
- `modulate2/modulate2.lisp:validate-submission@0c00316` checks a
  submission's fields against the fields its form declares in the
  submitted collection: a `:required` field may not be blank or missing,
  and a field whose IS is `:integer` must hold a whole number. It returns
  the errors as plists `(:field NAME :message MESSAGE)`.
- `modulate2/modulate2.lisp:report-errors@0c00316` stores a collection's
  errors for its record, replacing those before; an error without a
  field is an error of the whole collection. They are kept in the
  session beside the drafts and focus.
- `modulate2/modulate2.lisp:clear-drafts@0c00316` now clears a
  collection's errors with its drafts, and
  `modulate2/modulate2.lisp:discard-drafts@0c00316` discards both.
- Rendering marks an invalid field through
  `modulate2/modulate2.lisp:error-attributes@0c00316` and follows it with
  its message, from `modulate2/modulate2.lisp:error-message@0c00316`; a
  collection's own errors appear at its top through
  `modulate2/modulate2.lisp:collection-alert@0c00316`.
  `modulate2/modulate2.lisp:resolve-membership@0c00316` now also gives a
  collection its resolved record, for its errors.
- `modulate2/modulate2.lisp:receive-envelope@0c00316` merges a
  submission's fields into the drafts (SEED-D108).

### The editor in Markdown

The editor's language follows its field's AS format role (SEED-D30):
`modulate2/modulate2.lisp:editor-language@0c00316` maps `(:as :markdown)`
to `"markdown"` in the editor's parameters, and a field with no format
role names none. `seedEditor` passes the language to `createCodemirror`,
which, in
`platform/browser/pla.browser.maple/maple.lisp:build-script-cmirror@0c00316`,
now takes it as a third argument and uses Markdown for `"markdown"` and
Lisp otherwise.

`@codemirror/lang-markdown` is now declared in the CodeMirror npm
interface's `package.json`, at the version already installed as an
indirect dependency, 6.0.0. Declaring it as `^6.0.0` let npm resolve it
to 6.5.2, which would also have raised `@lezer/common`, shared by every
language, from 1.1.0 to 1.5.6; pinning the installed version kept the
change to the declaration. The CodeMirror bundle was rebuilt with
webpack, adding only the modules of Markdown and of the languages it
embeds (HTML, CSS and JavaScript), and `ext.js`, which was first
confirmed to reproduce from its inputs unchanged, was rebuilt from it.

Two faults in the interface's surroundings were found while rebuilding:

- `@codemirror/lang-lisp` is a copy of `npm-interfaces/llezer`, placed in
  the interface's `node_modules` by hand and not declared, so `npm
  install` prunes it. It was restored from `llezer`, whose
  `dist/index.js` was confirmed identical to the source embedded in the
  previous bundle. Until it is declared, any `npm install` in the
  interface removes it again.
- `ui-browser/package.json` has a trailing comma after `"d3"`, which makes
  it invalid JSON; webpack fails on it whenever it searches upward for a
  module it cannot find. It was not changed.

### The CMS

In `systems/demo.access/seed.lisp`:

- `systems/demo.access/seed.lisp:cms-article-form@0c00316` is the article
  form (SEED-D30): an `:article` collection with a required title, a
  Markdown body and the control that submits it, whose record is the
  article's index, or `:new` when creating.
- `systems/demo.access/seed.lisp:cms-view-forms@0c00316` returns the
  current view's forms, and `(adapt-envelope #'cms-view-forms)` joins the
  branch's pipeline, between `adapt-from-alist` and `adapt-from-json`,
  which still reads the old-style payloads of the list's edit buttons.
  `adapt-from-json` no longer declares `:title` and `:body`, which nothing
  sends flat any longer.
- Actions are keywords from a closed set (SEED-D29):
  `systems/demo.access/seed.lisp:cms-action@0c00316` matches an incoming
  name against `+cms-actions+` — `:new`, `:create`, `:edit` and `:back`
  — and each is handled by one function; an unknown action is answered
  with an error. `:save` joins at step 6.
- `systems/demo.access/seed.lisp:cms-create@0c00316` validates the
  submission against the form (SEED-D28); if it passes, writes the
  article and clears the form's drafts and errors, and otherwise reports
  the errors. A condition from Classic, such as a refused write, is
  reported as an error of the whole form.
- `systems/demo.access/seed.lisp:cms-back@0c00316` discards the view's
  drafts before returning to the list.
- The text protocol's load returns the body's draft for the current
  record, through `systems/demo.access/seed.lisp:cms-record@0c00316`,
  before the stored body (SEED-D34).
- `systems/demo.access/seed.lisp:render-cms-create@0c00316` renders the
  form inside the old frame.

### Two faults fixed on the way

- The `dx` macro quoted the CMS form's computed record, `(or index :new)`,
  so drafts were stored under the unevaluated form, and the text
  protocol's lookup for `:new` found none. `modulate/modulate.lisp:dx@0c00316`
  now evaluates the values after `:name` and `:record`
  (SEED-D109).
- The check that the tracked client is current failed in some runs,
  because Parenscript numbered renamed variables from a counter that
  depended on what the image had compiled first.
  `platform/browser/pla.browser.maple/maple.lisp:build-script-misc@0c00316`
  now builds with the counter starting at zero, and the check compares
  exactly (SEED-D110).

### Verification

Table: Test results at `0c00316`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 129 (15 new) | 268 (29 new) | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.client.test` | 3 (1 new), running 16 jsdom tests (1 new) | 3 | All pass |

The new modulate2 tests, in a new `m2-validation` suite and in
`m2-envelope` and `m2-collections`, cover `:required` and its
announcement; blank, whitespace-only and missing required fields, a valid
submission, whole numbers, and validation confined to the submitted
collection; errors on fields, their records, errors of the whole form as
an alert, their clearing and discarding, and their persistence; the
editor's language; a submission's fields kept as drafts; and `dx`
evaluating `:name` and `:record`. The new client tests check that the
editor is created in the language its parameters name, and that the
build does not depend on what Parenscript compiled before. The suites
were also run twice from freshly recompiled sources, the case in which
the staleness check had failed.

Against a running server, the create view rendered as a collection with
a required title, a body editor in Markdown and its Create control;
drafts were rendered from, with the focus marked, and the body's draft
returned by the text protocol; a blank title was refused, marking the
field invalid with its message and keeping the submitted body; a valid
submission created the article, which the list then showed, and cleared
the drafts; Back discarded them; an unknown action and an undeclared
draft were rejected; and the old edit flow still worked. The step's
browser checklist was not run until step 6 had landed, when it passed
with those of steps 5 and 6 (see the update on step 6).

### Files

Table: Files added or changed in step 4, at `0c00316`.

| File | Status | Notes |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | `:required`, validation, errors and their rendering, the editor's language, submitted fields kept as drafts |
| `modulate2/package.lisp` | Modified | Exports the validation and error functions |
| `modulate/modulate.lisp` | Modified | `dx` evaluates the values after `:name` and `:record` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | `createCodemirror` takes a language; `seedEditor` passes it; the build starts Parenscript's counter at zero |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/package.json`, `package-lock.json` | Modified | Declare `@codemirror/lang-markdown` 6.0.0 |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/cm-app.js` | Modified | Regenerated |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/build/iface.bundle.js` | Modified | Rebuilt with Markdown |
| `portals/portal.demo1/ui-browser/build/ext.js`, `int.js` | Modified | Rebuilt |
| `systems/demo.access/seed.lisp` | Modified | The article form, closed actions, the adapter, the create view; `render-cms-create`'s script removed |
| `test/test-collections.lisp` | Modified | 15 new tests |
| `test/helpers-m2.lisp` | Modified | The `m2-validation` suite; `tree-text` |
| `test/test-client.lisp`, `test/helpers-client.lisp`, `test/seed.client.test.asd` | Modified | The exact staleness check and the determinism test |
| `test/client/client.test.js` | Modified | The editor's language |


## Update 2026-11-20 — Step 5: the article list

Landed at `695fa97`. The CMS's list view is in the new grammar (Survey
A1), and the CMS addresses articles throughout by the index Classic's
operations take. `render-cms-list` is gone. The CMS also has a test system
of its own.

### The list

`systems/demo.access/seed.lisp:cms-list-view@695fa97` builds a row for
each visible article, newest first, through
`systems/demo.access/seed.lisp:cms-article-row@695fa97`: the article's
headline, its workflow state and its date, as `:observing` atoms in a
horizontal layout, and an edit control whose arguments carry the article's
index. The date is formatted by
`systems/demo.access/seed.lisp:cms-date@695fa97`. With no articles, the
view is a note saying so.

### Addressing articles by edit-article's index

Classic's `edit-article`, like its other article operations, takes a
1-based index over every article, deleted and archived ones included. The
list's rows had carried their 0-based position among the visible
articles, and the edit view and text protocol converted it with `(1+ …)`;
the two agree only while no article has been deleted, the risk the Plan
recorded under "Two different indices". The CMS now uses Classic's index
everywhere:

- `systems/demo.access/seed.lisp:cms-articles@695fa97` lists every
  article in that order, and
  `systems/demo.access/seed.lisp:cms-article@695fa97` finds the article at
  an index, or none.
- The list counts every article, showing only the visible ones, so a row's
  index still names its article after another is deleted.
- `systems/demo.access/seed.lisp:cms-edit@695fa97` takes the index from
  the envelope's `args` and answers an index that names no article with an
  error, leaving the view unchanged.
- The old edit view, `systems/demo.access/seed.lisp:render-cms-edit@695fa97`,
  and the text protocol's load and save find the article by the same
  index; the conversion is gone. The article form's record in the edit
  view is the same index.

The list's old-grammar edit buttons were the last senders of old-style
payloads, so the branch's `adapt-from-json` no longer reads `:index`; it
still reads the text protocol's `:text` and the frame's `:height` and
`:width`.

`systems/demo.access/seed.lisp:render-cms-view@695fa97` renders a
new-grammar view in the CMS's frame, for the list and the create view,
which is now `systems/demo.access/seed.lisp:cms-create-view@695fa97`.

### The CMS test system

`test/seed.cms.test.asd` follows the Square standard's layout, with
`test/package-cms.lisp`, `test/helpers-cms.lisp` and `test/test-cms.lisp`.
It loads `portal.demo1`, which loads the CMS branch, and calls the branch
in the image as the portal does. Each test runs inside
`test/helpers-cms.lisp:with-clean-blog@695fa97`, which binds a fresh
in-memory blog with a writer as the CMS's default account and an editor
who may delete, so nothing a test writes reaches another; a stand-in
session holds the medium the CMS renders with. Classic's reports to
standard output are discarded.

Its suites cover:

- `cms-list` — the note for an empty blog; rows newest first; a row's
  headline, state and date; and each row's edit index after an article
  before it is deleted.
- `cms-actions` — an unknown action rejected and not interned; `new`;
  `edit` opening the article its index names, after a deletion too, and
  rejecting an index that names none; Back returning to the list and
  discarding the drafts.
- `cms-create` — step 4's flows: a valid submission writing the article
  and clearing the drafts; a blank title refused, with the error on the
  title and the body kept for the editor; and a condition from Classic
  reported as an error of the whole form, nothing written.

### Verification

Table: Test results at `695fa97`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.cms.test` | 13 (new) | 37 (new) | All pass |
| `seed.modulate2.test` | 129 | 268 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.client.test` | 3, running 16 jsdom tests | 3 | All pass |

To confirm that the index tests test what they claim, the suite was run
against a mutant list that numbered only the visible rows: exactly the
two tests involving a deleted article failed.

Against a running server, an empty blog showed its note; the list showed
each article's headline, state and edit index, newest first; editing an
article opened it and the editor loaded its body; saving through the text
protocol updated that article; and an index naming no article was
rejected. The step's browser checklist was run after step 6 had landed,
and passed (see the update on step 6).

### Files

Table: Files added or changed in step 5, at `695fa97`.

| File | Status | Notes |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | The list view; articles addressed by edit-article's index; `render-cms-list` removed; `render-cms-view` and `cms-create-view` |
| `test/seed.cms.test.asd` | **New** | The CMS test system |
| `test/package-cms.lisp` | **New** | Its package |
| `test/helpers-cms.lisp` | **New** | Suites, the clean-blog fixture, session, envelopes, trees, runners |
| `test/test-cms.lisp` | **New** | 13 tests |


## Update 2026-11-20 — Step 6: the edit view

Landed at `39a5aa9`. The edit view is the article form in save mode
(Survey A2), and the text protocol's save path is gone. With it, the CMS's
three views — the list, the create view and the edit view — are all in the
new grammar, and no script is generated into their markup. The pane that
holds them, its control banks' secondary bank and the portal's views
around it are still old grammar.

### The view

`systems/demo.access/seed.lisp:cms-edit-view@39a5aa9` renders, under an
"Editing" heading, the article form (SEED-D30) filled from the article
being edited, its Save control carrying the article's index as
`edit-article` counts it. The editor loads the body through the text
protocol, as in the create view. When the index no longer names an
article, the view says so and offers Back.
`systems/demo.access/seed.lisp:cms-view-forms@39a5aa9` returns the edit
view's form, so the envelope adapter accepts its drafts and submissions.

### Saving

`:save` joins the branch's actions. `systems/demo.access/seed.lisp:cms-save@39a5aa9`:

- answers a save whose index names no article with an error;
- validates the submission against the form (SEED-D28), reporting the
  errors for the article's record and keeping the submitted values when
  it fails;
- otherwise saves the title and body with Classic's `edit-article` and
  clears the form's drafts for that article;
- reports a condition from Classic, or `edit-article` declining to save,
  as an error of the whole form.

After a successful save the view stays on the edit form, as the old Save
did, showing the saved values; Back returns to the list. The Survey does
not specify which.

### The text protocol

The text protocol now only loads: the body's draft for the article being
edited, or, failing that, the stored body. A request to save through it is
answered with an error; the body is saved with the form. Removed with the
save path: `render-cms-edit` and its inline Save script, the CodeMirror
token `*cms-cm-token*` only that script used, and four old-grammar imports
nothing used any longer (`uicc-button`, `uicc-field`,
`uir-call-refreshing`, `uir-contact-refreshing`).

### Verification

Table: Test results at `39a5aa9`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.cms.test` | 22 (9 new) | 63 (26 new) | All pass |
| `seed.modulate2.test` | 129 | 268 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.client.test` | 3, running 16 jsdom tests | 3 | All pass |

The new `cms-edit` suite covers the filled form and its Save control, with
no script in its markup; the view of an index naming no article; the
body's draft loaded for its own article only; a valid save, staying in the
edit view and clearing the drafts; a save after an article before it was
deleted; a blank title, an index naming no article and a condition from
Classic, each refused; and the text protocol refusing to save. Run against
a mutant that saved to the article's position among the visible articles,
exactly the deletion test failed.

Against a running server, the edit view rendered as the filled form; the
editor loaded the stored body, then the body's draft once one was sent; a
blank title was refused with the field marked invalid; a valid save
updated the article and stayed in the edit view; a save through the text
protocol was refused; and Back showed the updated list.

A test of the CMS in the browser, after this step landed, found it
working, passing the browser checklists of steps 4, 5 and 6.

### Files

Table: Files changed in step 6, at `39a5aa9`.

| File | Status | Notes |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | The edit view and `:save`; the text protocol loads only; `render-cms-edit`, its script, `*cms-cm-token*` and unused imports removed |
| `test/test-cms.lisp` | Modified | 9 new tests |
| `test/helpers-cms.lisp` | Modified | The `cms-edit` suite and its helpers |


## Update 2026-11-22 — Step 7a: labels and list fields

Landed at `874f700`, after the Plan's revision of 2026-11-21 detailed step
7 in three parts. This first part builds, in `modulate2` and the client,
the two pieces the metadata panel needs that do not depend on Classic: a
label declared beside a node's name (SEED-D96) and list
fields edited on the server as drafts (SEED-D95). No
branch uses either yet; the CMS's panel comes at 7c.

### Labels

A `dx` form or a stored `fx` form may carry `:label`, kept in the
manifestation's `mfn-label` slot. `dx` evaluates the value after `:label`
as it does those after `:name` and `:record`
(`modulate/modulate.lisp:dx@874f700`). The web medium renders:

- an `:entering` or `:choosing` field's label with the id
  `seed-label-` and the field's name, and the input or select refers to it
  through `aria-labelledby`. Before, the label was a `label` element
  associated with nothing;
- an `:observing` atom's label beside its value, in elements of the classes
  `mfn-label` and `mfn-value`. An atom without one renders as before;
- an editor's label as its `aria-label`.

A field without a label is labelled with its name, as before
(`modulate2/modulate2.lisp:field-label@874f700`).

### List fields

A named sequence whose BY includes `:extending` or `:reducing` is a list
field (`modulate2/modulate2.lisp:list-field-p@874f700`). Such a sequence
is built as a sequence even when it has no items, so that an empty list
field is still one (`modulate2/modulate2.lisp:construct@874f700`). As a
field, it belongs to the collections around it, and its items are not
fields.

It renders
(`modulate2/modulate2.lisp:generate-list-field@874f700`) as a group with
the role `group`, labelled by its label, carrying its field attributes and
`data-seed-list`. Its items come from its draft when it has one, even an
empty one, and otherwise from its members; each is a `data-seed-item`. A
`:reducing` field gives each item a remove control carrying
`data-seed-list-op="reduce"` and the item's index. An `:extending` field
has an entry, marked `data-seed-list-entry` and not itself a field, and an
add control carrying `data-seed-list-op="extend"`. None of these controls
carries an action. The Tier-1 defaults no longer inject controls into a
list field's members; a sequence that is not a field keeps the `:reducing`
default's `:remove` action, and the `:extending` default is still a stub
for such sequences.

A list field's value is the list of its items' values:

- **Arrays are read as lists.** The envelope adapter now reads every JSON
  array as a list (`modulate2/modulate2.lisp:json-value@874f700`), in
  fields, drafts and arguments alike.
- **Values are checked.** A draft or submitted value for a list field that
  is not a list of strings rejects the envelope
  (`modulate2/modulate2.lisp:checked-value@874f700`).
- **The rendered value is the list of items**, so a draft equal to it is
  dropped, as for any field.
- **`:required` means not empty,** with no change to validation, since an
  empty list is blank.
- **`field-draft` returns, as a second value, whether there is a draft,**
  since a list field's draft may be the empty list.

An envelope's `list` element is applied by
`modulate2/modulate2.lisp:apply-list-edit@874f700`, after the envelope's
drafts and submitted fields have been merged:

- `extend` adds its item, trimmed, unless it is blank or already in the
  list;
- `reduce` removes the item at its index;
- the edit applies to the field's draft, or else to the list it renders
  with, and the result is kept as the field's draft;
- a field that is not declared or is not a list field, an edit the field's
  modalities do not allow, an item that is not a string, an index that is
  not a whole number in range, or another edit rejects the envelope, and
  nothing is stored.

A request whose envelope names no action, as a list edit's does, ends the
pipeline with `(:ok t)`, as a request that only sends drafts does.

### The client

In `platform/browser/pla.browser.maple/maple.lisp@874f700`:

- **Gathering:** a list field's value is the values of its
  `data-seed-item` elements, sent as an array.
- **List edits:** a click on a control with `data-seed-list-op` posts an
  envelope naming no action, whose `list` element names the field and the
  edit: the entry's text for `extend`, the item's index for `reduce`. The
  view is then refreshed, unless the reply is an error. Enter in an entry
  adds its text.
- **Drafts:** a `change` event sends the draft of the nearest enclosing
  field, found with `closest`, except from a list field's entry, which is
  not part of the field's value.
- **Focus:** when the server holds the focus on a list field, its entry is
  focused after a swap, so that items can be added one after another.

The tracked `int.js` was regenerated. Binding a variable named `target` in
the handlers made Parenscript rename it, which renumbered generated
variables throughout the rest of the client; the handlers read
`event.target` directly instead, so the build's diff is confined to the
new code.

### Verification

Table: Test results at `874f700`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 151 (22 new) | 333 (65 new) | All pass |
| `seed.client.test` | 3, running 24 jsdom tests (8 new) | 3 | All pass |
| `seed.cms.test` | 22 | 63 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |

The new `m2-labels` suite covers `:label` in `dx` and stored forms, labels
associated with `:entering` and `:choosing` fields, the name as the
default label, and labelled `:observing` atoms. The new `m2-lists` suite
covers list fields as fields, empty and unnamed sequences, their
rendering and modalities, edits applied to drafts, an emptied list,
drafts per record, blank and duplicate items, edits with drafts, rejected
edits, lists submitted and sent as drafts, values that are not lists of
strings, and `:required`. The new jsdom tests cover gathering a list
field, adding by the control and by Enter, removing, a rejected edit, the
entry sending no draft, focus after a swap, and the focus reported from
inside a list field.

Run against three mutants — an empty draft treated as no draft, arrays not
read as lists, and list values not checked — each failed the test meant
for it.

### Files

Table: Files changed in step 7a, at `874f700`.

| File | Status | Notes |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | `:label`; list fields, their rendering and their edits; arrays read as lists |
| `modulate2/package.lisp` | Modified | `mfn-label` exported |
| `modulate/modulate.lisp` | Modified | `dx` evaluates the value after `:label` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | Gathering list fields, list edits, drafts with `closest`, focus |
| `portals/portal.demo1/ui-browser/build/int.js` | Modified | Regenerated |
| `test/test-lists.lisp` | New | The `m2-labels` and `m2-lists` suites |
| `test/helpers-m2.lisp` | Modified | The new suites; `envelope` takes a list element; `label-of` |
| `test/seed.modulate2.test.asd` | Modified | `test-lists` added |
| `test/client/client.test.js` | Modified | 8 new tests |
| `test/helpers-client.lisp` | Modified | Views with a list field |


## Update 2026-11-22 — Step 7b: the bridge

Landed at `f0076b3`. The Classic→fx bridge is the system
`seed.bridge.classic`, in `bridge.classic/`, as SEED-D94
provides. It depends on `seed.modulate2`, `classic` (for the slot
metadata's readers), `classic.schema.alpha` (for lenses), `closer-mop` and
`local-time`, and exports `panel-lens`, `lens-fields` and the condition
`bridge-error`. No branch uses it yet; the CMS's panel comes at 7c.

### Finding the lens

`bridge.classic/bridge.lisp:panel-lens@f0076b3` returns, for a class and
a purpose, the lens Classic's `find-lens` finds among a theme's resolved
lenses — for the class or a superclass — when the branch supplies them;
or else the branch's own lens, if it describes the class or a superclass
of it for that purpose; or else `nil` (SEED-D92).

### Generating fields

`bridge.classic/bridge.lisp:lens-fields@f0076b3` generates one field for
each of a lens's properties, in its order, each named after its slot as a
keyword. The kind of a slot
(`bridge.classic/bridge.lisp:slot-kind@f0076b3`) comes from the lens
entry's display mode and the slot's Classic options, and the field
(`bridge.classic/bridge.lisp:slot-field@f0076b3`) from its kind and
whether the branch can write it (SEED-D93), as the
Plan's table describes:

Table: The fields the bridge generates, at `f0076b3`.

| Kind of slot | Writable | Not writable |
|---|---|---|
| A list: a display mode of `:list`, or a type admitting a cons | A list field, `:extending` and `:reducing` | Its items as text, separated by commas |
| A date: a display mode of `:date`, or a type admitting a timestamp | A `bridge-error` | The date, as `2026-11-21`, with the AS role `:date` |
| A blob with a format | `:provision-text`, with the format as its AS role | Its text |
| A relation or a derived slot | A `bridge-error` | Its value as text |
| Any other slot, as text | `:entering` | Its text |

Each field is labelled with the branch's label for its slot, or else with
the slot's name made readable, so `date-created` becomes "Date created"
(SEED-D96). A slot without a value, or unbound, is shown
empty. Without an instance, as when one is being created, only the
writable slots are generated, empty.

Three points the Plan did not settle were decided as the code was
written:

- **Slots are matched by symbol,** as Classic's own rendering through
  lenses matches them (it calls `slot-exists-p` with the lens's symbol). A
  lens written in a branch's package must name Classic's exported slot
  symbols, such as `classic.schema.alpha:keywords`; a property naming no
  slot of the class, as a symbol from the wrong package does, signals a
  `bridge-error`, as SEED-D92 provides.
- **A writable slot the bridge has no field for** — a date, a relation or
  a derived slot — signals a `bridge-error` rather than being shown
  observed, on the same principle: the branch has said it can write the
  slot, and a panel that silently did not let it would hide the mismatch.
- **An instance not of the lens's class** signals a `bridge-error`.

### Verification

Table: Test results at `f0076b3`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.bridge.classic.test` (new) | 17 | 49 | All pass |

The suite (`test/seed.bridge.classic.test.asd@f0076b3`) defines test
classes with Classic's metaclass, with one slot of each kind. Its
`bridge-lens` suite covers a theme's lens preferred, a theme's lens for a
superclass, the branch's lens used without a theme's, and the branch's
lens refused for another class or purpose. Its `bridge-fields` suite
covers the order and names of the fields; text, list, date, relation,
derived and blob slots, writable and not; a list by display mode; labels;
slots without a value; generation without an instance; and the errors for
a property naming no slot and an instance of another class. A last test
places generated fields in a collection, checking that the writable ones
are its fields, the observed ones are not, and the list field renders its
items.

The code was written before the suite was first run, so it was checked
against four mutants: the branch's lens preferred to the theme's, the
display mode ignored, another slot returned for a name naming none, and
lists never writable. Each failed the tests meant for it. The other suites
were unaffected, as nothing outside the new system changed; they passed at
`874f700`.

### Files

Table: Files added in step 7b, at `f0076b3`.

| File | Status | Notes |
|---|---|---|
| `bridge.classic/seed.bridge.classic.asd` | New | The system |
| `bridge.classic/package.lisp` | New | The package and its exports |
| `bridge.classic/bridge.lisp` | New | Finding the lens; generating fields |
| `test/seed.bridge.classic.test.asd` | New | The test system |
| `test/package-bridge.lisp` | New | The test package |
| `test/helpers-bridge.lisp` | New | The suites, the test classes, helpers and runners |
| `test/test-bridge.lisp` | New | 17 tests |


## Update 2026-11-26 — Step 7c: the metadata panel

Landed at `b25e85b`, completing step 7 (Survey A3). The article form holds
the metadata panel, generated by the bridge of 7b from a lens the CMS
holds, with the list field of 7a for the article's categories. A test of
the CMS in the browser after this step landed found the panel working as
intended.

### The panel

`systems/demo.access/seed.lisp:+cms-metadata-lens+@b25e85b` is the panel's
lens, in Classic's format, for `publication-article` with the purpose
`:metadata`: the categories (`keywords`) displayed as a list, the current
state, the date created displayed as a date, and the author. It names
Classic's exported slot symbols, as the bridge requires. The blog has no
theme, so the CMS supplies no theme's lenses, and the bridge uses this one
(SEED-D92).

`systems/demo.access/seed.lisp:cms-meta-panel@b25e85b` is the nested `:meta`
collection of the fields the bridge generates, with only the categories
writable and labelled "Categories" (SEED-D93). In the edit
view it shows the state, date and author observed, and has its own Update
control carrying the article's index. In the create view it holds only the
categories, empty, and no Update control; Create submits them with the
rest. The article form
(`systems/demo.access/seed.lisp:cms-article-form@b25e85b`) places the
panel after the body, and labels the title "Title"
(SEED-D96). `demo.access` depends on `seed.bridge.classic`.

Classic stores an article's author as the URI of a person, so the panel
shows that URI. Showing the person's name would need a sublens in the
lens, as Classic's lenses allow, and the bridge to follow it.

### Saving the categories

- **Update** — the action `:update-meta`, added to the closed set
  (SEED-D29) — is handled by
  `systems/demo.access/seed.lisp:cms-update-meta@b25e85b`. It validates the
  panel's submission against the panel, saves the categories alone through
  `edit-article`'s `:categories`, and clears the panel's drafts, leaving
  those of the title and body for Save. Its errors are reported for the
  `:meta` collection.
- **Save** (`systems/demo.access/seed.lisp:cms-save@b25e85b`) passes the
  submitted categories to `edit-article` with the title and body.
- **Create** (`systems/demo.access/seed.lisp:cms-create@b25e85b`) passes
  them to `write-article`.
- **The last category.** `edit-article` applies only arguments that are not
  `nil`, so it cannot clear an article's categories.
  `systems/demo.access/seed.lisp:cms-categories-errors@b25e85b` refuses,
  for Update and Save, a submission that would remove an article's last
  category, with the error "Classic cannot yet remove an article's last
  category." on the field, as the Plan's Tensions and Risks provide. A
  submission that does not carry the categories leaves them as they are,
  and an article without categories may be saved with none.

### Errors replaced by an enclosing submission

A failed Update reported its error on the categories for the `:meta`
collection; a later Save, reporting its own errors for `:article`,
replaced only `:article`'s, so the earlier error stayed and was shown
twice. `modulate2/modulate2.lisp:report-errors@b25e85b` now replaces the
errors reported before on every field of the collection, nested
collections' included, as well as the collection's own, since its
submission carried those fields — as clearing a collection's drafts
already did. A nested collection's report still leaves the enclosing
collection's other errors alone.

### Verification

Table: Test results at `b25e85b`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.cms.test` | 33 (11 new) | 101 (38 new) | All pass |
| `seed.modulate2.test` | 152 (1 new) | 336 (3 new) | All pass |
| `seed.bridge.classic.test` | 17 | 49 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.client.test` | 3, running 24 jsdom tests | 3 | All pass |

The new `cms-meta` suite covers the panel in the edit view and in the
create view; categories added and removed as drafts, rendered after a
refresh without changing the article; Update saving the categories alone,
and removing one of several; removing the last category refused by Update
and by Save; an article without categories saved with none; Save and
Create writing the categories; a save without the categories keeping
them; and an Update naming no article. The new `modulate2` test covers
errors replaced by an enclosing submission; it failed before the fix.

Run against four mutants — no rule for the last category, the rule also
applied when a submission does not carry the categories, Save not passing
the categories to Classic, and Update clearing the whole form's drafts —
each failed the test meant for it.

Against a running server, the create view showed the panel with only the
categories; Create wrote a category; the edit view showed the categories
with their remove and add controls, the state, date and author, and
Update; an added category was kept as a draft and saved by Update;
removing every category was refused, with the field marked invalid; Save
with one category saved it and the title; and a list edit of the title
was rejected. No error was logged.

A test of the CMS in the browser, after this step landed, passed the
step's checklist: the panel showed the article's properties; categories
added by the control and by Enter, and removed, survived a refresh; Update
saved the categories and kept an unsaved title; removing every category
showed the error; and Create wrote a category with the article.

### Files

Table: Files changed in step 7c, at `b25e85b`.

| File | Status | Notes |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | The lens, the panel, `:update-meta`, categories in Save and Create, the last category refused |
| `systems/demo.access/demo.access.asd` | Modified | Depends on `seed.bridge.classic` |
| `modulate2/modulate2.lisp` | Modified | `report-errors` replaces errors on the collection's fields |
| `test/test-cms.lisp` | Modified | The `cms-meta` suite's 11 tests |
| `test/helpers-cms.lisp` | Modified | The suite; categories in test articles; list edits in envelopes; view helpers |
| `test/test-collections.lisp` | Modified | 1 new test |


## Update 2026-11-28 — Preparing step 8: keymaps

Before step 8 binds any keys, two pieces of documentation settle how Seed
declares them: a revision of the Plan, and an Arch document on keymapping
written in service of this project. No code changed.

### The Plan's revision of 2026-11-27

Committed at `80c8cf7`. It followed a review of Seed's React-era key UI,
`specify-key-ui` and its base and APL key specs, and of SpecOps's
`defcodetable`, both cited in the Plan. The React-era tables had the right
shape — keys grouped by kind and mode, a navigational table of prefixes by
directions, several keys for one action, a character map laid out as a
keyboard chart — but implicit columns, padded cells, actions repeated
across directions, translation mixed with meaning, one library's options
and functions in their cells, and macros that generated macros.
`defcodetable` showed the remedy: a labelled grid, `_` for an empty cell,
and expansion to a lookup in both directions.

From the answers given in that review, the revision adds three Proposed
records and an open question:

- SEED-D97: key bindings are tables laid out as code
  charts, with one macro for each kind of table — vocabulary, mode and
  layer — expanding to data with lookups in both directions; SpecOps's
  convention is followed, not its macro.
- SEED-D98: keys are written in an abstract notation that
  each medium renders, since Seed targets the browser, a terminal and other
  media.
- SEED-D99: keymaps are a Seed system of their own,
  provisionally `seed.keys`; `modulate2` holds the expression ontology and
  `maple` the browser's abstractions.
- SEED-O78: how keymaps reach CodeMirror and, later,
  ProseMirror, left for the Arch document.

Its Roadmap begins step 8 with that document.

### The Arch document on keymapping

`doc/Arch.Keymaps.md` (SEED-0017), a Draft written alongside this
entry, specifies Seed's keymapping across devices and media. It proposes
twenty-one records and leaves twelve questions open. Its design:

- **The vocabulary** that every device supplies is four directions, four
  triggers, four ranked modifier slots — `:alpha`, `:beta`, `:gamma` and
  `:delta` — and two universal commands, `:menu` and `:exit-mode`
  (SEED-D49, SEED-D50). A keyboard assigns Shift,
  Control, Meta and Super to the slots, by default in that order; a game
  controller might have only two.
- **Keyboard modifiers** are named as Emacs names them — Shift, Control,
  Meta, Super and Hyper — with Alt (Option) issuing Meta and the Windows
  logo key (Command) issuing Super (SEED-D46). **The
  notation** writes keys as keywords or characters, chords as lists and
  sequences as vectors (SEED-D47), with a virtual `:mod` for
  the platform's command key (SEED-D48).
- **Mode tables** declare a mode's operations once, and lay them out in
  matrices whose columns are the directions or the triggers and whose rows
  are slot sets, with a layout for each number of slots a device may have
  (SEED-D52, SEED-D56). The triggers' cells name
  intentions — `:engage`, `:alternate`, `:section`, `:cancel` — whose
  effect the modality at the point decides (SEED-D51).
- **Key tables** bind keys only a keyboard has, mostly to enter modes
  (SEED-D53). **Modes are kept on a stack:** entering pushes,
  from any mode; `:cancel` pops; and `:exit-mode`, `a` on a keyboard,
  returns to the default mode (SEED-D54). A binding may be
  holdable, entering its mode only while its control is held, on media that
  report releases (SEED-D55).
- **Movement has two tiers** (SEED-D63): the point tier,
  within the focused section — a branch view, the branch menu, the system
  menu — and the section tier, between sections. Each section keeps its own
  point and mode stack. The cross trigger moves between sections in one of
  two forms the portal chooses: a *section plane*, in which the directions
  move the focus, entered by tapping or holding Tab; or a *toggle*, in which
  Tab steps to the next section, for interfaces with few sections, as
  MAME's (SEED-D64). An editor passes the cross trigger to
  Seed and keeps its edit mode (SEED-D65), and overlays such
  as dialogs are modes on their section's stack (SEED-D66).
- **Every operation is reachable** through its mode's menu, laid out as
  PlayStation's XrossMediaBar, with sections from the operations' groups
  (SEED-D57).
- **Tables are data,** checked when defined and looked up both ways, and may
  extend one another for configuration (SEED-D58). **The
  browser** binds them as data through one generic binder, and a terminal
  medium reads them directly (SEED-D59).
- **The editors** keep their own keymaps, and Seed's edit-mode bindings are
  rendered into them at the lowest precedence (SEED-D60). This
  proposes an answer to SEED-O78, which stays in the Plan.
- **The control banks** are reached with the second slot and Up or Down,
  Control with Up or Down on a keyboard (SEED-D61). This
  proposes an answer to SEED-O56, which stays in the Plan.
- **Printable bindings,** such as `hjkl` and `a`, can be turned off and
  remapped, as WCAG 2.1.4 requires, and what they bind stays reachable
  through the menu (SEED-D62).

The document's first draft was revised in review before this entry:

- The modifiers were raised as belonging beside the directions and
  triggers, and became the vocabulary's ranked slots, so that a mode
  written for a keyboard serves a controller with fewer modifiers. The
  example of a spreadsheet mode using three slots, on a controller with two,
  became the document's Appendix C.
- Keys specific to keyboards, such as letters entering modes, were
  separated from the device-independent matrices into key tables.
- The first draft read the React-era combos, such as `"e h"`, as sequences
  (press `e`, then `h`). They were combos — `h` pressed while `e` is held —
  in the syntax of the key library the old spec used, which its comments
  call Keystroke (its options, such as `is_unordered` and `is_solitary`,
  match the Keypress library's, from general knowledge). They became modes
  on a stack, entered by keys that may also be held.
- The triggers' rows by modality gave way to intentions, and the menu was
  added as the fallback for whatever a device cannot reach directly.
- The two tiers of movement were raised in review, with the plane and
  toggle forms of section movement after Tab's role in programs such as
  Ultima VI and MAME. The cases they leave open — branches within branches,
  sections without a point, hidden sections, the control banks' tier,
  continuous movement and pointing, and editors that bind Tab — are the
  document's open questions.

The Plan's SEED-D97 now lists key tables among the kinds
of table, and describes vocabulary and mode tables as the Arch document
does. The Plan relates to the Arch document, and its
SEED-O78 and SEED-O56 name the records that propose their
answers.

### Sources consulted

The Arch document's account of other systems rests on their documentation
and source, consulted for it and cited there: Mousetrap's documentation;
CodeMirror's reference manual, for its `KeyBinding` interface, the `keymap`
facet and the keymaps of `@codemirror/commands`; `prosemirror-keymap`'s
source; the kitty keyboard protocol; MDN on `getModifierState`; the Emacs
manual on modifier keys; and WCAG's understanding of success criterion
2.1.4. It also checked the versions Seed builds and what Seed's editor
interfaces configure.

### Findings

- **Seed's ProseMirror bootstrap would fail as written.**
  `portals/portal.demo1/ui-browser/npm-interfaces/prosemirror/pm-app.js@80c8cf7`
  calls `keymap(baseKeymap)` without importing `keymap`, whose package,
  `prosemirror-keymap`, is not installed, and calls `EditorState` as a
  function rather than `EditorState.create`. Nothing uses it yet; it is to
  be corrected when `:provision-document` arrives.
- **Escape and Tab in CodeMirror.** Seed's editor uses CodeMirror's
  `minimalSetup`
  (`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/cm-app.js@80c8cf7`),
  whose keymap binds Escape to `simplifySelection`. That command declines
  when there is nothing to simplify, so a first Escape can collapse a
  selection and a second leave edit mode; and Tab is left unbound, so it
  leaves the editor as the cross trigger expects.
- **Browsers name the modifiers differently from their keys.** A browser
  reports the Windows logo key and Command as `metaKey`, and Firefox
  reports neither Super nor Hyper.
- **Seed already has interfaces for xterm.js and hotkeys-js** among its npm
  interfaces. xterm.js implements the kitty keyboard protocol, according to
  that protocol's documentation, and could host a terminal medium in the
  browser for testing. Nothing in the portal or `maple` refers to
  hotkeys-js.


## Update 2026-12-04 — Amendments before step 8

The records of the Plan's revision of 2026-11-27 and of the Arch document on
keymapping (SEED-0017), committed at `887ab7c`, were approved,
after which a further review settled what step 8 would build. No code
changed.

### The review

- **Keyboard modifiers.** SEED-D46, naming a keyboard's
  modifiers as Emacs does, was at first marked superseded by the abstract
  slots of SEED-D49, then restored: writing keyboard chords in
  slots would be a false unity, moving platform conventions such as Ctrl-S
  with a person's slot assignments. The modifiers are instead named on
  three planes — the platform's, the keyboard's and the abstract slots' —
  with one rule deciding which plane a press is read on
  (SEED-D67). A fifth slot, `:epsilon`, stands in for Hyper
  (SEED-D68).
- **The mode manifest.** The server keeps the stacks of modes and serves
  each as a manifest, which the client runs through a library of handlers
  written once in its code: a generic handler for most modes, which acts on
  a press or passes it down the stack, and handlers of their own for a few.
  Some modes, such as a field's edit mode, are pushed by the client without
  waiting for the server, and reported (SEED-D69).
- **The control banks** are a variable number of siblings to a pane's work
  area, not two fixed banks, reached by stepping along the row
  (SEED-D70, SEED-D100). The old-grammar
  secondary bank is left out of navigation until it is rebuilt in the new
  grammar.
- **Each pane's place,** its focus and last-visited memory, is kept in the
  Alpine data of the portal's `#main` element, which a refresh leaves in
  place, with the screen-level stack for modes that range over the whole
  screen (SEED-D71). Kept on the pane's own element, it would
  be lost at every refresh, which replaces everything inside `#main`.
- **Hint mode,** after browser extensions such as Vimium, labels every
  visible stop with a short code in the device's hint alphabet — letters on
  a keyboard, button sequences on a controller — typed to move the point
  there (SEED-D72). It exercised the model, showing the need
  for the screen-level stack, for opaque modes, and for moving the point
  before acting. It is not in the initial implementation.
- **Roles.** Tentative ARIA roles are recorded for the initial
  implementation, to be tried with NVDA (SEED-D73).
- **An aural medium** — reading Lisp code by ear, with short sounds chosen
  by each item's IS before its name, and a distinct sound for forms wrapped
  in `fx` — was raised as a test of Seed's independence of medium and of
  accessibility at once. It is recorded in the Arch document's media
  viewpoint and roadmap, with its design left to a document of its own
  (SEED-O69).

### The documents

The Arch document gains SEED-D67 to SEED-D73
and SEED-O69, its examples follow the banks' new operation,
and its roadmap begins with the initial implementation. The Plan's revision
of 2026-12-04 adds SEED-D100, refining SEED-D45, and
details step 8 in four parts:

- **8a:** CodeMirror's preparation;
- **8b:** the keys system;
- **8c:** the navigation projection;
- **8d:** the client and the server's memory.

Sorting becomes step 9; section movement, the mode menu and hint mode
follow the plan.


## Update 2026-12-04 — Step 8a: CodeMirror's preparation

Landed at `17ea41e`. The CodeMirror interface's dependencies are now all
declared, so that a clean install rebuilds the editor that ships; the
editor can take Seed's edit-mode bindings at the lowest precedence
(SEED-D60); and the client's test harness loads Mousetrap. Nothing yet
passes the editor Seed's bindings; 8d will.

### The interface's dependencies

Two packages in the interface's `node_modules` held files that its
`package.json` did not account for, and that any `npm install` or
`npm ci` there would have replaced:

- **`@codemirror/lang-lisp`** was a manual copy of the `dist` of
  `npm-interfaces/llezer`, whose package is named `codemirror-lang-lisp`.
  It is now declared as a dependency on an archive of exactly the files
  that were installed —
  `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/vendor/codemirror-lang-lisp-0.1.0.tgz@17ea41e`,
  5 KB, built with fixed timestamps and ownership so that it packs the same
  each time — under the name `cm-app.js` imports. Depending on
  `../llezer` directly was tried and rejected: npm packs a directory
  dependency by running its `prepare` script, a rollup rebuild, even with
  `--ignore-scripts`, and `llezer`'s working tree holds uncommitted
  changes to its source, so the rebuild could change the editor. A rebuild
  of `llezer`'s `dist` must now be packed into a new archive.
- **`@codemirror/autocomplete`** 6.11.0 had been patched by hand in
  November 2023: one line of its bracket-closing state moved, so that
  bracket positions are mapped through each change before the selection
  is checked. The patched files are byte for byte those of the published
  6.11.1, which carries the same fix. The interface now requires
  `^6.11.1`, locked at 6.11.1.

The interface's `package.json` and `package-lock.json` record both
(`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/package.json@17ea41e`).
After a clean `npm ci`, webpack rebuilt the tracked bundle byte for byte,
its embedded source maps included, before any change to the editor; built
in another directory, the bundle's source maps differ by the hashes
webpack derives from paths, and nothing else. The portal's
`ui-browser/package.json` lost the trailing comma that made it invalid
JSON.

### The editor takes Seed's keys

`cm-app.js` is generated from Lisp, by
`platform/browser/pla.browser.maple/maple.lisp:build-script-cmirror@17ea41e`,
which was confirmed to reproduce the tracked file before it was changed.
`createCodemirror` now takes an optional fourth argument, `options`, whose
`keys` — CodeMirror key bindings — are installed with `Prec.lowest`, so
that the editor's own commands take each key first and Seed's binding runs
only when they decline it (SEED-D60). Without it, the editor is as before.
The file, the bundle and the portal's `build/ext.js` were regenerated in
turn; before the change, each regenerated identical to its tracked copy,
and after it, the bundle and `ext.js` differ only in the `cm-app.js`
module.

### The test harness

The client's jsdom page loads the portal's Mousetrap after htmx and Alpine,
in the order `ext.js` does. Three new tests run the real CodeMirror bundle
in jsdom, with CodeMirror's layout measurements stubbed, since jsdom does
no layout: with a selection, the first Escape collapses it and only the
second reaches Seed's binding; Tab, which the editor leaves unbound,
reaches Seed's binding; and without Seed's keys the editor behaves as
before. A new build check confirms that the tracked `cm-app.js` is what its
generator writes (`test/helpers-client.lisp:build-editor-interface@17ea41e`);
run against the file as it was before the change, it fails.

### Verification

Table: Test results at `17ea41e`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.client.test` | 4, running 28 jsdom tests (4 new) | 4 (1 new) | All pass |

The other suites were not rerun: the only Lisp change is in the generator
of `cm-app.js`, and the check that `int.js` matches a fresh build passed.

### Files

Table: Files changed in step 8a, at `17ea41e`.

| File | Status | Notes |
|---|---|---|
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | `build-script-cmirror`: the `options` argument and its keys at `Prec.lowest` |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/cm-app.js` | Modified | Regenerated |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/build/iface.bundle.js` | Modified | Rebuilt |
| `portals/portal.demo1/ui-browser/build/ext.js` | Modified | Regenerated |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/package.json`, `package-lock.json` | Modified | `lang-lisp` declared; `autocomplete` at 6.11.1 |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/vendor/codemirror-lang-lisp-0.1.0.tgz` | New | The `lang-lisp` archive |
| `portals/portal.demo1/ui-browser/package.json` | Modified | The trailing comma removed |
| `test/client/client.test.js` | Modified | Mousetrap loaded; 4 new tests |
| `test/helpers-client.lisp`, `test/test-client.lisp` | Modified | The build check for `cm-app.js` |


## Update 2026-12-04 — Step 8b: the keys system

Landed at `7dd384c`. The keys system is the system `seed.keys`, in
`keys/` (SEED-D99), depending only on jzon. It holds the
notation, vocabulary and mode tables with their checks and lookups, the
rule that resolves a press, mode manifests as JSON, and the standard tables
of step 8, as the Arch document on keymapping (SEED-0017) specifies them.
Nothing uses it yet; 8d binds its manifests in the browser.

### The notation

`keys/notation.lisp:canonical-press@7dd384c` reads a press and returns it
in canonical form, so that two ways of writing one press are one press
(SEED-D47):

- **keys:** the named keys, among them the keypad's as Emacs names them
  and F1 to F24, and printable characters; the space character is the key
  `:space`;
- **chords:** modifiers in the order Shift, Control, Meta, Super, Hyper,
  with Shift and a letter written as the capital letter;
- **sequences:** vectors, a sequence of one being that press.

Anything else signals `keys-error`. `keys/notation.lisp:resolve-mod@7dd384c`
resolves the virtual `:mod` to Super on macOS and to Control elsewhere
(SEED-D48).

### Vocabulary tables

`defvocabulary` expands to a call of
`keys/vocabulary.lisp:vocabulary-from-spec@7dd384c` on its quoted clauses,
so that tests can call the constructor directly. A vocabulary has
sub-tables for directions, triggers, slots and the universal commands, in
alias sets that may be off until enabled (SEED-D50).
`keys/vocabulary.lisp:check-vocabulary@7dd384c` rejects:

- a header naming an unknown term;
- a row wider or narrower than its header;
- a cell the notation cannot read;
- two cells binding one control;
- a slot given something other than a modifier, or a modifier given two
  slots;
- a vocabulary without `:menu` or `:exit-mode` in alias sets that are on,
  or, on a keyboard, without a menu key that is not printable, so that
  turning printable keys off leaves every operation reachable (SEED-D62).

`keys/vocabulary.lisp:press-term@7dd384c` gives a press's term, with the
slots of the modifiers it adds to its control in rank order. It gives
nothing for a press outside the enabled alias sets, or one adding a
modifier that has no slot (SEED-D67). Shift and a letter of an alias set
such as `hjkl` gives that letter's term with `:alpha`. The other lookups
give a term's presses, the device's profile — its slots, whether it has a
keyboard's keys, and the terms it supplies — and the alias sets made only
of printable characters, which a person must be able to turn off.

### Mode tables

`defkeymode` likewise expands to a call of
`keys/modes.lisp:keymode-from-spec@7dd384c`. A mode declares its
operations, and its layouts, one for each number of slots, each with a
directions matrix and a triggers matrix whose rows are headed by slot sets
(SEED-D52, SEED-D56):

- **One cell, every column.** A row of one cell in a matrix of several
  columns applies its operation to every column, with the column's term as
  argument (SEED-D52). In a matrix of one column, a single cell is an
  ordinary cell.
- **Checks.** An operation the mode does not declare, a slot that is
  unknown or beyond its layout's slots, two rows with one head, two
  layouts for one slot count, and a header from the wrong family are
  rejected.
- **Choosing a layout.** `keys/modes.lisp:keymode-layout@7dd384c` gives a
  device the layout with the most slots it supplies, or else the smallest,
  without the rows needing slots it lacks (SEED-D56).
- **Lookups.** `keys/modes.lisp:mode-operation@7dd384c` gives the operation
  a term with slots names, always as a list of the operation and its
  arguments; `keys/modes.lisp:operation-presses@7dd384c` gives the presses
  that perform an operation on a device, combining a cell's slots with the
  vocabulary's modifiers and its term with the vocabulary's controls.
- **Stacking.** A mode is transparent and pushed by the server unless it
  declares itself opaque or local (SEED-D69).

`keys/modes.lisp:resolve-press@7dd384c` applies SEED-D67's rule: a press of
a vocabulary control resolves on the abstract plane, as its term with
slots; any other press stays on the keyboard plane, as its chord, for key
tables. Key tables and layer tables are not built, since step 8 needs
neither.

### Mode manifests

`keys/manifest.lisp:mode-manifest@7dd384c` gives a stack's manifest on a
device (SEED-D69): the device's enabled bindings, each a family, an alias
set, a term and a control as its key and modifiers, with its slots'
modifiers and its slot count; and each mode's name, whether it is opaque
or local, its operations with their labels, and the cells of the layout the
device uses, each with its slots, term, operation and arguments. The data
is neutral: rendering a control as a Mousetrap string is `maple`'s, at 8d
(SEED-D59).

### The standard tables

`keys/standard.lisp@7dd384c` defines:

- **`keyboard`,** the keyboard's vocabulary: the arrows and the keypad for
  directions, with `hjkl` off; Enter, Space, Tab and Escape as the
  triggers; Shift, Control, Meta, Super and Hyper as `:alpha` to
  `:epsilon` (SEED-D49, SEED-D68); the Menu key or Shift with F10 for the
  menu; and `a` to leave a mode.
- **`form-tree`,** the default mode: the directions move the point, `:beta`
  with Up or Down steps along the pane's row (SEED-D61, SEED-D70), Enter
  engages, Space alternates and Escape cancels (SEED-D51). The cross
  trigger's cell is empty, leaving Tab to the browser until section
  movement, as the Plan provides.
- **`field-editing`,** a field's edit mode, opaque and local: Enter submits
  a field that submits itself, and Escape leaves.

Commands may carry slots, as Shift with `a` gives `(:alpha :exit-mode)`;
no mode uses that yet. A vocabulary for a device without a keyboard's keys
takes keyword controls; only the keyboard is exercised so far.

### Verification

Table: Test results at `7dd384c`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.keys.test` (new) | 28 | 124 | All pass |

The suite's six suites cover the notation, vocabulary tables, mode tables,
the resolution rule, manifests and the standard tables, against small test
tables of their own and the spreadsheet mode of SEED-0017's Appendix C.
Twenty-seven tests were written before the code; the test that a keyboard's
menu needs a key that is not printable was added after it, when that rule
was found untested. Run against four mutants — a modifier without a slot
ignored, the richest layout always chosen, a chord's modifiers left in the
order written, and the vocabulary's checks skipped — each failed the tests
meant for it. The system compiles without warnings.

### Files

Table: Files added in step 8b, at `7dd384c`.

| File | Status | Notes |
|---|---|---|
| `keys/seed.keys.asd`, `keys/package.lisp` | New | The system and its exports |
| `keys/notation.lisp` | New | Keys, chords and sequences; `:mod` |
| `keys/tables.lisp` | New | Terms, slots and the grid every table shares |
| `keys/vocabulary.lisp` | New | Vocabulary tables, their checks and lookups |
| `keys/modes.lisp` | New | Mode tables, layouts, their lookups, and the resolution rule |
| `keys/manifest.lisp` | New | Mode manifests as JSON |
| `keys/standard.lisp` | New | The keyboard's vocabulary; the form-tree and edit modes |
| `test/seed.keys.test.asd`, `test/package-keys.lisp`, `test/helpers-keys.lisp`, `test/test-keys.lisp` | New | The test system, its suites, test tables and 28 tests |


## Update 2026-12-05 — Step 8c: the navigation projection

Landed at `133ace4`. Every tree `modulate2` renders for the web is now
marked with its navigation projection (SEED-D38, SEED-D40): `data-nav`
(`stop` or `group`) and `data-nav-key` on the elements the projection
keeps, with the roles of SEED-D73. Nothing moves the point yet; the client
of 8d walks these marks.

### Stops, groups and collapsing

The projection is computed as the tree is rendered, after each node's
Tier-1 defaults have added their controls
(`modulate2/modulate2.lisp:nav-kind@133ace4`,
`modulate2/modulate2.lisp:nav-stop-count@133ace4`):

- **Stops** are atoms whose modality is interactive — `:entering`,
  `:choosing`, `:cycling`, `:activating`, `:submitting` — and nodes with a
  widget modality, such as the editor.
- **Groups** are nodes holding two or more stops.
- **A node holding one stop collapses into it,** left unmarked, and the
  stop takes its key, so that each row of the article list, holding only
  its edit control, is reached at that control under the row's key.
- **Always groups:** toolbars — sequences with `(:as :controls)` — list
  fields, and the root of each rendered tree, even with one stop, so that
  a client finds a pane's row of control banks and work area
  (SEED-D100, SEED-D70) among its outermost marked
  elements, the banks being the toolbars among them.
- **Unmarked:** observed values, the wrappers rendering adds, and anything
  that is not a manifestation, such as an old-grammar region — today the
  secondary control bank — so that navigation does not enter it.

### Keys

`modulate2/modulate2.lisp:nav-key@133ace4` keys a node by its `:name`;
else by its `:record`; else, for a control, by its action; else by its
position among its parent's members, written with `#` — `#0`, `#1` — so
that a position cannot be taken for a record's key among the same
siblings. A list field's items are keyed `item-` and the item, so that an
item named "add" cannot be taken for the add control. The `:record` slot's
documentation now includes the rows of a list of records, and the CMS's
rows carry their article's index as edit-article counts it
(`systems/demo.access/seed.lisp:cms-article-row@133ace4`).

### Roles and focus

`modulate2/modulate2.lisp:nav-annotate@133ace4` adds the marks to the top
element of each stop's or group's rendering:

- a group takes the role `group` unless it has a role of its own, as a
  collection's `form` and a toolbar's `toolbar`, and its label if it has
  one;
- a field's stop is its wrapper: focusable from script (`tabindex="-1"`),
  a `group` labelled by the field's label element, or by its label when it
  has none, as the editor has not, and described by a hidden "Press Enter
  to edit." (SEED-D39, SEED-D73); its input is not itself a stop;
- a list field's entry has such a wrapper of its own, and its remove and
  add controls are stops
  (`modulate2/modulate2.lisp:generate-list-field@133ace4`).

The Plan placed the roving `tabindex` in 8c. Which stop has `tabindex="0"`
depends on the point, which only the client knows between requests, so
its assignment moved to 8d; in 8c, controls and inputs keep the browser's
own tab order, so that Tab works as before until the client manages it.
Section `region` roles wait for section movement, and SEED-D38's
annotation overriding the projection is not built, since nothing yet
needs it.

### Verification

Table: Test results at `133ace4`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 162 (10 new) | 373 | All pass |
| `seed.cms.test` | 36 (3 new) | 112 | All pass |
| `seed.client.test` | 4, running 28 jsdom tests | 4 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.bridge.classic.test` | 17 | 49 | All pass |

The new `m2-navigation` suite covers fields, controls and observed values;
a field's wrapper; controls keeping their tab order; groups, their roles
and their children; collapsing; positional keys; toolbars and roots as
groups; list fields; the Tier-1 defaults' controls counted; and distinct
keys among siblings. The new `cms-navigation` suite covers the article
list's rows keyed by their index, distinct keys in the list, create and
edit views, and the edit form's place in the projection. Two of the new
tests were wrong as first written — a predicate that matched any marked
element, and an expectation that dropped the toolbar — and were corrected
before the step landed. Run against four mutants — no collapsing, records
not used as keys, the Tier-1 controls not counted, and fields without
wrappers — each failed the tests meant for it.

Against a running server, the page's primary bank was a toolbar group
holding the "new" stop, and the old-grammar secondary bank was unmarked;
the list view was a group of the rows' edit stops, keyed by the articles'
indices; and the edit view held the `article` form, the `meta` panel, the
`keywords` list field with its entry, the `body` editor, and the form's
toolbar with Save and Back. No error was logged.

### Files

Table: Files changed in step 8c, at `133ace4`.

| File | Status | Notes |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | The projection, its keys and marks; the list field's stops |
| `systems/demo.access/seed.lisp` | Modified | The article list's rows carry their index as `:record` |
| `test/test-navigation.lisp` | New | The `m2-navigation` suite |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | The suite and its helpers |
| `test/test-cms.lisp`, `test/helpers-cms.lisp` | Modified | The `cms-navigation` suite |


## Update 2026-12-05 — Step 8d1: the server's side of keyboard navigation

Landed at `ea3ede8`. Step 8d was split in two, in review: 8d1, the server's
side, here, and 8d2, the client. Three choices were settled with it:

- **A pane's focus is a path of navigation keys** from the pane's row down,
  each member of the row written by its place in it, as
  `@1/article/title`, since the row's members have no keys of their own;
  the visited map is keyed by the paths of groups.
- **The old focus mark is to be replaced.** The server's mark of the
  focused field, `data-seed-focus` by field name, gives way at 8d2 to the
  pane's place, which the client keeps on `#main` and the server renders
  for a reload. 8d1 is additive: the client still reports a field's name
  as its focus, and the mark still serves, until 8d2 changes both.
- **Mousetrap's gaps.** The keypad's keys arrive with the arrows' codes, so
  they are left out of the browser's rendering, the arrows already serving;
  Mousetrap reads the Menu key's code, 93, as meta, so the client will
  catch that key with its own listener, by its name, while Shift with F10
  goes through Mousetrap. Browsers do not report Hyper.

### The keyboard's manifest

`maple` now depends on the keys system.
`platform/browser/pla.browser.maple/maple.lisp:browser-keys-json@ea3ede8`
renders the manifest of the keyboard's vocabulary and the form-tree and
edit modes, and
`platform/browser/pla.browser.maple/maple.lisp:browser-keys@ea3ede8` adds
its combos: each binding's Mousetrap string, alone and with the modifiers
of each slot set the modes' cells use for its term, with the term and slots
it gives (SEED-D59). Keyboard modifiers are named as Mousetrap names them
— Meta as `alt`, Super as `meta`
(`platform/browser/pla.browser.maple/maple.lisp:mousetrap-combo@ea3ede8`).
For the two modes, the combos are the four arrows, Control with Up and
Down, Enter, Space, Tab and Escape, Shift with F10, and `a`. The page
template
(`platform/browser/pla.browser.maple/maple.lisp:build-static-page@ea3ede8`)
puts the manifest, about 3.8 KB of JSON, on `#main` as `data-seed-keys`,
and the tracked `index.html` was regenerated; before the change, its
generator was confirmed to reproduce it.

### Each pane's place

An envelope may now report, beside its `focus`, a `visited` map and the
pane's local `modes`
(`modulate2/modulate2.lisp:envelope-place@ea3ede8`). A focus that is not a
string, a visited map that is not an object of strings, modes that are not
a list of names, or a place larger than the limits — 512 characters for a
path or key, 256 entries in the visited map, 8 modes of 64 characters —
rejects the envelope, and nothing is stored. The server keeps the place
beside the drafts
(`modulate2/modulate2.lisp:save-reported-state@ea3ede8`); a request that
reports no visited map or modes leaves those stored as they were.
`reported-place` gives it to a branch.

The root of the branch's view carries the stored place as JSON, in
`data-seed-place`, for the client to restore after a reload or in a new
session (`modulate2/modulate2.lisp:place-attributes@ea3ede8`, added to the
attributes that declare a view's context), and only on that branch's own
view, not on a view of another branch rendered beside it.

### Verification

Table: Test results at `ea3ede8`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 167 (5 new) | 393 | All pass |
| `seed.cms.test` | 37 (1 new) | 115 | All pass |
| `seed.client.test` | 7 (3 new), running 28 jsdom tests | 21 | All pass |
| `seed.keys.test` | 28 | 124 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.bridge.classic.test` | 17 | 49 | All pass |

The new tests cover a place reported, kept across requests, and rejected
when malformed or too large; the place rendered on its own branch's view
root, and not on another branch's; the place reported through the CMS and
rendered on its view; the tracked `index.html` matching its generator; the
page carrying the keyboard's manifest; and its Mousetrap combos, with the
keypad, the Menu key, Hyper and alias sets that are off left out. The test
that the place is rendered only on its own branch's view was added after
the code, when that behaviour was found untested. Run against three
mutants — the place rendered on any branch's view, a place not checked,
and the visited map and modes not saved — each failed the tests meant for
it. `maple` gives the 13 compiler warnings it gave before the change, and
no new one.

### Files

Table: Files changed in step 8d1, at `ea3ede8`.

| File | Status | Notes |
|---|---|---|
| `modulate2/modulate2.lisp`, `modulate2/package.lisp` | Modified | The place in the envelope, kept, and rendered on the view's root; `reported-place` |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | The keyboard's manifest with Mousetrap combos, on `#main` |
| `platform/browser/pla.browser.maple/pla.browser.maple.asd` | Modified | Depends on `seed.keys` |
| `portals/portal.demo1/ui-browser/index.html` | Modified | Regenerated |
| `test/test-collections.lisp`, `test/helpers-m2.lisp` | Modified | 5 tests of the place; the envelope helper reports one |
| `test/test-cms.lisp`, `test/helpers-cms.lisp` | Modified | The place through the CMS |
| `test/test-client.lisp`, `test/helpers-client.lisp` | Modified | The page's build check; the manifest and its combos |


## Update 2026-12-05 — Step 8d2: the client's keyboard navigation

Landed at `028c690`, completing step 8's code: the point moves through
the navigation projection of 8c by keyboard, fields have their edit mode,
and each pane's place is kept, reported and restored. The checklist in a
browser and with NVDA has not yet been run (Outstanding Work).

### Bindings and the handler

The client reads the keyboard's manifest from `#main` and binds each of
its combos with Mousetrap (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-bind@028c690`). A press goes to
the modes of the point's pane, top first, through one generic handler
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-press@028c690`, SEED-D69): a mode whose layout has a cell
for the press performs the cell's operation, from a library keyed by
operation, or by mode and operation where a mode's differs; an opaque
mode swallows the press, leaving it to the browser; a transparent one
passes it down; and below the stack, the universal commands answer —
the menu, a placeholder announcing that no menu is available yet, and
`a`, leaving every local mode. Mousetrap ignores fields, so in native
inputs, choices and text areas the client's own listener reads presses
as Mousetrap would (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-term@028c690`) and gives them to the
same handler, where the edit mode takes Enter and Escape and swallows the
rest, letters included. The Menu key, which Mousetrap reads as a
modifier, is caught by its name, and the browser's own menu, which it and
Shift with F10 also open, is held back. A press something has already
handled, as an editor's keymap does, is left to it (SEED-D60).

The operations are `move`, `bank`, `engage` — down into a group,
activating a control once, entering a field's edit mode — `alternate`,
announcing in a live region that nothing else is available yet, and the
edit mode's `submit`, for a field that submits itself or a list field's
entry, and `cancel`, returning to the field's stop. The edit mode's
layout is rendered into CodeMirror's key names and given to the editor
at the lowest precedence (`platform/browser/pla.browser.maple/maple.lisp:seed-editor-keys@028c690`), so that its
Escape leaves the editor once the editor declines it. The Enter listener
that served self-submitting fields and list entries gave way to the edit
mode's `submit`.

### The walker and the banks

The walker reads the projection from the marks: a pane is the root of a
branch's view, its row the outermost marked elements in it, and a
node's children the marked elements whose nearest marked ancestor it is.
Up goes to the parent group; Down to the child last visited, or else the
first (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-descend@028c690`); Left and Right to the next or
previous branch, into it at the point's depth below the ancestor they
share, or as deep as the branch goes, to the nodes last visited
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-sideways@028c690`, SEED-D38). Control with Up and Down
moves to the previous or next member of the row, wrapping, so that with
one bank either press reaches it, and returns to the point remembered
there (SEED-D70).

### Focus, the roving tabindex and edit mode

DOM focus is the point. Focus moved by any means — keys, a pointer, Tab —
moves the point, and focus in a field's input, choice or editor puts the
pane in the field's edit mode, which focus anywhere else leaves
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-follow@028c690`). Every marked element is focusable from
script, fields' own inputs and the editor's content leave the tab order,
and each member of a pane's row has one tab stop — the point, or the
place it would return to (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-mark@028c690`). This gives the
pane one tab stop per bank and one for the work area, as ARIA's toolbars
have, rather than one for the pane: a choice made in building, for
review. The point is outlined, and the group whose children Left and
Right move among has a dashed outline, which is how the focused group's
direction is shown; there is no indicator of depth yet.

### The place

Each pane's place — its focus path, visited map and local modes — is
kept in `#main`'s Alpine data, which the page template now provides, and
each envelope reports it (`platform/browser/pla.browser.maple/maple.lisp:seed-make-envelope@028c690`), its visited
map pruned to groups present in the pane
(`platform/browser/pla.browser.maple/maple.lisp:seed-nav-reported-visited@028c690`, SEED-D71); the client keeps the
whole map. After every swap the client renews each pane's tabindex,
adopts the place a view carries in `data-seed-place` for a pane it keeps
none for, as after a reload, and, if the swap took focus away, restores
the point of the pane that held it (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-settle@028c690`,
`platform/browser/pla.browser.maple/maple.lisp:seed-nav-restore@028c690`): to the element its path names, in its
edit mode if it was in one, so that after an item is added from a list
field's entry the entry is ready for the next; or, if that element is
gone, to the first stop of its row member, retried at the next swap,
since a pane's work area arrives in a request of its own. An editor's
edit mode waits for the new editor to be ready. No point is set on a
first visit, so that a page with no place stored does not pull focus into
a pane.

The server's mark of the focused field, `data-seed-focus`, and the
client's handling of it, are retired
(`modulate2/modulate2.lisp:field-attributes@028c690`).

### Corrections

Two faults were found by the check against a running server, and
corrected before the step landed:

- **The server never cleared the local modes,** a fault of 8d1: an empty
  list of modes was read as none reported, so a stale edit mode outlived
  the field. An empty list now clears them
  (`modulate2/modulate2.lisp:envelope-place@028c690`).
- **A place no longer in the view fell back by the visited memory,** not
  to the row member's first stop, as was agreed for 8d1. The create and
  edit forms share their keys, so opening an article put the point on
  its Save control, where the create form had been left. The test of the
  fallback had cleared the visited map, and so could not tell the two
  apart; it no longer does.

### Verification

Table: Test results at `028c690`.

| Suite | Tests | Checks | Result |
|---|---|---|---|
| `seed.modulate2.test` | 168 (1 new, 1 revised) | 394 | All pass |
| `seed.cms.test` | 37 | 115 | All pass |
| `seed.client.test` | 8 (1 new), running 48 jsdom tests (23 new, 3 replaced, 1 revised) | 23 | All pass |
| `seed.keys.test` | 28 | 124 | All pass |
| `seed.generate.test` | 39 | 69 | All pass |
| `seed.bridge.classic.test` | 17 | 49 | All pass |

The jsdom tests (`test/client/client.test.js@028c690`) cover the tab
stops; Up, Down, Left and Right with the visited memory; arrows left to
the browser away from the point; the point's marks; edit mode by Enter
and Escape, for an input, a choice and the editor, and by pointer;
letters as text in edit mode; Enter on a control and on a group; the
banks; Space and the Menu key announcing; Tab left to the browser; the
place reported, pruned, kept on `#main` and restored after a swap, from
a view after a reload, and outranking a view's place; the fallback;
the entry kept in edit mode after an add; the editor's edit mode entered
once the editor is ready; and a press already handled left alone. The
harness gives `#main` the manifest and the Alpine data, and its editor
stub a focusable content element; its views are rendered each in a
context of its own, which ended a leak of one view's drafts into the
next. Three expectations were wrong as first written — two of the
walker's, and a check of an attribute that does not exist — and were
corrected before they were run for the record. Run against ten
mutants — Down ignoring the visited memory, Left and Right ignoring
depth, the banks not wrapping, the edit mode not opaque, a view's place
overriding the client's or ignored, the visited map not pruned, an
editor's edit mode not entered when it is ready, the edit mode kept when
focus leaves, and the fallback by the visited memory — each failed the
tests meant for it. `maple` and `modulate2` give the compiler warnings
they gave before.

The client was also driven by keyboard against a running server, in
jsdom with the page's own scripts: creating an article from the bank,
editing its title, walking the form, saving, opening it from the list,
entering and leaving the CodeMirror editor, and reloading the page while
editing the title, which came back in edit mode with its draft. No error
was logged. To run htmx there, the driver removed jsdom's partial XPath,
without which htmx finds its attributes otherwise.

### Files

Table: Files changed in step 8d2, at `028c690`.

| File | Status | Notes |
|---|---|---|
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | The navigation client; the envelope's place; the editor's keys and focus; `#main`'s data; the point's styles |
| `modulate2/modulate2.lisp` | Modified | `data-seed-focus` retired; empty modes clear |
| `portals/portal.demo1/ui-browser/build/int.js`, `build/int.css`, `index.html` | Modified | Regenerated |
| `test/client/client.test.js` | Modified | Navigation tests; the harness |
| `test/helpers-client.lisp`, `test/test-client.lisp` | Modified | Fixtures, the manifest's fixture; `#main`'s data checked |
| `test/test-collections.lisp` | Modified | The focus mark's test revised; empty modes |


## Update 2026-12-05 — Step 8: the checklist in a browser

The checklist of step 8 was run by hand in a desktop browser on Linux,
against the client of `028c690`. The trial with a screen reader is
shelved: NVDA needs Windows, and installing a screen reader on the
machine at hand raised problems. Orca, GNOME's screen reader, which works
with Firefox and Chrome, is the candidate when it is taken up, with the
browsers' accessibility inspectors for a first look at the roles, names
and descriptions SEED-D73 gives; whether a screen reader's browse mode
takes the arrows before the page does (SEED-O60) is still to be learnt.

Table: The checklist's results.

| Item | Result |
|---|---|
| Tab to the bank, Enter on "new", Ctrl+Down to the title | As designed. Tab reaches "new" at the third press, after the portal's sidebar, whose old-grammar elements keep the browser's tab order |
| Enter on the title to edit, Escape back to its stop | As designed |
| Up, Down, Left and Right, and the group outlined | As designed |
| Enter on the body, Escape out of the editor | As designed. With no selection, one Escape leaves the editor; a second, at the stop, does nothing, since the form-tree mode has nothing to cancel. With a selection, the first Escape collapses it |
| A tag added from the entry | As designed. The entry is reached by Enter on the list field's group, which goes down to its first child — the entry when there are no tags — and a second Enter edits it; after Enter adds a tag, the entry is empty and ready for the next |
| Space, the Menu key and Shift with F10 | Not confirmed. Nothing visible happens, as designed, since their announcements go to a live region hidden from sight; whether the region received them was not checked in the browser, only in jsdom. The keyboard used has no Menu key |
| A reload while editing | A field's draft is sent when the field changes, which is when it loses focus: a title left with Escape survives a reload, a title being typed does not. The editor sends its draft after a pause in typing. A list field's entry is never a draft, as intended: text kept there across a reload would look like an item never added |
| The roles with a screen reader | Shelved |

Two findings are left for later (Outstanding Work):

- **Announcements seen.** A sighted keyboard user takes an announcement
  no one can see for a key that does not work. A visible status line —
  a short message in the pane, fading — would serve both, and screen
  readers would still read it.
- **Drafts of fields while typing.** Fields send their drafts when they
  lose focus, the editor after a pause in typing. Sending a field's
  draft after a pause too, or sending pending drafts when the page is
  left, would make a reload keep what was typed, at the cost of a
  request at each pause.

## Update 2026-12-09 — The wiki demo, W1a: the wiki's store

Landed at `5d84369`, the first part of W1 of the wiki demo's Plan
(SEED-0018), whose work this Log records. W1, the wiki and its authoring
branch, was split in two: W1a, here, the wiki's foundations, without an
interface, and W1b, the interface — the Wiki tab, its list, the forms and
their actions — so that no commit shows controls whose views have not
arrived. W0 of the Plan, the documents around it, was done at `aeb8c6a`
and `c7b583a`: the Survey (SEED-0011) gained dated notes where its account
of Lexis and the composer no longer holds, and SEED-0015's Roadmap points
its increment D to SEED-0018, before step 9.

### The wiki and its account

`demo.access` holds the wiki in `*wiki*`, an imprint of its own made with
Classic's `make-wiki` (SEED-D74), and its account in `*wiki-account*`: an
editor, who can both write and publish. Both are made, with the sample
pages, when the system loads, unless they exist already
(`systems/demo.access/setup.lisp:make-demo-wiki@5d84369`).

### One layer over Classic's wiki

The demo reaches Classic's wiki only through a few functions in
`systems/demo.access/setup.lisp@5d84369`, as SEED-0018's "Tensions and Risks" asks, so that a change in
Classic touches one place. They silence Classic's reports to standard
output (`systems/demo.access/setup.lisp:quietly@5d84369`), and turn its several ways of failing — a
plain error for a duplicate anchor, and a printed note and NIL for an
unknown page or a transition its workflow refuses — into one condition,
`wiki-error`, carrying a message for the person writing:

- `write-wiki-page` writes a draft titled by its anchor
  (`systems/demo.access/setup.lisp:write-wiki-page@5d84369`);
- `publish-wiki-page` publishes one (`systems/demo.access/setup.lisp:publish-wiki-page@5d84369`);
- `wiki-page` finds a page by its anchor, ignoring case, and `wiki-pages`
  lists those not deleted, by title (`systems/demo.access/setup.lisp:wiki-pages@5d84369`).

### A page's address

`systems/demo.access/setup.lisp:wiki-slug@5d84369` gives a page's slug: its anchor's letters and
digits, lowercased, with each run of other characters between them made
one hyphen, and none at either end (SEED-D78); letters outside ASCII are
kept, as SEED-O72 leaves open. `systems/demo.access/setup.lisp:wiki-title-problem@5d84369` says why a
title cannot name a new page: it has no letter or digit, so no address; it
names a page that exists, in any case; or its slug is another page's, as
"C++" is "C"'s, naming that page. `write-wiki-page` refuses such a title,
writing nothing, so that the sample pages and the branch obey one rule.

### The sample pages

Since the store is in memory, the wiki starts with sample pages, chosen to
show each kind of link (SEED-D74): Welcome, Seed, Classic and Lexis,
published and linking to each other; Roadmap, a draft, linked from
Welcome; and a link from Lexis to Markdown, a page not yet written
(`systems/demo.access/setup.lisp:+sample-wiki-pages+@5d84369`). Their text describes the three systems
the demo joins. A link is written in double square brackets in the pages'
prose, not shown in code, since Classic reads links from the raw text and
would take one in code for a link (SEED-O74).

### Verification

`test/test-wiki.lisp@5d84369` adds the suite `cms-wiki` to
`seed.cms.test`: 11 tests, 29 checks, each against a fresh, empty wiki that
`with-clean-wiki` binds (`test/helpers-cms.lisp@5d84369`). They cover the
slugs; a page written as a draft; Classic's reports silenced; a title
without letters or digits, a title naming an existing page, and a title
whose address is taken, each refused with nothing written; publishing, and
publishing an unknown page or one already published refused; the list's
order; and the sample pages, with their states, links, backlinks and
broken link. Run against five mutants, four — slugs without the runs
collapsed, no check of a taken address, publishing not refusing a page
already published, and the list unsorted — failed the tests meant for
them. The fifth, the silencing removed from `write-wiki-page`, changed
nothing that can be seen: `create-page` prints nothing today, and the
silencing is a guard against its doing so; the test that reports are
silenced catches the one function that prints, `publish-page`.

`asdf:test-system` on `portal.demo1` ran 135 checks, the CMS's 106 and the
new 29, all passing, in a fresh image. The new code compiles without
warnings, the portal builds the demo's wiki when it loads, and the check of
the portal by keyboard in jsdom gave the same output as before.

### Files

Table: Files changed in W1a, at `5d84369`.

| File | Action | Description |
|---|---|---|
| `systems/demo.access/setup.lisp` | Modified | The wiki, its account, the access layer, slugs, the sample pages |
| `systems/demo.access/package.lisp` | Modified | The wiki's names exported |
| `test/test-wiki.lisp` | **New** | The suite `cms-wiki` |
| `test/helpers-cms.lisp`, `test/package-cms.lisp`, `test/seed.cms.test.asd` | Modified | The suite, `with-clean-wiki`, `page-titles`; `has-item` and `has-items` imported |


## Update 2026-12-09 — The wiki demo, W1b: the authoring interface

Landed at `3914d63`, completing W1 of SEED-0018: the Wiki tab, its list of
pages, and one page form for create and edit.

### The branch

The portal gains a third tab, Wiki, holding the branch `:wiki` of
`demo.access`, shaped as the CMS's is (SEED-D75): a list of pages, and one
form for create and edit. Each row of the list shows a page's title and
state, with a control to edit it carrying its anchor, and is keyed by the
anchor in the navigation projection (`systems/demo.access/seed.lisp:wiki-page-row@3914d63`); the
primary bank holds "new". The page form is a collection, `:page`, whose
record is the page's anchor, or `:new`, of a required title and a Markdown
body in CodeMirror, loaded through the branch's text protocol, with Create
or Save, and Back (`systems/demo.access/seed.lisp:wiki-page-form@3914d63`). The edit view shows the
page's anchor, which does not change when its title does, since Classic
does not rename pages and links name them by it.

The actions are `new`, `create`, `edit`, `save` and `back`, from a closed
set, as the CMS's are. Create and Save check the fields against the form,
then against the access layer's rules — a title that gives no address, or
another page's, for a new page, and a body too long — reporting each on its
field (`systems/demo.access/seed.lisp:wiki-field-errors@3914d63`); a refusal the access layer still
raises is an error of the whole form. Create returns to the list; Save
stays in the edit view. The CMS's renderer of a view in its pane's frame
is shared by both branches, as `render-branch-view`; nothing else in the
CMS changed.

### The access layer

`systems/demo.access/setup.lisp:revise-wiki-page@3914d63` gives a page a new title and body, keeping
its anchor, and refuses an unknown page as `wiki-error`.
`systems/demo.access/setup.lisp:wiki-body-problem@3914d63` bounds a body at 64 KB, counted in the
octets of its UTF-8 encoding, as SEED-D83 sets it, with `babel`, which
`demo.access` now names; `write-wiki-page` and `revise-wiki-page` both
refuse a body over it.

### Keys in the client's paths

A pane's point is a path of keys joined by `/`, and a page's anchor, keying
its row, may hold one, as "AC/DC" does. Each key's `/` and `%`, which
escapes it, are now percent-encoded as a path is written, and decoded as it
is read (`platform/browser/pla.browser.maple/maple.lisp:seed-nav-escape-key@3914d63`, SEED-D82); other characters,
the positions' `#` among them, are left as they are, so that paths without
those two characters are unchanged. Visited maps name a child by its bare
key, and need no change. The tracked `int.js` was rebuilt.

### A collision of test names

Four of the new tests were first given the names of tests in the CMS's
suites — `new-opens-the-create-view`, `create-blank-title-refused`,
`save-blank-title-refused` and `back-returns-to-the-list-and-discards-drafts`.
The two files share a package, and FiveAM keeps one test for each name, so
the later definitions silently replaced the CMS's tests, which stopped
running. The total of checks gave it away, 173 where 184 were expected;
the wiki's tests were renamed with a `wiki-` prefix. It is the second such
collision, after step 6's `labels`: nothing warns when a `def-test`
redefines another's name (Outstanding Work).

### Verification

`test/test-wiki.lisp@3914d63` adds four tests to `cms-wiki` — a page
revised, keeping its anchor; an unknown page refused; the body's limit in
octets; and a body too long refused when written or revised — and the
suite `cms-wiki-authoring`: 19 tests, 39 checks, covering the list, its
keys, an empty wiki and the bank; new; create, and its refusals of a blank
title, a title without an address, and a body too long; edit by anchor,
and an unknown page; save, and a blank title; the editor's text protocol,
with its draft; back; and an undeclared action. A jsdom test covers keys
holding a slash or a percent sign, in a path and restored after a swap.
Run against five mutants — the title's address not checked, drafts not
cleared on save, drafts not discarded on back, rows not keyed by anchor,
and no limit on the body — each failed the test meant for it.

Table: The test systems at `3914d63`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 320 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 31 | All pass |
| `portal.demo1` | `seed.cms.test` | 184: the CMS's 106, the wiki's 78 | All pass |
| `pla.browser.maple` | `seed.client.test` | 59, and 49 jsdom tests | All pass |

The Wiki tab was driven by keyboard against a running server, in jsdom
with the page's own scripts: the list showed the five sample pages, keyed
by their anchors; a page titled "AC/DC" was created from the bank, its
envelope carrying the title and an empty body, and joined the list as a
draft; Enter on its row opened its edit view, showing its anchor; and the
pane's place, `@1/AC%2FDC`, escaped, was kept by the server and rendered
back on a reload. No error was logged. The new code gives no compiler
warning.

### Files

Table: Files changed in W1b, at `3914d63`.

| File | Action | Description |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | The branch `:wiki`, its views, form and actions; the Wiki tab; `render-branch-view` shared |
| `systems/demo.access/setup.lisp`, `systems/demo.access/package.lisp` | Modified | `revise-wiki-page`; the body's limit |
| `systems/demo.access/demo.access.asd` | Modified | Depends on `babel` |
| `platform/browser/pla.browser.maple/maple.lisp`, `portals/portal.demo1/ui-browser/build/int.js` | Modified | Keys escaped in paths; rebuilt |
| `test/test-wiki.lisp`, `test/helpers-cms.lisp` | Modified | The suite `cms-wiki-authoring`; the branch's helpers |
| `test/client/client.test.js`, `test/helpers-client.lisp` | Modified | Escaped keys; the view they run against |


## Update 2026-12-09 — The wiki demo, W2: publishing

Landed at `955dcec`: W2 of SEED-0018, publishing, and the links to pages
not yet written shown to authors.

### Publish

The edit view of a draft has a Publish control, beside Save and Back,
carrying the page's anchor (`systems/demo.access/seed.lisp:wiki-page-form@955dcec`). Publishing
publishes the page as it is stored, apart from the form's unsaved changes,
with the editor's account, and the view stays open on it
(`systems/demo.access/seed.lisp:wiki-publish@955dcec`, SEED-D79); a page already published has no
Publish control. The access layer's refusal — a page that does not exist,
or one already published — is answered with its message as an error. Edits
to a published page are published as they are saved, since Classic keeps
no unpublished revision of one (SEED-O73).

### Links to pages not yet written

The access layer reads a page's links to pages that do not exist from
Classic's records of its broken links, which Classic heals as the pages
they name are written (`systems/demo.access/setup.lisp:wiki-missing-links@955dcec`).
The edit view lists them, as "Links to pages not yet written: Markdown",
and shows the page's state; the list marks a row whose page has any, as
"1 link to pages not yet written" (`systems/demo.access/seed.lisp:wiki-missing-links-mark@955dcec`,
SEED-D80). To authors, a link to a draft is not missing; to visitors, at
W3, it will be.

### Verification

`test/test-wiki.lisp@955dcec` adds the suite `cms-wiki-publishing`: 7
tests, 17 checks, covering missing links and their healing when the page
they name is written; Publish in a draft's edit view and not a published
page's; publishing, staying in the edit view; publishing refused for an
unknown page and for one already published; the edit view's list of
missing links; and the list's marks. Run against four mutants — Publish
shown for every page, the list's marks left out, refusals not caught, and
the edit view's list left out — each failed the test meant for it. No
test's name repeats another's in its package.

`asdf:test-system` on `portal.demo1` ran 201 checks, all passing; the
other test systems are unchanged. Against a running server, driven by
keyboard in jsdom, the list marked Lexis, for its link to Markdown; the
Roadmap draft's edit view showed its state and Publish; Enter on Publish
posted the action with the page's anchor, and the view returned showing
the page published, without Publish; and the list then showed Roadmap
published. No error was logged.

### Files

Table: Files changed in W2, at `955dcec`.

| File | Action | Description |
|---|---|---|
| `systems/demo.access/seed.lisp` | Modified | Publish; the state and missing links in the edit view; the list's marks |
| `systems/demo.access/setup.lisp`, `systems/demo.access/package.lisp` | Modified | `wiki-missing-links` |
| `test/test-wiki.lisp`, `test/helpers-cms.lisp` | Modified | The suite `cms-wiki-publishing` |


## Update 2026-12-09 — The wiki demo, W3a: the public route

Landed at `2fcf0db`: the first part of W3 of SEED-0018, the route through
which a portal serves the public faces of its systems' branches (SEED-D77),
checked with a stand-in face. No portal declares one yet; the wiki's face,
and the portal's declaration of `/wiki/`, are W3b.

### The route

`http-contact-service-start` takes two new keys: `:public-prefixes`, the URL
prefixes a portal declares, and `:public-fetch`, a function of a prefix and
the rest of the path. A GET under a declared prefix calls it with no
session, and its answer becomes the response
(`seed.contact.http/contact.http.lisp:public-handler@2fcf0db`): a string is an HTML page, with status 200; a
plist names its body, and its content type and status if they are not HTML
and 200; and no answer is a 404, with a short page saying so
(`seed.contact.http/contact.http.lisp:public-response@2fcf0db`). Content types other than HTML answer part
of SEED-O70: the wiki's face will serve its own stylesheet. Static serving
passes by the declared prefixes, as it passes by the portal's own routes
(`seed.contact.http/contact.http.lisp:static-path-p@2fcf0db`). Each prefix is one route, whose wildcard
matches the prefix itself as well as the paths below it.

The rest of the path reaches the face percent-decoded, as UTF-8, without
the request's query. It is decoded from the URI as it was sent
(`seed.contact.http/contact.http.lisp:raw-request-path@2fcf0db`): the path Hunchentoot gives has been
decoded already, in its default encoding, which is not UTF-8, so that "é"
arrived as a replacement character.

### The portal's declaration

`implement-start-controls` takes `:public`, a list of the portal's faces,
each a prefix, a system and a branch. `platform/browser/pla.browser.maple/maple.lisp:make-public-fetch@2fcf0db` makes
from them the prefixes and the public fetch, which grows the face's branch
through the portal's grow function, with no session and the input
`(:public path)`, in the portal's package; a prefix no face declares is
answered with nothing.

### Verification

`seed.contact.http` has a test system of its own, `seed.contact.http.test`,
the seventh, sharing `test/` with the others; `asdf:test-system` on
`seed.contact.http` runs it. Its suite `http-public` tests the route as
functions: which paths a prefix claims, that they are not static, and the
responses of each kind of answer. Its suite `http-public-slow` starts the
service on a free port with a stand-in face (`test/helpers-http.lisp@2fcf0db`)
and requests over loopback: the index at the prefix, a page and a stylesheet
with its content type, a path decoded and a query left out, a path not
answered, and the portal's static files served as before; 39 checks in all.
At first, the slow tests' record of the face's calls stayed empty: it was
bound around the requests, and the server's threads see only its global
value. The client's tests gain the suite `client-public`, for
`make-public-fetch` and the expansion of `implement-start-controls`
(`test/test-public.lisp@2fcf0db`).

Nine mutants were run. Eight failed the tests meant for them: a prefix
matched anywhere in a path, declared prefixes served as static, the path
taken from the server's decoding, no answer served as a page, the route
not registered, a session passed to the face, faces not told apart by
prefix, and the portal's package not bound. That last was at first
survived, since the test ran in the package it checked for; it now calls
the fetch from another. The ninth, registering only the wildcard route,
survived because the bare prefix's route was redundant, and that route was
removed.

Table: The test systems at `2fcf0db`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 320 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 31 | All pass |
| `portal.demo1` | `seed.cms.test` | 201 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 49 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

No test's name repeats another's in its package. The new code gives no
compiler warning. A check of the portal on a port of its own, which
served its index and views as before, is not counted: it ran on compiled
files older than the sources, left by comparing the warnings with and
without the change, which the sources' restoring, in the same second, did
not outdate. W3b's check, through the route, stands in its place.

### Files

Table: Files changed in W3a, at `2fcf0db`.

| File | Action | Description |
|---|---|---|
| `seed.contact.http/contact.http.lisp`, `seed.contact.http/package.lisp` | Modified | The public route |
| `seed.contact.http/seed.contact.http.asd` | Modified | Depends on `quri`; its test system |
| `platform/browser/pla.browser.maple/maple.lisp`, `platform/browser/pla.browser.maple/package.lisp` | Modified | `:public` and `make-public-fetch` |
| `test/seed.contact.http.test.asd`, `test/package-http.lisp`, `test/helpers-http.lisp`, `test/test-http.lisp` | Created | The HTTP contact's test system |
| `test/test-public.lisp` | Created | The suite `client-public` |
| `test/seed.client.test.asd`, `test/package-client.lisp`, `test/helpers-client.lisp` | Modified | Its place in the client's tests |


## Update 2026-12-09 — The wiki demo, W3b: the public face

Landed at `e917c43`, completing W3 of SEED-0018: the wiki's published pages,
served by the portal under `/wiki/` to anyone, without a session.

### The face

The portal declares its one public face, `/wiki/`, served by the branch
`:wiki-public` of `demo.access` (`portals/portal.demo1/demo1.lisp@e917c43`,
SEED-D77), which answers with `systems/demo.access/public.lisp:wiki-public-answer@e917c43`: the index at
`/wiki/`, a published page at its slug, the stylesheet at `/wiki/wiki.css`,
as CSS, and, for any other address, a page saying that no published page
has it, linking to the index, with the status 404. A draft's address is
not found (SEED-D79).

A page's content is composed by classic.composer's `compose-feature`,
without the theme's frame, and rendered by `lexis.html` into a Spinneret
tree (`systems/demo.access/public.lisp:wiki-page-article@e917c43`, SEED-D76); its text is not processed
as Lexis's inline markup, being the Markdown reader's. The composer gives
the content as a section titled by the page's title, and that title is
lifted to the document's, so that it is the page's one `h1`
(`systems/demo.access/public.lisp:lift-section-title@e917c43`); content of another shape is kept whole
under the title. A body over the limit is not read, and a note stands in
its place (SEED-D83). The page is placed in Seed's frame: the document's
head, the stylesheet, and a header naming the wiki and linking to the index
(`systems/demo.access/public.lisp:wiki-frame@e917c43`). It is printed without Spinneret's indentation
or the spaces it puts after each string, which came between a link and the
punctuation after it, as "Classic ,".

### Links, marks and the composer's hooks

The face defines methods for the composer's hooks on Classic's wiki pages:
`markdown-options` gives the reader the face's wiki-link resolver, and
`entity-href` a published page's address. Since they hold for every wiki
page in the image, they apply only while the face composes, with the wiki
bound in `*public-wiki*`; otherwise a page has the composer's defaults.
The resolver links to a published page's address, its slug
percent-encoded, and marks a link to any other page
(`systems/demo.access/public.lisp:wiki-link-form@e917c43`, SEED-D80): a span of the class
`wiki-missing`, titled "This page is not available", with a last part,
"(page not available)", which the stylesheet hides from sight, since a
title is not reliably read aloud. Each of its texts is in an element of its
own: Lexis joins the strings beside one another, an attribute's value among
them, so that the hidden part's class and text were first joined into one.

### Backlinks and the index

The pages that link to a page are read from Classic's records, and the
published ones listed after the body as "What links here"
(`systems/demo.access/public.lisp:wiki-backlinks-aside@e917c43`). The index lists the published pages
by title, alphabetically, or says that none are published
(`systems/demo.access/public.lisp:wiki-index-article@e917c43`). Both are built in Seed's frame as
Spinneret, not through the composer: Lexis drops the classes the
stylesheet needs, and the composer has no tier for backlinks, which its
own wiki demo builds too. The plan had the stylesheet served as a static
file; it is the face's own answer, as settled when W3 was split, and no
page's slug, which holds no dots, can be its address.

### Verification

`test/test-wiki-public.lisp@e917c43` holds the suite `cms-wiki-public`: 15
tests, 43 checks, calling the face as a function — the index, published
pages only, alphabetically, and an empty one; a page headed by its title;
its body; links to published pages, with display text; marks on links to
drafts and to pages that do not exist, with their title and hidden part;
backlinks from published pages only; drafts and unknown addresses not
found; pages found by slug, with non-ASCII letters percent-encoded; text
kept as written around links; HTML in a body escaped and a `javascript:`
link reduced to its text; the frame; the stylesheet; a body too long; the
composer's hooks outside the face; and the branch reached through the
portal's grow function, as the route reaches it. Run against twelve
mutants — drafts counted as published, every link resolved, the hooks
holding outside the face, the title not lifted, backlinks from drafts,
slugs not encoded, the body's limit not checked, Spinneret's spaces kept,
not-found answered with 200, pages found by anchor rather than slug, and
raw HTML and any scheme let through — each failed the test meant for it.

Table: The test systems at `e917c43`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 320 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 31 | All pass |
| `portal.demo1` | `seed.cms.test` | 244: the CMS's 106, the wiki's 138 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 49 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

The new code gives no compiler warning. W1b's `wiki-save` did, for its
unused `state`, though W1b's entry said otherwise; it is declared ignored
(`systems/demo.access/seed.lisp:wiki-save@e917c43`). Against a running
server, every address answered as it should: the index, pages, the
stylesheet as CSS, and 404s for the Roadmap draft and an unknown page.
Welcome's link to Roadmap carried the missing mark. Roadmap was then
published through the portal, by keyboard, as at W2; its address then
answered 200, Welcome's link to it was a link, the index listed it, and its
page listed Welcome as linking to it. No error was logged. `/wiki`, without
its slash, is answered by the portal's router with a plain 404, not sent to
the index.

### Files

Table: Files changed in W3b, at `e917c43`.

| File | Action | Description |
|---|---|---|
| `systems/demo.access/public.lisp` | Created | The face: composition, links and marks, backlinks, the index, the frame, the stylesheet |
| `systems/demo.access/seed.lisp` | Modified | The branch `:wiki-public`; `wiki-save`'s warning |
| `systems/demo.access/package.lisp`, `systems/demo.access/demo.access.asd` | Modified | The face's exports; depends on `classic.composer`, `lexis.html`, `spinneret` and `quri` |
| `portals/portal.demo1/demo1.lisp` | Modified | Declares `/wiki/` |
| `test/test-wiki-public.lisp` | Created | The suite `cms-wiki-public` |
| `test/helpers-cms.lisp`, `test/package-cms.lisp`, `test/seed.cms.test.asd` | Modified | The face's helpers; `every-item` |


## Update 2026-12-09 — The wiki demo, W4: links between the two

Landed at `4e5a8af`, completing W4 and the Roadmap of SEED-0018: links in
Seed's own interface, from the authoring branch to the public pages.

### The modality

`modulate2` gains `:linking` on the BY axis (SEED-D81): an atom whose value
is an address, rendered on the web as an anchor to it, opening in a new tab
without giving the page it opens a hold on this one, and labelled by its
`:label`, or else by its address (`modulate2/modulate2.lisp:generate@4e5a8af`). The anchor
holds a part hidden from sight, "(opens in a new tab)", for those who
listen. A link is a stop in the navigation projection, keyed by its name,
and in the browser's tab order as an anchor is (`modulate2/modulate2.lisp:nav-stop-p@4e5a8af`).
Only a path from the root and an http or https URL, in any case, are linked
(`modulate2/modulate2.lisp:link-address@4e5a8af`); any other value — another scheme, such as
`javascript:`, a protocol-relative or relative address, a value not a
string — is shown as its label, as observed text, and is not a stop.

The client needed no change: its `engage` operation clicks a stop that is
a control, an anchor among them, and its listener for clicks takes only
controls with actions and list edits, so that the click's default, which
follows the link, is left to the browser.

### The links

The Wiki tab's bank holds, beside New, "The public pages", a link to the
public index; the edit view of a published page holds "View the public
page", a link to its address, and a draft's holds none
(`systems/demo.access/seed.lisp:wiki-edit-view@4e5a8af`). The link follows the page form: placed
before it, it was the view's first stop, and opening a page put the point
on it rather than on the title field.

### Verification

`test/test-links.lisp@4e5a8af` holds the suite `m2-links` of
`seed.modulate2.test`: 6 tests, 41 checks — the modality in the
vocabulary; the anchor, its address, tab and `rel`; its label, the part
that says where it opens, and the address shown without a label; the stop
and its key; paths and web addresses linked; other values not. The suite
`cms-wiki-links` of `seed.cms.test`, in `test/test-wiki.lisp@4e5a8af`, has
4 tests, 8 checks: a published page's link, with a non-ASCII slug encoded;
none for a draft; the bank's link beside New; and the edit view still
opening on the title field. A jsdom test presses Enter on a link: it is
clicked once, its default left to the browser, nothing is posted, and
Right then moves on.

Run against seven mutants — any string linked, a protocol-relative address
linked, links not stops, no new tab, no hidden part, a draft's edit view
given a link, and the link placed before the form — each failed the test
meant for it, links not being stops in the jsdom test too. The first
version of the first mutant left the check in place and survived; made to
link any string, it failed.

Table: The test systems at `4e5a8af`.

| Main system | Test system | Checks | Result |
|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 361 | All pass |
| `seed.keys` | `seed.keys.test` | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 31 | All pass |
| `portal.demo1` | `seed.cms.test` | 252: the CMS's 106, the wiki's 146 | All pass |
| `pla.browser.maple` | `seed.client.test` | 73, and 50 jsdom tests | All pass |
| `seed.contact.http` | `seed.contact.http.test` | 39 | All pass |

No test's name repeats another's in its package. `modulate2.lisp` gives the
one style warning it gave before. Driven by keyboard against a running
server, in jsdom, the bank's link led to `/wiki/` and Welcome's edit view's
to `/wiki/welcome`; the view opened on the title field, Up and Right
reached the link, and Enter followed it, posting nothing; both addresses
answered 200, and no error was logged.

### The checklist

The person who asked for the demo ran its checklist in a browser, against
their own server, and reported that it works: the public index from the
bank's link, in a new tab, without the draft; a page's links and its
backlinks; a link to the draft marked, and the draft's address not found;
a page written and published in the portal, healing the link to it on the
public page and the mark in the list, with its own backlinks; and the
public page opened by keyboard from its edit view. The trial with a screen
reader, the checklist's optional last step, is not reported apart.

### The demo

SEED-0018's Roadmap is complete. Its work landed in six commits, each
logged here: the wiki's store, at `5d84369`; the authoring interface, at
`3914d63`; publishing, at `955dcec`; the public route, at `2fcf0db`; the
public face, at `e917c43`; and these links, at `4e5a8af`. An author writes
Markdown pages in the portal's Wiki tab, by keyboard as well as pointer,
with links between them by title; publishes them; and sees, in the list
and the edit view, the links to pages not yet written. Visitors read the
published pages at `/wiki/`, with no session: composed by classic.composer
and rendered by Lexis, in Seed's frame, with links to published pages,
marks on links to others, backlinks and an index. Along the way Seed's
HTTP contact gained public routes, with a test system of its own; the
client, keys escaped in its paths; and `modulate2`, links. What the demo
found for other projects, and what it left, is in Outstanding Work.

### Files

Table: Files changed in W4, at `4e5a8af`.

| File | Action | Description |
|---|---|---|
| `modulate2/modulate2.lisp` | Modified | `:linking`: its address, stop and rendering |
| `systems/demo.access/seed.lisp` | Modified | The bank's link to the index; the edit view's to the page |
| `test/test-links.lisp` | Created | The suite `m2-links` |
| `test/helpers-m2.lisp`, `test/seed.modulate2.test.asd` | Modified | Its place in modulate2's tests |
| `test/test-wiki.lisp`, `test/helpers-cms.lisp` | Modified | The suite `cms-wiki-links`; `tree-attrs` |
| `test/client/client.test.js`, `test/helpers-client.lisp` | Modified | Enter on a link; the view it runs against |


## Outstanding Work

- Step 8 of SEED-0015: the trial with a screen reader, shelved — Orca
  and the browsers' accessibility inspectors on Linux, or NVDA when a
  Windows machine is available — with whether browse mode takes the
  arrows first (SEED-O60). From the checklist: a visible status line for
  announcements, and drafts of fields sent while typing. To review from
  8d2: a tab stop for each bank and the work area; no point set on a
  first visit; and the visited memory shared by the create and edit
  forms, whose keys match.
- Step 9 of SEED-0015, sorting, now that the wiki demo (SEED-0018) is
  complete.
- From the wiki demo, to suggest to Lexis: keeping the classes of the
  forms it renders (SEED-D80), and not joining an attribute's value with
  the text beside it in a passthrough. To Classic: taking a page's links
  from its parsed body (SEED-O74), and the `wiki-pages/` prefix of its
  URIs. Before a second public face: SEED-O70, and `/wiki` without its
  slash, answered with a plain 404.
- Recompiling a system in an image that has it loaded: the `seed` macro
  defines a function, such as `make-contacts`, only when it is not yet
  defined as the macro expands, so that a forced recompile in such an
  image leaves the definition out of the compiled file, which a fresh
  image then lacks. A rebuild in a fresh image restores it.
- Test names that collide: two `def-test`s of one package with one name
  leave only the later, with no warning — twice so far. A check, in the
  tests or in Square's review, that names are unique in each package.
- Correct Seed's ProseMirror bootstrap and add `prosemirror-keymap`, when
  `:provision-document` arrives.
- Show an article's author by name in the metadata panel, through a
  sublens, rather than as the person's URI.
- Check the portal's template "create" button, now that `formInput`
  reaches the client.
