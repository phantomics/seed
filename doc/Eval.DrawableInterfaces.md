---
id:            SEED-0021
title:         "Drawable Interfaces: Renderers for Sheets, Charts and Drawing as Prior Art"
genre:         Eval
subtype:       prior-art
scope:         project
project:       Seed
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-08
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0004
  - SEED-0012
  - SEED-0013
  - SEED-0014
  - SEED-0017
  - SEED-0019
  - SEED-0020
  - LEXTER-0016
  - LEXTER-0019
  - LEXTER-0028
  - LEXTER-0031
cites:
  - title:     "Exact: Essential eXpression Articulating Coherent Topology"
    locator:   "~/src/chat/Exact.md"
    external:  true
  - title:     "Quadratic, the main line at its last MIT-licensed commit"
    locator:   "github.com/quadratichq/quadratic, read in the fork github.com/apryse/quadratic, commit d6e9b0595 (2023-08-25), MIT licence"
    external:  true
  - title:     "Quadratic, branch next-controller-refactor before the licence change"
    locator:   "Same repository, commit e185217e9 (2023-08-25 07:06 -0700), MIT licence in its tree"
    external:  true
  - title:     "PixiJS"
    locator:   "github.com/pixijs/pixijs, commit 5e6694b (2026-11-30), version 8.23.0, MIT"
    external:  true
  - title:     "pixi-viewport"
    locator:   "github.com/pixijs-userland/pixi-viewport, commit 7828ff1 (2026-12-01), version 7.1.0, MIT"
    external:  true
  - title:     "KLineChart"
    locator:   "github.com/klinecharts/KLineChart, commit 4a67cb9 (2026-11-17), npm klinecharts 10.1.1, Apache-2.0"
    external:  true
  - title:     "Atrament"
    locator:   "github.com/jakubfiala/atrament, commit 854c4c5 (2025-11-25), npm 4.6.0 and 5.1.0, MIT"
    external:  true
  - title:     "Glide Data Grid"
    locator:   "github.com/glideapps/glide-data-grid, commit 0875d78 (2026-01-21), npm 6.0.3, MIT"
    external:  true
  - title:     "canvas-datagrid"
    locator:   "github.com/TonyGermaneri/canvas-datagrid, commit b37b10a (2026-11-15), version 0.27.2, BSD 3-Clause"
    external:  true
  - title:     "x-spreadsheet"
    locator:   "github.com/myliang/x-spreadsheet, commit 0c55f3e (2023-08-15), npm x-data-spreadsheet 1.1.9, MIT"
    external:  true
  - title:     "AG Grid"
    locator:   "github.com/ag-grid/ag-grid, commit 76d2dae (2026-12-04), version 36.3.0; Community MIT, Enterprise commercial"
    external:  true
  - title:     "AG Charts"
    locator:   "github.com/ag-grid/ag-charts, commit 82687f6 (2026-12-04)"
    external:  true
  - title:     "IronCalc"
    locator:   "github.com/ironcalc/IronCalc, commit f055855 (2026-12-04), release 0.9.1, MIT or Apache-2.0"
    external:  true
  - title:     "TironCalc"
    locator:   "github.com/ironcalc/TironCalc, commit d51559b (2026-11-20)"
    external:  true
  - title:     "grist-core"
    locator:   "github.com/gristlabs/grist-core, commit e87a1a6 (2026-12-02), release 1.7.23, Apache-2.0"
    external:  true
  - title:     "HyperFormula"
    locator:   "github.com/handsontable/hyperformula, commit 00c0830 (2026-12-02), release 4.0.0, proprietary; 3.x GPLv3"
    external:  true
  - title:     "Univer"
    locator:   "github.com/dream-num/univer, commit 63667e4 (2026-12-06), release 1.6.3, Apache-2.0 with proprietary Pro plugins"
    external:  true
  - title:     "Google Docs will now use canvas based rendering"
    locator:   "Google Workspace Updates, https://workspaceupdates.googleblog.com/2021/05/Google-Docs-Canvas-Based-Rendering-Update.html (May 2021; consulted December 2026)"
    external:  true
  - title:     "Google Announces Seismic Change to Docs"
    locator:   "WebAIM, https://webaim.org/blog/seismic-change-to-docs (August 2021; consulted December 2026)"
    external:  true
  - title:     "Improved accessibility for Google Sheets, Slides, and Drawings"
    locator:   "Google Workspace Updates, https://workspaceupdates.googleblog.com/2018/01/improved-accessibility-for-google.html (January 2018; consulted December 2026)"
    external:  true
  - title:     "Use a braille display with Google Docs, Sheets, Slides and Drawings"
    locator:   "Google Docs Editors Help, https://support.google.com/docs/answer/6057417 (consulted December 2026)"
    external:  true
  - title:     "Building a professional design tool on the web"
    locator:   "Evan Wallace, Figma blog, https://www.figma.com/blog/building-a-professional-design-tool-on-the-web/ (December 2015; consulted December 2026)"
    external:  true
  - title:     "WebAssembly cut Figma's load time by 3x"
    locator:   "Figma blog, https://www.figma.com/blog/webassembly-cut-figmas-load-time-by-3x/ (June 2017; consulted December 2026)"
    external:  true
  - title:     "Figma rendering: Powered by WebGPU"
    locator:   "Figma blog, https://www.figma.com/blog/figma-rendering-powered-by-webgpu/ (September 2025; consulted December 2026)"
    external:  true
  - title:     "Building accessibility into a canvas-based product"
    locator:   "Figma blog, https://www.figma.com/blog/building-accessibility-into-a-canvas-based-product/ (July 2026; consulted December 2026)"
    external:  true
  - title:     "Figma — Made by Evan"
    locator:   "https://madebyevan.com/figma/ (undated; consulted December 2026)"
    external:  true
  - title:     "VisiData"
    locator:   "github.com/saulpw/visidata, commit b59251b (2026-12-03), GPLv3"
    external:  true
  - title:     "sc-im"
    locator:   "github.com/andmarti1424/sc-im, commit 8cd391b (2026-10-28), 4-clause BSD"
    external:  true
  - title:     "Notcurses"
    locator:   "github.com/dankamongmen/notcurses, commit 365ad53 (2026-12-05), Apache-2.0"
    external:  true
  - title:     "Terminal graphics protocol"
    locator:   "kitty documentation, https://sw.kovidgoyal.net/kitty/graphics-protocol/ (consulted December 2026)"
    external:  true
  - title:     "wgpu-native"
    locator:   "github.com/gfx-rs/wgpu-native, commit 418b61e, MIT or Apache-2.0"
    external:  true
  - title:     "cl-webgpu"
    locator:   "github.com/takeiteasy/cl-webgpu (MIT; work in progress; consulted December 2026)"
    external:  true
  - title:     "SkiaSharp discussion 2585, on Skia's C API"
    locator:   "github.com/mono/SkiaSharp/discussions/2585 (consulted December 2026)"
    external:  true
  - title:     "Bundle sizes"
    locator:   "bundlephobia.com size API and the npm registry, for the versions named in each rendition (consulted December 2026)"
    external:  true
---

# Drawable Interfaces: Renderers for Sheets, Charts and Drawing as Prior Art

This evaluation examines how existing systems draw a spreadsheet's grid in a
browser, and whether the same means of drawing could also serve a chart and
freehand drawing. It is prior art for the renderer behind Seed's
`:provision-sheet` modality (SEED-0004), and for the shared ground between
it and the providers of the chart-editing Survey (SEED-0012) and the canvas
of the programmatic-drawing Survey (SEED-0014). A last section asks how the
same interfaces could be drawn outside the browser, in a terminal and in a
window Seed owns, through Lexter (LEXTER-0016, LEXTER-0019).

Seed will have its own formula engine and its own model of a sheet's data,
particular to how Seed works. This evaluation is therefore about the
**renderer alone**: the systems that bundle an engine are judged by how far
their renderers can be used without it.

The purpose is to learn, not to rank products. Seed is scored against the
same rubric, with each claim marked *realised* or *architectural*, as in
SEED-0013.


## Method

Evidence comes from each project's documentation and from its code, read at
a pinned revision in a clone made for this evaluation; the revisions are
listed in the front-matter. Where a system is not open, its vendor's public
engineering posts are used instead, and third-party commentary is marked as
such. Bundle sizes are those Bundlephobia reports for the version named,
except where they are marked as measured locally: those are the published
file's size compressed with gzip, measured for this evaluation. Nothing was
run or benchmarked: claims about speed come from reading the code, and say
so. No screen reader was run either: what S6 finds is inferred from the
roles and attributes each system renders. Seed is assessed at revision
`f55abca`, Lexter at `ab71fd8`.

