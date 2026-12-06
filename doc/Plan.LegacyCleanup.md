---
id:            SEED-DRAFT-legacycleanup
title:         "Legacy Cleanup: Development Plan"
genre:         Plan
scope:         project
project:       Seed
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-05
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0015
  - SEED-0016
  - SEED-0017
  - SEED-0018
cites:
  - title:     "Square: Software QUality Assurance Regimen & Ethos"
    locator:   "~/src/chat/square/Square.md"
    external:  true
  - title:     "Subresource Integrity, W3C Recommendation"
    locator:   "https://www.w3.org/TR/SRI/"
    external:  true
  - title:     "git-filter-repo"
    locator:   "https://github.com/newren/git-filter-repo"
    external:  true
decisions:
  - SEED-DRAFT-legacycleanup-D1
  - SEED-DRAFT-legacycleanup-D2
  - SEED-DRAFT-legacycleanup-D3
  - SEED-DRAFT-legacycleanup-D4
  - SEED-DRAFT-legacycleanup-D5
  - SEED-DRAFT-legacycleanup-D6
  - SEED-DRAFT-legacycleanup-D7
  - SEED-DRAFT-legacycleanup-D8
open-questions:
  - SEED-DRAFT-legacycleanup-O1
  - SEED-DRAFT-legacycleanup-O2
  - SEED-DRAFT-legacycleanup-O3
---

# Legacy Cleanup: Development Plan

This plan tidies the Seed repository after years of churn, without changing
what Seed does. It removes tracked files that nothing loads, builds, serves
or tests; builds the JavaScript bundles the repository still tracks for
production rather than for debugging; takes the Lisp grammar repositories
out of Seed's tree; makes the downloading of browser libraries pinned and
checked; corrects `.gitignore` and the systems' metadata; brings the test
suites closer to the Square standard; and records the answers to open
questions that have been settled. It keeps Git's history as it is. The
regrouping of the top-level directories, the licence, and a JavaScript
distribution that would free Seed's users from npm are left to later work.
Each step is committed and recorded on its own, in a Log to accompany this
plan.

Code references are pinned to revision `cedc033`.

## Problem

The repository tracks 227 files, 28.1 MB in all. Most of that weight is
generated or abandoned. The client the portal serves is assembled from
Seed's own generated files and from vendor bundles, and both kinds are
tracked; but beside them lie the React and Svelte clients of 2023, a 6 MB
bundle that the page no longer loads, two unreferenced images of 6.4 MB,
and the remains of a top-level `seed` system. A reader cannot tell which
files matter.

Git's history is not the problem it appears to be. Its 510 commits, back to
2017, pack to about 5.6 MB, because the large files are text that
compresses well; the 60 MB in `.git` is mostly loose objects that `git gc`
packs. The weight is in what the working tree tracks.

### Starting point: the vendor bundles

The CodeMirror, ProseMirror and pragmatic-dnd interfaces are built by
webpack in development mode with the `eval-source-map` devtool
(`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/webpack.config.js@cedc033`).
Each module is wrapped in an `eval` call with its source map inlined, which
makes the bundles several times larger than they need to be and would fail
under a Content Security Policy that forbids `eval`. The portal
concatenates them, with the libraries `retrieve-flat-source` downloads and
canvas-datagrid, into `ui-browser/build/ext.js`
(`portals/portal.demo1/demo1.lisp@cedc033`), which the page loads with
Seed's own client, `int.js`.

Table: The vendor bundles as built now, and as built for production on 2026-12-05.

| Bundle | Tracked | Size now | Production | Production, compressed with gzip |
|---|---|---|---|---|
| CodeMirror interface, `iface.bundle.js` | Yes | 3,852,062 bytes | 552,216 bytes | 187,514 bytes |
| ProseMirror interface, `iface.bundle.js` | Yes | 1,468,000 bytes | 199,497 bytes | — |
| pragmatic-dnd interface, `iface.bundle.js` | No | 293,851 bytes | 21,893 bytes | — |
| `ui-browser/build/ext.js`, the concatenation | Yes | 6,155,320 bytes | about 1,315,000 bytes | — |

### Starting point: fetching libraries

`platform/browser/pla.browser.common/common.lisp:retrieve-flat-source@cedc033`
downloads the libraries listed in
`platform/browser/pla.browser.maple/maple.lisp:*flat-sources*@cedc033` unless
they are already present. It has three faults:

- it looks for an existing file relative to the current directory, but
  writes the file relative to the portal's system, so unless the two
  coincide it downloads every library again on each build;
- it takes whatever the server returns, with no check of its content; the
  Mousetrap and Bulmaswatch addresses name no version, so the same entry
  can fetch a different file tomorrow;
- Dexador decodes a text response into a string unless asked for octets,
  so the file written depends on the response's declared encoding.

### Starting point: the repository's configuration

- Two directories under `ui-browser/npm-interfaces/`, `llezer` and
  `lezer-common-lisp`, are recorded as submodules, but there is no
  `.gitmodules`, so a fresh clone cannot fetch them. They are clones of
  separate repositories that hold the sources of the Common Lisp grammar
  for CodeMirror; the CodeMirror interface uses a packed build of that
  grammar, `vendor/codemirror-lang-lisp-0.1.0.tgz`, not the clones. Both
  clones have uncommitted work.
- `.gitignore` ignores `iface.bundle.js` at any depth, though two such
  bundles are tracked. Its rule `*/package-lock.json` matches only a lock
  file one level below the root, so it ignores none of the tracked lock
  files, but it suggests that lock files are meant to be ignored, though
  the Log relies on them (SEED-0016 records that a clean `npm ci` rebuilt
  the CodeMirror bundle byte for byte). The rules for
  `ui-browser/static/` are in that directory's own `.gitignore`, which
  ignores everything there, itself included, and so is not tracked; the
  four scripts tracked there were added in spite of it.
- `portals/portal.demo1/keys.sexp` holds a PBKDF2 password hash for an
  account named "user". Nothing reads it:
  `seed.access/seed.access.lisp:read-keys-from-file@cedc033` is called only
  by a macro nothing uses.
- Eleven `.asd` files still carry Quickproject's placeholders: "Describe …
  here" as a description, "Your Name" as an author, or "Specify license
  here" as a licence. The repository has no `LICENSE` file.

### Starting point: tests and documents

Seed has six test systems in `test/`, all on FiveAM. None uses cl-hamcrest,
which the Square standard requires beside FiveAM, and no main system links
its `test-op` to its tests (SEED-0016 lists the first as outstanding work).
Seven open questions have answers that have since been accepted, but record
no resolution: SEED-O20, SEED-O46, SEED-O47, SEED-O50, SEED-O55, SEED-O56
and SEED-DRAFT-classiccms-O11. SEED-0017 still says that none of it is
built, though step 8 of SEED-0015 built its first part, and `AGENTS.md` says
that Seed federates with no repositories, though `compass.sexp` lists four.

## Goals

- Every tracked file is loaded, built, served, tested or documented by
  something, or is a source a person edits, except the files listed as
  kept for later review in "What is removed".
- The tracked vendor bundles are production builds, a fifth of their
  present size, with no `eval`.
- A fresh clone has no broken submodules, and `.gitignore` describes what
  is not tracked.
- Each downloaded library is pinned to a version and checked against a
  SHA-256 digest, and is downloaded once.
- Each system's `.asd` names its author and says what it is.
- The test suites use cl-hamcrest where Square's assertion rule calls for
  it, and `asdf:test-system` runs each system's tests.
- The documents' open questions and status lines match what has been built
  and accepted.
- Seed behaves as before: every test system passes, and the CMS's
  checklist passes in a browser.

## Settled Decisions

### SEED-DRAFT-legacycleanup-D1 — History is kept as it is

**Status:** Accepted
**Context:** Rewriting history with git-filter-repo would remove the large
files from every commit, but changes every commit's hash. Seed's documents
pin about 400 code references and step records to commits, Classic's Log of its
Compass migration cites Seed's commits, and the repository is public on
GitHub. The history packs to about 5.6 MB, so a rewrite would save little.
Two searches for credentials have been made: the REPL transcripts
committed in 2018 hold none, and no file name in the history suggests
one. The only credential found is the password hash in `keys.sexp`. No
secret scanner has yet been run over the whole history; step 0 runs one.
A credential in the history, like the hash, would stay in every existing
clone and in GitHub's caches after a rewrite; changing it is the remedy,
not a rewrite.
**Decision:** History is not rewritten. Files are removed from the tree
going forward, and `git gc` packs the loose objects locally.
**Alternatives:** Rewriting on a trial clone with git-filter-repo, then
rewriting the pinned references in Seed's and Classic's documents through
filter-repo's map of old commits to new, and force-pushing — rejected: it
breaks the references of anyone who cloned the repository, and the
documents' references to short hashes are hard to rewrite safely, for
about 5 MB.

