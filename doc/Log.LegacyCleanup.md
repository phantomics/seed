---
id:            SEED-DRAFT-legacycleanuplog
title:         "Legacy Cleanup: Development Log"
genre:         Log
scope:         project
project:       Seed
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0019
  - SEED-0016
  - SEED-0018
cites:
  - title:     "Square: Software QUality Assurance Regimen & Ethos (SQUARE-0001), version 0.2.0"
    locator:   "~/src/chat/square/Spec.Square.md"
    external:  true
  - title:     "Square's Membership Matchers Plan (SQUARE-0003): has-item, has-items and every-item (SQUARE-D6), the phantomics fork of cl-hamcrest (SQUARE-D7), Square's version, 0.2.0 (SQUARE-D8)"
    locator:   "~/src/chat/square/doc/Plan.MembershipMatchers.md"
    external:  true
  - title:     "phantomics/cl-hamcrest, the fork providing hamcrest/fiveam and the membership matchers"
    locator:   "https://github.com/phantomics/cl-hamcrest, at 03b47a9"
    external:  true
  - title:     "gitleaks, a scanner for secrets in Git repositories"
    locator:   "https://github.com/gitleaks/gitleaks, release v8.30.1 (gitleaks_8.30.1_linux_x64.tar.gz, SHA-256 551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb, as the release's checksums file gives it)"
    external:  true
---

# Legacy Cleanup: Development Log

This document chronicles the cleanup of the Seed repository that the
Legacy Cleanup Plan (SEED-0019) describes: removing tracked files nothing
uses, building the tracked vendor bundles for production, taking the
grammar repositories out of the tree, pinning and checking downloaded
libraries, correcting `.gitignore` and the systems' metadata, bringing the
test suites closer to the Square standard, and bringing the documents'
open questions up to date. Each of the plan's steps is recorded in a
section of its own as it lands, beginning with step 0, the baseline.

## Problem

The repository tracks files that nothing loads, builds, serves or tests,
beside those that matter, and a reader cannot tell them apart; its vendor
bundles are development builds, several times their production size; two
directories are recorded as submodules with no `.gitmodules`; downloaded
libraries are neither pinned nor checked; and its `.gitignore`, its
systems' metadata and its test suites have drifted from what they should
say. SEED-0019 gives the full account. The cleanup comes before the wiki
demo (SEED-0018), which changes `portal.demo1`, so that the two do not
conflict.

## Design Decisions

The plan's records, SEED-D84 to SEED-D91, govern the work. No decision of
the Log's own was needed at step 0.

## Implementation

### Step 0 — The baseline

Step 0 changes nothing in the repository but this Log. It records the
state every later step is checked against, at `8e70666`, the commit that
assigned the plan its number.

#### The verification

Each of the plan's checks was run as the plan's "Verification" section
gives it. Each test system was loaded and run in a fresh image with
`asdf:test-system`; `seed.client.test` runs the client's jsdom tests in
Node as part of its own.

Table: The test systems at the baseline, at `8e70666`.

| Test system | Checks | Result |
|---|---|---|
| `seed.generate.test` | 69 | All pass |
| `seed.modulate2.test` | 394 | All pass |
| `seed.keys.test` | 124 | All pass |
| `seed.bridge.classic.test` | 49 | All pass |
| `seed.cms.test` | 115 | All pass |
| `seed.client.test` | 23, and 48 jsdom tests | All pass |

The portal was loaded in a fresh image and served on port 9191, port 9090
being in use by the owner's own instance. It was then driven by keyboard
in jsdom with the page's own scripts, as step 8 of SEED-0015 was checked
(SEED-0016, the update on 8d2): creating an article from the bank,
editing its title, walking the form, saving, opening it from the list,
entering and leaving the CodeMirror editor, and reloading the page while
editing the title, which came back in edit mode with its draft. No error
was logged by the client or the server. The owner runs the CMS's checklist
in a browser after the steps that could affect it. `compass check`
reported no errors and no warnings over the 19 documents.

#### The secret scan

SEED-D84 keeps history as it is, and has step 0 scan the whole history
for credentials. The plan chose gitleaks, built with `go install`; the Go
installed is version 1.15, which cannot build gitleaks 8, so the release's
prebuilt binary for Linux was used instead, checked against the SHA-256
digest the release's checksums file gives, and kept outside the
repository. `gitleaks git`, over every reference, scanned the 484 commits
that change files, of the repository's 514, about 59 MB of changes, and
reported one finding:

Table: The secret scan's findings.

| Rule | File | Commit | Finding | Judgement |
|---|---|---|---|---|
| `generic-api-key` | `portal.demo1/main.js2`, line 49299 | `1687f89`, 2018-11-04 | `_this2.labelKey = _ref2.props.labelKey;` | Not a credential: a property assignment in a bundled React component |

The scan found no credential. It did not report the PBKDF2 password hash
in `portals/portal.demo1/keys.sexp`, which matches none of its patterns,
and which SEED-0019 already records under "Tensions and Risks"; the hash
is removed from the tree in step 1, and stays in history.

#### The repository's measures

Table: The repository at the baseline.

| Measure | Value |
|---|---|
| Entries in the index | 228: 226 files and 2 submodule links |
| Size of the tracked files | 28,117,079 bytes |
| `.git` | 62 MB: 2,348 objects in one pack of 5.58 MiB, and 4,269 loose objects of 54.27 MiB |
| `ui-browser/build/ext.js` | 6,155,320 bytes |
| The CodeMirror interface's `iface.bundle.js` | 3,852,062 bytes |
| The ProseMirror interface's `iface.bundle.js` | 1,468,000 bytes |