**Quadratic.** Quadratic's current code is under the Quadratic Source
Available License, which forbids publishing any portion of it. Only two
commits are used, both of which carry the MIT licence in their tree: the
main line's last commit before the licence changed, `d6e9b0595`, and a
commit on the branch `next-controller-refactor` made hours before it,
`e185217e9`. Neither the current code nor the current repository's `docs/`
was read. Both trees also hold a one-line `LICENSE_SHORT` reading "Copyright
(c) 2022 Quadratic, Inc., all rights reserved." It was added in April 2022
beside the Elastic License that preceded MIT, was not changed while MIT was
in force, and nothing in the code refers to it; the MIT `LICENSE`, the
README's MIT badge and the packages' `"license": "MIT"` state the terms.
Code borrowed from these commits must keep the MIT notice.

The stance is **learning from prior art**. Formula engines, storage and
calculation are out of scope except where they stand in the way of using a
renderer by itself.

**Exact and the provider interface.** The question of one stack is read
through Exact (cited), the methodology the chart-editing Survey applies.
SEED-0012 divides chart editing at a joint: a figure is described once, in a
Lisp vocabulary, as geometry in data space — anchors in time and value, and
parameters such as a retracement's ratios — and a provider draws it behind a
narrow interface (SEED-0012#finding-the-joints). A renderer evaluated here
is therefore a candidate provider, not a home for the vocabulary: a
vocabulary shaped by its renderer would be the downward absorption SEED-0012
finds in the current figures, held inside dygraphs' callbacks. Whether one
renderer can serve the sheet, the chart and the drawing is a question of
*collection*, Exact's term for finding one form behind things from
different fields. It asks which universals the three uses share, and
whether a layer built on them would be confirmed by a second instance or
would generalise along the wrong lines, as a design built before its joint
is known risks doing. Three open questions bear on it: whether charts need
one provider or two (SEED-O29), whether figures are compiled for a provider
or interpreted on the client (SEED-O31), and whether drawing shapes and
chart figures are one figure form (SEED-O43).

Ten renditions follow: three Canvas 2D grid components (Glide Data Grid,
canvas-datagrid, x-spreadsheet); Google's canvas-rendered editors; a scene
graph on WebGL and WebGPU (PixiJS 8); Quadratic's MIT-era renderer on PixiJS;
Figma, as an upper bound; a grid of virtualised page elements (AG Grid
Community); the integrated spreadsheet systems IronCalc, Grist, HyperFormula
and Univer, as one rendition; and Seed. After the comparison, three
sections take up the question of one stack: the universals the three uses
share; a drawable layer on PixiJS measured against SEED-0012's requirements
for a chart provider, beside KLineChart, SEED-0012's first provider; and
the expedient stack of KLineChart, with Atrament for drawing, walked
through the tasks that concern a chart.


## The Shared Scenario

Each rendition is walked through six tasks; where a system is not available
to Seed, or has no renderer, the walk-through says what its sources show.
The expedient stack, which draws no sheet, is walked through the tasks that
concern a chart.

**S1 — Scroll and zoom a large sheet.** A sheet of 100,000 rows and 20
columns of daily prices and figures derived from them: date, open, high,
low, close, volume and indicators. Fling from the first row to the last;
zoom out until whole columns are in view; zoom back.

**S2 — Edit a cell by keyboard.** Move the point to a cell with the arrow
keys (SEED-D63's point tier), enter its edit mode with Enter, type, and
leave with Escape (SEED-D39), the draft being kept by the server
(SEED-D34).

**S3 — Text and formats.** A column of notes whose long text overflows into
empty neighbouring cells and is cut at the first filled one; prices aligned
right, negative values in red, a fixed number of decimals; all legible at
every zoom.

**S4 — A linked chart.** A candlestick chart of the same rows beside the
sheet; selecting rows in the sheet highlights their candles, and selecting
candles selects their rows.

**S5 — Markup.** Draw a freehand stroke over the chart with a pen or a
mouse; the stroke is kept as data, as SEED-0014's strokes are, and redrawn
when the page is reloaded.

**S6 — Read it without sight.** With NVDA, move through the sheet and hear
each cell's column, row and value, and hear the change of mode on entering
edit mode, as SEED-D73's live region announces it.


## The Rubric

Table: Evaluation criteria R1–R10.

| Code | Criterion | What "strong" means |
|------|-----------|---------------------|
| R1 | Scale | Cost follows the viewport, not the sheet: only what is visible is drawn, and scrolling redraws only what changed |
| R2 | Text | Crisp at every zoom, clipped at cell edges, overflowing into empty neighbours, with alignment and number formats |
| R3 | Interaction | Hit-testing, selection, zoom, and editing through a native input laid over the cell |
| R4 | Accessibility | A layer that screen readers read as a grid, kept in step with the point |
| R5 | Separability | The renderer can be fed from an external data model, without its own engine or a framework |
| R6 | Fit with Seed's client | Mounted as a registered component given data (SEED-D32); selection, point, drafts and modes owned by the server (SEED-D34); keys from Seed's tables (SEED-D69) |
| R7 | One stack for three uses | The same means of drawing can also draw a candlestick chart and freehand strokes, as instances of forms the three uses share (see "Universals Across the Three Uses") |
| R8 | Carry-over | Its techniques or its code carry over to a native window or a terminal |
| R9 | Licence and maintenance | A permissive licence over everything Seed would use, and active maintenance |
| R10 | Weight | What it adds to the page, beside htmx and Alpine.js |


## Rendition: Glide Data Grid

Glide Data Grid is a React component that draws a data grid with Canvas 2D.
It is MIT-licensed; its last stable release, 6.0.3, is from February 2024,
and its repository is active but has issued only alpha builds since.

**R1 — Scale: strong.** It walks only the visible columns and rows
(`render/data-grid-render.walk.ts`). When scrolling, it copies the previous
frame onto the canvas shifted by the distance scrolled and draws only the
newly exposed strips (`blitLastFrame`), and a set of damaged cells redraws
only those cells (`damage`). A stack of padding elements works around the
browser's limit on an element's height. Its README claims millions of rows.

**R2 — Text: partial.** Text is drawn with `fillText`, with metrics cached
per font; cells are clipped one by one, and long text is truncated before
it is measured. There is no overflow into empty neighbours, though merged
cells exist. Alignment is a property of the cell; formatting is the
caller's, who supplies each cell's displayed string.

**R3 — Interaction: partial.** Hit-testing is arithmetic, constant-time for
fixed row heights. Selection rings and the fill handle are drawn on the
canvas. Editing is a React overlay rendered through a portal positioned
over the cell. There is no zoom.

**R4 — Accessibility: strong, for a canvas.** An off-screen `<table
role="grid">` mirrors the visible rows, with `aria-rowcount`,
`aria-colindex` and `aria-selected` (`data-grid.tsx`, `accessibilityTree`).
Keyboard bindings are a configurable map.

**R5 — Separability: partial.** The data model is wholly external: the grid
asks for cells through `getCellContent` and reports edits through
`onCellEdited`, with no engine of its own. But it requires React, with
lodash and marked as further peer dependencies.

**R6 — Fit with Seed's client: partial.** Selection can be controlled from
outside, key bindings can be turned off one by one, and an imperative handle
offers `scrollTo`, `updateCells` and `focus`. Mounting it means running a
React root inside an htmx and Alpine.js page, and its React editor would
have to give way to Seed's own edit mode.

**R7 — One stack: weak.** Custom cell renderers receive the canvas context
and the cell's rectangle, and a sparkline cell exists; there is no free
drawing layer for a chart or strokes.

**R8 — Carry-over: partial.** Its techniques — walking the visible range,
blitting on scroll, damage sets, arithmetic hit-testing, cached metrics —
map onto any immediate-mode 2D interface, Skia's among them. Blitting on
scroll is a terminal's scrolling region by another name.

**R9 — Licence and maintenance: partial.** MIT, but nearly three years
without a stable release.

**R10 — Weight: partial.** About 64 KB compressed, before React, ReactDOM,
lodash and marked.

**Scenario walk-through.** S1: strong, except zoom. S2: works, through its
own React editor. S3: no overflow. S4, S5: need a second canvas. S6: its
mirrored table would be read as a grid, by its roles (inferred).

**Steal:** Blitting on scroll and damage sets. Cells asked for by callback.
An off-screen ARIA grid mirroring the visible rows.

**Reject:** A React root and a React editor inside Seed's page.


## Rendition: canvas-datagrid

canvas-datagrid is a framework-free Canvas 2D grid, offered as a custom
element, under the BSD 3-Clause licence. It is maintained actively: 0.27.2
was released in November 2026. Seed's old grammar uses it today, at 0.4.6
(see "Rendition: Seed").

**R1 — Scale: partial.** Only visible rows are drawn (`lib/draw.js`,
`drawRows`), but every draw repaints the whole viewport, with no damage
regions or blitting, and the cache of row offsets is rebuilt over every row
when the grid is resized. Its documentation shows a sparse array of a
million rows by 26 columns drawn; sorting, filtering and automatic column
sizing touch every row.

**R2 — Text: partial.** Text is drawn with `fillText`, with measurements
cached per text and width; each cell is clipped, so nothing overflows.
Formatters per type, and events to format and draw text, are the hooks for
number formats.

**R3 — Interaction: partial.** Hit-testing scans the cells kept from the
last draw. Editing lays an `<input>`, `<textarea>` or `<select>` over the
cell. Zoom exists only as pinching on touch screens.

**R4 — Accessibility: weak.** No ARIA roles or attributes at all. A hidden
input appended to the document receives every key.

**R5 — Separability: partial.** No framework and one small dependency; but
its data is an array it holds, with sorting, filtering and trees of its own.
Paging data in as the visible range changes is the documented way to show
more than is loaded.

**R6 — Fit with Seed's client: partial.** It mounts as an element and can
be driven by methods (`setActiveCell`, `selectArea`, `beginEditAt`,
`scrollIntoView`) and events (`activecellchanged`, `selectionchanged`,
`datachanged`). It owns its selection and focus, and its hidden input
competes with Seed's key bindings.

**R7 — One stack: weak.** Events before and after each cell is drawn hand
over the canvas context; there are sparkline examples, but no free drawing
layer.

**R8 — Carry-over: partial.** Walking the visible rows and keeping the
geometry of the last draw for hit-testing carry over; repainting everything
is affordable natively but is the weaker model.

**R9 — Licence and maintenance: strong.** BSD 3-Clause; active releases
since September 2026. Version 0.26.0 removed `eval` from its bundles, which
Seed's 0.4.6 still calls (`CHANGELOG.md`, #311).

**R10 — Weight: partial.** About 60 KB compressed, with one dependency.

**Scenario walk-through.** S1: no zoom, and a full repaint on each step.
S2: its own input, competing with Seed's keys. S3: no overflow. S4, S5: a
second canvas. S6: not read as a grid.

**Steal:** A grid as a plain element, driven by methods and events.

**Reject:** A grid that holds the data and the focus.


## Rendition: x-spreadsheet

x-spreadsheet is a spreadsheet application in Canvas 2D under the MIT
licence. It has been effectively dormant since 2023: the last release on
npm is from 2021, and 412 issues are open.

It limits drawing to the visible cells (`viewRange`), but repaints
everything on each render, and scrolling and hit-testing loop over the rows
from the first, so their cost grows with the sheet (R1, weak). Text is drawn
with `fillText`, measured a character at a time without a cache, and
clipped at each cell (R2, partial); selection is drawn with page elements
and editing uses a `<textarea>` (R3, partial); there is no ARIA (R4, weak).
Its renderer is bound to a `DataProxy` that bundles the formula engine,
merges, filters, validation and history, and it is a whole application,
with a toolbar, context menu and a key listener on the window (R5, R6,
weak). About 42 KB compressed, measured locally (R10).

**Scenario walk-through.** S1: its cost grows with the sheet, and there is
no zoom. S2: its own `<textarea>`, and a key listener on the window that
would compete with Seed's binder. S3: number formats, but no overflow. S4,
S5: grid only. S6: not read as a grid, having no roles.

**Steal:** Nothing beyond limiting drawing to the visible range.

**Reject:** An application where a component is wanted.


## Rendition: Google Docs and Sheets

Google's editors are not available to Seed; they are included for what
their published history shows about canvas and accessibility.

Google moved **Docs** to canvas-based rendering in 2021, "to improve
performance and improve consistency in how content appears across different
platforms", and added that support for screen readers, braille devices and
magnification "will not be impacted". WebAIM's testing of Google's canvas
example found "only rudimentary assistive technology support", and reported
the concerns of blind users. No post from Google was found announcing that
**Sheets** draws its grid with canvas; that it does is community observation
(a 2017 discussion describes cells in canvas, with headers, selection and
editors as page elements), not confirmed. Sheets has had braille support
since 2018, and its help lists NVDA, JAWS, ChromeVox and VoiceOver, with
screen-reader and braille support turned on under Tools, Accessibility
settings; how that layer is built is not documented.

The lesson is for R4: a canvas renderer at Google's scale still keeps a
separate accessible layer, turned on by the user, and the first versions of
such layers were judged rudimentary by the people who rely on them.

**Scenario walk-through.** S1: Sheets scrolls and zooms large sheets as a
product, by means its sources do not describe. S2–S5: not judged; nothing
published bears on them. S6: screen readers and braille displays are
supported once the user turns that support on; how the layer reads a cell
is not documented.

**Steal:** An accessible layer as a separate, deliberate part of the design.

**Reject:** Treating accessibility as unaffected by a move to canvas.


## Rendition: PixiJS 8

PixiJS is a 2D scene graph for the browser, MIT-licensed and released
monthly; 8.23.0 shipped in November 2026. It draws with WebGL, WebGPU or,
since 8.16.0, Canvas 2D (`autoDetectRenderer.ts`). pixi-viewport, also
MIT, adds dragging, pinching, wheel zoom, clamping and deceleration, and
resumed releases in November 2026 with 7.x for PixiJS 8.

**R1 — Scale: partial.** PixiJS gives the means, not the policy: objects
can be culled outside an area (`cullable`, `cullArea`, the `CullerPlugin`),
and a container can be cached as a texture (`cacheAsTexture`). Culling
skips drawing but does not create or destroy objects; a grid must still
create only what is near the viewport.

**R2 — Text: partial.** Three kinds of text: `Text`, drawn to a texture per
label, best in quality and worst for thousands of labels; `BitmapText`,
batched glyph quads with multi-channel signed-distance-field (MSDF) fonts,
sharp at any zoom and suited to cells; and `HTMLText`, rich and expensive.
`BitmapText` has no clipping at an edge, so clipping and overflow must be
written.

**R3 — Interaction: partial.** Federated pointer events with hit areas; zoom
and panning from pixi-viewport, whose wheel and pinch can zoom one axis
alone, as a chart's time axis zooms; `DOMContainer`, which places a real
`<input>` in the scene, is marked experimental (`src/dom/DOMContainer.ts`).

**R4 — Accessibility: weak.** The accessibility system lays a page element
(a `button` by default) over each accessible object, with a label and a
live-region setting, switched on when the user presses Tab. It has no
notion of a grid or an active cell, and one element per object does not
scale to a sheet.

**R5 — Separability: strong.** No framework, and no data model: the scene
holds what it is given.

**R6 — Fit with Seed's client: strong.** One canvas, mounted as a component,
drawing rectangles of cells it is sent, with keys and state handled
elsewhere.

**R7 — One stack: strong.** `Graphics` draws paths, rectangles and lines —
candle bodies and wicks, strokes as polylines — and pixi-viewport gives the
chart the sheet's panning and zoom. Pointer events give the samples of a
freehand stroke. R7 scores what the means can draw, not what drawing it
costs: a chart on PixiJS is a chart library to write, as "A Drawable Layer
as a Chart Provider" shows.

**R8 — Carry-over: partial.** The concepts carry over. The code does not,
though its WebGPU renderer and WGSL shaders are the browser's form of what
a native WebGPU implementation runs (see "Native and Terminal Media").

**R9 — Licence and maintenance: strong.** MIT for both, both active.

**R10 — Weight: weak.** About 282 KB compressed for the whole library, and
12 KB for pixi-viewport. PixiJS 8 can be imported in parts; how much smaller
a grid's subset is was not measured. The weight would be shared by the
sheet, the chart and the drawing.

**Scenario walk-through.** S1: strong once the grid creates only what is
near the viewport. S2: an overlay, written by Seed. S3: MSDF text, with
clipping and overflow written by Seed. S4, S5: in the same scene. S6: needs
a layer of Seed's own.

**Steal:** One scene graph over WebGL, WebGPU and Canvas 2D. MSDF bitmap
text for cells. Zoom from pixi-viewport.

**Reject:** Its per-object accessibility layer, for a grid.


## Rendition: Quadratic's MIT-era renderer

At both commits, Quadratic draws its grid in TypeScript on PixiJS 6 and
pixi-viewport 4, in `src/gridGL/`: 62 files and 8,295 lines at `d6e9b0595`,
68 files and 8,218 lines at `e185217e9`. The application around it is React
with Recoil. At `d6e9b0595` the cells come from a TypeScript model; at
`e185217e9` they come from the Rust core through WebAssembly, whose bindings
return the cells, fills, borders and code cells of a rectangle as JSON
(`getRenderCells`, `getRenderFills` in `quadratic-core/src/wasm_bindings/controller.rs`).

**R1 — Scale: partial.** A loop redraws only when a layer is marked dirty
(`pixiApp/Update.ts`). At `d6e9b0595`, *quadrants* of 20 columns by 102 rows
are drawn into mipmapped textures, shown only below 75% zoom, rebuilt one
per frame after 200 ms without interaction, with live cells drawn in place
of any that is dirty (`quadrants/`). At `e185217e9`, quadrants are turned
off and cells are kept in *hashes* of 20 by 40, built a row of hashes at a
time within a fifteenth of a second per frame, and hidden outside the view
(`cells/CellsSheet.ts`). Both build for the whole sheet: by arithmetic, not
measurement, a sheet of 100,000 rows would need about a thousand quadrant
textures, or 2,500 hashes built in advance. Drawing is virtualised; memory
is not.

**R2 — Text: strong.** Text is drawn as MSDF bitmap text. At `d6e9b0595`, a
fork of PixiJS's `BitmapText` (`pixiOverride/BitmapTextClip.ts`) leaves out
the glyphs beyond a left or right clip, and `UI/cells/CellsLabels.ts` lets
text overflow into empty neighbours, cut at the first filled one, on the
side its alignment sets (left-aligned text spills right, centred text both
ways). At `e185217e9`, the glyphs of every label in a hash are merged into
one mesh per font. The code notes its limits: one line, no right-to-left
clipping, no clipping beyond the nearest neighbour.

**R3 — Interaction: strong.** Pointer positions are turned into cells by
arithmetic on the viewport's world coordinates, not by the scene's
hit-testing (`interaction/pointer/Pointer.ts`). Grid lines, headings, the
cursor and selection are separate layers of `Graphics`. The cell editor is
a `contentEditable` element positioned with a CSS matrix built from the
viewport's transform, which follows the viewport as it moves
(`interaction/CellInput.tsx`). The viewport's zoom is clamped between 1%
and 1000% (`pixiApp/PixiApp.ts`), and a replacement for pixi-viewport's
wheel handling zooms with Ctrl or a trackpad's pinch
(`pixiOverride/Wheel.ts`).

**R4 — Accessibility: weak.** No ARIA at either commit.

**R5 — Separability: weak, for the module.** The `PixiApp` classes are
plain TypeScript, but the grid component, the editor and the keyboard
handling are React and Recoil, and the renderer reads the sheet's model
directly. The approach separates; the module does not.

**R6 — Fit with Seed's client: weak.** Keys arrive through a listener on
the window and React state, the opposite of a server that owns the point
and the modes.

**R7 — One stack: partial.** PixiJS could draw the chart and the strokes;
Quadratic's renderer does not.

**R8 — Carry-over: partial.** Hashes of cells, an MSDF atlas, the rules for
clipping and overflow, and a loop driven by dirty flags carry over as ideas;
the TypeScript and GLSL do not.

**R9 — Licence and maintenance: partial.** MIT, frozen in August 2023, on
PixiJS 6; borrowing it means porting it to PixiJS 8.

**R10 — Weight:** not applicable; it is not a package.

**Scenario walk-through.** S1: smooth by design, at the cost of building for
the whole sheet. S2: its own editor and keys. S3: the strongest here among
the GPU renderers. S4, S5: possible on its stack, not built. S6: nothing.

**Steal:** Overflow rules by alignment. Clipping glyphs out of the mesh.
Merged label meshes per region. An editor placed by the viewport's
transform. Cells found by arithmetic, not by the scene.

**Reject:** Building every region of the sheet in advance. Keys on the
window.


## Rendition: Figma

Figma is not available to Seed. It is the upper bound: what owning the
whole renderer costs and gives. Its engineering posts describe an editor
written in C++, compiled to WebAssembly since 2017, which draws with "a
highly-optimized tile-based engine" over WebGL, with "our own DOM, our own
compositor, our own text layout engine" — "a browser inside a browser". It
turned down page elements, SVG and Canvas 2D because they were tuned for
scrolling rather than zooming, re-uploaded every frame, and laid text out
differently in each browser. The same C++ builds as a native program for
rendering on servers and for tests.

In September 2025 Figma described moving its renderer to WebGPU after "a
year of hard work": reworking its graphics interface so that draw calls
take explicit arguments, translating its GLSL shaders to WGSL with a custom
processor and naga, using Dawn natively, and falling back to WebGL by device
blocklist or in the middle of a session. The result was faster on some
devices and neutral on others, with "no regressions".

In July 2026 Figma described its accessibility layer: an internal
accessibility tree updated in place; a *mirror DOM* of elements positioned
with CSS from each layer's transform, not hidden, so that magnifiers and
voice control work too; selection on the canvas and keyboard focus kept in
step both ways; and announcements through a live region that merges
repeats. It took from 2022 to 2025 to reach all of Figma's products.

Its lessons, criterion by criterion: a tiled renderer over a retained scene
makes cost follow the viewport (R1); owning text means owning shaping,
bidirectional text and fallback, a cost of years (R2); zoom was a main
reason to leave the page's elements (R3); a canvas needs a parallel layer of
page elements kept in step with focus, positioned where the content is drawn
(R4); separating the scene from the graphics interface made the move to
WebGPU possible (R8); and one renderer draws vectors, text and images, so
grid, chart and drawing could share it (R7).

**Scenario walk-through.** Figma draws no sheet; the tasks are read as what
its published design would give. S1, S3: a tiled engine over a retained
scene and a text layout engine of its own would carry a large sheet and its
overflowing text. S2: its own text editing, inside its own scene. S4, S5:
vectors and strokes in the same renderer. S6: the mirror DOM, kept in step
with selection, is the pattern for a grid's accessible layer.

**Steal:** A mirror of page elements, positioned where the canvas draws.
A graphics interface narrow enough to change underneath.

**Reject:** Writing a text layout engine.


## Rendition: AG Grid Community

AG Grid is a grid of page elements, virtualised by row and by column. Its
Community edition is MIT; its Enterprise edition is commercial. It is used
here as the contrast to canvas. It is released every six or seven weeks;
36.3.0 shipped in November 2026.

**R1 — Scale: strong.** It renders only the viewport, ten rows beyond it by
default and 200 pixels of columns either side, and at most 500 rows unless
told otherwise; a sheet taller than the browser's limit on an element's
height is stretched.

**R2 — Text: partial.** The browser's text, at the browser's quality, cut
with an ellipsis; no overflow into neighbours.

**R3 — Interaction: partial.** Editing with built-in or custom editors; no
zoom beyond the browser's. Selecting ranges, the fill handle and the
clipboard are Enterprise.

**R4 — Accessibility: strong.** The roles `grid` or `treegrid` with row and
column counts and indices; tested mainly with JAWS and VoiceOver. Its
documentation warns that virtualisation confuses screen readers, and
offers `ensureDomOrder`.

**R5 — Separability: partial.** A plain JavaScript constructor,
`createGrid`; with `readOnlyEdit`, the grid reports an edit instead of
making it, so that an external store stays the source of truth. It brings
its own model of rows, with sorting and filtering, which Seed would bypass.

**R6 — Fit with Seed's client: partial.** It mounts without a framework, and
hooks let the host take keys and choose the next cell; its focus and edit
state are its own.

**R7 — One stack: weak.** Charts are a separate canvas library, AG Charts,
and its candlestick series are Enterprise; nothing for freehand drawing.

**R8 — Carry-over: weak.** Page elements and CSS only.

**R9 — Licence and maintenance: partial.** An MIT core, very active, with
the features a spreadsheet most needs under the commercial licence.

**R10 — Weight: weak.** About 392 KB compressed with every module.

**Scenario walk-through.** S1: rows and columns virtualised, but no zoom
beyond the browser's. S2: its own editors; with `readOnlyEdit` the edit is
reported for the server to make, and hooks let Seed's binder take the keys,
though the focus stays the grid's. S3: the browser's text, cut with an
ellipsis, with no overflow. S4: a separate chart library, whose candlesticks
are Enterprise. S5: nothing. S6: its roles would be read as a grid
(inferred), with the warnings about virtualisation its documentation gives.

**Steal:** Its ARIA grid, and its warnings about virtualisation and screen
readers. Edits reported rather than made.

**Reject:** Two rendering stacks, page elements for the grid and canvas for
the charts.


## Rendition: Integrated Spreadsheet Systems

IronCalc, Grist, HyperFormula and Univer each bundle a spreadsheet engine.
The question is how far each one's renderer can serve without it.

### IronCalc

IronCalc's engine is Rust compiled to WebAssembly; its web interface is
React 19, and draws the grid with one Canvas 2D class,
`webapp/IronCalc/src/components/WorksheetCanvas/worksheetCanvas.ts`
(`WorksheetCanvas`, 3,143 lines). It is licensed MIT or Apache-2.0, at the
user's choice, and is very active.

- **R1, partial.** Only visible cells are drawn. Row heights and column
  widths are stored as runs and searched by bisection (`axis.ts`), so
  finding a position stays cheap across all 1,048,576 rows; the visible
  block is fetched in
  one call per pane per frame. There is no cache of tiles: each render
  redraws the visible area.
- **R2, strong.** `fillText` with wrapping, clipped to the cell and the
  pane, and overflowing left or right into empty neighbours, including from
  cells just outside the view (`computeCellTextLeftRight`).
- **R3, strong.** Hit-testing by coordinates, an editor laid over the cell,
  a fill handle, zoom, and frozen panes.
- **R4, weak.** Labels on the toolbar and menus, nothing for the grid.
- **R5, partial — the most separable here.** The canvas class reads the
  engine only through about 33 methods of its `Model`
  (`getCellsBlock`, `getCellStyle`, `getFormattedCellValue`,
  `getRowSizes`, `getSelectedView` and others). An object with the same
  methods, fed by Seed's server, could stand in for the engine; it would
  also have to hold the selection and frozen panes the canvas reads from
  the model, and the React wiring around the canvas would be rewritten.
- **R6, partial.** A React component; the canvas class itself needs no
  framework.
- **R7, weak.** Grid only. **R8, partial.** TironCalc is a terminal front end
  in Rust that shares the engine, not the renderer.
- **R10.** About 159 KB compressed for the interface, before React; a
  stand-in model avoids the 2 MB WebAssembly engine.
- **Scenario walk-through.** S1: the visible block only, redrawn whole,
  with zoom. S2: its own editor, and keys handled in a React hook
  (`useKeyboardNavigation.ts`). S3: the strongest of the Canvas 2D grids,
  overflowing even from cells beyond the view. S4, S5: grid only. S6: not
  read as a grid, having no roles for it.

### Grist

Grist draws its grid with page elements, built with its own frameworks
(Knockout-based `koDom` and grainjs) in `app/client/components/GridView.ts`.
Rows are virtualised (`koDomScrolly.js`); columns are not. Text is the
browser's, cut with an ellipsis (R2, partial). A live region announces the
cursor's cell, without grid roles (R4, partial). The grid view is built from
Grist's own document model, fed by its Python engine, and is application
code rather than a component (R5, R6, weak). Its charts are Plotly (R7,
weak). Apache-2.0, open core, very active.

**Scenario walk-through.** S1: rows virtualised and columns not, with the
browser's zoom only. S2: its own editors, in Grist's own document model.
S3: an ellipsis, no overflow. S4: Plotly charts, beside the grid. S5:
nothing. S6: the cursor's cell announced through a live region, without a
grid's roles (inferred).

### HyperFormula

HyperFormula has no renderer; it is "a headless spreadsheet calculation
engine". It is usually paired with Handsontable, which left the MIT licence
in 2019. HyperFormula itself became proprietary with 4.0.0, released on
2 December 2026; 3.x remains GPLv3. Its new `hyperformula-ui` package, MIT,
is a formula editor and formula bar that connects to any grid through an
adapter, with a live region for screen readers — a reference for formula
editing, not for drawing. R1–R8 do not apply, and neither does the
scenario: with no renderer, HyperFormula performs none of its tasks, and
its formula editor bears only on S2's typing into a cell.

### Univer

Univer draws sheets, documents and, in its commercial editions, slides,
with its own canvas engine, `@univerjs/engine-render`: a scene graph of
engines, scenes, viewports, layers and shapes (rectangles, paths, text,
images), with a document layout engine for text. Around it are plugins with
lifecycle stages, dependency injection and a React interface. Apache-2.0,
with charts, shapes, pivot tables, slides and boards in proprietary
plugins; weekly releases.

- **R1, strong.** Visible segments per viewport; viewports cached with
  buffered edges, repainting only what scrolling exposes (`viewport.ts`).
- **R2, strong.** Cells laid out by the document engine, with rich text,
  wrapping and rotation, and an overflow cache for spilling into
  neighbours.
- **R3, strong.** Picking, zoom by scaling the scene, frozen panes; the cell
  editor is itself a Univer document.
- **R4, weak.** No accessibility layer for the grid.
- **R5, partial.** The scene graph works alone: its tests build engines,
  scenes and shapes directly. The sheet renderer does not: its skeleton
  needs Univer's worksheet and services injected.
- **R6, weak.** Univer owns selection, editing and shortcuts.
- **R7, partial.** The scene graph could draw a chart and strokes; Univer's
  own charts and shapes are commercial.
- **R10, weak.** About 442 KB compressed for the render engine alone.
- **Scenario walk-through.** S1: strong, with buffered viewports. S2: its
  editor is a Univer document, and its shortcuts are Univer's. S3: strong,
  by its document engine. S4, S5: its scene graph could draw a chart and
  strokes, but Univer's charts and shapes are commercial. S6: not read as a
  grid.

**Steal:** IronCalc's runs and bisection for row and column positions, its
overflow from cells beyond the view, and its narrow interface between
canvas and model. Univer's cached, buffered viewports.

**Reject:** Adopting any of them whole: each would mean bypassing its
engine, its framework or its services, and two have moved, wholly or in
part, to proprietary licences.


## Rendition: Seed

Seed is assessed at revision `f55abca`. Its new grammar names the modality
but does not yet draw anything: `:provision-sheet` and `:provision-chart`
render placeholders, marked "Stub: canvas-datagrid" and "Stub: dygraph"
(`modulate2/modulate2.lisp@f55abca`). The old grammar draws sheets with
canvas-datagrid
(`generate/generate.lisp:branch-spec-cvdatagrid-tree@f55abca`), at 0.4.6,
which calls `eval`; with htmx's evaluation of the values on `#main`, that
makes the page need `'unsafe-eval'` under a Content Security Policy
(SEED-0020); charts are drawn with Dygraph, fetched as a
pinned library
(`platform/browser/pla.browser.maple/maple.lisp:*flat-sources*@f55abca`).
There is no drawing canvas. An Atrament interface holds a `package.json`
and its lock file, and nothing in Seed calls it; whether such placeholder
interfaces stay is SEED-O77.

What Seed does have is the client a renderer must fit, *realised* for forms:
widgets are registered components given data (SEED-D32); focus and drafts
are reported to the server, which keeps them (SEED-D34); the keyboard's
tables are rendered as data and bound by one generic binder (SEED-D59,
SEED-D69); and the navigation projection renders ARIA roles, a roving
`tabindex` and a live region for modes (SEED-D73).

- **R1–R3: weak, for the sheet.** Nothing is drawn by the new grammar; the
  old grammar's canvas-datagrid is the old version described above. The
  keyboard model for a spreadsheet exists as an illustrative mode in
  SEED-0017's Appendix C (*architectural*).
- **R4: partial.** The projection's roles and live region are *realised* for
  forms; a grid has none.
- **R5: partial.** Seed's own data model is the premise (*architectural*).
- **R6: partial.** The model a renderer must fit is *realised* for forms and
  CodeMirror, not for a canvas.
- **R7: weak.** Grid, charts and drawing would today be three libraries.
- **R8: partial.** Key tables are independent of medium (SEED-D59), and
  SEED-0017 describes a terminal medium (*architectural*).

**Scenario walk-through.** S1–S3: not yet. S4: Dygraph, beside but not
linked. S5: nothing. S6: the projection's live region, for forms.


## Comparison

Table: Summary scores per criterion. ● strong; ◐ partial; ○ weak; – not applicable or not available. R7 scores what each can draw, not what it costs; "A Drawable Layer as a Chart Provider" measures the cost. Seed's row scores its present state under SEED-0013's rule: what is not built scores at most ◐.

| Rendition | R1 Scale | R2 Text | R3 Interaction | R4 Access | R5 Separable | R6 Seed fit | R7 One stack | R8 Carry-over | R9 Licence | R10 Weight |
|---|---|---|---|---|---|---|---|---|---|---|
| Glide Data Grid | ● | ◐ | ◐ | ● | ◐ | ◐ | ○ | ◐ | ◐ | ◐ |
| canvas-datagrid | ◐ | ◐ | ◐ | ○ | ◐ | ◐ | ○ | ◐ | ● | ◐ |
| x-spreadsheet | ○ | ◐ | ◐ | ○ | ○ | ○ | ○ | ○ | ○ | ◐ |
| Google Docs and Sheets | ● | – | – | ◐ | – | – | – | – | – | – |
| PixiJS 8 | ◐ | ◐ | ◐ | ○ | ● | ● | ● | ◐ | ● | ○ |
| Quadratic, MIT era | ◐ | ● | ● | ○ | ○ | ○ | ◐ | ◐ | ◐ | – |
| Figma | ● | ● | ● | ● | – | – | ● | ● | – | – |
| AG Grid Community | ● | ◐ | ◐ | ● | ◐ | ◐ | ○ | ○ | ◐ | ○ |
| IronCalc | ◐ | ● | ● | ○ | ◐ | ◐ | ○ | ◐ | ● | ◐ |
| Grist | ◐ | ◐ | ◐ | ◐ | ○ | ○ | ○ | ○ | ◐ | – |
| HyperFormula | – | – | – | – | – | – | – | – | ○ | – |
| Univer | ● | ● | ● | ○ | ◐ | ○ | ◐ | ○ | ◐ | ○ |
| Seed (now) | ○ | ○ | ○ | ◐ | ◐ | ◐ | ○ | ◐ | – | – |

Three patterns stand out. First, **the strengths are spread across systems
that cannot be combined**: drawing proportional to the viewport (Glide,
Univer), text that overflows into its neighbours (Quadratic, IronCalc,
Univer), an accessible grid (Glide, AG Grid, Figma), and separability with
the means to draw all three uses (PixiJS, at a cost the later sections
measure) are each found somewhere, and never together. Second, **every grid component owns its focus and its keys**;
none expects a server to own the point, the mode and the draft, as Seed's
does. Third, **no canvas renderer reaches screen readers without a separate
layer of page elements**, and where one exists it was built deliberately,
late and at cost.


## Universals Across the Three Uses

The renditions show the parts of a drawable layer scattered across systems
built for one use each. Gathered, in Exact's sense of collection, they
suggest that what a sheet, a chart and a drawing share is narrower than
"one renderer": it is a space to draw in, and figures anchored in it.

Table: Candidate universals of a drawable layer, as each of the three uses would instantiate them.

| Universal | In a sheet | In a chart | In a drawing | Where the renditions show it |
|---|---|---|---|---|
| **Axis**: an ordered mapping between a coordinate in data and a position on screen, not necessarily uniform | Rows of varying height and columns of varying width | Bars by index, with sessions' gaps closed, and price on a linear or logarithmic scale | Uniform pixels of the image | IronCalc's runs searched by bisection (`axis.ts`); SEED-0012's requirement that a provider handle bars with gaps |
| **Viewport**: two axes, with panning, zoom, and conversion between data and screen | The visible window of the grid, zoomed whole | The visible bars, zoomed along time, with price scaled to fit | The visible part of the canvas, zoomed whole | pixi-viewport's conversions between world and screen; Quadratic's editor placed by the viewport's transform |
| **Anchored figure**: anchors in a space, geometry derived from them, and parameters | A selected range, two anchors in column and row; the fill handle | A trend line, retracement or channel (SEED-0012's figures) | A stroke, many anchors with times and pressures (SEED-0014's stroke event stream); a shape | SEED-0012's universals of anchors, derivations and families |
| **Handle and snap**: anchors dragged, and snapped to what the space offers | Snapping to cell edges | Snapping to a bar's open, high, low or close | Snapping to pixels, or to a grid | KLineChart's magnet (SEED-0012); Glide's and IronCalc's fill handles |
| **Layer and region**: drawing in layers, cached by region, marked dirty by change | Grid lines, cells, selection, headings | Series, figures, crosshair | The image, and the provisional stroke | Quadratic's layers and regions; Univer's buffered viewports; SEED-0014's incremental rendering |

What does not collect is as telling. Laying out text in cells — overflow,
clipping, number formats — belongs to the sheet; drawing candles, choosing
ticks and formatting axis labels belong to the chart's series; a brush's
profile and the effects of SEED-0014 belong to the drawing. These are
presets and series drawn *in* a space, not parts of the layer.

**SEED-O43, tentatively.** SEED-O43 asks whether the difference between
anchors in image pixels and anchors in time and price belongs to the space
a figure lives in or to the figure. The table suggests the space: an axis
supplies the coordinates, the viewport the conversion, and the space the
features to snap to, so that a figure is only anchors, derived geometry and
parameters. `define-chart-figure` would then be the chart's preset of a
general figure form, and a sheet's selected range and a drawing's stroke
would be figures in their own spaces. This is a candidate joint, not a
confirmed one.

**The evidence is uneven.** Of the three uses, only the chart has an ad hoc
version to learn from — dygraphs with the figures of `systems/abcd`
(SEED-0012#starting-point). The sheet's renderer and the drawing do not yet
exist. By Exact's rule that repetition reveals the joint, the table is a
hypothesis, and each universal should be built when it recurs: axes and the
viewport when the sheet's renderer is built, anchored figures and handles
when a second chart provider is, and strokes when drawing is.

**What carries over is the vocabulary.** Because a figure is geometry in
data space, evaluated in Lisp as well as drawn
(SEED-0012#one-description-many-uses), a provider outside the browser can
draw the same definitions: a terminal provider could render a retracement's
levels as Lexter's character graphics or tiles. For R8, the space and the
figure carry over; the renderer need not.


## A Drawable Layer as a Chart Provider

SEED-0012 states what a chart provider must do (SEED-0012#requirements).
Measured against those requirements, KLineChart, SEED-0012's first provider,
and a drawable layer on PixiJS differ in who writes what. KLineChart is read
at version 10.1.1 (commit `4a67cb9`, Apache-2.0, no runtime dependencies);
PixiJS and pixi-viewport at the revisions of their rendition.

Table: SEED-0012's requirements for a chart provider, as KLineChart meets them, as PixiJS and pixi-viewport give the means, and what Seed would write on PixiJS.

| Requirement | KLineChart 10.1.1 | PixiJS 8 with pixi-viewport | What Seed writes on PixiJS |
|---|---|---|---|
| Render series with axes, pan and zoom | Candles, or an area series; axes that can be registered and overridden, and several price axes; panning and zoom by gesture and by method (`zoomAtTimestamp`, `scrollToTimestamp`) | Drawing, and panning; zoom along one axis alone, by the `axis` option of the wheel and pinch plugins, with `keepAspectRatio` off in `ClampZoom` | Axes with ticks and labels; price rescaled to the visible bars; the crosshair |
| Convert between data and pixel coordinates | `convertToPixel` and `convertFromPixel`, by timestamp, bar index and value; the public methods snap to whole bars, and positions within a bar use helpers the package does not export | Conversion between the viewport's world and the screen | The axes that map data to the world: bars by index, price by scale |
| Draw a figure's geometry | A template's `createPointFigures` receives the points as pixels and returns lines, polygons, circles, arcs, rectangles, text and paths; `registerFigure` adds kinds | `Graphics` paths, lines and shapes; `BitmapText` | The geometry language's client side, as on any provider (SEED-O31) |
| Handles, movement and snapping for anchors, reporting new anchors at the end of an edit | Built in: point handles, dragging of points and of the whole overlay, weak and strong magnets to the bars' prices; `onDrawEnd` and `onPressedMoveEnd` report points as timestamp, bar index and value | Pointer events and hit areas | Handles, dragging and snapping, once, over anchors in any space |
| Draw candles | Built in; since 10.1.0 a callback can colour each bar | Rectangles and lines in `Graphics` | The candle series, batched |
| Handle bar data with gaps directly | The time axis is indexed by bar, so sessions' gaps take no space | — | The bar axis |

On KLineChart, Seed writes only what SEED-0012 planned: the translation of
`define-chart-figure` into overlay templates, or an interpreter of figures
on the client. On PixiJS, Seed writes the chart itself — axes, ticks,
labels, rescaling, the crosshair, candles, handles and snapping. KLineChart's
own 240 KB of minified code is an upper bound on that work, since it also
holds indicators and overlays Seed would not need. The table
divides that work in two. Axes, the conversion between data and screen,
and handles with snapping are the universals of the previous section,
which a sheet on PixiJS would need as well. Ticks, labels, rescaling, the
crosshair and candles are the chart's own series. A chart provider on
PixiJS is therefore cheap only after a sheet on PixiJS has built the
universals; before that, it is the whole of a chart library.

Three of KLineChart's properties bear on Seed's client as well. Its hotkeys
are handled by a `keydown` listener on the whole document, which would
compete with Seed's generic binder (SEED-D59), as the grid components'
listeners do (R6). It renders no ARIA (R4). And its overlays are the means
for the linked chart and markup of S4 and S5: it reports clicks on bars and
the crosshair's position by timestamp, can colour chosen bars, and, since
10.0.0, has a built-in `brush` overlay that records a freehand stroke as
points in time and price.


## The Expedient Stack: KLineChart, with Atrament for Drawing

Beside a single drawable layer stands the stack SEED-0012 already points
to: KLineChart for the chart, its overlays for figures and markup, and
Atrament, which Seed already has as an npm interface, for the drawing
canvas of SEED-0014. This section walks that stack through the tasks that
concern a chart. Atrament is read at commit `854c4c5` (MIT), with its
published 4.6.0 and 5.1.0.

**S4 — A linked chart: partial, with one overlay to write.** From the sheet
to the chart, the server sends the timestamps of the selected rows; a
callback on the bars' style, added in 10.1.0, colours those bars, or an
overlay of two points spans their time range, and `scrollToTimestamp`
brings them into view. From the chart to the sheet, the actions
`onCandleBarClick` and `onCrosshairChange`, to which `subscribeAction`
subscribes, report a bar's timestamp and index, which the client reports to
the server. KLineChart has no means of selecting a range of candles; a
custom overlay of two points, whose `onDrawEnd` reports both ends as
timestamps, would supply it (inferred from the overlay API, not tried).

**S5 — Markup: strong, with KLineChart's brush alone.** The built-in
`brush` overlay (`src/extension/overlay/brush.ts`) draws continuously while
the pointer is pressed and keeps each point as a timestamp and a value,
with positions between bars kept by interpolation. Its points go to the
server when drawing ends, and on reload the stroke is recreated from them
with `createOverlay`; after panning and zooming, the chart redraws it from
its timestamps, so the stroke stays anchored in time and price. A stroke so
kept is a figure of many anchors, as the universals above would have it.
Its limits:

- the stroke is drawn as one line of constant width through the raw
  points, with no smoothing and no pressure;
- nothing thins the points, overriding an overlay compares old and new
  points as serialised text, and hit-testing walks every segment, so many
  long strokes may be slow (not measured);
- KLineChart listens to mouse and touch events, not pointer events, so a
  pen's pressure does not reach it;
- by the arithmetic of its conversion between bar indices and pixels, the
  stroke may be drawn half a bar to the right of where the pointer was
  (inferred from the code, not observed).

The first of these limits has a known remedy outside KLineChart: a library
such as perfect-freehand (MIT, from general knowledge; not checked) turns
points, with pressure where it is recorded, into the outline of a stroke of
varying width, which any renderer can fill — KLineChart's `path` figure or
PixiJS's `Graphics` alike.

**S6 — Read it without sight: weak.** Nothing in the chart reaches a screen
reader; its bars, figures and strokes would need an accessible layer of
Seed's own, as the sheet does (inferred from the absence of ARIA).

**Atrament over the chart: weak.** Capturing the stroke with Atrament on a
canvas laid over the chart, and redrawing it as an overlay, would gain
little and cost three things. KLineChart's public `convertFromPixel` snaps
positions to whole bars, which breaks a freehand shape, and positions
between bars need helpers the package does not export. Atrament's disabled
mode still receives and cancels pointer events, so its canvas must be set
to `pointer-events: none` whenever the chart should take input, and the
chart cannot be panned or zoomed while drawing. And Atrament's smoothing
and variable width are lost when the stroke is redrawn as a polyline.

**Atrament on the drawing canvas.** Atrament's place is SEED-0014's canvas,
where it draws the provisional stroke and records the stroke event stream.
There, its version matters. Seed's interface pins `^4.6.0`, which a caret
keeps below 5; 4.6.0 uses a pen's pressure to draw but does not record it.
Atrament 5.1.0 records pressure with each segment, with breaking changes
from 4.x, such as modes named by strings rather than symbols. Its main
module is smaller, about 2.6 KB compressed against 5.8 KB, measured
locally, though not like for like: 4.6.0's module includes the worker for
filling, which 5.1.0 ships as a separate file. Neither version handles a
transform or zoom: points are recorded in the canvas's own pixels, and
resizing the canvas clears it.

**The criteria that apply.** R1–R3 concern grids and do not apply.

- **R4 — Accessibility: weak.** KLineChart renders no ARIA; its container
  takes focus, and nothing more.
- **R6 — Fit with Seed's client: partial.** Methods and actions let the
  server drive the chart and hear from it; its hotkeys are handled by a
  `keydown` listener on the whole document, which would compete with Seed's
  binder (SEED-D59).
- **R7 — One stack: partial.** The chart and its markup share one stack;
  the sheet and the drawing canvas do not.
- **R9 — Licence and maintenance: strong.** KLineChart is Apache-2.0, with
  six releases since July 2026; Atrament is MIT, and quieter.
- **R10 — Weight: strong.** KLineChart is about 61 KB compressed, measured
  locally, with no runtime dependencies; Atrament 5.1.0's main module about
  2.6 KB, with its worker for filling beside it.

**Steal:** Figures and strokes kept as points in time and value, redrawn by
the chart. Actions that report bars by timestamp.

**Reject:** Atrament laid over the chart for markup. Hotkeys on the whole
document.


## Native and Terminal Media

Seed's tables of keys already reach beyond the browser (SEED-D59), and
SEED-0017 describes a terminal medium (SEED-0017's section "A terminal").
Lexter, a GPU terminal emulator in Common Lisp under the 3-clause BSD
licence, gives that medium two possible forms.

### Seed as a host program

Seed could write its interface as a byte stream to any terminal, with
Lexter as the richest of them. LEXTER-0019 sets a native side channel, for
programs in Lexter's own image, apart from the in-band channel of escape
sequences (LEXTER-0019#two-channels), and sorts the in-band means by tier:
existing standards — palettes by OSC, 24-bit colour, box-drawing, block,
sextant and octant characters, and overprinting
(LEXTER-0019#tier-0-what-existing-standards-already-carry); thin extensions
for detection and palettes; and candidate Lexter sequences for swatches,
layers and masks, and tile sets a host loads. Its measure of degradation
leads it to a rule for the protocol's design: prefer encodings made of
characters, as kitty's Unicode placeholders are
(LEXTER-0019#degradation-in-other-terminals-and-under-multiplexers). Its
limits are severe: under tmux, little beyond characters, known SGR
attributes and palettes survives, and only programs written for Lexter
reach its own tiers (LEXTER-0019#honest-limits). LEXTER-0019 has no tier
for pixel images: a chart sent to Lexter in-band would be tiles or
characters.

Other terminals offer pixels. kitty's graphics protocol places images sent
as RGB, RGBA or PNG at a cell with pixel offsets, under or over the text by
a z-index, and through Unicode placeholders that survive tmux; it is
implemented by Ghostty, Konsole, WezTerm, iTerm2, xterm.js and others.
Notcurses (Apache-2.0) draws bitmaps through Sixel, kitty and the Linux
framebuffer, degrading through octants, sextants and half blocks, on
z-ordered planes. Among terminal programs for tables, VisiData (GPLv3) draws
through curses, plots on a canvas of braille characters, and moves long work
over millions of rows into threads; sc-im (4-clause BSD), a spreadsheet in
ncurses with keys in the manner of vi, draws plots through gnuplot rather
than in the terminal. A sheet in a terminal is therefore well trodden; a
chart and strokes in one are pixels where the terminal allows and character
graphics where it does not.

### Lexter in Seed's image

Seed could instead load Lexter into its own image and draw through a
function pane, in a window whose compositor Lexter runs, with no browser.
A function pane (`src/panes/function-pane.lisp` in Lexter) is made with a
render function of the pane and a surface, key and character handlers, and
state; it is redrawn only when marked dirty, and its surface is then
composed into the window. The surface takes characters, glyphs, cells
and tiles, with colour chosen through swatches. Mouse input reaches panes
in cells, not pixels, and a function pane does not yet handle it. The
`lexter/panes` system brings the terminal stack with it, and GLFW must run
on the main thread.

The cell model sets what can be drawn. Tiles are a glyph format: two
cell-sized tiles of sixteen colours in a cell, so that a larger picture is
an array of tiles in neighbouring cells (LEXTER-D91). Overlays, built as
48-byte instances (LEXTER-D150), are placed in cells or in pixels, as
LEXTER-0028 records of its building, so a glyph can sit between cells, but
it is still a glyph. Pixel images in the grid are an open question
(LEXTER-O53). The CPU renderer draws grids and overlays into an image
without OpenGL (LEXTER-0031, LEXTER-D111), which would let a server render
snapshots. A sheet fits Lexter natively; a candlestick chart would be
rasterised into tiles, and a freehand stroke would be entered at cell
resolution, until Lexter's panes take pixels.

### What carries over from the browser

The browser's WebGPU has native implementations, wgpu-native (Rust, MIT or
Apache-2.0) and Dawn, behind the shared C header `webgpu.h`; cl-webgpu, a
Common Lisp binding to it, is a work in progress. WGSL shaders written for
the browser should run there unchanged (general knowledge). Canvas 2D's
native counterpart is Skia, which backs Chrome's canvas and runs in the
browser as CanvasKit, but Skia's upstream C API has been removed, and no
Common Lisp binding was found (not confirmed). So a renderer written on
WebGPU in the browser has a native route from Lisp, while one written on
Canvas 2D has a native counterpart in principle but no ready path. This
bears on SEED-O37, whether Seed should have a native mode that owns its
window.


## Synthesis

The recommendations below, notably the order in which a drawable layer is
reached, its stopping rule, and the upgrade of Atrament, are decisions in
waiting. This evaluation recommends them; a future Plan, not yet named,
would record them as decision records.

### What Seed should adopt

**Cost that follows the viewport.** Row and column positions as runs,
searched by bisection (IronCalc's `axis.ts`); cells found by arithmetic, not
by a scene's hit-testing (Glide, Quadratic); cached regions built lazily,
only near the viewport — Quadratic's quadrants and hashes, without building
the whole sheet in advance — with blitting on scroll and damage sets where
the renderer is immediate (Glide).

**Text as cells need it.** MSDF bitmap fonts on a GPU renderer (Quadratic,
PixiJS's `BitmapText`), with clipping that leaves out glyphs beyond the
edge, and overflow into empty neighbours by alignment, including from cells
just beyond the view (Quadratic, IronCalc). For Seed, which cells are empty
is the server's knowledge: the server can send each visible cell's overflow
span with its text, and the client only draws.

**Editing through a native input placed by the viewport's transform**
(Quadratic, canvas-datagrid). For Seed this is the field's edit mode that
already exists (SEED-D39), with its native inputs and CodeMirror, laid over
the cell.

**An accessible layer of page elements, kept in step with the point.**
Glide's off-screen grid of the visible rows and Figma's mirror DOM show the
shape. In Seed, that layer is the server's rendering: the visible window of
the sheet rendered as an ARIA grid, with the projection's roving `tabindex`
and live region (SEED-D73), while the canvas draws the same window as
pixels. The trial with screen readers that SEED-O60 calls for applies to it.

**One drawable layer, reached in order.** PixiJS 8 is the only candidate
that is separable, framework-free and able to draw the grid, the candles
and the strokes in one scene, over WebGL, WebGPU or Canvas 2D. But a layer
built for three uses before two of them exist would generalise from one
instance, and a chart on it would mean writing a chart library first (see
"A Drawable Layer as a Chart Provider"). By Exact's rules that the ad hoc
version comes first and that repetition reveals the joint, the layer is
reached in four steps, each built because it is needed:

1. **The figure vocabulary and the KLineChart provider**, as SEED-0012 plans
   (its steps C1–C4), with KLineChart's `brush` overlay for markup on the
   chart. This is the shortest path to charting for test users, and it
   gives the vocabulary its first instance.
2. **A sheet renderer of Seed's own on PixiJS**, built because no grid
   examined fits Seed's client, and building the universals of axis,
   viewport, anchored figure and handle as it goes. It may begin before
   the KLineChart provider is in users' hands, though that provider is
   likely to come first and to have some test use before the sheet becomes
   the focus.
3. **A chart provider on PixiJS**, behind the same provider interface, as
   the second-instance test of the figure vocabulary: the same
   `define-chart-figure` forms, with no figure-specific code in the
   adapter, and the cost reduced to the chart's own series because the
   universals already exist.
4. **The drawing canvas of SEED-0014 on the same layer**, with strokes as
   figures of many anchors, which is where SEED-O43 is answered.

**The stopping rule.** If at the third step a provider on PixiJS would only
redo what KLineChart does, without gain for the sheet or the drawing, stop
at what is genuinely shared — the axes, the viewport and the figure form —
and keep KLineChart for candles. The figure vocabulary loses nothing
either way, which is the point of the joint.

**Atrament 5 for the drawing canvas.** Seed's interface should move from
Atrament 4.6.0, which it holds only because there has been no occasion to
upgrade, to 5.1.0 or later, which records a pen's pressure with each
segment of a stroke, as the stroke event stream of SEED-0014 needs
(SEED-O42), and whose main module is smaller. The upgrade has breaking
changes, such as modes named by strings, and nothing in Seed calls Atrament
yet, so now is the cheapest time to make it. For Atrament, this answers
SEED-O77's question whether the placeholder npm interfaces should stay:
it should, upgraded, as the drawing canvas's means of input.

### What Seed should keep as its own

- **The data model and the engine.** Every integrated system examined would
  have to be bypassed to use its renderer; IronCalc's narrow interface
  between canvas and model is the pattern to follow, not its engine.
- **State on the server.** Selection, the point, drafts and the mode stack
  reach the renderer as data and leave it as reported state (SEED-D34,
  SEED-D69). No grid component examined works this way; Seed's renderer
  should be written to.
- **Keys from Seed's tables.** No component's own key bindings; the generic
  binder of SEED-D59 drives the grid as it drives forms.

### Questions for a Plan

- **Substrate.** The order above puts the sheet on PixiJS 8. A grid on
  Canvas 2D would be lighter, but would serve neither the chart's second
  provider nor the drawing, and has no ready native route. Whether the
  chart later moves to the same layer is the third step's test, and bears
  on SEED-O29.
- **The figure vocabulary's client side.** Interpreting figures on the
  client keeps the vocabulary independent of KLineChart's templates, which
  receive their points as pixels; compiling into those templates is faster
  but invites the vocabulary to take KLineChart's shape (SEED-O31).
- **The brush's fidelity.** Whether KLineChart's `brush` draws strokes half
  a bar from the pointer, as its arithmetic suggests, should be tested in a
  browser before markup relies on it; and whether strokes need thinning
  before they are stored.
- **Selecting a range of candles.** A custom overlay of two points, for the
  linked chart of S4, which KLineChart does not provide.
- **Keys on the chart.** KLineChart's hotkeys listen on the whole document;
  whether they can be turned off, and the chart driven by Seed's binder
  through its methods (SEED-D59).
- **Where layout is computed.** How much of overflow, formats and column
  widths the server sends, and how much the client measures; text width
  depends on the font the client has.
- **Regions and caching.** The size of the regions, when they are built and
  dropped, and how a change on the server marks them dirty.
- **The accessible window.** Rendering the visible rows as an ARIA grid
  through htmx as the point moves, and how a screen reader's browse mode
  meets it (SEED-O60).
- **The terminal.** Lexter in Seed's image, through a function pane, as the
  first medium beyond the browser, with VT output as the fallback for other
  terminals; and whether Lexter's panes should take pixels, for charts and
  strokes (LEXTER-O53).
- **Replacing canvas-datagrid.** Until a renderer of Seed's own exists,
  canvas-datagrid 0.26.0 or later removes the `eval` that 0.4.6 calls.

### Where Seed is not competing

Seed will not write a text layout engine, as Figma did, or match Univer's
breadth of document and slide rendering, or set aside a capable chart
library before a layer of its own has earned the place. Its claim is
narrower: that a sheet, a chart and a drawing described once on the server,
as figures in their spaces, can in time be drawn by one small renderer, in
the browser and beyond it, with the server owning what the user is doing.


## Appendix — Source Map

Table: Where the evidence for each rendition comes from, and its standing. "Not confirmed" claims rest on general knowledge or third-party sources and were not checked against primary ones.

| Rendition | Code read, at the revision cited | Documentation and posts | Not confirmed |
|---|---|---|---|
| Glide Data Grid | Rendering walk, blit, damage, accessibility tree, editor overlay, cell callbacks | README; npm and Bundlephobia | A build without React |
| canvas-datagrid | Drawing of rows, hit-testing, editor inputs, custom element, events | Documentation on large arrays and drawing on the canvas; CHANGELOG | — |
| x-spreadsheet | View range, drawing, selector, editor, data proxy | README; npm | — |
| Google Docs and Sheets | — | Workspace Updates (2018, 2021); WebAIM (2021); Docs Editors Help | That Sheets draws its grid with canvas (community observation); how its accessible layer is built |
| PixiJS 8 | Renderer detection, culling, cache as texture, text kinds, accessibility system, DOM container | Release notes; npm and Bundlephobia | The size of a grid's subset |
| Quadratic, MIT era | `src/gridGL` at both commits; `wasm_bindings` and render types at `e185217e9`; `LICENSE` and `LICENSE_SHORT` | — | Memory and build time for 100,000 rows (arithmetic only) |
| Figma | — | Figma blog (2015, 2017, 2025, 2026); Evan Wallace's site | That Figma draws text with Skia (third-party; not used) |
| AG Grid Community | Viewport services, row buffer, ARIA roles, editors, licence files; AG Charts' series | AG Grid documentation in the repository; npm and Bundlephobia | — |
| IronCalc | `WorksheetCanvas`, `axis.ts`, overflow, model calls; TironCalc's manifest | Documentation on the desktop app; npm and Bundlephobia | A public desktop repository |
| Grist | `GridView.ts`, `koDomScrolly.js`, the announcer | README on enterprise features | — |
| HyperFormula | Engine sources, `hyperformula-ui`, `LICENSE.txt`, CHANGELOG | Handsontable README and 2019 announcement | — |
| Univer | `engine-render` scene, viewports, sheet skeleton, tests, plugin service | README on commercial plugins | When slides became commercial |
| Seed | `modulate2/modulate2.lisp`, `generate/generate.lisp`, `maple.lisp` at `f55abca` | SEED-0012, SEED-0013, SEED-0014, SEED-0017, SEED-0019, SEED-0020 | — |
| Universals across the three uses | The renditions above | Exact; SEED-0012's universals; SEED-0014's strokes and incremental rendering | The universals as a whole: a hypothesis, by the section's own account |
| A drawable layer as a chart provider | KLineChart at `4a67cb9`: the overlay template, figure kinds, conversion between data and pixels, the store's helpers, actions, hotkeys, the candle bar's style; pixi-viewport's wheel, pinch and zoom clamp | SEED-0012's provider requirements; KLineChart's documentation and changelog in its repository; npm | — |
| The expedient stack | KLineChart's `brush` overlay and its drawing mode; Atrament at `854c4c5` and its published 4.6.0 and 5.1.0: recording, pointer handling, modes | Atrament's README and changelog; SEED-0014's strokes | The brush's half-bar offset; touch and pen input to the brush; speed with many long strokes; selecting a range of candles by a custom overlay |
| Native and terminal media | Lexter at `ab71fd8`: function pane, pane protocol, surface; VisiData, sc-im, Notcurses, wgpu-native | LEXTER-0016, LEXTER-0019, LEXTER-0028, LEXTER-0031; kitty documentation; cl-webgpu; SkiaSharp discussion | Dawn's `webgpu.h`; WGSL unchanged natively; no Common Lisp Skia binding |