### SEED-DRAFT-legacycleanup-D2 — Generated files stay tracked until the JavaScript distribution

**Status:** Accepted
**Context:** The portal's page needs `ext.js`, which is built from vendor
bundles that only npm can produce, and `ext.css`, which joins the Bulma and
Bulmaswatch stylesheets that `retrieve-flat-source` downloads. If `ext.js`
or the bundles were no longer tracked, a fresh clone could not serve the
page without npm. Seed's own
generated files, `int.js`, `int.css`, `index.html` and the CodeMirror
interface's `cm-app.js`, are tracked deliberately, and tests check that
`int.js`, `index.html` and `cm-app.js` match a fresh build
(SEED-DRAFT-classiccmslog-D13). The client's tests in
jsdom load the tracked CodeMirror bundle.
**Decision:** Seed's generated files stay tracked, as now. The vendor
bundles that are tracked now, the CodeMirror and ProseMirror interfaces'
`iface.bundle.js` and `ext.js`, stay tracked, rebuilt for production
(SEED-DRAFT-legacycleanup-D3), and `ext.css` stays tracked, unchanged. The
bundles and `ext.js` stop being tracked when a JavaScript distribution
serves prebuilt bundles, which is later work.
**Alternatives:** Stop tracking every vendor bundle now — rejected: a fresh
clone would need npm until the distribution exists. Build the distribution
in this plan — rejected: it is a design of its own (it separates Seed's
generated glue from the libraries, and chooses where the bundles are
published), and this plan is meant to be mechanical.

### SEED-DRAFT-legacycleanup-D3 — Vendor bundles are production builds

**Status:** Accepted
**Context:** The development build's `eval-source-map` devtool inlines each
module's source map and wraps it in `eval`. That serves debugging in a
browser's developer tools, but makes the tracked bundles about seven times
larger than production builds, and fails under a Content Security Policy
without `'unsafe-eval'`.
**Decision:** Every interface under `ui-browser/npm-interfaces/` that webpack
builds is built with `mode: "production"` and no devtool. A developer who
needs source maps builds locally with `--mode development`, and does not
commit the result.
**Alternatives:** Production builds with source maps in separate `.map`
files — deferred: useful for debugging the browser client, but the maps would
be either tracked, adding weight, or missing from fresh clones; it can be
added if debugging needs it.

### SEED-DRAFT-legacycleanup-D4 — A tracked file is removed when nothing uses it

**Status:** Accepted
**Context:** The repository holds abandoned clients, build outputs and
experiments beside the files that matter, and a reader cannot tell them
apart. History keeps every removed file, and `git show` or `git checkout`
recovers one.
**Decision:** A tracked file is removed when no system, build step, page or
test loads, builds, serves or tests it, and it is not a source a person
edits for current work. The evidence for each removal is recorded in "What
is removed" below: a search of the tree for references to it, and the date
of its last change. A file the search cannot settle is kept, and noted.
**Alternatives:** Moving abandoned files to an `attic/` directory — rejected:
history is already the attic, and an `attic/` keeps the weight and the
confusion. Removing only the largest files — rejected: the small abandoned
files are what make the tree hard to read.

### SEED-DRAFT-legacycleanup-D5 — The grammar repositories leave Seed's tree

**Status:** Accepted
**Context:** `llezer` holds the source of `codemirror-lang-lisp`, and
`lezer-common-lisp` a fork of `@nextjournal/lezer-clojure` with a modified
grammar. They are separate repositories, cloned inside Seed's tree and
recorded as submodules without a `.gitmodules`. The CodeMirror interface
depends on the packed build of `codemirror-lang-lisp` in its `vendor/`
directory, not on the clones, so Seed builds without them. That packed
build matches, byte for byte, the uncommitted `dist/` in the `llezer`
clone. Its repository's only commit, "Initial commit" of 2023-10-31,
gives the package another name, and `dist/` is not tracked there, so no
commit yet records the source the packed build came from.
**Decision:** The two submodule entries are removed from Seed's index, and
their owner moves the clones out of Seed's tree, keeping their uncommitted
work. The owner first commits the work in `llezer`; a build from that
commit is confirmed to reproduce `vendor/codemirror-lang-lisp-0.1.0.tgz`,
or replaces it if it differs. The CodeMirror interface keeps the packed
build, and a short `vendor/README.md` names the repository and commit it
was built from and how to rebuild it.
**Alternatives:** Adding a `.gitmodules` to make them proper submodules —
rejected: Seed does not need them to build, and submodules add a step to
every clone for something only the grammar's developer uses. The grammar
belongs with the JavaScript distribution when it is built.