#### The grammar repositories

Step 0 also has the owner commit the uncommitted work in the clones of
`llezer` and `lezer-common-lisp` (SEED-D88). It was agreed that this is
done before step 2, which it alone blocks. At the baseline, `llezer`, at
its only commit, `1ecd5a4`, has changes to `package.json`, `src/index.ts`
and `src/syntax.grammar`, and untracked `build/`, `webpack.config.js` and
`src/syntax2.grammar`; `lezer-common-lisp`, at `dde55e0`, has changes to
`src/clojure.grammar`.

## Verification

At the baseline, every test system passes: 774 checks in the six systems,
and 48 jsdom tests. The live check of the portal by keyboard passes, and
`compass check` reports nothing. The secret scan found no credential.

## Files

Table: Files added or changed in step 0.

| File | Action | Description |
|---|---|---|
| `doc/Log.LegacyCleanup.md` | **New** | This Log |
| `doc/INDEX.md` | Modified | Regenerated |

## Update 2026-12-05 — Step 1: removals

Landed at `4d8b7c0`. The 54 files SEED-0019 lists under "What is removed"
are removed from the tree (SEED-D87), and `ui-browser/package.json` is
pruned to the one library read from its `node_modules`.

### The search

Before removing them, the tree was searched once more for each file's
name — 17 patterns, over the 151 tracked files that remained, the
documents aside, which describe the files rather than use them. Nothing
referred to any of them. The only hits were the CodeMirror and ProseMirror
interfaces' `cm-app.js` and `pm-app.js`, whose names contain "app.js", and
a commented-out line in `seed.contact.http/contact.http.lisp` naming
`./static/app.css`, a file that is not among the removals.

### What was removed

Table: The removals of step 1.

| Removed | Files |
|---|---|
| `portals/portal.demo1/ui-browser.react/`, the React client | 17 |
| `portals/portal.demo1/ui-browser.svelte/`, the Svelte experiment | 17 |
| `portals/portal.demo1/App.js`, `src.js`, `gulpfile.js`, `package-lock.json`, the gulp build | 4 |
| `portals/portal.demo1/detritus.lisp`, `keys.sexp` | 2 |
| `ui-browser/build/app.js`, `app.css`, and `ui-browser/webpack.config.js`, which built them | 3 |
| `ui-browser/static/image-active.png`, `image-resting.png`, `scmindent.js` | 3 |
| `ui-browser/npm-interfaces/hotkeys-js/` | 2 |
| `seed.asd-old`, `seed.lisp-old`, `package.lisp`, the old root system | 3 |
| `seed.ui-spec.web.base/` | 3 |

`portals/portal.demo1/ui-browser/package.json@4d8b7c0` now depends on
`canvas-datagrid` alone, which the portal's `:ext-js` provision reads from
`node_modules` (`portals/portal.demo1/demo1.lisp@4d8b7c0`); `codemirror`,
`d3` and `bulma`, the webpack development dependencies, and the `build`
script that ran the removed webpack configuration are gone. The lock file
was refreshed with `npm install --package-lock-only`, which leaves
`node_modules` alone: it holds 3 packages where it held several hundred,
and `canvas-datagrid` is at 0.4.6 with the same integrity digest as
before.

The removed directories held untracked files — `node_modules`, a `dist`
build of the React client, and editor backups, about 127 MB — which the
owner deleted. With the React client's own `.gitignore` removed, its
`dist` build had shown as untracked. Outside the repository, Quicklisp's
index of local projects still listed the removed
`seed.ui-spec.web.base.asd`, and was regenerated with
`(ql:register-local-projects)`.

### Verification

Table: The test systems after step 1, at `4d8b7c0`.

| Test system | Checks | Result |
|---|---|---|
| `seed.generate.test` | 69 | All pass |
| `seed.modulate2.test` | 394 | All pass |
| `seed.keys.test` | 124 | All pass |
| `seed.bridge.classic.test` | 49 | All pass |
| `seed.cms.test` | 115 | All pass |
| `seed.client.test` | 23, and 48 jsdom tests | All pass |

Each system was run in a fresh image, as at the baseline. The portal,
loaded in a fresh image and served on port 9191, served its page and its
five assets, and the check by keyboard in jsdom gave the same output as at
the baseline, with no error logged. `compass check` reported nothing.

Table: The repository's measures after step 1.

| Measure | Baseline | After step 1 |
|---|---|---|
| Tracked files | 226 | 173 |
| Size of the tracked files | 28,117,079 bytes | 15,043,719 bytes |

### Files

Table: Files changed in step 1, at `4d8b7c0`.

| File | Action | Description |
|---|---|---|
| The 54 files above | Removed | Nothing used them |
| `portals/portal.demo1/ui-browser/package.json` | Modified | `canvas-datagrid` alone; no `build` script |
| `portals/portal.demo1/ui-browser/package-lock.json` | Modified | Refreshed: 3 packages |


## Update 2026-12-06 — Step 2: the submodules and `.gitignore`

Landed at `bdb52b3`, with `vendor/README.md` at `9e79e39`. The two
grammar repositories are out of Seed's tree (SEED-D88), `.gitignore` names
only what is not tracked (SEED-D90), and the repository is packed.

### The grammar repositories

The two submodule entries, `llezer` and `lezer-common-lisp` under
`ui-browser/npm-interfaces/`, were removed from the index, and their owner
committed their work and moved the clones to `~/src/js/`. A fresh clone
of Seed now has no submodule entries and nothing untracked.

