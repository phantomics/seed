---
id:            SEED-DRAFT-frame-ontology
title:         "The Frame Ontology: Development Plan"
genre:         Plan
scope:         project
project:       Seed
component:     modulate2
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0032
  - SEED-0028
  - SEED-0031
  - SEED-0017
  - SEED-0023
  - SEED-0003
  - SEED-0004
  - SEED-0015
  - SEED-0016
  - SEED-0026
  - SEED-0029
  - SEED-0030
decisions:
  - SEED-DRAFT-frame-ontology-D1
  - SEED-DRAFT-frame-ontology-D2
  - SEED-DRAFT-frame-ontology-D3
  - SEED-DRAFT-frame-ontology-D4
  - SEED-DRAFT-frame-ontology-D5
  - SEED-DRAFT-frame-ontology-D6
  - SEED-DRAFT-frame-ontology-D7
  - SEED-DRAFT-frame-ontology-D8
open-questions:
  - SEED-DRAFT-frame-ontology-O1
  - SEED-DRAFT-frame-ontology-O2
---

# The Frame Ontology: Development Plan

This Plan moves Seed's screen frame — the portal's sidebar, its menus,
and the layouts of panes in which branches show their views — out of the
old grammar of `modulate` and into `modulate2`, with the medium classes
and `render` that `modulate2` still takes from `modulate`. It is the stage
the form ontology's Plan names after Phase B (SEED-0028, "Problem", stage
5; SEED-D170), and it is designed from the prior art of frames and layouts
(SEED-0032): a layout is declared as data, in divisions that say how their
members are arranged and how they change in a small space, the geometry
resolved by the medium for the space each division has; its regions are
named, each pane's content is loaded by a request of its own as now, and
each region is a landmark that keymapping's section movement can move
among (SEED-0017). The
retirement of `modulate` follows, in a Plan of its own.

## Problem

The frame is the last of Seed's interface that every view passes through
and that the old grammar still builds (SEED-0032, "Rendition: Seed"):

- **The arrangement is code, not data.** A system's `:summary` branch
  returns *aspects*, objects naming its layouts' panes, and
  `modulate/modulate.lisp:amake@b9c1968` writes each layout as a row of
  even columns and each pane as a column of three rows, in code. Nothing
  but `amake`, and the portal for the layouts' names, reads them; and
  keymapping's section movement, which needs the portal's sections
  declared, with their arrangement (SEED-D63), has nothing to read.
- **Layouts are known by position.** The portal's menu posts a layout's
  index in the `:summary` list, kept in the session as the system's
  `:view-point`, so that a layout added or reordered moves what the index
  names.
- **No region is a landmark.** The menus and the panes are unmarked, and
  Tab is left to the browser until section movement arrives (SEED-0017,
  "Roadmap", item 2), which "needs the whole portal's structure in the new
  vocabulary".
- **`modulate2` depends on `modulate`.** The medium classes and `render`
  are `modulate`'s, which `modulate2` imports (SEED-O88), across the hooks
  of SEED-D17; the new grammar's views are rendered inside the old
  grammar's components, each beginning a rendering of its own (SEED-O122);
  and what gives a view its branch's context once the old panes are gone
  is open (SEED-O52).
- **The frame is untested.** No test covers the portal's `:view`, its
  sidebar, its `:base` layout or the wiring of a pane's body; one test
  renders a pane.

What works should be kept: each pane's body loads its branch's view by a
request of its own and is reloaded alone (SEED-D157), as strong as the
web's own frames (SEED-0032, "Rendition: Turbo Frames and htmx"); the
client finds a pane, gathers its fields and reloads it by the context its
root declares (SEED-D31); and a pane's control banks and work area are a
row the keyboard walks (SEED-D70).

## Goals

- The portal's frame and every system's layouts are built in `modulate2`,
  and `modulate2` depends on nothing of `modulate`.
- A layout is declared as plain data, read by the portal to build the
  frame and by section movement to move among it, so that no arrangement
  or order is written twice.