### SEED-DRAFT-legacycleanup-D6 — Downloaded libraries are pinned and checked

**Status:** Accepted
**Context:** `retrieve-flat-source` accepts whatever the address returns, and
two of its addresses name no version. A library that changes upstream, or is
replaced in transit or by a compromised server, would be built into the
portal unnoticed. Subresource Integrity solves the same problem in the
browser by pairing each address with a digest of the expected content.
**Decision:** Each entry of `*flat-sources*` names a versioned address and
the SHA-256 digest of the file's octets. `retrieve-flat-source` fetches the
octets, checks the digest before writing, and checks an existing file's
digest before using it. A mismatch signals an error, with restarts to fetch
the file again or to use it anyway. It looks for an existing file and
writes a new one at the same pathname, relative to the portal's system.
**Alternatives:** Pinning versions without digests — rejected: a version in
an address is a request, not a guarantee. Subresource Integrity attributes
on the page's script tags — not applicable: the libraries are concatenated
into `ext.js` and served by the portal, not loaded from their addresses.

### SEED-DRAFT-legacycleanup-D7 — `.gitignore` names only what is not tracked

**Status:** Accepted
**Context:** `.gitignore` ignores `iface.bundle.js`, though two such bundles
are tracked, and `ui-browser/static/` has an untracked `.gitignore` that
ignores everything in it, though four scripts there are tracked. The rule
`*/package-lock.json` ignores no tracked lock file, since it matches only
one level below the root, but it reads as if lock files were not to be
tracked, and the reproducible builds the Log records depend on them. A rule
that contradicts the index, or that does not do what it reads as doing,
misleads a reader about what is generated, and can hide a new file that
should have been added.
**Decision:** `.gitignore` lists only what is not tracked: editor backups,
compiled Lisp, `node_modules/`, the client tests' fixtures, and the outputs
that are not tracked, such as the pragmatic-dnd interface's bundle and the
two stylesheets downloaded into `ui-browser/static/`. The rules for that
directory move into the root `.gitignore`, naming the files, and its own
`.gitignore` is deleted. Lock files are tracked wherever a `package.json`
is. Rules for files that no
longer exist, such as older builds' `main.js` and `portal.js`, are
removed.
**Alternatives:** Keeping the rules for the vendor bundles in anticipation
of the JavaScript distribution — rejected: the rules are added when the
files stop being tracked.

### SEED-DRAFT-legacycleanup-D8 — Test suites adopt cl-hamcrest and `test-op` in place

**Status:** Accepted
**Context:** Square requires cl-hamcrest beside FiveAM, an assertion rule
(`is` for scalars and predicates; `assert-that` with `has-slots`,
`has-plist-entries` or `contains` for instances, associative structures and
collections), and a `test-op` on each main system that runs its tests.
Seed's six test systems share one `test/` directory, each with its own
package and helpers files, where Square expects one package and one helpers
file per test directory. Classic already depends on `hamcrest/fiveam`.
**Decision:** The six test systems stay where they are and depend on
`hamcrest/fiveam`. Assertions are converted where Square's rule calls for a
matcher, not wholesale. Each main system gains
`:in-order-to ((asdf:test-op (asdf:test-op …)))` naming its test system.
The test directory's layout is left to the regrouping of the repository
(SEED-DRAFT-legacycleanup-O2).
**Alternatives:** Restructuring the tests into one test directory for each
system now — deferred: it moves every test file, and belongs with the
regrouping of the systems they test. Converting every `is` — rejected: Square
keeps `is` for scalars, predicates and equality, and many of Seed's
assertions are of those kinds; step 6's review establishes which are not.

## What is removed

Table: Tracked files to remove, with the evidence that nothing uses them.

