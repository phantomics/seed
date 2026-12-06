---
id:            SEED-DRAFT-wikidemo
title:         "A Simple Wiki Demo: Development Plan"
genre:         Plan
scope:         project
project:       Seed
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0011
  - SEED-0015
  - SEED-0016
  - SEED-0017
  - SEED-0009
  - SEED-0003
  - SEED-0004
cites:
  - title:     "Classic's wiki preset and its Wiki Preset Guide (CLASSIC-0021)"
    locator:   "~/src/lisp/classic/mod/classic.models.common/wiki.lisp and doc/wiki/Guide.Wiki.md, at 807640b"
    external:  true
  - title:     "classic.composer's wiki demo and composition protocol"
    locator:   "~/src/lisp/classic.composer/examples/wiki-demo.lisp and src/protocol.lisp, at e6f77a0"
    external:  true
  - title:     "Lexis's Markdown reader and HTML renderer"
    locator:   "~/src/lisp/lexis/mod/markdown/ (markdown->lexis) and mod/html/ (render-html-tree), with doc/Ref.Markdown.md, at 31dd926"
    external:  true
  - title:     "MediaWiki: red links and Special:WhatLinksHere"
    locator:   "https://www.mediawiki.org/wiki/Help:Links and https://www.mediawiki.org/wiki/Help:What_links_here (consulted December 2026)"
    external:  true
  - title:     "ikiwiki: a wiki compiler"
    locator:   "https://ikiwiki.info/ (consulted December 2026)"
    external:  true
  - title:     "Obsidian's internal links, and Wiki.js's Markdown editor"
    locator:   "https://help.obsidian.md/links and https://docs.requarks.io/editors/markdown (consulted December 2026)"
    external:  true
decisions:
  - SEED-DRAFT-wikidemo-D1
  - SEED-DRAFT-wikidemo-D2
  - SEED-DRAFT-wikidemo-D3
  - SEED-DRAFT-wikidemo-D4
  - SEED-DRAFT-wikidemo-D5
  - SEED-DRAFT-wikidemo-D6
  - SEED-DRAFT-wikidemo-D7
  - SEED-DRAFT-wikidemo-D8
  - SEED-DRAFT-wikidemo-D9
  - SEED-DRAFT-wikidemo-D10
open-questions:
  - SEED-DRAFT-wikidemo-O1
  - SEED-DRAFT-wikidemo-O2
  - SEED-DRAFT-wikidemo-O3
  - SEED-DRAFT-wikidemo-O4
  - SEED-DRAFT-wikidemo-O5
---

# A Simple Wiki Demo: Development Plan

This plan adds a second demonstration to Seed's demo portal beside the
blog authoring of SEED-0015: a small wiki, whose pages are written in
Markdown with `[[links]]` in Seed's authoring interface and read by
visitors as published web pages that link to each other. It takes up the
Survey's increment D (SEED-0011, "The wiki views") in a reduced form, and
comes before SEED-0015's step 9, sorting, which the wiki does not need.
Most of what a wiki needs already exists outside Seed: Classic's wiki
preset keeps the pages and their link graph, Lexis reads Markdown with
wiki links and renders HTML, and classic.composer composes a page by a
theme. Seed's work is the authoring branch, publishing, and a way to serve
public pages, which it does not yet have.

## Problem