- One declaration serves every size and medium: a division's arrangement
  is resolved by the medium, from the space the division has, by rules
  given as data and held by a reference resolver.
- Every region has a name its author gives; a layout is chosen and kept by
  its name.
- A pane's body still loads, and reloads, its branch's view alone.
- Every section is a landmark, marked for section movement, which this
  Plan prepares and keymapping builds.
- The frame is under test before it moves, and each step that changes its
  markup says what changed.

## Settled Decisions

### SEED-DRAFT-frame-ontology-D1 — The medium classes and `render` move into `modulate2`, which `modulate` re-exports

**Status:** Accepted
**Context:** `ui-medium`, `uim-web`, `uim-terminal` and `render` are
defined in `modulate`, and `modulate2` imports them, with
`*rendered-context*` and `context-attributes` (SEED-O88). SEED-D17 kept the
dependency running from `modulate2` to `modulate`, with hooks through
which `modulate` hands the new grammar's forms to `modulate2`, and the
ontology's first Log deferred a shared base system as churn (SEED-0003). The
critique proposed moving the classes into `modulate2` or into a system of
their own (SEED-0023). `modulate2` is to become `seed.modulate` when the
old system is retired.
**Decision:** The medium classes, `render`, `*rendered-context*` and
`context-attributes` are defined in `modulate2`'s folder and in the
`seed.modulate2` package; `seed.modulate` imports and re-exports them, so
that every reference written `seed.modulate::uim-web` or imported from
`seed.modulate` still reads wherever `seed.modulate` is loaded, and the
rename at retirement puts them in `seed.modulate`. The test systems that
read them so without loading it — `seed.modulate2.test`,
`seed.client.test` and `seed.mod.fin-chart.test` — come to depend on
`seed.modulate`. `seed.modulate` comes to depend on `seed.modulate2`, and
`seed.modulate2` on nothing of `seed.modulate`. `modulate` calls
`construct`, `manifest` and `modulate2`'s `generate` directly, so that
`*dx-foreign*`, `*express-foreign*` and the guard against bouncing go; one
hook remains, the other way, which `modulate` fills as it loads, for
`modulate2`'s catch-all `generate` to render an old component placed in a
new tree. `render` is `modulate2`'s generic, its method for manifestations
`modulate2`'s and its method for old components `modulate`'s. This
supersedes SEED-D17's direction of dependency, and answers what remains of
SEED-O88.
**Alternatives:** A small system of their own, beneath both — rejected, at
the steward's choice: one more system to hold what rides with the classes
of manifestation. Defining them in the `seed.modulate` package from
`modulate2`'s folder — rejected: the package would be defined in one
system and extended by another, or its definition moved out of the system
whose package it is, and SBCL warns of a package defined at variance with
itself.

### SEED-DRAFT-frame-ontology-D2 — The frame and every layout are declared as divisions of sections, plain data, a system's returned by its `:summary`