| Path | What it is | Evidence |
|---|---|---|
| `portals/portal.demo1/ui-browser.react/` (17 files) | The React client | Last changed 2023-10-29; referred to only by `detritus.lisp` |
| `portals/portal.demo1/ui-browser.svelte/` (17 files) | A Svelte experiment | Last changed 2023-10-29; nothing refers to it |
| `portals/portal.demo1/App.js`, `src.js`, `gulpfile.js`, `package-lock.json` | The React era's gulp build | Last changed 2023-10-29; `gulpfile.js` names a path under `~/src/lisp/seed2` |
| `portals/portal.demo1/detritus.lisp` | Old build functions for the React client | Not a component of `portal.demo1.asd` |
| `portals/portal.demo1/keys.sexp` | A password hash for an account "user" | Nothing reads it; see "Tensions and Risks" |
| `portals/portal.demo1/ui-browser/build/app.js`, `app.css` | Output of the old `ui-browser` webpack build | The page loads `ext.*` and `int.*` only; `app.js` last changed 2023-10 |
| `portals/portal.demo1/ui-browser/webpack.config.js` | Builds `static/codemirror.bundle.js` and `cmApp.bundle.js` | Superseded by the CodeMirror interface's own build |
| `portals/portal.demo1/ui-browser/static/image-active.png`, `image-resting.png` | Two images, 6.4 MB | Last changed 2023-12-31; nothing refers to them |
| `portals/portal.demo1/ui-browser/static/scmindent.js` | Dorai Sitaram's Lisp indenter for Node | Nothing refers to it |
| `portals/portal.demo1/ui-browser/npm-interfaces/hotkeys-js/` | A `package.json` and lock file | Nothing builds it; Mousetrap is the browser's binder (SEED-0017) |
| `seed.asd-old`, `seed.lisp-old`, `package.lisp` at the root | A top-level `seed` system | Not a system ASDF can find; `package.lisp` is loaded only by `seed.asd-old` |
| `seed.ui-spec.web.base/` | An early interface specification | Last changed 2023-10-29; no system depends on it; its `.asd` names a file that does not exist |

These are 54 files, 12.7 MB. In `ui-browser/package.json`, the dependencies
`codemirror`, `d3` and `bulma` and the webpack development dependencies are
removed as well: only `canvas-datagrid` is read from its `node_modules`, and
Bulma is fetched by `retrieve-flat-source`.

Table: Files examined and kept.

| Path | Why it is kept |
|---|---|
| `portals/portal.demo1/ui-browser/play.html` | A page for `demo.sheet`'s play branch, last changed 2025-03; to review in the regrouping |
| `ui-browser/npm-interfaces/xterm/`, `atrament/` | Placeholders for the terminal medium (SEED-0017) and drawing (SEED-0014); see SEED-DRAFT-legacycleanup-O3 |
| `portals/portal.model.moss/` | The minimal example portal, last changed 2025-09 |
| `ui-browser/static/htmx.min.js`, `alpine.js`, `mousetrap.min.js`, `dygraph.min.js` | Read into `ext.js`, and by the client's tests in jsdom |
| `modulate/` | Still loaded by the portal and the systems, until modulate2 supplants it |

With the removals made and the bundles rebuilt, the tracked files come to
about 6 MB, from 28.1 MB.

## Fetching libraries

An entry of `*flat-sources*` becomes a key, an address, and keyword
properties:

```lisp
(:mousetrap "https://unpkg.com/mousetrap@1.6.5/mousetrap.min.js"
            :sha256 "…")
(:alpine    "https://unpkg.com/alpinejs@3.14.8/dist/cdn.js"
            :file "alpine.js" :sha256 "…")
```

Description: Two entries of `*flat-sources*` in the new form. Each names a
key, a versioned address, an optional local file name, and the SHA-256
digest of the file.

Not every library is tracked. Of the six, the four scripts in
`ui-browser/static/` are tracked. The Bulma and Bulmaswatch stylesheets are
downloaded into the same directory on the first build and are not tracked:
they are ignored by that directory's own untracked `.gitignore`, whose rules
SEED-DRAFT-legacycleanup-D7 moves to the root. A fresh clone does not need
them, because `ext.css`, which joins them, is tracked.

All six are published on npm, at the versions the entries name or, for
Mousetrap and Bulmaswatch, will name — `htmx.org`, `alpinejs`,
`mousetrap`, `dygraphs`, `bulma` and `bulmaswatch` — and unpkg serves the
files of those packages. Each digest
is established the same way, tracked or not: the file is taken from its
package's tarball, after checking the tarball against the integrity digest
the npm registry publishes for it, and compared with the file at the
entry's address and with the copy in `ui-browser/static/`. Dygraph's
current address on dygraphs.com, its file on unpkg and the tracked copy
already have the same SHA-256. Mousetrap's tracked file announces version
1.6.5; its address and Bulmaswatch's move to their versioned addresses on
unpkg.

