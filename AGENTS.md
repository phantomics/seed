## Documentation — Compass

Project documentation follows **Compass** (Common Ontological Model for Prose
Artifacts by Structural Standard). Use the `compass-*` skills rather than
improvising documents:

- `compass-author` — scaffold a new document (Survey/Eval/Plan/Log/Ref/Guide/
  Spec/Arch/Glossary/Memo) with correct front-matter and per-genre section
  shape.
- `compass-review` — the toolchain's checks plus a judgment-level review before
  accepting a doc.
- `compass-lookup` — resolve identifiers, sections, records, and references.

The skills carry the standard and its reference bundle. Load @Compass.md on
demand only if you need the source text — do not preload it.

Run `compass check` before finishing any change to the documentation, and fix
the errors it reports in the files you changed. `compass help` lists the other
commands (`show`, `outline`, `refs`, `index`, `next`, `rules`, and others).
Numbers are assigned with `compass assign` only when a person asks for it; never
edit the ledger, `doc/REGISTRY.sexp`, by hand.

Project-specific facts the skills cannot infer:

- Compass namespace: SEED
- Docs directory: doc/                       <!-- flat; grouping via front-matter -->
- The `compass` command: on the PATH (`~/.local/bin/compass`)
- Federated repositories (if any): VOX (`../vox`), ORIGIN (`../origin`),
  SPECOPS (`../specops`), CLASSIC (`../classic`), LEXTER (`../lexter`)

Essentials (full rules in Compass.md): every document opens with a §7 YAML
front-matter block; genre and status use the controlled vocabularies; decision
records are ADR-shaped (`D`-records); new documents and their records keep
provisional `<NAMESPACE>-DRAFT-<slug>` identifiers until a steward assigns
numbers; code references in Log/Plan are commit-pinned (`path:symbol@revision`),
never bare line numbers; documents authored with LLM help carry `provenance:`;
an assistant never sets `approved-by` or an authoritative status.

## Testing — Square (Common Lisp)

Automated tests in this project follow **Square** (Software QUality Assurance
Regimen & Ethos). Use the `square-*` skills rather than improvising a suite:

- `square-author` — scaffold the test system and write conforming `def-test`s.
- `square-review` — judgment-level conformance review before accepting tests.
- `square-run` — run the suite via the ASDF `test-op` seam and triage failures.

The skills carry the standard and its reference bundle. Load @Spec.Square.md on
demand only if you need the source text — do not preload it.

Project-specific facts the skills cannot infer:

- Compass namespace: SEED
- Test directory: test/, shared by eight test systems, each with its own package
  and helpers file (a known deviation, SEED-O76); an add-on in mod/ keeps its
  test system in its own test/ directory, mod/<add-on>/test/ (SEED-D131)
- Test-system form: a sibling system named for the system it tests, with
  `.test`: seed.generate.test, seed.modulate2.test, seed.keys.test,
  seed.bridge.classic.test, seed.contact.http.test, seed.client.test (for
  pla.browser.maple), seed.cms.test (for portal.demo1, which loads the CMS
  and wiki branches of demo.access) and seed.fin-chart.test (for abcd, whose
  branches portal.demo1 loads, and its analyses, abcd/analysis); and, in mod/,
  seed.app.fin-chart.test, seed.mod.fin-chart.test, seed.app.time.test and
  seed.app.decimal.test
- New systems: Quicklisp finds Seed's systems through the index of
  ~/quicklisp/local-projects, which a new .asd deep in the tree does not
  update; run `(ql:register-local-projects)` once after adding one
- Run command: `sbcl --non-interactive --eval '(asdf:test-system :seed.keys)'`,
  likewise for seed.generate, seed.modulate2, seed.bridge.classic,
  seed.contact.http, pla.browser.maple, portal.demo1, seed.app.fin-chart,
  seed.mod.fin-chart, seed.app.time and seed.app.decimal; abcd loads only
  under the portal's priority reader, so its tests run as
  `(asdf:test-system :seed.fin-chart.test)`; seed.client.test also
  runs the client's jsdom tests in Node (`npm install` in test/client first),
  which `(seed.client.test:run-all-tests :skip-slow t)` leaves out, and
  seed.contact.http.test starts the HTTP service on a free port, which
  `(seed.contact.http.test:run-all-tests :skip-slow t)` leaves out
- cl-hamcrest: the phantomics fork at 03b47a9 or later, found by ASDF at
  ~/quicklisp/local-projects/cl-hamcrest      <!-- the Quicklisp release lacks
  hamcrest/fiveam, has-accessors, instance-of, and the membership matchers -->
- Square version: 0.2.0

Essentials (full rules in Spec.Square.md): FiveAM + cl-hamcrest only — no homegrown
assertion macros or alternative frameworks; every test isolated via a
`with-clean-*` fixture; no bare `sleep` in async tests (poll with a timeout);
every `def-test` opens with a docstring stating the invariant it proves;
inclusion is `has-item`/`has-items` and "every member" is `every-item`, never a
vacuous `(is (every …))`.