SEED-D88 has a build from `llezer`'s new commit compared with the packed
grammar the CodeMirror interface installs. The first commit of the work,
`8c68906`, could not be built: its grammar imports `./props`, but
`src/props.js` was not in the commit, since `llezer`'s own `.gitignore`
excludes `/src/*.js`, a rule meant for generated parsers. With the clone's
copy of the file supplied, the build reproduced the package's files, so
that was the only gap. The owner committed the file, forced past the rule,
at `a957b97`. A build from a clean clone at that commit reproduces every
file of `vendor/codemirror-lang-lisp-0.1.0.tgz` byte for byte, though
`llezer` keeps no lock file and its build tools resolved afresh: rollup
2.80.0, @lezer/generator 1.8.1, rollup-plugin-ts 3.4.5 and TypeScript
4.9.5, under Node 20.

`npm pack` does not make the same package: `llezer`'s `package.json`
names no `files`, so it would add `build/` and `webpack.config.js` to the
four files of `dist/`, the licence, the README and `package.json` that the
vendored package holds. The vendored tarball is in GNU format, with its
entries sorted by name and dated 2000-01-01, owned by user 0. A `tar`
command fixing those, piped through `gzip -n` at its default level,
recreates it byte for byte, so that its SHA-256 and the SHA-512 the
interface's lock file records both match.
`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/vendor/README.md@9e79e39`
names the repository and commit, gives the build and packing commands —
run as written in a scratch clone, they gave the recorded digest — and
says that a replaced tarball needs `npm install` to record its new digest
in the lock file. `a957b97` was not yet pushed to `llezer`'s repository
on GitHub when the README was written.

### `.gitignore`

`.gitignore@bdb52b3` was rewritten to name editor files, compiled Lisp,
`node_modules/`, the client tests' fixtures, the pragmatic-dnd interface's
bundle, and the two stylesheets `retrieve-flat-source` downloads into
`ui-browser/static/`. The rules for the tracked bundles, for lock files,
for hidden files one level down, and for the old builds' `main.js`,
`portal.js` and `style-assets` are gone, and `ui-browser/static/`'s own
untracked `.gitignore`, which ignored everything in that directory, was
deleted.

Before the change, the files the old rules hid were listed, and compared
with those the new rules hide. They are the same, but for the old
`static/.gitignore` itself and three local items in `ui-browser/static/`
that its blanket rule had hidden — a symbolic link into `/tmp`, an
`old-delete/` directory and `test.txt` — which the owner removed. No
tracked file is ignored any longer; the old rules had ignored the two
tracked bundles. The pragmatic-dnd bundle stays untracked, as the plan
has it, though `ext.js` includes it: a fresh clone serves the tracked
`ext.js`, and rebuilding `ext.js` needs npm in any case (SEED-D85).

### Packing

`git gc` packed the repository's loose objects: `.git` went from 62 MB to
20 MB, with one pack of 6,351 objects, 18.81 MiB, and 24 loose objects
left, 180 KiB, too recent to prune. The whole history therefore packs to
about 19 MiB, not the 5.6 MB SEED-D84 gives: that was the size of the one
pack that existed, which held 2,348 objects, while the other 4,269,
about 54 MiB loose, included the large files. A rewrite of history would
save more than the plan reckoned; the plan's other reasons for keeping
history as it is — the pinned references in Seed's and Classic's
documents, and a public repository others may have cloned — are
unchanged.

### Verification

Each test system passed in a fresh image, with the baseline's counts: 774
checks in the six systems, and 48 jsdom tests. The portal, served on port
9191 from a fresh image, gave the same output as at the baseline to the
check by keyboard in jsdom, with no error logged. `compass check`
reported nothing.

### Files

Table: Files changed in step 2, at `bdb52b3` and `9e79e39`.