`retrieve-flat-source` fetches with Dexador's `:force-binary t`, computes
the digest with Ironclad, and takes the function that fetches as a
parameter, so that the tests, in `seed.client.test`, can supply octets
without a network. The callers in `portals/portal.demo1/demo1.lisp` change to
the new entry form; `systems/abcd` and `systems/demo.sheet` import the
function and the list but do not call it.

## Verification

Each step is verified by the same checks, run before the first step to
record a baseline:

- the six test systems, each in a fresh image:
  `(asdf:test-system "seed.generate.test")`, and likewise
  `"seed.modulate2.test"`, `"seed.keys.test"`, `"seed.bridge.classic.test"`,
  `"seed.cms.test"` and `"seed.client.test"`; once
  SEED-DRAFT-legacycleanup-D8 has linked them, `asdf:test-system` on each
  main system runs the same suites;
- the client's tests in jsdom, which `seed.client.test` runs with
  `node --test client.test.js` in `test/client/`, after `npm install` there
  has installed jsdom; they load the CodeMirror bundle;
- in a fresh image, `(asdf:load-system "portal.demo1")`, then
  `(portal.demo1::contact-start)`, which serves the portal on port 9090,
  and passing the CMS's checklist in a browser: the list, create and edit
  views, the editor in Markdown, the metadata panel, and keyboard
  navigation into and out of CodeMirror;
- `compass check`, for the steps that change documents.

## Scope and Non-Goals

- **In scope:** the removals above; the submodules; production builds;
  `retrieve-flat-source`; `.gitignore`; the authors and descriptions in the
  `.asd` files; cl-hamcrest and `test-op`; the documents' resolutions and
  stale lines.
- **Not in scope:** rewriting history (SEED-DRAFT-legacycleanup-D1); the
  licence (SEED-DRAFT-legacycleanup-O1); regrouping the top-level directories
  and the tests' layout, which needs more thought and is a later project of
  its own; removing unused code inside files that are kept, such as the
  commented-out blocks in `demo1.lisp`; the JavaScript distribution
  (SEED-DRAFT-legacycleanup-D2); the branches, which stay as they are.

## Tensions and Risks

- **A file used in a way the search misses.** Seed loads files through
  `asdf:system-relative-pathname` with paths in strings, and loads systems
  from directories. Each removal is checked by searching for the file's
  name, and by the full verification; a mistake is undone with `git revert`.
- **The password hash stays public.** `keys.sexp` remains in history
  (SEED-DRAFT-legacycleanup-D1). If its password is used anywhere, it should
  be changed. Credentials for a deployed portal belong in a file outside the
  repository; designing that is part of preparing an instance for test
  users, not of this plan.
- **Production builds behave differently.** Minification renames what is
  internal to a bundle; what the glue in `cm-app.js` sets on `window`
  survives. The client's tests and the browser checklist cover the editor
  and its keymap at the lowest precedence.
- **The grammar's uncommitted work.** The clones in `llezer` and
  `lezer-common-lisp` have uncommitted changes, and the packed build Seed
  uses comes from the uncommitted work in `llezer`. They are committed, then
  moved, not deleted, and only by their owner.
- **The wiki demo.** SEED-0018 is about to change `portal.demo1`. The
  removals and the rebuilt bundles should land before its work begins, so
  that the two do not conflict.
- **Ironclad's weight.** Checking digests adds Ironclad to
  `pla.browser.common`, which takes some time to compile once.

## Open Questions

### SEED-DRAFT-legacycleanup-O1 — The licence

The repository has no `LICENSE` file. Thirteen `.asd` files say GPL-3.0,
and nine say "Specify license here"; `ui-browser/package.json` says
GPL-3.0-or-later. Which licence, or licences,
Seed is offered under, and whether it should be the GPL, the AGPL for a
system that serves pages, or something else, is for its author to decide,
outside this plan.

### SEED-DRAFT-legacycleanup-O2 — The test directory's layout

Square expects one package file and one helpers file for each test
directory; Seed's six test systems share `test/` with a package and helpers
file each. Should each system's tests move beside it, or should Square
recognise a shared directory of several test systems? Either answer belongs
with the regrouping of the top-level directories.

### SEED-DRAFT-legacycleanup-O3 — Placeholder npm interfaces