Seed's portal serves one thing: its own interface, through `POST
/render/` and `POST /contact/`
(`seed.contact.http/contact.http.lisp:http-contact-service-start@028c690`),
behind the portal's login, which its `:view` branch checks before it
renders anything (`portals/portal.demo1/seed.lisp@028c690`, the branch's
call to `authorize`); every other path is served as a static file
(`seed.contact.http/contact.http.lisp:match-static-path@028c690`).
Nothing Seed builds can be visited as a page of its own. A wiki is the
natural first case: its pages are published content, read by people who
are not authoring, and they link to each other by address.

### Starting point: Classic

Classic's wiki preset (CLASSIC-0021) is complete enough for the demo:

- `make-wiki` creates an imprint like the blog's, with its own in-memory
  store, the editorial workflow, its roles, and a theme holding the wiki's
  lenses.
- A `wiki-page` is an article — a title and a Markdown body — with an
  **anchor**, by which `create-page`, `edit-page`, `publish-page` and
  `find-page` address it, ignoring case. The anchor is the title unless
  given, and does not change when the title does.
- `[[Target]]` and `[[Target|Display]]` name pages by anchor. Creating and
  editing a page records its links, its backlinks and its broken links,
  and heals the broken links of others when a page they name appears.
- Pages are drafts until published; publishing needs the editor role.

Its rough edges: the page functions print to standard output; the helpers
a renderer needs — `find-page-by-anchor`, `all-wiki-pages` — are not
exported; a page cannot be renamed, and a published page cannot be
deleted; Classic reads links from the raw text, while the renderer reads
them through the Markdown grammar, so the two can differ, as for a
`[[link]]` inside a code block; and a page's URI is minted under
`wiki-pages/`, not the `pages/` its methods intend, because the class's
method is never reached.

### Starting point: Lexis and classic.composer

The Survey's limits on Lexis (SEED-0011, "Honest Limits", items 4 and 5)
no longer hold. Lexis now reads Markdown, through 3bmd, into Lexis forms
(`lexis.markdown:markdown->lexis`), with tables, definition lists and wiki
links, target first; a wiki link becomes whatever a resolver the caller
gives returns. Raw HTML in the text is escaped by default, and links whose
schemes are not allowed, such as `javascript:`, lose their target.
`lexis.html` renders Lexis forms as a Spinneret tree or an HTML string.
The reader never calls `cl:read`: it parses text, so the hardened reading
SEED-O24 asks for concerns raw Lexis bodies, which the wiki does not have.

classic.composer composes a page as a Lexis document, by the theme of the
publication, reading Markdown bodies through Lexis; a branch supplies the
reader's options, its wiki-link resolver among them, through the generic
`markdown-options`, and a page's address through `entity-href`. Its wiki
demo renders an index and interlinked pages to static files, with broken
links marked and backlinks listed — the demo this plan builds, without a
server.

### Starting point: Seed

The CMS of SEED-0015 gives the authoring side: forms that are collections
of fields, drafts kept by the server, Markdown in CodeMirror, list fields,
the Classic→fx bridge, and keyboard navigation. Its articles are
addressed by Classic's list index
(`systems/demo.access/seed.lisp:cms-article@028c690`); wiki pages are
addressed by anchor, which avoids the index's faults (SEED-O51). Seed has
no way to render a hyperlink: its stops are fields and controls
(`modulate2/modulate2.lisp:+stop-modalities+@028c690`).

## Goals

- **Author pages:** a Wiki tab in the demo portal, listing pages with
  their state, and creating and editing a page's title and Markdown body,
  by keyboard as well as by pointer.
- **Publish pages:** a Publish control, so that visitors see only what an
  editor has published.
- **Visit pages:** an index of published pages and a page for each, at
  addresses of their own, outside the portal and its login, whose
  `[[links]]` lead to each other.
- **See the link graph:** on each page, the published pages that link to
  it; links to pages that do not exist, or are not published, marked as
  such.
- **Cross between them:** from a page's edit view to its public page, and
  from the portal to the public index.
- **A general way out:** public pages served through a mechanism any
  system can use, of which the wiki is the first user.

## Settled Decisions

### SEED-DRAFT-wikidemo-D1 — The wiki has an imprint of its own

**Status:** Proposed
**Context:** Classic's page functions need only an imprint with the
editorial workflow, so pages could live in the blog's imprint. But
`create-page` adds each page to the imprint's container, and
`get-articles` does not filter by type: pages would appear in the CMS's
article list and shift the indices by which the CMS addresses articles.
**Decision:** `demo.access` creates a wiki with `make-wiki`, beside the
blog, with its own in-memory store and theme, and an account with the
editor role, which can both write and publish. A few sample pages, some
published and linking to each other, are created when the system loads,
so that the demo has something to show after every restart.
**Alternatives:**
- Pages in the blog's imprint — rejected: they would corrupt the CMS's
  list and its indices.
- An empty wiki — rejected: the store is in memory, and a demo that must
  be rebuilt by hand after each restart shows little.

### SEED-DRAFT-wikidemo-D2 — Authoring is a branch of its own, keyed by anchor

**Status:** Proposed
**Context:** The CMS's views — a list, and one form for create and edit
(SEED-D30) — fit wiki pages, but its actions address articles by index,
and its form carries a metadata panel that pages do not have.
**Decision:** A `:wiki` branch in `demo.access`, shown in a third tab of
the portal, with the CMS's shape: a list of pages, each row showing its
title and state, with an edit control; a create view and an edit view
sharing one form of a required title and a Markdown body. The form's
record is the page's anchor, or `:new`; actions name pages by anchor. The
anchor is the title at creation, shown and not editable afterwards, since
Classic does not rename pages. The CMS's helpers are shared where they are
the same, rather than copied, and nothing in the CMS changes otherwise.
**Alternatives:**
- One branch for articles and pages — rejected: the two are addressed
  differently, and their forms differ.
- An editable anchor — rejected: Classic keeps a page's anchor for life,
  and its links name it.

### SEED-DRAFT-wikidemo-D3 — Pages are composed by classic.composer; Seed renders their content on demand

**Status:** Proposed
**Context:** A public page could be rendered by Seed, as a read-only
manifestation, or by Classic's own publishing path: classic.composer
composing it by the wiki's theme, and Lexis rendering the result. The
composer's `compose-page` returns a whole document, the theme's frame
included, while Seed's public face needs a frame of its own around
content — so that composing the whole page and framing it again would
give two frames. Pages served by Seed and pages meant to be distributed
on their own, from a content delivery network or any static host, differ
in what they need: the first are rendered when asked for, inside Seed's
frame; the second must be whole and durable.
**Decision:**

- **Composed by classic.composer.** The page's content — its body, read
  from Markdown with the wiki's links resolved, and its backlinks — is
  composed by classic.composer, through its content tiers rather than its
  frame, and rendered by `lexis.html` as a fragment, a Spinneret tree.
  Seed supplies the composer's hooks for wiki pages: the wiki-link
  resolver, through `markdown-options`, and each page's address, through
  `entity-href`.
- **Rendered on demand inside Seed's frame.** For pages viewed through
  Seed, the public face renders the fragment when a page is requested,
  and places it in a page frame of Seed's own: the document's head, a
  stylesheet, and a header linking to the index. This is the demo's only
  rendering.
- **Whole pages, stored, later.** For durable content, distributed apart
  from Seed, the composer would render each published page whole, by the
  theme's frame, and the result be stored, renewed when a page or a page
  it links to changes. It is outside this plan (Scope and Non-Goals), and
  this decision leaves it open: the two renderings share the composition,
  and differ in the encoding the caller asks for, as SEED-0009's stage
  model has it.
- **Dependencies.** The demo comes to depend on `classic.composer`,
  `lexis.markdown` and `lexis.html`.

The page's place in the composer's interface — which of its tiers to call
for the content without the frame — is settled when the public face is
built (Roadmap, W3).
**Alternatives:**
- Rendering by `modulate2` — deferred (SEED-DRAFT-wikidemo-O2): Seed
  would take on publication layout, which Classic's themes already
  describe.
- The whole composed page, inside Seed's frame — rejected: two frames.
- The whole composed page alone, with the stylesheet added to the theme
  — rejected for Seed's own viewing: the theme's frame is Classic's, and
  Seed's pages need their own header and links; kept for stored pages.
- Static files only, written on publish — rejected as the only rendering:
  they go stale without their own bookkeeping for edits, unpublishing and
  links that heal; stored whole pages, later, take this role with that
  bookkeeping.

### SEED-DRAFT-wikidemo-D4 — The portal serves declared public prefixes, each mapped to a system's branch

**Status:** Proposed
**Context:** The portal's HTTP service routes everything through a
session and the portal's own interface, and serves every other path as a
static file. Public pages need a route that takes a path, has no session
and no login, and answers a whole HTML document or not-found. The route
could be written for the wiki alone, or once for any system.
**Decision:** `seed.contact.http` gains a public `GET` route under URL
prefixes the portal declares, each mapped to a system and the branch that
serves its public face — for the demo, `/wiki/` to `demo.access`'s wiki.
The declared prefixes are excluded from static serving, as `/contact/` and
`/render/` are, so that the route sees their requests. The branch
receives the rest of the path, with no session, and answers a document or
nothing, which becomes a 404. Only declared prefixes are served, so that
no other branch is reachable from outside the portal. A public face only
reads: in SEED-0009's terms, its operations are of the `safe` effect
class. Whether systems should also declare faces of their own, for the
portal to mount, is SEED-DRAFT-wikidemo-O1.
**Alternatives:**
- A route for the wiki alone — rejected in planning: quicker, but the blog
  will want the same.
- A fixed scheme, such as `/pub/<system>/<branch>/…`, serving any branch
  — rejected: it exposes every branch, and its addresses are poor.

### SEED-DRAFT-wikidemo-D5 — A page's address is its slug, unique in the wiki

**Status:** Proposed
**Context:** Pages are named by anchors, which ignore case and may hold
spaces and punctuation; addresses need a plain form. Lexis's slug rule
keeps letters and digits, makes spaces hyphens and drops the rest, so two
anchors can share a slug — "C++" and "C" are both `c`.
**Decision:** A page's address is `/wiki/` and the slug of its anchor, by
the demo's own slug function — lowercase letters and digits, with runs of
other characters made single hyphens — used both for addresses and by
the wiki-link resolver, so that the two agree; non-ASCII letters are kept
and percent-encoded in hrefs. Creating a page whose anchor's slug is
empty, as for an anchor made only of punctuation such as "++", or is
another page's slug, is refused with an error on the title field, so that
every page has an address and a slug names one page. The index is
`/wiki/`.
**Alternatives:**
- Anchors in addresses, percent-encoded — rejected: addresses with
  encoded punctuation are poor, and case would distinguish addresses that
  name one page.
- Classic's URIs in addresses — rejected: they are minted with a random
  part, and under the wrong prefix today.

### SEED-DRAFT-wikidemo-D6 — Visitors see published pages only

**Status:** Proposed
**Context:** Classic's composer lists drafts with published pages, and
the composer demo's resolver links to unpublished pages. A wiki whose
drafts can be read by address has no publishing.
**Decision:** The public face serves only published pages: a draft's
address is not found; the index lists published pages; a link to an
unpublished page is marked as missing, as a link to a page that does not
exist is; and a page's backlinks list only published pages. In the
authoring branch, the list shows each page's state, and the edit view of
a draft has a Publish control, performed with the editor account. Edits
to a published page are published as they are saved, since Classic keeps
no unpublished revision of a published page (SEED-DRAFT-wikidemo-O4). A
published page cannot be withdrawn: Classic's wiki has no function to
archive a page, and its workflow deletes only drafts and archived pages.
**Alternatives:** Every page visible, publishing later — rejected in
planning: publishing is small, and without it the demo shows no workflow.

### SEED-DRAFT-wikidemo-D7 — Links to missing pages are marked in the page

**Status:** Proposed
**Context:** A wiki shows a link to a page that does not exist
differently, as MediaWiki's red links do. Lexis's renderer drops the
`:class` of the forms it renders, and its link renders only an `href` and
a title, so a resolver cannot mark a link through either.
**Decision:** The resolver returns, for a missing or unpublished page, an
HTML passthrough holding a `span` with the class `wiki-missing` and the
link's text, which Spinneret escapes, styled by the public face's
stylesheet and titled "This page is not available", which holds for a
page not yet written and for a draft alike. The broken links of
each page are also shown in its edit view, from Classic's records, and
marked in the page list. Lexis keeping the classes of rendered forms is
suggested to the Lexis project.
**Alternatives:**
- A tag of the demo's own, registered with Lexis, with a renderer method
  — rejected for now: it registers a tag in Lexis globally from an
  application.
- An emphasis — rejected: it cannot be told from emphasis in the text.

### SEED-DRAFT-wikidemo-D8 — A hyperlink is an atom whose BY is `:linking`

**Status:** Proposed
**Context:** The edit view links to the page's public address, and the
portal to the public index. `modulate2` renders no hyperlinks: an
`:activating` control posts an action, and an observed value is not a
stop.
**Decision:** `modulate2` gains the modality `:linking` on the BY axis of
the IS/AS/BY grammar (SEED-0003, SEED-D13), as the provisioning
modalities were added to it (SEED-0004, SEED-D22): an atom whose value is
an address, rendered on the web as an `a` element with that `href`,
opening in a new tab, and labelled by its `:label`. It is a stop in the
navigation projection (SEED-D38), and Enter on it follows it, as the
client's `engage` operation already does for anchors (SEED-0017,
SEED-D69). Addresses are limited to paths and `http` and `https` URLs.
**Alternatives:**
- An `:activating` control whose reply names an address for the client
  to open — rejected: a round trip and a client instruction where the
  page has a native element.
- An observed value with an AS role rendering it as a link — rejected:
  following a link is interaction, and an observed value is not a stop.

### SEED-DRAFT-wikidemo-D9 — Navigation keys are encoded in paths

**Status:** Proposed
**Context:** The client writes a pane's point as a path of navigation keys
joined by `/` (SEED-0017, SEED-D71). The page list's rows will be keyed
by their anchors, which may contain `/`, as in "AC/DC", and the path
would then be read as two keys. The CMS has the fault already: a list
field's items are keyed `item-` and their value, so a category containing
`/` breaks the path of its remove control.
**Decision:** The client percent-encodes each key in a path, and decodes
them when it reads one. The server stores paths as text, and needs no
change.
**Alternatives:** Keying rows by slug — rejected: it hides the problem
for one view, and any `:name` or `:record` could hold a `/`.

### SEED-DRAFT-wikidemo-D10 — Page bodies are bounded, and their HTML escaped

**Status:** Proposed
**Context:** Page bodies come from authors and are rendered for anyone.
The Markdown parser has no limit on its input, and parses by recursive
descent; Lexis can pass raw HTML through, for trusted input.
**Decision:** A page's body is limited in length — 64 KB, as a field
error on saving, and checked again before rendering — and is read with
Lexis's defaults: raw HTML escaped, and links kept only with the schemes
`http`, `https`, `mailto` and `classic` — the last rendered as `https`
addresses on the URI's authority — or with no scheme, as the paths the
resolver writes are. A link with any other scheme, such as `javascript:`,
is reduced to its text. The reader parses text and never calls `cl:read`
(SEED-O24 concerns raw Lexis bodies).
**Alternatives:** No limit — rejected: a public page whose rendering an
author can make arbitrarily costly.

## Design

### The wiki and its accounts

`systems/demo.access/setup.lisp` creates `*wiki*` with `make-wiki` and an
editor account, and the sample pages: a home page, linking to two others,
one of them a draft, and a link to a page that does not exist, so that
each kind of link shows. Classic's page functions are called with
standard output bound to a string, since they print.

### The authoring branch

Table: The authoring branch's views and actions.

| View | Content | Actions |
|---|---|---|
| List | A row for each page, not deleted: its title, its state, a mark if it has broken links, and an edit control; the bank's "new" | `new`, `edit` |
| Create | The page form, empty | `create`, `back` |
| Edit | The page form, filled; the anchor shown; the page's broken links; Publish for a draft; a link to the public page, for a published page | `save`, `publish`, `back` |

The page form is a collection whose record is the anchor: a required
title, and the body as Markdown in CodeMirror (`:provision-text`, loading
its text through the branch's text protocol, as the CMS's does). Creating
calls `create-page` with the editor account; saving calls `edit-page`;
publishing, `publish-page`. A failure Classic signals or prints becomes
an error the view shows: a duplicate anchor or slug on the title, a body
too long on the body. Drafts, focus and the place are kept as in the CMS,
by the envelope adapter.

### The public face

Table: A public request, from the route to the page.

| Step | What happens |
|---|---|
| Route | A `GET` under a declared prefix, which static serving passes by, reaches the portal's public handler, with no session |
| Dispatch | The handler calls the system's public branch with the rest of the path |
| Lookup | An empty path is the index; else the slug names a page, through a table from slugs to anchors built from the wiki's pages; a page not found or not published answers nothing |
| Composition | classic.composer composes the page's content, or the index's, without the theme's frame, with the wiki bound for the resolver |
| Links | The resolver makes each `[[Target]]` a link to the target's address if the page is published, else the missing mark (SEED-DRAFT-wikidemo-D7) |
| Backlinks | The published pages among the page's `page-linked-from` are listed after the body |
| Frame | The content, rendered by `lexis.html` as a fragment, is placed in Seed's page frame: title, stylesheet, a header linking to the index |
| Answer | The HTML document, or a 404 with a short page linking to the index |

The composer's hooks are generic functions specialised on `wiki-page`, so
the methods the demo defines hold for every wiki page in the image; they
find the wiki through a variable bound while a page is composed, since
the composition context carries no imprint. The index lists published
pages alphabetically, through the composer's container listing filtered
to published pages, or a list the demo builds if the composer cannot be
filtered.

The stylesheet is a small file of its own, served statically, for the
page frame, the index, backlinks and the missing mark.

### Between the two

The edit view of a published page carries a `:linking` atom to its
address (SEED-DRAFT-wikidemo-D8); the Wiki tab's bank carries one to the
public index.

### The Survey's open questions

Table: The Survey's wiki questions, and what this plan does with each.

| Question | This plan |
|---|---|
| SEED-O23, the source of `[[link]]` completion | Deferred, with completion (Scope and Non-Goals) |
| SEED-O24, hardening the reading of Lexis | Not needed by the wiki: Markdown is parsed, never read with `cl:read`; the body's length is bounded (SEED-DRAFT-wikidemo-D10). The question stands for raw Lexis bodies |
| SEED-O26, where the preview is rendered | Proposes an answer for published pages: on the server, by classic.composer and Lexis (SEED-DRAFT-wikidemo-D3); the preview itself is deferred |
| SEED-O27, the model of revision history | Untouched, but its answer bears on SEED-DRAFT-wikidemo-O4 |
| SEED-O28, how `[[target]]` resolves | Proposes an answer: the context is the caller, which gives Lexis's Markdown reader a resolver — in the wiki, a resolver to pages by anchor; elsewhere, Lexis's default, a reference within the document. Neither the source format nor a flag decides it |

### Tests

- **Authoring,** in `seed.cms.test`, which tests `demo.access`, in a
  suite of its own: the list, create, edit and publish through the
  branch's envelopes, as the CMS's tests do; refused duplicate anchors and
  slugs; the body's limit; drafts kept.
- **The public face,** called as a function, without HTTP: the index lists
  published pages only; a page renders its body, its links to published
  pages as links, and to missing and unpublished ones as marked; backlinks;
  a draft or unknown slug answers nothing; HTML in a body is escaped.
- **The route,** in a test system for `seed.contact.http`, which has none
  yet and gains one at W3: a declared prefix is dispatched with its path
  and no session, and not served as a static file; an undeclared one is
  not dispatched.
- **The grammar,** in `seed.modulate2.test`: `:linking` rendered as a
  link, a stop, with its address checked.
- **The client,** in jsdom: keys with `/` in paths, and Enter following a
  link.
- **By hand:** create pages linking to each other, publish some, and visit
  them; follow links, backlinks and the index; see a missing link.

## Scope and Non-Goals

- **In scope:** the goals above.
- **Not in scope:** `[[link]]` completion in the editor; a rendered preview
  in the authoring view (Survey increment C); typed pages and their
  infoboxes; revision history and diffs; renaming, withdrawing and
  deleting pages; whole pages rendered and stored for distribution
  (SEED-DRAFT-wikidemo-D3); search; accounts and sessions for visitors;
  rendering public pages with `modulate2`; sorting (SEED-0015's step 9,
  after this plan).
- **Not changed:** Classic and Lexis. Their rough edges are worked around
  in the demo, and changes are suggested to their projects, as the Survey
  did.

## Tensions and Risks

- **Two readings of links.** Classic records links from the raw text, the
  page renders them through the Markdown grammar; the backlinks and broken
  links Classic records can differ from the links a page shows, for
  `[[links]]` in code. Acceptable for the demo; the fix, Classic reading
  links from the parsed body, is Classic's (SEED-DRAFT-wikidemo-O5).
- **Global methods.** The composer's hooks are generic functions
  specialised on Classic's class, defined by an application. A second
  application defining them, or the composer's own demo loaded beside,
  would replace them.
- **Edits are live, and publishing is for good.** Saving a published page
  changes the public page at once, and a published page cannot be
  withdrawn (SEED-DRAFT-wikidemo-D6).
- **Classic's quirks.** Printing to standard output, internal helpers
  reached with `::`, inconsistent failure — an error for a duplicate
  anchor, NIL for a missing page — are wrapped in one place in the demo,
  so that a change in Classic touches one place.
- **The URI prefix.** Nothing in the plan derives addresses from Classic's
  URIs, so the `wiki-pages/` prefix does not matter here; it is reported
  to Classic.

## Open Questions

### SEED-DRAFT-wikidemo-O1 — How are public faces declared?

The portal maps URL prefixes to systems' public branches
(SEED-DRAFT-wikidemo-D4). Whether systems should also declare public
faces of their own, which a portal mounts under prefixes of its choosing,
and what a face may answer besides HTML — a stylesheet, a feed — is open,
to be settled when a second public face is wanted.

### SEED-DRAFT-wikidemo-O2 — Should Seed render public pages itself?

A read-only manifestation in `modulate2`, rendered for the web without
the client, would give one rendering path for authoring and reading, and
let other media present published content. For now the composer renders
them (SEED-DRAFT-wikidemo-D3); this may be revisited when Seed has a
medium beyond the web.

### SEED-DRAFT-wikidemo-O3 — Slugs of non-ASCII titles

Lexis's slug rule keeps non-ASCII letters, which then need encoding in
addresses. Whether to keep them, encoded, or to transliterate them, is
open; the demo keeps and encodes them.

### SEED-DRAFT-wikidemo-O4 — Unpublished changes to published pages

Classic keeps one body for a page, so an edit to a published page is
public at once. Holding an edit until it is published needs a draft
revision of a published page, in Classic, or Seed's drafts kept past a
save — a question for the workflow increment (Survey increment B) and
SEED-O27.

### SEED-DRAFT-wikidemo-O5 — Where links are read from

Classic scans raw text for `[[links]]`; Lexis's reader parses them. The
Survey suggested format-dispatched link handling in Classic (SEED-0011,
"Suggested Classic Extensions", item 3); with the Markdown reader in
place, Classic could take a page's links from the parsed body, through a
resolver that collects them. To be suggested to Classic.

## Prior Art

Table: Prior systems and what this plan draws from each.

| System | What to draw from |
|---|---|
| classic.composer's wiki demo | The composition of pages and an index from a wiki, the resolver and address hooks, broken links marked, backlinks as page metadata |
| MediaWiki | Links to missing pages marked ("red links"); a page's backlinks ("What links here"); addresses from titles |
| Pier (Smalltalk) | A meta-described content management and wiki system whose authoring forms come from its model, as SEED-0011 relates |
| ikiwiki | A wiki compiled to static pages, rebuilt when pages change: the precedent for stored whole pages (SEED-DRAFT-wikidemo-D3), and for the bookkeeping they need |
| Obsidian, Wiki.js | `[[Target]]` and `[[Target\|Display]]` links in Markdown, target first — the syntax Classic, 3bmd and SEED-0011 adopt |
| The CMS of SEED-0015 | The authoring branch's shape: a list, one form for create and edit, drafts, and actions from a closed set |

## Roadmap

1. **W0 — This plan, and the documents around it.** The plan reviewed
   and accepted; the Survey's statements that Lexis has no Markdown
   reader and that the composer's Markdown mode is unbuilt revised; and
   SEED-0015's Roadmap pointed here for increment D, with the new order:
   this plan before its step 9, sorting.
2. **W1 — The wiki and its authoring branch.** The wiki imprint, the
   editor account and the sample pages; the Wiki tab with its list,
   create and edit views by anchor; the slug rule and its refusal of
   duplicates; the body's limit; keys encoded in the client's paths.
   Tests in `seed.cms.test` and jsdom.
3. **W2 — Publishing.** The Publish control, the state and broken-link
   marks in the list, the broken links in the edit view.
4. **W3 — The public face.** The declared public route in
   `seed.contact.http`, its prefixes excluded from static serving, with a
   test system of its own; the wiki's public branch, composing pages and the
   index with the composer; the resolver, the missing mark, backlinks, the
   page frame and its stylesheet; not-found. Tests of the face as a
   function and of the route.
5. **W4 — Between the two.** The `:linking` modality in `modulate2`, and
   links from the edit view and the bank to the public pages. Then the
   checklist by hand, and the Log's account of the demo.

Each part is committed and logged on its own, in SEED-0016, as
SEED-0015's steps are.
W3 can come before W2, with every page public for the moment, if the
public pages are wanted sooner.