| File | Action | Description |
|---|---|---|
| `portals/portal.demo1/ui-browser/npm-interfaces/llezer`, `lezer-common-lisp` | Removed | Submodule entries; the clones moved out of the tree |
| `.gitignore` | Modified | Names only what is not tracked |
| `portals/portal.demo1/ui-browser/static/.gitignore` | Deleted | Untracked; its rules moved to the root |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/vendor/README.md` | **New** | The packed grammar's source, and how to rebuild it |


## Update 2026-12-06 — Step 3: production builds

Landed at `e395d92`. The vendor bundles are production builds, with no
`eval` and no inlined source maps (SEED-D86), and `ext.js`, which joins
them, is rebuilt.

### The builds

The webpack configurations of the CodeMirror, ProseMirror and
pragmatic-dnd interfaces
(`portals/portal.demo1/ui-browser/npm-interfaces/codemirror/webpack.config.js@e395d92`, and the same file in the
other two) now set `mode: "production"` and no devtool, with a comment
saying that a build with `--mode development` gives source maps for local
debugging.

The ProseMirror interface could not have been rebuilt after `npm ci`, as
the plan has each interface rebuilt: its `package.json` named no webpack,
and its `node_modules/.bin/webpack` was a dangling link, so its bundle had
been built with a webpack from elsewhere. It now names webpack 5.98.0 and
webpack-cli 6.0.1 as development dependencies, the versions the
pragmatic-dnd interface locks (`portals/portal.demo1/ui-browser/npm-interfaces/prosemirror/package.json@e395d92`).
Its lock file gained webpack and its dependencies, 116 entries, and every
ProseMirror library kept the version it had. This addition was not in the
plan.

Each interface was built after `npm ci`, then built again: each second
build was identical to the first. Before anything was changed, `ext.js`
was rebuilt from the old bundles through the portal's `:ext-js`
provision, and reproduced the tracked file exactly; after the bundles were
rebuilt, it was rebuilt twice, identically. The provision was run from
the portal's directory, where `retrieve-flat-source` finds the tracked
libraries in `ui-browser/static/`, so that nothing was downloaded and
those files were left unchanged — the fault SEED-0019 records, that it
looks for them relative to the current directory, is step 4's to correct.

Table: The bundles and `ext.js` before and after step 3.

| File | Before | After | After, with gzip |
|---|---|---|---|
| CodeMirror interface, `iface.bundle.js` | 3,852,062 bytes | 552,216 bytes | 187,188 bytes |
| ProseMirror interface, `iface.bundle.js` | 1,468,000 bytes | 199,236 bytes | 59,872 bytes |
| pragmatic-dnd interface, `iface.bundle.js`, not tracked | 293,851 bytes | 21,893 bytes | 6,531 bytes |
| `ui-browser/build/ext.js` | 6,155,320 bytes | 1,314,752 bytes | — |

The CodeMirror and pragmatic-dnd bundles have the sizes SEED-0019
measured for production builds; the ProseMirror bundle is 261 bytes
smaller than the plan's 199,497, built with the webpack it now names.
webpack warns that the CodeMirror bundle exceeds its recommended size of
244 KiB, which is advice, not an error. The compressed sizes are with
`gzip -9`. The tracked files come to 5,696,470 bytes, from 28,117,079 at
the baseline.

### `eval` that remains

None of the rebuilt bundles contains `eval`. `ext.js` still contains two
calls, in libraries it joins as they are: one in canvas-datagrid, and one
in htmx, which evaluates `js:` expressions with it. The page's `#main`
uses such an expression in its `hx-vals`
(`platform/browser/pla.browser.maple/maple.lisp:build-static-page@e395d92`),
so a Content Security Policy that forbids `eval` would still break the
page after this step. That is outside SEED-0019 (Outstanding Work).

### Verification

The bundles were loaded in jsdom, old and new, and the globals each
defines compared: each bundle, and `ext.js` as a whole, define the same —
`createCodemirror` and `python`; `createProsemirror`; the drag-and-drop
functions; and, in `ext.js`, `htmx`, `Alpine`, `Mousetrap`, `Dygraph` and
`canvasDatagrid` beside them. No test exercises the ProseMirror or
pragmatic-dnd bundles otherwise.

Each test system passed in a fresh image, with the baseline's counts: 774
checks in the six systems, and 48 jsdom tests, which load the rebuilt
CodeMirror bundle and exercise the editor's keymap at the lowest
precedence. The portal, served on port 9191 from a fresh image, served
the new `ext.js`, and the check by keyboard in jsdom — which enters and
leaves the real CodeMirror editor from it — gave the same output as at the
baseline, with no error logged. `compass check` reported nothing.

### Files

Table: Files changed in step 3, at `e395d92`.