The xterm and atrament interfaces hold only a `package.json` and a lock
file. They name planned work, the terminal medium and drawing, but nothing
builds them, and either could be added again in a minute. Should they stay
as reminders, or go until their work is planned?

## Prior Art

Table: Prior practice and what this plan draws from each.

| Practice | What to draw from |
|---|---|
| git-filter-repo (cited above) | The standard tool for removing files from history, and its map of old commits to new; considered and declined (SEED-DRAFT-legacycleanup-D1) |
| npm's lock files and `npm ci` (from general knowledge) | Reproducible installs from a tracked lock file (SEED-DRAFT-legacycleanup-D7) |
| webpack's devtool documentation (from general knowledge) | `eval` source maps are meant for development only (SEED-DRAFT-legacycleanup-D3) |
| Subresource Integrity (cited above) | An address paired with a digest of the expected content (SEED-DRAFT-legacycleanup-D6) |
| Quicklisp's dists (read in the installed client's `dist.lisp`) | Each release is listed with its archive's size and MD5 and SHA-1 digests, but the client checks only the size; the digests Seed's libraries need are the part Quicklisp's client leaves out |
| The Square standard (cited above) | FiveAM with cl-hamcrest, the assertion rule, and the `test-op` contract (SEED-DRAFT-legacycleanup-D8) |

## Roadmap

Each step ends with the verification passed, is committed on its own, and
is recorded in the Log.

1. **Step 0 — Baseline.** Run the verification and record the results.
   Run a secret scanner, such as gitleaks, over the whole history and
   record what it finds (SEED-DRAFT-legacycleanup-D1). The grammar
   repositories' owner commits their uncommitted work, in `llezer` the
   source of the packed build (SEED-DRAFT-legacycleanup-D5).
2. **Step 1 — Removals** (SEED-DRAFT-legacycleanup-D4). Remove the files in
   "What is removed", after searching the tree once more for each; prune
   `ui-browser/package.json` to `canvas-datagrid` and refresh its lock file.
3. **Step 2 — Submodules and `.gitignore`** (SEED-DRAFT-legacycleanup-D5,
   SEED-DRAFT-legacycleanup-D7). Remove the two submodule entries from the
   index; the owner moves the clones out of the tree; confirm that a build
   from `llezer`'s new commit reproduces the packed build, and add
   `vendor/README.md` to the CodeMirror interface naming that commit;
   rewrite `.gitignore`, moving the rules of `ui-browser/static/` into it;
   run `git gc` locally.
4. **Step 3 — Production builds** (SEED-DRAFT-legacycleanup-D3). Set
   production mode and no devtool in the CodeMirror, ProseMirror and
   pragmatic-dnd configurations; rebuild each after `npm ci`; rebuild
   `ext.js` through the portal's `:ext-js` provision; check that each build
   is the same when repeated.
5. **Step 4 — Fetching libraries** (SEED-DRAFT-legacycleanup-D6). Rewrite
   `retrieve-flat-source` and the entries of `*flat-sources*`, with digests;
   update the portal's calls; tests in `seed.client.test`, without a
   network, for a digest that
   matches, one that does not, an existing file, and a file found at the
   pathname it is written to. Confirm that rebuilding `ext.js` downloads
   nothing.
6. **Step 5 — System metadata.** Give each `.asd` its author and a
   description of what the system is, leaving the licence fields as they
   are (SEED-DRAFT-legacycleanup-O1), and the template variables of
   `templates/template.charts/system.asd` as they are.
7. **Step 6 — Tests** (SEED-DRAFT-legacycleanup-D8). Review the suites
   against Square with the `square-review` skill and record what it finds;
   add `hamcrest/fiveam` to each test system; convert the assertions the
   rule calls for; link each main system's `test-op` — `seed.generate`,
   `seed.modulate2`, `seed.keys`, `seed.bridge.classic`,
   `pla.browser.maple` to the client's tests, and `portal.demo1` to the
   CMS's tests; add Square's block to `AGENTS.md`.
8. **Step 7 — Documents.** Prepare, for the steward to record, the
   resolutions of SEED-O20, SEED-O46, SEED-O47, SEED-O50, SEED-O55, SEED-O56
   and SEED-DRAFT-classiccms-O11, each naming the accepted record that
   answers it; correct SEED-0017's statement that none of it is built; and
   correct `AGENTS.md`'s list of federated repositories.