**Status:** Accepted
**Context:** Keymapping decided that a portal declares its sections and
their arrangement, as a small tree of rows and columns, drawn from its
layout, and sketched one (SEED-D63; SEED-0017, "Appendix D — Section
movement, traced"). The prior art agrees on the shape: CLIM declares a
frame's panes apart from its layouts, which name them; Zellij's layouts
and i3's are trees of data whose leaves name what fills them; Eclipse's
cycling of views reads the model that lays them out, and VS Code's F6,
written apart from its grid, shows the cost of not doing so (SEED-0032,
"Synthesis"). CLIM's and Spec 2's layouts became code, which no one can
read or write out. The objects of `modulate2` stay plain data, so that what
builds a view can cross between images (SEED-0026, "Between Images: Vox";
SEED-0028, "Phase B", B1). Rows and columns, though, fix one geometry, at
one size: a layout of columns on a desktop may need to be a sandwich of
its panes, or one pane at a time, on a phone, and the chart's layout is
better as a slice of chart above its list of entities than as columns.
i3 makes a container's arrangement a property it may change — split
either way, tabbed or stacked — and Eclipse sets stacks, one part shown,
beside containers of parts side by side (SEED-0032, "Rendition: Tiling
Window Managers", "Rendition: The Eclipse Workbench").
**Decision:** A layout is plain data: a name, a label, and a tree of
*divisions* whose members are divisions, *panes*, each naming the branch
whose view it shows, and *regions*, each naming a part of the frame the
portal fills. A division says how its members are arranged, not where:
`:flow`, the direction they run when there is room — `:across`, side by
side, or `:down`, one above another; `:compact`, how they change in a
small space — `:stack`, one above another, `:one-at-a-time`, one shown
and the others a switch away, or `:accordion`; or `:matrix`, a grid of
like members, any one of which may be maximised. A member may give its
share of the division — a weight, or a least share, as the chart's at
least three quarters — and whether it may be made brief or hidden
(SEED-DRAFT-frame-ontology-D8). Members share a division evenly unless
they say otherwise. A system's `:summary` branch returns its layouts, so that the
portal reads them by growing the branch, as it reads their names now, and
a system in another image may declare them too. The portal declares its
own frame in the same vocabulary — the system menu, the layout menu, the
key field, and a region where the chosen layout goes — and its own layout
for when no system is chosen, as `:base` is now. Section movement reads
the one tree, the frame with the chosen layout within it. `modulate2`
reads a declaration, refusing what it does not declare, as it refuses a
sub-form no axis entry declares (SEED-D165), and writes it back as it was
written, and builds the frame's manifestation tree from it. Which
arrangement a division takes at a size is decided by the medium
(SEED-DRAFT-frame-ontology-D7). A pane's control banks are its branch's,
asked for as they are now (SEED-D45, SEED-D100), not written in the
layout.
**Alternatives:** Rows and columns, as SEED-D63 sketched them — rejected,
at the steward's choice: they couple a layout to one geometry, so that
every size would need a layout of its own. A form registering a system's
layouts in a table of the image — rejected, at the steward's choice: bound
to the image the portal runs in. The frame built in code, only systems'
layouts declared — rejected, at the steward's choice: section movement
would assemble its sections from two sources. Layouts as `dx` trees returned by `:summary`,
read as SEED-0004 reads the aspects — rejected: section movement would read
a tree of manifestations for its arrangement, and a layout could not be
written back.

### SEED-DRAFT-frame-ontology-D3 — Regions are named by their authors, and a layout is chosen and kept by its name

**Status:** Accepted
**Context:** The portal chooses a system's layout by its index, kept in
the session (`:view-point`). JupyterLab refuses a widget without an id,
Qt warns of a dock without a name when it saves, VS Code and Eclipse key
all they keep by id, and Turbo treats a response without the frame it
expects as an error; JupyterLab saves a generated id by its title, and Qt
keeps the place of an absent dock by its name (SEED-0032, "Synthesis").
Zellij matches a slot by what fills it, as a Seed pane is known by its
branch. Keymapping keeps each section's point by its place (SEED-D71). A
landmark's label, for assistive technology, must be unique and is for
people (SEED-0032, "Rendition: WAI-ARIA's Landmarks and the Authoring
Practices").
**Decision:** Every layout and every region has a name its author gives.
A pane's name is its branch's, and a branch appears at most once in a
layout; a declaration naming two regions alike, or showing one branch
twice, is refused. The menu posts a layout's name, the session keeps the
name for each system, and a name no longer among the system's layouts
falls back to its first, as xmonad falls back to its declared layout.
What is kept of a pane stays keyed as it is — its place by its system and
branch (SEED-D71), its drafts by its branch (SEED-D34) — which its name
is; its label, unique within the frame, is apart from it.
**Alternatives:** Indices, as now — rejected: what an index names moves
with every change to the list. Names generated by the portal — rejected:
JupyterLab's own sidebars show what is lost. A branch shown twice, its
panes named apart — deferred, at the steward's choice, until a layout
needs it: its panes would most likely share their place and drafts.

### SEED-DRAFT-frame-ontology-D4 — A pane's body loads its branch's view by its own request, and its root declares its context

**Status:** Accepted
**Context:** Each pane's body posts its branch's address when it loads and
again on a `reload` event, so that one pane is reloaded alone
(SEED-D157); the client finds a pane, gathers its fields and reloads it by
the context its root declares (SEED-D31), and falls back to the page where
it finds none (SEED-D44). The old pane's root carries that context because
its `:join` names the system and branch; what gives `modulate2` the context
once the old panes are gone is open (SEED-O52). A new-grammar view inside
an old component begins a rendering of its own (SEED-O122). Turbo and htmx
confirm the shape, and add nothing Seed lacks (SEED-0032, "Rendition:
Turbo Frames and htmx").
**Decision:** A pane is a node of `modulate2`, built from its leaf of the
declaration, whose root declares its system, branch and region, as a
branch view's root does (SEED-D101); its header holds its label and its
branch's primary bank, its footer the secondary, and its body is a node
whose renderer posts the branch's address on load and on `reload`, as the
body does now, with the report of its size. The client's reading of
context, its gathering, its reload and its navigation's rows keep working
on the attributes they read; what the new pane must give the client in
place of the old frame's scope is given in the same step. A branch's view
is rendered as its own root, no longer wrapped in an old frame of type
`:meta-code`, as `abcd`'s `:nav`, `:chart` and `:chentity` and
`demo.access`'s `render-branch-view` wrap theirs now. With the frame, the
banks and the views out of old components, no old component encloses a
manifestation: SEED-O122 is answered for the frame, and SEED-O52 by the
declaration.
**Alternatives:** One request for the whole frame, every pane rendered
inline in one rendering — rejected, at the steward's choice: reloading one
pane, the fallback to the page and the client's view roots would all be
redesigned.

### SEED-DRAFT-frame-ontology-D5 — Every section is a landmark, marked for section movement, which keymapping builds

**Status:** Accepted
**Context:** Keymapping decided that the browser renders each section as
an ARIA landmark region (SEED-D63), and moves among sections in a tier of
its own, each keeping its point (SEED-D63, SEED-D64, SEED-D71). JupyterLab
gives every area a landmark and moves to one alone by key; VS Code gives
some parts no role, to make screen readers "less chatty"; Chrome binds F6
to its own toolbars; and the APG warns that a choice which follows the
focus "can be devastating" when each choice is a request (SEED-0032,
"Synthesis").
**Decision:** Every section is a landmark: the system and layout menus
navigation, the area of the layout main, each pane a region labelled by
its header, the key field a labelled region; the landmarks and the
sections section movement moves among are the same set. Each section is
marked with its name for section movement, which this Plan does not
build: the section tier, its forms and its keys remain keymapping's
(SEED-0017, "Roadmap", item 2). A menu's item is chosen on activation, not
as the focus moves, and after a switch of layout the focus is placed, not
lost to the page; a pane loading is marked busy.
**Alternatives:** The menus and the area of the layout alone as landmarks,
as VS Code does — rejected, at the steward's choice: section movement
would move among regions assistive technology cannot see, and Seed's
frames have few panes. Section movement built in this Plan — rejected,
at the steward's choice: its plane, forms and keys, and SEED-O63 to
SEED-O66, are keymapping's, and the frame needs only to give it sections.

### SEED-DRAFT-frame-ontology-D6 — The frame is put under test before anything moves

**Status:** Accepted
**Context:** Nothing tests the portal's `:view`, its sidebar, its `:base`
layout or the wiring of a pane's body, and the client relies on that
markup's attributes. The form ontology put the second tier under test
before restructuring it (SEED-D128).
**Decision:** The first step adds tests of the frame as it is, changing no
code: the portal's views logged out, with no system and with a system's
layout; the menus and what they post; a pane's root and its context; and
a body's request, its triggers and its report of size. The steps after
keep what those tests pin that the client reads, and change the rest
deliberately, each saying what changed.
**Alternatives:** Tests of the new frame alone, written as it is built —
rejected, at the steward's choice: what the move changes would be seen
only in a browser.

### SEED-DRAFT-frame-ontology-D7 — The medium resolves a layout's arrangement, by size classes decided for each division

**Status:** Accepted
**Context:** A layout declares how its divisions are arranged at each size
(SEED-DRAFT-frame-ontology-D2), and only the medium knows the space it has:
the browser, from its window and each element's box; a terminal, from its
columns and lines, which it learns again when the window changes; a CLIM
frame, from its sheet. Material names sizes by *window size classes*, from
compact to expanded, and changes its canonical layouts between them, two
panes becoming one at a time (SEED-0032, "Rendition: Material's Adaptive
Layouts"). A division within a narrow pane may be compact while the window
is expanded. CSS chooses geometry by container queries, but script cannot
read which geometry it chose without measuring the page, and the client's
tests run in jsdom, which lays nothing out (SEED-0032, "Rendition: CSS
Grid, Container Queries and ResizeObserver"). Section movement, which runs
in the client (SEED-D71), must know the arrangement in effect, not the one
declared, to move between neighbours, as SEED-D63's tree of rows and
columns assumed it could.
**Decision:** Sizes are classed *brief*, *compact*, *medium* and
*expanded*, decided for each division from the space it is given, against
thresholds that are data: defaults from Material's breakpoints for the
last three, a threshold of Seed's own for brief, and a division's
declaration may set its own. What the classes do to each `:flow`,
`:compact` and `:matrix`, and to each member's share and state, is
specified as data, and `modulate2` holds a *reference resolver*, which
takes a declaration and sizes and returns the *arrangement in effect* —
which members are shown, in which direction, and which are brief or
hidden. The medium resolves: the browser by a `ResizeObserver` on each
division, which decides its class and sets it as an attribute,
`data-seed-size`, from which the frame's styles choose its geometry and
section movement reads its arrangement; a terminal medium, or a CLIM one,
by the reference resolver, in the image that draws it, when either is
built. The browser's deciding of classes is tested against the reference
resolver's cases, in jsdom with sizes given; its geometry in a browser,
as the steward checks the frame. Section movement reads the arrangement in
effect, and so moves by the geometry the medium shows, not by the
declaration's tree: this refines SEED-D63's "small tree of rows and
columns".
**Alternatives:** Container queries alone — rejected: script could not
know the arrangement in effect, and jsdom could not test it. Classes for
the whole window, as Material's are — rejected: a division's own space is
what decides it. The semantics written as prose and cases only, the
resolver left for a terminal medium's Plan — rejected, at the steward's
choice: the resolver makes the cases precise, and is small. Each size its
own layout, chosen by constraints, as Zellij's swap layouts are —
rejected: one declaration would be written several times.

### SEED-DRAFT-frame-ontology-D8 — A member may be brief: the smallest size class, and a state its user may choose

**Status:** Accepted
**Context:** A panel collapsed to a strip — Brave's sidebar of tabs reduced
to their icons, VS Code's activity bar, Material's navigation *rail*
between its drawer and its bar at the bottom (SEED-0032, "Rendition:
Material's Adaptive Layouts") — is neither shown in full nor hidden. The
chart's list of entities should be hideable, or reduced while the chart
takes the space. Keymapping asks what becomes of a section the medium has
folded away (SEED-O65). The prototype layouts already name the size
"brief".
**Decision:** *Brief* is the lowest size class
(SEED-DRAFT-frame-ontology-D7), and a member's state: shown, brief or
hidden, the last two as its declaration permits, chosen by its user or by
its division's size. A brief pane is shown, by default, as its label, or
an icon it declares, on a strip that expands it when activated, needing
nothing of its branch; a branch may offer a brief view of its own, the
body's report of its size telling it which is asked. What the user
chooses is kept for each member, as each pane's place is (SEED-D71). A
brief section remains a section, to which section movement may move; a
hidden one leaves the cycle, and how it is reached, if at all, remains
keymapping's (SEED-O65).
**Alternatives:** Brief as a state only, with no size class — rejected: a
division whose space falls to a strip would have no class to resolve to.
Hidden as the only reduced state — rejected: what is hidden cannot be seen
to be there, or reached by a key, and a strip costs little.

## The Declaration

Illustratively — the form is settled in step F3 — `abcd`'s `:summary`
returns its two layouts, its welcome page becoming a branch of its own:

```lisp
((:start :label "Start"
   (:division :flow :across :compact :stack
     (:pane :welcome :label "Welcome")
     (:pane :nav :label "Browse")))
 (:chart :label "Chart"
   (:division :flow :down :compact :one-at-a-time
     (:pane :chart :label "Chart" :share (:at-least 3/4))
     (:pane :chentity :label "Entities" :brief t :hidden t))))
```

The chart takes at least three quarters of the height, its entities the
slice below, which their user may make brief or hide; in a compact space,
one of the two is shown at a time. A grid of several charts is the chart
branch's own content, not the frame's. A form showing one branch several
times is left until a layout needs it (SEED-DRAFT-frame-ontology-D3); a
grid of its panes, or of the participants of a call, would then be a
`:matrix` division's work.

The portal declares its frame, the chosen layout going where
`(:region :layout)` stands:

```lisp
(:division :flow :across :compact :one-at-a-time
  (:division :flow :down :brief t
    (:region :system-menu :label "Systems")
    (:region :layout-menu :label "Layouts")
    (:region :key :label "Key"))
  (:region :layout :label "Workspace" :share (:at-least 3/4)))
```

From the frame and the chosen layout, `modulate2` builds one tree:
divisions as sequences carrying their directives, each region and pane a
section with its name and landmark, each pane a container of its header,
body and footer. The medium resolves its arrangement
(SEED-DRAFT-frame-ontology-D7), and section movement reads what it
resolved. A declaration is read, checked and written back, so that what a
user might one day rearrange could be kept as differences from it, which
the declaration would still outrank, as Eclipse's saved perspectives fail
to (SEED-0032, "Rendition: The Eclipse Workbench"). No user rearranges a
layout in this Plan, beyond making a member brief or hidden.

## The Frame's Regions

The portal fills its regions with `modulate2` forms: the system menu, a
list of the portal's systems and its base, each chosen on activation; the
layout menu, a list of the chosen system's layouts by label, posting a
name; and the key field, entered and submitted. Logged out, the frame is
the placard, its key field and its Enter. The portal's `:view` branch
reads these through the envelope stage, as other branches read theirs;
its `:base` layout is declared as a system's is, of the welcome pane and
the templates' pane. The old sidebar's dead `:systems` branch, its
`"itempoint"` class and the portal's import of a role `modulate` never
defines go with it.

## Scope and Non-Goals

- **In this Plan:** the medium classes and `render`; the declaration of
  divisions and sections, the frame and the panes built from it in
  `modulate2`; size classes, brief among them, and the reference resolver
  of arrangements; the browser's resolving of them; the
  systems' layouts — `abcd`, `demo.access` and `demo.sheet` — and their
  banks in the new grammar; the portal's regions; landmarks and the marks
  of sections; the client's styles and helpers for the frame; the tests of
  the frame.
- **Not in this Plan:** section movement itself, its keys among them, now
  that the browser takes F6 (SEED-0017); the terminal and CLIM media,
  which will resolve arrangements with the reference resolver; a grid of
  several charts, which is the chart branch's own content, and a form
  showing one branch several times; the content of `demo.sheet`'s
  panes — its code editors, grid and graph — which stays in the old
  grammar, rendered within the new panes, until `modulate` is retired;
  `express`, `template.charts` and the aspects themselves, left for that
  retirement; a user's rearrangement of layouts; the server naming
  the views an action makes stale, which concerns reporting across
  branches (SEED-O132), and the client's points of extension, both left to
  the Plans they belong to; and the move from htmx 1.9 to version 4,
  whose out-of-band swaps and trigger headers changed, a step of its own.

## Tensions and Risks

- **The markup changes.** Unlike the form ontology's Phase A, this Plan
  changes what is rendered: the frame's classes, its landmarks and its
  sections. The client reads the panes' attributes, and its styles the
  old frame's classes; F1's tests pin the first, and the styles are
  rewritten in F5, so that between F3 and F5 the frame may look plainer
  than it does, but works.
- **The old pane's scope.** The body's wiring and some of the client's
  helpers read what the old pane put in Alpine's scope — its `mode`, its
  patching — rather than the context its root declares. What the new pane
  must give in their place is found in F1 and given in F3.
- **Old content in new panes.** `demo.sheet`'s content stays in the old
  grammar, in panes now `modulate2`'s: the reverse of today's enclosure,
  served by the one hook SEED-DRAFT-frame-ontology-D1 keeps. The content is
  loaded by the body's own request, so it shares no rendering with the
  frame.
- **Between F3 and F4.** For one step, the new panes sit in the old
  frame's main area — the old grammar enclosing the new again, until F4
  builds the frame — and the old sidebar's menu of layouts posts an index,
  which the portal maps to the layout's name until F4 replaces the menu.
- **Banks built in a nil session.** A pane's banks are grown while the
  frame is built, in the portal's request, and carry the context they
  were built in (SEED-D43, SEED-D101); the panes built from the
  declaration must bind each branch's context as `:summary` does now.
- **Two resolvers.** The browser decides size classes in its own code, and
  a terminal will use the reference resolver: two implementations of one
  set of rules, which could drift. The rules are data, and the browser's
  code is tested against the reference resolver's cases, in jsdom with
  sizes given.
- **Geometry seen only in a browser.** jsdom lays nothing out, so that what
  the frame's styles make of each class is checked by the steward in a
  browser, as the frame is now.
- **Tracked builds.** Changes to the client require the page and its
  scripts to be built again, which the tests check.

## Open Questions

### SEED-DRAFT-frame-ontology-O1 — How should an add-on contribute a pane to a system's layout?

No add-on does yet: the financial charts' add-on renders within `abcd`'s
own pane. The prior art offers two means (SEED-0032, "Synthesis"): a
layout reserves named slots, which an add-on fills by name, as Eclipse's
placeholders and i3's marks are filled; or an add-on names a layout, a
region in it and a rank, and is placed there, as Eclipse's extensions and
JupyterLab's widgets are. Either keeps the layout's declaration unedited,
and either must keep an add-on's pane in layouts saved before it was
installed, which Eclipse fails to. Which, when an add-on needs it?

### SEED-DRAFT-frame-ontology-O2 — Should the chosen layout be part of the page's address?

The session keeps each system's chosen layout. Turbo and htmx may push a
region's request into the browser's history, so that the back button and
a bookmark return to it, provided the address renders the whole page
again (SEED-0032, "Rendition: Turbo Frames and htmx"). Should a system and
its layout be addressable, and the session's choice follow the address, or
is the session enough?

## Prior Art

Table: Prior systems and what this Plan draws from each (SEED-0032).

| System | What to draw from |
|---|---|
| CLIM | Panes declared apart from named layouts, which name them; a layout switched by setting one value |
| Spec 2 | Layouts apart from content, children named, so that named content survives a switch |
| Qt's main window | One rule of identity, warned of when missing; placeholders keeping an absent region's place |
| Eclipse | Perspectives as named layouts switched from a menu; placement by id; navigation reading the model — and saved state that must not shadow the declaration |
| VS Code | Namespaced ids keying all that is kept; F6 returning to each part's last focus — and an order kept apart from the layout, to avoid |
| JupyterLab | Ids required; a landmark for every area — and movement to one alone, to avoid |
| Emacs | Content and region apart; each window's own point; placement by rule apart from the layout |
| Zellij | A small declared tree whose leaves name their content; slots matched by what fills them |
| Tiling managers | i3's tree as data; marks as names that movement and placement share; a stack of focus in each container; xmonad's fallback to the declared layout |
| Oberon | Banks of commands told the viewer they act on; a small vocabulary |
| Turbo and htmx | A region's id as its identity; a region's own reload; `aria-busy` |
| WAI-ARIA and the APG | A landmark for every section; re-entry to the element last focused; choices on activation |
| Material's adaptive layouts | Size classes, and layouts that change between them, two panes becoming one at a time; the rail between drawer and bar, as brief |
| CSS Grid, container queries and `ResizeObserver` | Geometry chosen by size, from an attribute script sets, which script and its tests can read |

## Roadmap

Each step ends with every test system passing as `AGENTS.md` runs it, is
committed on its own, and is recorded in a Log accompanying this Plan;
the steward checks each step that changes the frame in a browser. The
steward writes the `**Resolution:**` of each question a step answers once
it is built: SEED-O88's rest at F2, when the steward also marks SEED-D17
superseded by SEED-DRAFT-frame-ontology-D1; SEED-O52 and SEED-O122 at
F3.

The frame's tests are `seed.modulate2.test`'s, which becomes
`seed.modulate`'s test system at retirement: the frame and its layouts
serve any portal made with the system, not one. Tests of a particular
portal's frame or of a system's layouts are that portal's or that
system's, as `seed.cms.test` is `portal.demo1`'s and `seed.fin-chart.test`
`abcd`'s.

1. **Step F1 — The frame under test.** In `seed.modulate2.test`, which
   loads `seed.modulate` for them, tests of a pane as `amake` makes it: its
   root and its context, and its body's request, triggers and report of
   size. In `seed.cms.test`, tests of `portal.demo1`'s views logged out,
   with no system and with each system's layout, and of its menus and what
   they post. An account of what the client reads from the old pane's
   scope. No change to the code under test
   (SEED-DRAFT-frame-ontology-D6).
2. **Step F2 — The medium classes and `render` into `modulate2`.** The
   dependency reversed, the hooks reduced to one, `seed.modulate`
   re-exporting; `seed.modulate2.test`, `seed.client.test` and
   `seed.mod.fin-chart.test` depending on `seed.modulate`, and the tests of
   the hooks rewritten for the one that remains; rendered output
   unchanged, which F1's tests prove (SEED-DRAFT-frame-ontology-D1).
3. **Step F3 — The declaration and the panes.** Sections read, checked and
   written back in `modulate2`; the pane, its body's renderer and its
   context; divisions, members' shares and states, size classes and the
   reference resolver of arrangements, with its cases; `abcd`'s,
   `demo.access`'s and `demo.sheet`'s layouts declared, `abcd`'s welcome a
   branch, their banks in the new grammar; the branches' views rendered as
   their own roots, their `:meta-code` wrappers removed; layouts chosen by
   name, the old menu's index mapped to the name; what the client needs of
   the new pane (SEED-DRAFT-frame-ontology-D2 to
   SEED-DRAFT-frame-ontology-D4, SEED-DRAFT-frame-ontology-D7). The new
   frame's tests in `seed.modulate2.test`, F1's of the pane rewritten over
   the new one.
4. **Step F4 — The portal's frame.** The frame declared; the menus, the key
   field, the placard and the base layout in the new grammar; landmarks,
   the marks of sections, choices on activation and the focus placed after
   a switch; the menu of layouts posting names; the sidebar's leftovers
   removed
   (SEED-DRAFT-frame-ontology-D2, SEED-DRAFT-frame-ontology-D5).
5. **Step F5 — The client and its styles.** Each division's size class
   decided by a `ResizeObserver` and set as `data-seed-size`, tested
   against the reference resolver's cases; styles choosing the frame's
   geometry from the class; one member at a time switched, members made
   brief or hidden and kept so, a brief pane's strip; the old frame's
   styles and helpers removed where nothing uses them; the client's tests'
   pane made by the new frame; the page and its scripts built again
   (SEED-DRAFT-frame-ontology-D7, SEED-DRAFT-frame-ontology-D8).

**The retirement of `modulate`** — in a Plan of its own, after this one:
`demo.sheet`'s content, `express`, the aspects, `template.charts` and the
graph interface.