| File | Action | Description |
|---|---|---|
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/webpack.config.js`, `prosemirror/webpack.config.js`, `pragmatic-dnd/webpack.config.js` | Modified | Production mode, no devtool |
| `portals/portal.demo1/ui-browser/npm-interfaces/prosemirror/package.json`, `package-lock.json` | Modified | webpack and webpack-cli as development dependencies |
| `portals/portal.demo1/ui-browser/npm-interfaces/codemirror/build/iface.bundle.js`, `prosemirror/build/iface.bundle.js` | Modified | Rebuilt for production |
| `portals/portal.demo1/ui-browser/build/ext.js` | Modified | Rebuilt |


## Update 2026-12-06 — Step 4: fetching libraries

Landed at `9665a54`. Each of the browser's libraries is pinned to a
version and checked against its SHA-256 digest, and is downloaded once
(SEED-D89).

### The digests

Each digest was established as SEED-0019 describes. For htmx, Alpine,
Mousetrap, Dygraph and Bulma, the file was taken from its npm package's
tarball, after the tarball was checked against the integrity digest the
registry publishes; in each case the file in the tarball, the file at the
entry's address, and the copy in `ui-browser/static/` were identical.
Mousetrap's old address, which named no version, serves the same bytes as
`mousetrap@1.6.5` on unpkg, where its entry now points.

Bulmaswatch did not go as the plan expected. No release on npm matches
the stylesheet Seed uses, which `ext.css` joins: it is the yeti theme's
build on the theme's site, from the `gh-pages` branch of its repository,
commit `9f39263` of 2020-06-16 ("build css with #81 merged"), built
against Bulma 0.8.1, where npm's latest release, 0.8.1, holds a build
against Bulma 0.8.0. Rather than change the stylesheet, its entry names
that commit's file on GitHub, by its full hash, as the owner chose. With no
registry digest to check it against, its digest rests on GitHub's and
jsDelivr's copies of that commit's file agreeing with the local copy.

Table: The browser's libraries, as `*flat-sources*` names them at `9665a54`.

| Key | Source | File | SHA-256 |
|---|---|---|---|
| `:htmx` | npm's `htmx.org` 1.9.12, from unpkg | `dist/htmx.min.js` | `449317ad…a2a452` |
| `:alpine` | npm's `alpinejs` 3.14.8, from unpkg | `dist/cdn.js`, written as `alpine.js` | `075a34ef…477db9` |
| `:mousetrap` | npm's `mousetrap` 1.6.5, from unpkg | `mousetrap.min.js` | `dac68f8e…10bfc1` |
| `:dygraph` | Dygraph 2.2.1, from dygraphs.com | `dist/dygraph.min.js` | `79022073…5a6510` |
| `:bulma` | npm's `bulma` 1.0.4, from unpkg | `css/bulma.min.css` | `67fa26df…914bee` |
| `:bulma-theme-yeti` | Bulmaswatch's repository at commit `9f39263`, from GitHub | `yeti/bulmaswatch.min.css` | `53c8aee4…0787b1` |

### Retrieval

`platform/browser/pla.browser.common/common.lisp:retrieve-flat-source@9665a54`
takes entries of the form `(key address &key file sha256)`
(`platform/browser/pla.browser.maple/maple.lisp@9665a54`, `*flat-sources*`).
It looks for each library at the pathname it writes it to, under the
portal's directory, whatever the current directory; checks a file present
against its entry's digest before using it; and otherwise fetches the
library's octets, undecoded
(`platform/browser/pla.browser.common/common.lisp:fetch-octets@9665a54`,
with Dexador's `:force-binary`), checks their digest with Ironclad, and
writes them. A digest that is not the entry's signals
`flat-source-mismatch`, with the restarts `fetch-again`, which fetches the
library again and checks it, and `use-anyway`, which uses it as it is; an
entry that names no digest is refused. The function that fetches, and the
portal's directory, are parameters, so that tests need neither the
network nor the portal's tree. `pla.browser.common` now depends on
Ironclad. Its callers in `portals/portal.demo1/demo1.lisp` call it as
before, and needed no change; `systems/abcd` and `systems/demo.sheet`
import it and the list without calling it.

`pla.browser.common` cannot be loaded on its own: its package uses
`seed.generate`, which its system definition does not name. It has loaded
because `pla.browser.maple` loads `seed.generate` first. The fault
predates this step, and is left to step 5, which revises the systems'
definitions.

### Verification

`test/test-sources.lisp@9665a54` adds the suite `client-sources` to
`seed.client.test`, which its fast run, without Node, includes: 11 tests,
40 checks. They cover a library fetched when its digest matches, and
written under its entry's file name; one refused when its digest differs,
with nothing written; one present, not fetched; one found where it is
written, from another current directory; one present with the wrong
digest, refused, then fetched again or used as it is through the
restarts; a list of keys; an entry with no digest; every entry pinned to a
version or commit, with a digest of 64 hexadecimal digits; and the four
tracked libraries matching their entries' digests. Run against three
mutants — fetched octets not checked, a file present not checked, and a
file looked for relative to the current directory, the fault this step
corrects — each failed the tests meant for it.

Two checks were made end to end. With fetching made to signal an error,
the portal's `:ext-js` and `:css-base` provisions, run from a directory
other than the portal's, built `ext.js` and `ext.css` without fetching,
identical to the tracked files. And the six libraries, fetched from their
addresses into a scratch directory, passed their checks and were
identical to the portal's copies.

Each test system passed in a fresh image: `seed.client.test` with 63
checks, 40 of them new, and 48 jsdom tests, and the others with the
baseline's counts. The portal, served on port 9191 from a fresh image,
gave the same output as at the baseline to the check by keyboard in
jsdom, with no error logged. The new code compiles without warnings.

### Files

Table: Files changed in step 4, at `9665a54`.

| File | Action | Description |
|---|---|---|
| `platform/browser/pla.browser.common/common.lisp` | Modified | `retrieve-flat-source`, pinned and checked; `flat-source-mismatch` |
| `platform/browser/pla.browser.common/package.lisp` | Modified | The condition and its restarts exported |
| `platform/browser/pla.browser.common/pla.browser.common.asd` | Modified | Depends on Ironclad |
| `platform/browser/pla.browser.maple/maple.lisp` | Modified | `*flat-sources*`, with versions and digests |
| `test/test-sources.lisp` | **New** | The suite `client-sources` |
| `test/helpers-client.lisp`, `test/package-client.lisp`, `test/seed.client.test.asd` | Modified | The suite, its helpers, and the fast run |


## Update 2026-12-06 — Step 5: the systems' metadata

Landed at `bb50a1b`. Each system's definition names its author and says
what the system is.

### Descriptions and authors

Nine definitions still carried Quickproject's placeholder description,
"Describe … here", and seven of them its placeholder author, "Your Name
<your.name@example.com>". Each was given a description of what the system
is, read from its components and its main source, and the authors were
given as the other systems give them.

Table: The descriptions given at `bb50a1b`.

| System | Description, in short |
|---|---|
| `seed.generate` | Seed's core: the `seed` and `branch` macros, growing a branch's output, adapters, and Philo's file access |
| `seed.modulate` | Seed's first interface grammar, in use until `seed.modulate2` supplants it |
| `pla.browser.common` | Tools shared by the browser platforms, among them downloading the browser's libraries |
| `pla.browser.maple` | The browser platform: a portal's page, styles and client, the keyboard's manifest, and the editors' interfaces |
| `portal.demo1` | The demonstration portal |
| `seed.access` | The `authorize` macro, which gates a portal's interface |
| `seed.contact.http` | The HTTP service through which a portal's page renders views and posts to branches, and which serves its static files |
| `abcd` | Chart analyses of currency prices, each from a template, computed with April and charted with `app.chart` |
| `demo.sheet` | A demonstration of spreadsheet cells, graphs and charts, computed with April over price data |

The licence fields were left as they are (SEED-O75), as were the template
variables of `templates/template.charts/system.asd`, which Quickproject
fills when it makes a system from the template. `demo.access` and
`seed.modulate2` already had descriptions of what they are.

### `pla.browser.common`'s dependency

Step 4 found that `pla.browser.common` could not be loaded on its own,
since its package uses `seed.generate`, which its definition did not name.
`platform/browser/pla.browser.common/pla.browser.common.asd@bb50a1b` now
names it, with a comment saying why, and the system loads on its own.

### Verification

Each changed definition was loaded, and ASDF gave the new author and
description for each. Each test system passed in a fresh image, with the
counts of step 4: 69, 394, 124, 49, 115, and 63 checks with 48 jsdom
tests. The portal, served on port 9191 from a fresh image, gave the same
output as at the baseline to the check by keyboard in jsdom, with no error
logged. `compass check` reported nothing.

### Files

Table: Files changed in step 5, at `bb50a1b`.

| File | Action | Description |
|---|---|---|
| `generate/seed.generate.asd`, `modulate/seed.modulate.asd`, `portals/portal.demo1/portal.demo1.asd`, `seed.contact.http/seed.contact.http.asd`, `systems/abcd/abcd.asd`, `systems/demo.sheet/demo.sheet.asd` | Modified | Description and author |
| `platform/browser/pla.browser.common/pla.browser.common.asd` | Modified | Description, author, and the dependency on `seed.generate` |
| `platform/browser/pla.browser.maple/pla.browser.maple.asd`, `seed.access/seed.access.asd` | Modified | Description |


## Update 2026-12-07 — Step 6: the tests

Landed in two commits: the defects the review found and the links from the
main systems at `4c441e9`, and the assertions converted to cl-hamcrest's
matchers, with Square's block in `AGENTS.md`, at `b887c8e` (SEED-D91).

### The review

The six test systems were reviewed against Square with the `square-review`
skill, by three reviewers reading two systems each. All six were
non-conforming on the three counts SEED-D91 expected — no cl-hamcrest, the
`is`-versus-`assert-that` rule not followed, no `test-op` link from a main
system — and otherwise close to conforming: no homegrown assertion
framework, no bare `sleep`, no `handler-case` with `fail`, no exact
assertion on a report string, and a docstring stating an invariant on every
test. The reviewers listed about 170 places where Square's rule calls for a
matcher, and what should stay `is`; nine defects that made tests unreliable
or misleading; and nits, which are recorded under Outstanding Work.

The review found that the Quicklisp release of cl-hamcrest has no
`hamcrest/fiveam`, `has-accessors` or `instance-of`; only the phantomics
fork, which Classic already uses, does. It also found that Square had no
matcher for inclusion: a check that a list includes a member could not sit
inside a composite matcher, nor could "every member" be stated without the
vacuous `(is (every …))`. Before the conversion, the fork gained
`has-item`, `has-items` and `every-item`, and Square was amended to take
them, in its Membership Matchers Plan (SQUARE-0003: SQUARE-D6 blesses the
three, SQUARE-D7 names the fork as the provider of the vocabulary, and
SQUARE-D8 gives Square its version, 0.2.0). The conversion followed the
amended standard (SQUARE-0001, version 0.2.0), against the fork at
`03b47a9`.

### The defects, at `4c441e9`

Table: The defects the review found, and their corrections.

| Defect | Correction |
|---|---|
| `run-suite` with a name that names no suite ran nothing and reported success, in all six systems | `%resolve-suite-name` signals an error unless the name names a suite (`test/helpers-m2.lisp:%resolve-suite-name@4c441e9`, and likewise in each helpers file); a test in each system's root suite, `run-suite-rejects-unknown-names`, failed before the correction |
| `with-source-root`, added in step 4, drew its directory's name from the default random state, so fresh images reused names, and did not empty the directory first | A freshly seeded random state, and the directory emptied before and after (`test/helpers-client.lisp:with-source-root@4c441e9`) |
| A bridge test was named `labels`, `CL:LABELS`, in FiveAM's global registry | Renamed `field-labels` |
| `edit-view-has-the-panel` compared the article's date with the clock's, and could fail at midnight | Compares the article's own creation date |
| Two tests checked the whole image's keyword package for a name anything could intern | Each checks the name absent first; the CMS's uses a name nothing else would intern, and modulate2's unintern its name in an `unwind-protect` |
| `removing-the-last-category-refused` checked Save after Update in one session, so Save's check could pass on Update's leftover error | Split into `update-refuses-removing-the-last-category` and `save-refuses-removing-the-last-category`, each from a fresh session |
| `branch-context-restored-after-call` assumed the global context was NIL beforehand | Binds a known context, and checks it is restored |
| Docstrings promised checks their tests did not make | The tests check them: an entering atom's label and input; a sequence's items; the header of an atom with controls; all four trigger keys; that Hyper forms no combo; and the manifest read from the page itself (`test/helpers-client.lisp:page-attribute@4c441e9`); three docstrings describing mechanics or history reworded |
| The jsdom tests ran in Node with no timeout | Launched and polled against a deadline of 300 seconds, and ended if they overrun (`test/helpers-client.lisp:run-node-tests@4c441e9`); Node 20.0 has no `--test-timeout`. With a deadline of one second, the overrun was reported and no Node process was left |

The six main systems — `seed.generate`, `seed.modulate2`, `seed.keys`,
`seed.bridge.classic`, `pla.browser.maple` for the client's tests, and
`portal.demo1` for the CMS's, since it loads the CMS branch — gained
`:in-order-to` links to their test systems
(`keys/seed.keys.asd@4c441e9`, and likewise), so that
`asdf:test-system` on each runs its tests.

### The conversion, at `b887c8e`

Each test system depends on `hamcrest/fiveam` and imports `assert-that` and
only the matchers it uses. The assertions were converted where Square's
rule calls for a matcher, and not wholesale, by three agents working from
the review's lists, then checked; the owner decided that:

- membership in a BY or AS list is folded into the matcher stating the
  rest of the contract as `has-item`, so that it still means "includes";
- a list of one element whose exact contents are the result is converted
  to `contains`, like longer ones;
- a vacuous `(is (every …))` becomes `every-item`.

Table: The kinds of conversion, at `b887c8e`.

| Kind | Example |
|---|---|
| Several accessors of one manifestation or Classic article | `(assert-that m (instance-of 'mfn-atom (has-accessors 'mfn-value "hello" 'mfn-by (contains :observing))))` |
| Membership folded in | `(has-accessors 'mfn-by (has-item :entering) 'mfn-value "Hello")` |
| Plists: control values, contexts, field descriptors, the envelope's output and place | `(has-plist-entries :collection :article :action :save)` |
| Parsed JSON | `(has-hash-entries "index" 3 "articleKind" "post")` |
| Several attributes of one rendered node | `(assert-that (tree-attrs node) (has-plist-entries :role "form" …) (hasnt-plist-keys :x-init))`, through a new helper (`test/helpers-m2.lisp:tree-attrs@b887c8e`) |
| Lists whose exact contents are the result | `(assert-that (philo p :items :region t) (contains '(a) '(x y z) '(c)))` |
| Errors, exactly or among others | `(contains (has-plist-entries :field :keywords :collection :article))` |
| Every member | `(every-item (has-accessors 'mfn-by (has-item :observing)))` |

`is` stays for scalars, single attributes and accessors, notation values
in the keys system, golden masters, `search` containment, predicates, and
absences no matcher expresses. Several checks became stricter: error
replies must be strings and errors name their collection; Philo's three
offset tests check the whole region, so that nothing extra was written;
the manifest's `opaque` must be present and exactly `true`; both of a
reduced sequence's controls are checked, where one was; and a reported
visited map is checked whole. The branch context's plist is checked by its
entries and its length, so that its exact key set stays the contract while
its order, incidental to a plist, no longer is. In
`sibling-keys-are-distinct`, a check that passed vacuously when there were
no groups now asserts that there are groups, then compares each group's
keys with themselves without duplicates.

`AGENTS.md@b887c8e` gained Square's block, with Seed's facts: the shared
test directory, a known deviation (SEED-O76); the six test systems and the
main systems that run them; the run commands; the phantomics fork at
`03b47a9` or later; and Square's version, 0.2.0.

### Verification

Each converted assertion was checked to fail on wrong values. Four mutants
of the code under test, each run against the suites it concerns, failed
the converted assertions meant for them: a view's root without its region
attribute; a control's label altered; the bridge's observed fields made
`:entering`, which failed five bridge tests; and a manifest's `opaque`
given as anything but a boolean.

Table: The test systems after step 6, run through their main systems, at `b887c8e`.

| Main system | Test system | Checks before | Checks after | Result |
|---|---|---|---|---|
| `seed.generate` | `seed.generate.test` | 69 | 65 | All pass |
| `seed.modulate2` | `seed.modulate2.test` | 394 | 320 | All pass |
| `seed.keys` | `seed.keys.test` | 124 | 117 | All pass |
| `seed.bridge.classic` | `seed.bridge.classic.test` | 49 | 31 | All pass |
| `portal.demo1` | `seed.cms.test` | 115 | 106 | All pass |
| `pla.browser.maple` | `seed.client.test` | 63, and 48 jsdom tests | 59, and 48 jsdom tests | All pass |

The counts are those of step 5 and those after; the defects' corrections
first added 25 checks, and the conversion, folding several `is` forms into
one `assert-that`, then removed more. Each system was run in a fresh image
with `asdf:test-system` on its main system. The portal, served on port
9191 from a fresh image, gave the same output as at the baseline to the
check by keyboard in jsdom. `compass check` reported nothing.

### Files

Table: Files changed in step 6, at `4c441e9` and `b887c8e`.

| File | Action | Description |
|---|---|---|
| `test/helpers.lisp`, `helpers-m2.lisp`, `helpers-keys.lisp`, `helpers-bridge.lisp`, `helpers-cms.lisp`, `helpers-client.lisp` | Modified | `run-suite` refuses unknown names; `with-source-root`, `page-attribute`, `run-node-tests`; `tree-attrs` |
| `test/test-*.lisp`, all eleven | Modified | The defects' corrections; the conversion |
| `test/package*.lisp`, all six | Modified | `assert-that` and the matchers used |
| `test/seed.*.test.asd`, all six | Modified | Depend on `hamcrest/fiveam` |
| `generate/seed.generate.asd`, `modulate2/seed.modulate2.asd`, `keys/seed.keys.asd`, `bridge.classic/seed.bridge.classic.asd`, `platform/browser/pla.browser.maple/pla.browser.maple.asd`, `portals/portal.demo1/portal.demo1.asd` | Modified | `:in-order-to` links to their tests |
| `AGENTS.md` | Modified | Square's block |


## Update 2026-12-08 — Step 7: the documents

Landed at `a174468`, completing SEED-0019.

### Open questions resolved

Seven open questions had answers since accepted and built, but recorded no
resolution. Compass makes recording one a person's act, so the resolutions
were drafted, each naming the accepted record that answers it and the
commit that built it, and the steward recorded them, as a dated
`**Resolution:**` line at the end of each record — the form Compass gives a
critique's findings, which it alone defines.

Table: The open questions resolved at `a174468`.

| Question | Answered by | Built at |
|---|---|---|
| SEED-O20, the bridge's granularity | SEED-DRAFT-classiccms-D19: fields for slots, composed by the branch into the instance's form | `b25e85b` |
| SEED-O46, how constraints are written | SEED-DRAFT-classiccmslog-D9: on the BY axis | `0c00316` |
| SEED-O47, how errors are represented | SEED-DRAFT-classiccmslog-D10: annotations the medium renders | `0c00316` |
| SEED-O50, generated handlers or one listener | SEED-D27, as revised, with SEED-D31: one delegated listener | `d4ae092` |
| SEED-O55, the navigation model | SEED-D40, SEED-D38, SEED-D34 and SEED-D71 | `133ace4`, `028c690` |
| SEED-O56, reaching the control banks by keyboard | SEED-D61, refined by SEED-D70 | `028c690` |
| SEED-DRAFT-classiccms-O11, keymaps and the text editors | SEED-D60 | `17ea41e`, `028c690` |

Three of the answering records and one of the questions are accepted but
still carry provisional identifiers; once numbered, the references to them
will be reported as stale aliases until they are rewritten.

### Stale lines corrected

- SEED-0017's abstract said none of it was built; it now says that its
  initial implementation, step 8 of SEED-0015, landed at `028c690`, and
  the rest is not yet built (`doc/Arch.Keymaps.md@a174468`).
- `AGENTS.md` said Seed federates with no repositories; the owner
  corrected it at `4c441e9` to the five `compass.sexp` lists: VOX, ORIGIN,
  SPECOPS, CLASSIC and LEXTER.
- SEED-0019 cited Square by its old file name, `Square.md`; it now cites
  `Spec.Square.md` as SQUARE-0001, version 0.2.0, with the Membership
  Matchers Plan, SQUARE-0003, beside it (`doc/Plan.LegacyCleanup.md@a174468`).

### Files

Table: Files changed in step 7, at `a174468`.

| File | Action | Description |
|---|---|---|
| `doc/Survey.ClassicInterface.md`, `doc/Plan.ClassicCMS.md`, `doc/Log.ClassicCMS.md` | Modified | The seven resolutions, recorded by the steward |
| `doc/Arch.Keymaps.md` | Modified | The abstract's statement of what is built |
| `doc/Plan.LegacyCleanup.md` | Modified | Square cited as SQUARE-0001 and SQUARE-0003 |
| `doc/Log.LegacyCleanup.md` | Modified | Step 6's account |


## SEED-0019, complete

Table: SEED-0019's goals, and how each was met.

| Goal | Met |
|---|---|
| Every tracked file is used by something, or is a source a person edits | 54 files removed at step 1, after a search of the tree for each; five kept for later review, as the plan lists |
| The tracked vendor bundles are production builds, a fifth of their size, with no `eval` | At step 3: `ext.js` from 6,155,320 to 1,314,752 bytes, the bundles without `eval`. Two calls remain in libraries `ext.js` joins as they are, htmx and canvas-datagrid (Outstanding Work) |
| A fresh clone has no broken submodules, and `.gitignore` describes what is not tracked | At step 2 |
| Each downloaded library is pinned and checked, and downloaded once | At step 4 |
| Each system's definition names its author and says what it is | At step 5, with `pla.browser.common`'s missing dependency added |
| The test suites use cl-hamcrest where Square's rule calls for it, and `asdf:test-system` runs each system's tests | At step 6, with nine defects corrected and the review's nits recorded for later |
| The documents' open questions and status lines match what has been built and accepted | At step 7 |
| Seed behaves as before | After each step, every test system passed in a fresh image, and the check of the portal by keyboard in jsdom gave the baseline's output |

The tracked files went from 226, 28,117,079 bytes, to 176, 5,815,427
bytes, at `a174468`, the documents added since included;
`.git` from 62 MB to 20 MB once packed. History was kept as it is
(SEED-D84); the scan of it found no credential.


## Outstanding Work

- **The review's nits,** left from step 6 for the regrouping of the
  repository's layout (SEED-O76) or a later pass over the tests: about 20
  tests checking more than one behaviour; five suite descriptions that
  restate their names; file preambles that do not say whether their tests
  are pure; `run-all-tests` without `&key skip-slow` in five systems, and
  runners built on `run!` rather than `run`, `explain!` and
  `results-status`; `write-fixtures` exported beside the two runners;
  `signals error` where a narrower condition would be exact; three
  helpers in test files that other files depend on (`dx`, `field-named`,
  `tag-form`), and `field-named` in `helpers-bridge.lisp`, now unused;
  `local-time` used by the CMS's tests without being declared; and the
  client's digest test reaching `portal.demo1` by system name.
- **`eval` in the page,** outside SEED-0019: htmx evaluates the `js:`
  expression in `#main`'s `hx-vals`, and canvas-datagrid calls `eval`, so
  the page needs `'unsafe-eval'` under a Content Security Policy until
  `#main`'s values are given another way and canvas-datagrid is replaced
  or confined.
- **`llezer`'s commit `a957b97` pushed** to its repository on GitHub, so
  that the commit `vendor/README.md` names can be fetched: at the close of
  SEED-0019 its clone was still two commits ahead of GitHub.
- **SEED-0019's open questions:** the licence (SEED-O75); the test
  directory's layout (SEED-O76), with the regrouping of the top-level
  directories, which the plan leaves to later work; and the placeholder
  npm interfaces, xterm and atrament (SEED-O77).
- **The JavaScript distribution** that would serve prebuilt bundles, after
  which the vendor bundles and `ext.js` stop being tracked (SEED-D85).
