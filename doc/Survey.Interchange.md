---
id:            SEED-DRAFT-interchange
title:         "Interchange: Seed's Boundaries and Formats"
genre:         Survey
scope:         project
project:       Seed
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0001
  - SEED-0005
  - SEED-0008
  - SEED-0009
  - SEED-0011
  - SEED-0012
  - SEED-0015
  - SEED-0017
  - SEED-0021
  - SEED-0023
  - SEED-0024
  - VOX-DRAFT-vox
  - ORIGIN-0003
  - ORIGIN-0004
  - ORIGIN-0006
  - ORIGIN-0008
  - ORIGIN-0012
  - ORIGIN-0016
  - LEXTER-0016
  - LEXTER-0028
  - LEXTER-0029
open-questions:
  - SEED-DRAFT-interchange-O1
  - SEED-DRAFT-interchange-O2
  - SEED-DRAFT-interchange-O3
  - SEED-DRAFT-interchange-O4
  - SEED-DRAFT-interchange-O5
  - SEED-DRAFT-interchange-O6
  - SEED-DRAFT-interchange-O7
  - SEED-DRAFT-interchange-O8
  - SEED-DRAFT-interchange-O9
  - SEED-DRAFT-interchange-O10
  - SEED-DRAFT-interchange-O11
  - SEED-DRAFT-interchange-O12
  - SEED-DRAFT-interchange-O13
  - SEED-DRAFT-interchange-O14
cites:
  - title:     "Fuel"
    locator:   "https://github.com/theseion/Fuel at commit 0a6d844d (README.md, docs/); release notes for 4.0.0, https://theseion.github.io/Fuel/releases/4.0.0/ (consulted December 2026)"
    external:  true
  - title:     "Fuel: a fast general purpose object graph serializer"
    locator:   "M. Dias, M. Martinez Peck, S. Ducasse and G. Arévalo, Software: Practice and Experience 44 (2014), https://rmod-files.lille.inria.fr/Team/Texts/Papers/Dias14a-Official-SPE-Fuel.pdf"
    external:  true
  - title:     "STON: Smalltalk Object Notation"
    locator:   "S. Van Caekenberghe, ston-paper.md (2012) and code in https://github.com/svenvc/ston at commit cd74c2cf"
    external:  true
  - title:     "Tonel"
    locator:   "https://github.com/pharo-vcs/tonel at commit 2c49370d"
    external:  true
  - title:     "Deep Into Pharo, chapter 7: Monticello"
    locator:   "Pharo books, 2023 edition, https://books.pharo.org/deep-into-pharo/ (consulted December 2026)"
    external:  true
  - title:     "FAQ: FileOut Code Format"
    locator:   "Squeak wiki, https://wiki.squeak.org/squeak/1105 (updated April 2020; consulted December 2026)"
    external:  true
  - title:     "GemBuilder for Smalltalk User's Guide 8.4, chapters 3 and 4"
    locator:   "GemTalk Systems, https://downloads.gemtalksystems.com/docs/GBS/8.x/GBS-VW-UsersGuide-8.4/ (consulted December 2026)"
    external:  true
  - title:     "GemStone/S 64 Bit Programmer's Guide 3.7, chapter 11: Class Creation, Versions, and Instance Migration"
    locator:   "GemTalk Systems, https://downloads.gemtalksystems.com/docs/GemStone64/3.7.x/GS64-ProgGuide-3.7/ (consulted December 2026)"
    external:  true
  - title:     "Seamless"
    locator:   "https://github.com/pharo-ide/Seamless at commit 21db1bf3 (README.md and the transfer strategies)"
    external:  true
  - title:     "Seamless: A Reflective Middleware for Pharo (draft)"
    locator:   "N. Papoulias, 2015, https://inria.hal.science/hal-01145792"
    external:  true
  - title:     "Glamorous Toolkit book"
    locator:   "feenk, https://book.gtoolkit.com/ — pages on Remote Phlow, Phlow for Python, the LanguageLink protocol, LanguageLink lifetimes and garbage collection, the GemStone inspector, and Lepiter storage (consulted December 2026)"
    external:  true
  - title:     "Glamorous Toolkit: remote Phlow, gt4gemstone, wire encoding, Lepiter and PythonBridge"
    locator:   "github.com/feenkcom: gtoolkit-remote at commit c653be3c, gt4gemstone at 90534cb7, gtoolkit-wireencoding at 80079519, lepiter at f0c12f70, PythonBridge at 7827f679"
    external:  true
  - title:     "Restful Objects Specification"
    locator:   "D. Haywood, version 1.0.0 (June 2012), https://www.restfulobjects.org/spec/1.0/; version 1.1 draft, restfulobjects-spec.pdf at commit 10312bca (2021, unfinished)"
    external:  true
  - title:     "Apache Causeway: Restful Objects viewer"
    locator:   "https://github.com/apache/causeway at commit 5d55230b, viewers/restfulobjects"
    external:  true
  - title:     "Naked Objects Framework"
    locator:   "https://github.com/NakedObjectsGroup/NakedObjectsFramework at commit d162ee11 (the Restful API document and the Angular client)"
    external:  true
  - title:     "The Domain Model as REST Anti-pattern"
    locator:   "R. Öberg, DZone, 8 December 2010, https://dzone.com/articles/domain-model-rest-anti-pattern"
    external:  true
  - title:     "SLIME"
    locator:   "https://github.com/slime/slime at commit 6234c9d3 (swank.lisp, swank/rpc.lisp, swank/backend.lisp, slime.el, contrib/swank-presentations.lisp)"
    external:  true
  - title:     "SLY"
    locator:   "https://github.com/joaotavora/sly at commit 70350623 (README.md, slynk/slynk-rpc.lisp, contrib/slynk-mrepl.lisp)"
    external:  true
  - title:     "SLIME is insecure and easily allows local attackers to execute arbitrary code"
    locator:   "SLIME issue #286, https://github.com/slime/slime/issues/286 (2015–2019; consulted December 2026)"
    external:  true
  - title:     "Messaging in Jupyter"
    locator:   "jupyter_client, docs/messaging.rst at commit e713c9e7 (specification version 5.5), https://jupyter-client.readthedocs.io/en/latest/messaging.html"
    external:  true
  - title:     "The Notebook file format"
    locator:   "nbformat, docs/format_description.rst and sign.py at commit cfb73afd"
    external:  true
  - title:     "Widget messaging protocol"
    locator:   "ipywidgets, packages/schema/messages.md at commit 8ada3542"
    external:  true
  - title:     "JupyterLab rendermime"
    locator:   "jupyterlab, packages/rendermime and packages/rendermime-interfaces at commit 4dadf066"
    external:  true
  - title:     "Integrating your objects with IPython"
    locator:   "IPython, docs/source/config/integrating.rst at commit 65fa4887"
    external:  true
  - title:     "Security in the Jupyter Server"
    locator:   "https://jupyter-server.readthedocs.io/en/latest/operators/security.html (consulted December 2026)"
    external:  true
  - title:     "A Large-scale Study about Quality and Reproducibility of Jupyter Notebooks"
    locator:   "J. F. Pimentel, L. Murta, V. Braganholo and J. Freire, MSR 2019, https://leomurta.github.io/papers/pimentel2019a.pdf"
    external:  true
---

# Interchange: Seed's Boundaries and Formats

Seed exchanges data across several boundaries: with the browser, with
files, with Classic in the same image, between branches, and soon between
Lisp images. Between images it will use Vox, the declarative exchange of
the Psyche design program, which Seed's branch system is the first to
consume (VOX-DRAFT-vox, SEED-0009); the browser and files keep formats of
their own, and others may be added. This Survey takes stock of every
boundary, to place Vox among them: what crosses each one, in what form,
how identity and trust are handled, and who renders what arrives. It looks
at application and interface systems that have answered the same
questions — Smalltalk, Glamorous Toolkit, Restful Objects, Swank and
Jupyter — and leaves the fundamentals of data interchange, the carriers
and encodings beneath Vox, to Vox's own documents. A Survey is
exploratory and non-normative: it records the territory and its open
questions, and leaves the decisions to Plans.

## Motivation

**Vox is about to be built.** Its Survey stages it in-image first, with
Seed's branches as its first workload (VOX-DRAFT-vox, "What would be new
work"; SEED-0009, "Build stages"). What Seed needs of it — which payload
profiles, which symbols, what a remote failure looks like — should be
known before Vox's Plan is written, not discovered after.

**Vox is one boundary of several.** The branch Survey describes Seed's
interlinks between images (SEED-0009, "Interlinks via Vox"), and Vox's
Survey describes Seed's use of Vox from Vox's side ("Vox and Seed"). Neither
looks at the browser, at files, or at Classic, and so neither shows which
of Seed's rules about interchange are general and which belong to one
boundary. A rule that names from outside the image are never interned, for
one, is already kept by one of Seed's boundaries and broken by others
(see "The Browser"). And Origin, which administers images and the
processes within them, has already worked out much of what Seed needs: its
control vocabulary, Impulse, separates what is said from how it is
carried, and is the nearest model for Seed's own boundary with the
browser (see "Vocabularies and Formats").

**The form ontology is about to change.** The critique of the form
ontology proposes keeping only declared data and structured axes on the
manifestation tree, with the results of passes beside it (SEED-0023). That
tree, or the `fx` and `dx` forms that build it, is what would cross
between images (SEED-O17); what it may hold is a constraint on the
refactor as much as on Vox.

## Starting Point

Seed's boundaries at revision `4cbf770`:

Table: Seed's boundaries at `4cbf770`, what crosses each, and in what format.

| Boundary | Peer | What crosses | Format |
|---|---|---|---|
| Browser, inbound | The client in the browser | Requests to `/render/` and `/contact/`, each a system, a branch and an input; the envelope of drafts, focus and submissions | Form parameters; the envelope as JSON |
| Browser, outbound | The client in the browser | Rendered views; arguments of controls; the keyboard's manifest; the client's code | HTML; JSON inside the markup and in responses; JavaScript built from Parenscript and bundled packages |
| Public pages | Any visitor | The wiki's published pages, with no session (SEED-D77) | HTML |
| Files | The system's own source | Catalogs and other data held as Lisp forms, read and rewritten in place (SEED-0001, SEED-D3); a system's definition | Lisp source text |
| Classic | Classic, loaded in the same image | Instances and lenses, turned into fields (SEED-0011) | Lisp objects, through Classic's schema |
| Branches | Other branches in the same image | Input and results through `grow` | Keyword plists |
| Between images | Other Lisp images | Nothing yet | Vox (planned) |

**The browser.** The portal's HTTP service, built on Clack and Hunchentoot,
serves static files, `/render/` and `/contact/`, and the public prefixes
(`seed.contact.http/contact.http.lisp:http-contact-service-start@4cbf770`).
A request names its system and branch, and carries its input as form
parameters; the portal passes them to `grow`
(`platform/browser/pla.browser.maple/maple.lisp:implement-start-controls@4cbf770`).
In the new grammar, as the CMS's Plan designed it (SEED-0015), the input
is an envelope (SEED-D26): JSON holding the
drafts, the focus and any submission, which the branch's first stage reads
(`modulate2/modulate2.lisp:parse-envelope@4cbf770`), accepting drafts only
for fields the view declares (SEED-D28, SEED-D34). The server answers with
HTML, naming the regions to refresh (SEED-D33); controls carry their
arguments as JSON in the markup (`data-args`), widgets are registered
components given data parameters (SEED-D32), and the page carries the
keyboard's manifest as JSON (`keys/manifest.lisp:manifest-json@4cbf770`,
SEED-0017). The client's own code is generated: Parenscript compiled to
JavaScript, bundled with packages from npm
(`platform/browser/pla.browser.maple/maple.lisp:build-script-misc@4cbf770`).

**Files.** Philo reads a file's forms as data and rewrites a range of them
as source text, splicing the whole file and renaming it into place
(SEED-D3), with `*read-eval*` bound to false
(`generate/philo.lisp:philo-parse-segments@4cbf770`). The catalog's
moves are written back this way (SEED-D119). Older code reads a system's
files with the reader's defaults
(`generate/generate.lisp:from-system-file@4cbf770`), and a system's
definition is code, evaluated when the system is loaded
(`generate/generate.lisp:load-system-directory@4cbf770`). These are the
system's own files, written by its authors.

**Classic.** The CMS and the wiki keep their content in Classic, loaded
into the same image. The bridge reads an instance through a lens and
Classic's metaclass, and generates a field for each property
(`bridge.classic/bridge.lisp:lens-fields@4cbf770`, SEED-0011); nothing is
encoded. If Classic ever ran in an image of its own, this would become a
boundary between images, and it would divide in two. Its control —
starting, stopping, checking and configuring the image — would be Origin's
work, in Impulse, Origin's vocabulary for administering images and the
processes within them (ORIGIN-0004, ORIGIN-0006). Its data — instances,
lenses and the fields made from them — would cross by Vox: either Classic
would generate the `fx` fields and send them as Datum, so that a
description crosses as Glamorous Toolkit's views do (see "Prior Art"), or
its instances would cross under the Instances profile, through decoders
Seed registers.

**Branches.** A branch is called through `grow`, with a system, a branch, a
session and an input; its input is normalised into a keyword plist by its
first stages (SEED-0009, "The Stage Model"). Within one image the plist is
passed as it is, sharing structure with the caller.

## Kinds of Boundary

The boundaries differ in who is on the other side, and so in what each must
guarantee.

Table: Kinds of boundary, by peer, trust, need for canonical bytes, and identity.

| Kind | Peer | Trust in the peer | Canonical bytes | Identity across it |
|---|---|---|---|---|
| Image and client | A browser, later a terminal | None: anything may arrive | No | Navigation keys, field names, records (SEED-D40, SEED-D113) |
| Image and store | Files the system owns | Its authors' | Not bytes, but text: Philo's rewrites keep what they do not change (SEED-D3) | Keys in the file's forms |
| Image and foreign system, in the same image | Classic, today | Full: same image, same authors | No | Classic's URIs and instances |
| Image and foreign system, data | Classic in an image of its own, by Vox | Limited: what its profiles admit | Yes, for logs | Classic's URIs |
| Image and administrator, control | Origin, by Impulse | Origin's tiers (ORIGIN-D33) | No | Origin's selectors for images and processes |
| Image and medium's endpoint | A terminal, Lexter, a desktop toolkit such as McCLIM | Its input as untrusted as the browser's; its output escaped for it | No | The endpoint's own: a terminal's cursor, Lexter's cells, a toolkit's records |
| Image and a REPL's image | A Lisp image reached through Swank, Seed's own or another | Seed trusts it with what it sends, by design; its replies are read as untrusted | No | Swank's numbered references (SEED-DRAFT-interchange-O1) |
| Branch and branch | Another branch, same image | Full | No | None needed |
| Image and image | Another Lisp image, by Vox | Limited: what its profiles admit | Yes: for logs, hashes and replays | To be decided (SEED-DRAFT-interchange-O1) |

The first row is the one where trust matters most, and the last is the one
being designed. Between them, the store needs its rewrites to preserve the
author's text, which Philo achieves by splicing source rather than
printing data afresh (SEED-0001). A system in an image of its own is two
boundaries, not one: a control plane in Impulse, through Origin, and a
data plane in Vox.

**Seed as an orbital.** Origin would administer Seed's own image as it
administers others, and Seed would then answer Impulse: describing itself,
reporting its status and health, and handing its state across a restart.
Impulse's handoff — a datum exported for each stratum of state, versioned,
fail-safe, with volatile strata never serialised (ORIGIN-D73 to
ORIGIN-D77, in ORIGIN-0012) — is the model for carrying Seed's reported
state, now held only in memory, across a restart. That boundary belongs
to a later document, and is not examined here.

## What Crosses

Eight kinds of thing cross Seed's boundaries, or will. The list is not
closed: each new medium, store or peer may add to it.

- **Values.** Plists of input and results; the data of `fx` forms. Between
  images these are Vox's Datum profile: trees of numbers, characters,
  strings, keywords, symbols of registered packages, lists and vectors
  (VOX-DRAFT-vox, "Payload profiles").
- **Descriptions.** `fx` and `dx` forms, and the manifestation trees they
  build. The usual case is to send the forms and rebuild on the receiving
  side; manifestation instances would cross only under Vox's Instances
  profile, through a decoder the receiver registers (SEED-O17). Glamorous
  Toolkit's views, which cross as specifications and are rendered by the
  receiver, are the nearest precedent (see "Prior Art").
- **Renderings for a medium's endpoint.** HTML to the browser now; later,
  characters and control sequences to a terminal, cell records written
  through Lexter's API (LEXTER-0016), and calls on a desktop toolkit's API,
  such as McCLIM's. A rendering is the end of a description's journey,
  made for one medium and read by no one who would decode it back into
  Seed's vocabulary; what returns from the endpoint is input, decoded into
  that vocabulary (see "Media as Endpoints").
- **Effects.** Descriptors of work, shaped like Vox words and run by an
  executor (SEED-0009, "Effects and Transactions"; SEED-O19).
- **Arrays.** Price series and other bulk numbers for charts (SEED-0012):
  between images, Vox's Arrays profile, or on one host an exchange buffer
  named by reference (VOX-DRAFT-vox, "The three things Vox carries").
- **Events.** Normalised input recorded for replay (SEED-0009, "The event
  log"), whose canonical bytes make the log hashable.
- **References.** Names of things that stay where they are: a navigation
  key, a field's name, a record, a URI (SEED-O51). Between images, a
  reference to an object that stays in another image has no form yet
  (SEED-DRAFT-interchange-O1).
- **Code.** Code crosses three boundaries, each deliberately. To the
  browser, as JavaScript Seed generates and serves. From files, as a
  system's definition, evaluated when the system is loaded
  (`generate/generate.lisp:load-system-directory@4cbf770`), and as the
  system's source. And, if Seed gains a REPL, to a Lisp image through
  Swank, where whatever is sent is evaluated (see "A REPL through Swank").
  It crosses no other boundary: between images, by Vox, it is in the Never
  profile, and the data Philo reads from files is read so that it cannot
  run (SEED-0001) — though older accessors still read with the reader's
  defaults (see "Files" under "Starting Point").

## Vocabularies and Formats

A format says what values may cross; a vocabulary says what they mean —
which operations a peer may ask for, and with what arguments. Origin keeps
the two apart. Impulse is a vocabulary: a closed set of verbs over
S-expressions that are data only, dispatched and never evaluated, with a
small set of universal verbs and a typed sub-vocabulary for each kind of
target (ORIGIN-0003, "What the survey settled"). Vox is an envelope and
a carrier, and Vox's Survey forbids it to absorb Impulse's verbs
(VOX-DRAFT-vox, "Vox and Impulse"). "The lexicon is defined over the
datum, not the carrier": the same request serves a call within one image
and a message between processes (ORIGIN-0003, "Squaring Impulse
with foreign orbitals"; ORIGIN-D34, ORIGIN-D75).

Seed has the same structure without having named it. A branch's
vocabulary is its normalised input — the keyword plist every decode stage
produces (SEED-0009, "The Stage Model") — and the formats are its
encodings: JSON from the browser, form parameters, and in time Vox from
another image. Each decodes to the same plist, and the branch need not know
which it came from. JSON and Vox are therefore not rivals but two
encodings of one vocabulary, and a new format is a new decoder.

**The browser envelope is Seed's Impulse.** Of Seed's boundaries, the
browser's corresponds most closely to Impulse's: an untrusted peer sending
data that is dispatched against a closed vocabulary.

Table: Impulse's design and the browser envelope that corresponds to it.

| Impulse | Seed's browser envelope |
|---|---|
| A closed lexicon of verbs over S-expressions, dispatched, never evaluated (ORIGIN-0003, rubric item G2) | A closed set of messages — drafts, focus, submissions, list edits, actions — parsed from JSON and dispatched (SEED-D26) |
| "Validation is the guarantee; the readtable is defense in depth" (ORIGIN-D30) | The view's description validates what arrives: drafts only for declared fields, submissions only of declared collections (SEED-D28) |
| Keyword-only symbols, enforced in both directions (ORIGIN-D31) | Names from the client are found, never interned (`modulate2/modulate2.lisp:known-keyword@4cbf770`) |
| "The dispatcher never signals": every request has a datum for its answer (ORIGIN-D24) | The envelope's stage is total: a rejected envelope ends in a reply of `(:error MESSAGE)`, not a signalled condition (`modulate2/modulate2.lisp:adapt-envelope@4cbf770`) |
| The foreign-orbital invariant: every verb answerable by a peer that cannot evaluate, catch a condition or share a heap | The browser is such a peer; every message it sends is meaningful without Lisp |
| Declared against observed state; `apply` with validation, a dry run and confirmation (ORIGIN-D47, ORIGIN-D48) | Drafts are the candidate state, the stored record the observed one, and a submission the `apply` (SEED-D34, SEED-D107) |

Seed reached most of Impulse's discipline independently; the old
grammar's adapters, which keep none of it, are the exception
(SEED-DRAFT-interchange-O4).

**What Origin adds.** Four of Impulse's settled conclusions bear on Seed's
interchange beyond the browser:

- **Effect classes.** Origin resolved the effects of its verbs into a
  ladder — *safe*, which changes nothing; *idempotent*, which changes
  state but reaches the same end when repeated; and *effecting*, which
  accumulates — and a second, independent dimension of delivery,
  synchronous or not. "A control loop may auto-issue only safe and
  idempotent verbs — never effecting ones", and the effect class maps onto
  permission tiers (ORIGIN-0003, "The verb space: two dimensions, not
  three"). Seed's branches and the browser's messages can be placed on the
  same ladder (SEED-DRAFT-interchange-O3).
- **Self-description.** Impulse's `describe` is "mandatory, free, and
  queried like everything else", reporting for each leaf its type, its
  effect class and its access (ORIGIN-0003, "What the survey settled").
  A manifestation tree says much the same of a view: IS gives a value's
  type, BY its access and modality, and each control names an action
  (SEED-DRAFT-interchange-O9; SEED-O18).
- **Errors as data.** Impulse answers every request with a datum,
  success or structured error, and never signals across its boundary
  (ORIGIN-D24); Vox delivers a failure as a condition with restarts. The
  two can meet in more than one way (SEED-DRAFT-interchange-O2).
- **Symbols.** Impulse sends keywords only, converting other symbols on
  sending and refusing them on receipt, so that it needs no registry of
  packages (ORIGIN-D31); Vox resolves symbols of registered packages
  (SEED-DRAFT-interchange-O6).

**Validating what arrives from another image.** A form received from
another image can be checked as the envelope is. The ontology's
vocabulary is finite — its modalities, roles and sub-forms — and a received
`fx` or `dx` form can be validated against it before it is expressed, as
Impulse validates each request against its grammar after reading it
(ORIGIN-D30). Vox's profiles bound the form of what arrives; only a
vocabulary bounds its meaning.

## Inside the Image: Holding a Branch's Input

A branch's vocabulary is an abstract shape — the fields its input may
hold — and a plist is only one way to hold it in memory. Every call now
builds a fresh plist: the decode stages cons one from each request's JSON
or parameters (`generate/generate.lisp:adapt-from-json@4cbf770`,
`modulate2/modulate2.lisp:adapt-envelope@4cbf770`). For most branches that
is no cost worth counting. For a branch called at a high rate — a feed of
prices, a stream of input events — the allocation on every call, and the
garbage it leaves, may be.

Table: Ways a branch could hold its input, and their costs.

| Representation | For | Against |
|---|---|---|
| A plist, as now | Open: a key the branch does not know is simply ignored; easy to print and log; already a Vox Datum | Allocates on every call; finding a key takes time proportional to its place in the list |
| A structure for each branch | Typed slots, reached directly; a slot's type checks what arrives | Still allocates once per call; its shape is fixed, so a change to it is a change of version; needs the branch's input to be declared |
| A record allocated once and reused — a scratch record | No allocation at all on the branch's path | The branch's concurrency must be bounded, with a record for each worker; the input must not outlive the call; the record must be cleared between calls; needs the branch's input to be declared |

The scratch record has a counterpart in Vox. Vox carries bulk data as
exchange buffers, flat regions named by reference and never serialised,
and on Psyche such buffers pass between endpoints with their ownership
(VOX-DRAFT-vox, "The three things Vox carries"). A decoder could write
straight from a request's bytes into a branch's record, with no plist
between, as a producer fills an exchange buffer that a Vox word then
names; the branch would borrow the record for the length of its call.
For input decoded at a boundary, whose only other owner is the decoder,
that offers a third answer to SEED-0009's question of copy semantics
within one image ("Copy semantics within one image"), beside copying and
immutability: the input is lent, not given. Calls from one branch to
another through `grow` are another matter: a record lent by the caller
and reused would bring back the aliasing SEED-0009 warns of, and such
calls still face its choice between copying and immutability.

Each representation beyond the plist needs the branch to declare the
shape of its input. That declaration is what a `describe` would report
(SEED-DRAFT-interchange-O9), and what validation checks; the vocabulary
then has one definition and several representations, as it has one
definition and several encodings ("Vocabularies and Formats";
SEED-DRAFT-interchange-O12).

## Between Images: Vox

What Seed would ask of Vox, in the order it would need it:

1. **The in-image stage, with validation.** Payloads checked against the
   Datum profile even when nothing is encoded, catching closures, cycles
   and unbounded depth (SEED-0009, "Build stages"); and copied, or declared
   immutable, since branches may change their input destructively
   (SEED-0009, "Copy semantics within one image").
2. **Datum, for plists and forms.** A branch's input crosses unchanged. The
   forms of an interface cross if they hold only Datum: keywords, strings,
   numbers, lists, and symbols of registered packages.
3. **Symbols of registered packages.** Seed's forms carry keywords for most
   of their vocabulary, but also, in places, symbols of other packages —
   the Classic class a lens describes, for one
   (`systems/demo.access/seed.lisp@4cbf770`). Which
   packages Seed would register, and how, is a question for both projects
   (SEED-DRAFT-interchange-O6; VOX-DRAFT-vox-O3).
4. **Completions as conditions.** A remote failure delivered as a condition
   with restarts (VOX-DRAFT-vox, "Completions"). Whose restarts they are is
   a choice: the failing image's, held open while the caller chooses, as
   Swank's debugger holds them; or the caller's own, offered on a failure
   that crossed as data, as Impulse's answers cross
   (SEED-DRAFT-interchange-O2).
5. **Arrays, for charts,** when a chart's data first crosses between
   images.
6. **Instances, if ever,** for manifestations or Classic's objects, through
   registered decoders (SEED-O17; VOX-DRAFT-vox-O4).

**A constraint on the refactor.** If the refactored manifestation keeps
only declared data and structured axes (SEED-0023, its Synthesis), then
the axes are what a Datum payload would carry. An axis object whose
contents are plain data — keywords, lists, plists — can be written as a
sub-form of its `fx` form and rebuilt on arrival; one holding closures or
references to other nodes cannot. Axis objects expressible as Datum, with
the results of passes — recomputed on arrival — left out of what crosses,
are therefore a candidate constraint for the refactor Plan to weigh.

**A branch's semantics.** Calls across images can be retried, cached or
logged only if the caller knows what a branch does: whether it only reads,
whether repeating it changes nothing further, or whether it has effects.
Restful Objects marks each action safe, idempotent or neither, and its
servers enforce it (see "Prior Art"); Seed's branches declare nothing of
the kind (SEED-DRAFT-interchange-O3).

## The Browser

The browser keeps formats of its own — HTML for what it shows, JSON for
what it reports — and Vox does not reach it. The server renders; the
client holds no state the server does not have, reporting its drafts and
focus as they change (SEED-D34). Jupyter's widgets show the alternative,
two copies of the state with messages to reconcile them (see "Prior Art");
Seed's choice avoids the second copy.

**Names from the client.** The new grammar's envelope never interns a name
it receives: it finds the keyword if the image already has it — "Names
from the client are never interned"
(`modulate2/modulate2.lisp:known-keyword@4cbf770`). That
is Vox's rule for symbols, already kept at the browser. The old grammar's
paths into the same service do not keep it:

- `generate/generate.lisp:adapt-from-alist@4cbf770` interns each key it
  receives as a keyword before checking it against the keys it wants;
- `platform/browser/pla.browser.maple/maple.lisp:implement-start-controls@4cbf770`
  interns the system and branch a `/render/` request names;
- the portal's own view branch interns a name it receives and loads the
  ASDF system of that name (`portals/portal.demo1/seed.lisp@4cbf770`, the
  branch `:view`);
- `systems/abcd/seed.lisp@4cbf770` and `systems/demo.sheet/seed.lisp@4cbf770`
  read values from requests with `read-from-string`, with `*read-eval*` at
  its default.

All of these belong to the old grammar, which is to be retired; until
then they are the boundary's weakest points, and a retirement that carried
them over into the new grammar would carry their exposure with them
(SEED-DRAFT-interchange-O4).

**A second client.** A terminal medium would be another client, rendered
for on the server as the browser is. It would need its own format for
what it reports; the envelope's shape — drafts, focus, submission — need
not change (see "Media as Endpoints").

## Media as Endpoints

The browser is one of several endpoints a rendering may reach. Each is
the end of a description's journey: what Seed sends it is the
description's last form, made for that medium and decoded by no one back
into Seed's vocabulary. What comes back is input — keys, pointer events,
edits — and it must be decoded into the envelope's vocabulary, as the
browser's JSON is.

Table: The media's endpoints, what Seed would send each, and what comes back.

| Endpoint | What Seed sends | What comes back | Where it runs |
|---|---|---|---|
| The browser | HTML, with JSON in its markup | The envelope, as JSON (SEED-D26) | Another process, over HTTP |
| A terminal | Characters and control sequences | Sequences for keys and the mouse, decoded into the key events of the keymapping architecture (SEED-0017) | A terminal device or pseudo-terminal |
| Lexter | Cell records — glyphs in layers and masks, colours, line attributes — written through its API, with an overlay list for cursors (LEXTER-0016; built as LEXTER-0029 and LEXTER-0028 record) | Lexter's input events | In Seed's image, or in an image of its own |
| A desktop toolkit, such as McCLIM | Calls on the toolkit's API: panes, output records, possibly presentations | The toolkit's events; in CLIM, commands and the objects `accept` returns | In Seed's image |

**Lexter, in two placements.** Lexter in Seed's image is a library Seed
calls: its cell records are written in place, nothing is encoded, and its
events arrive as Lisp objects (SEED-0021, "Lexter in Seed's image"). Lexter
in an image of its own — a terminal host administered by Origin, as
Origin's prior-art evaluation takes for its shared scenario
(ORIGIN-0003, "The Shared Scenario") — is a boundary between images,
divided as Classic's would be: its control in Impulse, through Origin,
and its data by Vox. A grid of cell records is bulk data of a fixed shape,
the case for Vox's Arrays profile, or on one host an exchange buffer
named by reference; its input events are Datum.

**McCLIM.** A desktop toolkit in Lisp is reached by calls, not by a
format, but the choice of what to call is a choice of mapping. CLIM's
presentations bind an object to a type and a view when it is displayed,
and its commands are chosen by translators from presentation types and
gestures (SEED-0023, which reads CLIM for the critique of the form
ontology). Seed's manifestations could become presentations, carrying
their IS and AS into CLIM's types, or be drawn as plain output; the
first would let CLIM's own machinery offer the interactions BY declares.

**What every endpoint needs.** Each endpoint needs an encoder of its own,
dispatched on the medium; the medium classes that would choose them are
the subject of the critique's finding SEED-O88. Each needs a decoder that
turns its input into the envelope's vocabulary. And each needs a rule for
escaping what it renders: HTML's is Spinneret's, but a terminal
interprets control sequences found in text, so that data rendered to it
could set a window's title, write the clipboard, or worse (see "Security
Considerations"; SEED-DRAFT-interchange-O13).

## A REPL through Swank

Seed could offer a REPL as one of its modes of interface: Emacs's REPL,
realised in Seed, connected through Swank to a Lisp image — Seed's own,
or another, such as a Classic or Lexter image administered by Origin. Seed
would be a Swank client, playing the part SLIME plays in Emacs: sending
forms to evaluate as `(:emacs-rex …)` requests, rendering what returns,
and presenting the debugger, the inspector and the REPL's history in its
own media. Swank would give one path into any image, Seed's own included;
a REPL into Seed's own image alone would need no protocol, but would serve
no other.

This boundary differs from Seed's others in one respect: code crosses it
by design. Origin keeps evaluation out of Impulse's vocabulary, as "a
separate, privileged break-glass tier" (ORIGIN-0003, "The verb space: two
dimensions, not three"), and a REPL through Seed would be that tier,
reached from the browser or a terminal. Who may open it, to which images,
and on what authority, are questions of security first
(SEED-DRAFT-interchange-O14). Swank's own protections are a listener on
the loopback interface and an optional shared secret, read from
`~/.slime-secret` (SLIME, `swank.lisp`, `authenticate-client` and
`*loopback-interface*`); whether they are enough has been disputed (SLIME
issue #286).

What returns from Swank is printed S-expressions, which Seed would have to
read. Emacs reads Swank's replies and then refuses all but "conses,
symbols, numbers, and strings without text properties"; Seed would need
the same care, reading replies as Impulse reads its requests — a hardened
reader, `*read-eval*` false, and a check of the result (ORIGIN-D30) —
since a reply comes from an image that may itself be compromised.

What Seed would render is already a description. Swank's inspector sends
an object's contents as a list of strings, `(:value …)` parts and
`(:action …)` parts; its debugger sends the condition, the restarts and
the frames as lists of strings. Expressed into manifestations, these
could be rendered in any of Seed's media — an inspector in the manner of
Glamorous Toolkit's, built from Swank's protocol. The numbers by which
Swank refers to inspected parts and presented objects, each with its own
lifetime, are references of the kind SEED-DRAFT-interchange-O1 asks
about.

## Files

Seed's files hold Lisp source: data as forms, written by people and
rewritten by Philo without disturbing what it does not change. That is
their strength, and Vox's printed form would not improve on it. Two
practices of other systems are worth weighing. Lepiter stores each page as
JSON with a schema version, migrates older files version by version, and
keeps a snippet of an unknown kind as the JSON it was, so that it is
written back unchanged; Jupyter's notebooks validate against a JSON Schema
per minor version (see "Prior Art"). Seed's files carry no version, and
what a reader does with a form it does not know is not settled
(SEED-DRAFT-interchange-O7).

## Adding a Format

The branch Survey's stage model already places formats: decode stages turn
an external representation into a plist, and encode stages turn a result
into the representation a caller wants (SEED-0009, "The Stage Model"). A
new format is a decoder and an encoder, and a branch's act need not change.
The prior art adds three practices: a receiver that ignores what it does
not know, as Jupyter's messages and MIME types allow; a version carried
with the format, apart from the versions of what it carries, as Fuel
checks its format's version apart from the shapes of the classes it
loads; and a plain representation that any receiver can show, as Jupyter
requires `text/plain` (SEED-DRAFT-interchange-O5,
SEED-DRAFT-interchange-O8).

## Security Considerations

Seed's boundaries differ in how far the peer is trusted ("Kinds of
Boundary"), and that bears on how each of them is designed.
Philo is the precedent: the file accessor it replaced was rewritten, not
patched, for defects of integrity and safety — a write in three passes
that a crash could leave corrupt, now a whole-file splice and an atomic
rename (SEED-D3); an end of file signalled as an unhandled error; and
reading that could run code, now done with `*read-eval*` false "so a data
file cannot execute code at read time" — and its Log records what remains
exposed (SEED-0001, "Pitfalls and Subtleties" and "Outstanding Work").
The topics below are offered in the same spirit: concerns to keep in mind
in the design of each boundary, with where Seed stands at `4cbf770`. They
are not rules.

**1. The reader, and code at read time.** The Lisp reader runs code when
`*read-eval*` is true, and reader macros extend what reading can do.
Philo binds `*read-eval*` false; the old grammar's systems read request
values with the reader's defaults ("The Browser"). Swank reads its peer's
messages with the full reader and evaluates them. Impulse reads with a
hardened readtable but treats a check of the result against its grammar
as the real guarantee, "the line that cannot be crossed" (ORIGIN-D30).
Philo's Log notes a further exposure — a file naming a package that is not
loaded still errors at read time — and the alternative of a tokenizer that
balances parentheses without interpreting symbols (SEED-0001,
"Outstanding Work"). A boundary that reads a peer's input with the Lisp
reader takes on all of this, and files read as data are safest read as
Philo reads them. A REPL is the one boundary where reading and evaluating
what arrives is the purpose ("A REPL through Swank"); even there, the
replies Seed reads come from another image, and are read with the same
care.

**2. Interning and exhaustion.** Names from outside the image, interned,
grow the symbol table without limit; Erlang's atom table, never collected,
is the precedent Vox's Survey cites. The envelope finds names and never
interns them (`modulate2/modulate2.lisp:known-keyword@4cbf770`), Impulse
refuses non-keyword symbols (ORIGIN-D31), and Vox would carry other
symbols as descriptors, never interned automatically. Size is the other
exhaustion: Vox bounds a Datum payload's depth, length and total size,
but Seed's HTTP service sets no bound of its own on a request
(SEED-DRAFT-interchange-O10).

**3. Names that select code.** Requests name systems, branches and
actions, and in the old portal an ASDF system to load
(`portals/portal.demo1/seed.lisp@4cbf770`). The exposure is least where a
name from outside selects code only through a table the receiver keeps —
the portal's table of systems, a branch's actions, Impulse's registry of
control types (ORIGIN-D23) — and greatest where it reaches a package,
`symbol-function`, or a loader given a system's name. Tier 2's `:adapting`
hooks already work the first way: the data names a hook, and the branch
supplies the code that answers it (SEED-D16). A REPL is the deliberate
exception, a channel whose purpose is to run what it is sent, and so a
tier of authority of its own (SEED-DRAFT-interchange-O14).

**4. Rebuilding runs code.** Making an instance runs its initialisation
methods. Fuel's materialisation can send a message the stream names to a
global it names, and STON instantiates any class whose name it reads;
Vox's Instances profile admits only decoders the receiver registers, for
that reason (see "Prior Art"). A `dx` form received from another image
would be built through `construct`, and what building it may invoke is
part of what the receiver trusts (SEED-DRAFT-interchange-O11).

**5. Validation against the vocabulary.** The view's description
validates what the browser sends: a draft for an undeclared field, or a
submission of an undeclared collection, is refused (SEED-D28), and the
envelope's stage answers every request, refusing with data rather than a
condition ("Vocabularies and Formats"). A form from another image can be
validated against the ontology's vocabulary in the same way. Validation
against the vocabulary is the guarantee; the encoding is a defence in
depth.

**6. Authority and effect.** A session's cookie is set `HttpOnly` and
`SameSite=Strict` (`seed.contact.http/contact.http.lisp:http-contact-service-start@4cbf770`).
Public pages are served without a session (SEED-D77), and their routes
accept only GET requests (the same function), which already confines
them to the requests that, in Origin's sense, ought to be safe — though
whether the branch behind a public prefix changes nothing rests on the
branch, not the route.
Origin maps its ladder of effects onto permission tiers, with a ceiling
pinned by the listener and lowered by the client (ORIGIN-0003,
ORIGIN-D33); Seed's branches could be placed on the same ladder
(SEED-DRAFT-interchange-O3). Between images, authentication belongs to
Vox's carriers (VOX-DRAFT-vox-O9).

**7. What is rendered.** Views are rendered as trees interpreted by
Spinneret (`modulate2/modulate2.lisp@4cbf770`, the `render` method on
`manifestation`), which escapes
text and attribute values; links are limited to paths and to http and
https addresses, refusing `javascript:` and other schemes
(`modulate2/modulate2.lisp:link-address@4cbf770`, SEED-D81). Some
attributes, though, hold expressions the browser evaluates — Alpine.js's
`x-` attributes — and one built from data would let that data run in the
browser. The wiki's pages pass through Classic's composer, whose handling
of Markdown was not examined here. The browser's code comes only from
Seed and from the packages it bundles, never from data, which makes those
packages part of what Seed trusts. Other endpoints have escaping rules of
their own: a terminal acts on control sequences wherever they appear in
what it is sent, so text rendered to it unescaped could set its window's
title, write to its clipboard, or move and rewrite what it shows
("Media as Endpoints"; SEED-DRAFT-interchange-O13). Jupyter's lesson
applies once descriptions cross between images: trust moves to the
description, and what a received description can make the receiver render
is part of what the receiver trusts (SEED-DRAFT-interchange-O11).

**8. Integrity of stores and logs.** Philo's atomic rename makes each write
all or nothing, but concurrent writers are "last-writer-wins" (SEED-0001,
"Outstanding Work"). An event log in canonical bytes can be hashed, and so
checked for tampering (SEED-0009, "The event log"). Philo's splices change
only what they mean to change, which keeps what they do not touch as its
author wrote it.

**9. References as capabilities.** A reference to something kept in
another image grants access to it, and its safety rests on its being hard
to guess, limited to the session or peer it was given to, and revocable. Restful Objects allows
an instance's identifier to be encrypted; Seamless never released what it
referred to, and so held every transferred object for good (see "Prior
Art"; SEED-DRAFT-interchange-O1).

**10. Failures and disclosure.** An error that crosses a boundary can
reveal what lies behind it: Swank sends printed conditions, Restful
Objects an optional stack trace, LanguageLink a frame's variables. What a
failure may safely report depends on who receives it. A callee that holds
a failed call open for its caller's choice of restart holds resources
while it waits, for as long as nothing limits the wait
(SEED-DRAFT-interchange-O2).

**11. Versions and tolerance.** Ignoring what is not understood —
Jupyter's rule — keeps old readers working, but lets a peer send what the
receiver will not check. Seed's envelope is strict: it refuses drafts for
fields the view does not declare. Which boundaries tolerate and which
refuse is a choice for each boundary (SEED-DRAFT-interchange-O5).

**12. Personal data.** The event log would record users' input, and
sessions hold their drafts. How long either is kept, and whether either
leaves the image — in a log, a handoff, or a payload — are questions of
privacy as much as of format, as Origin's Survey of the browser found
(ORIGIN-0016, "Privacy obligation").

**13. Reused memory.** A scratch record reused from call to call ("Inside
the Image") holds one request's data until the next overwrites it. A
record not cleared between calls can show one caller's data to another,
and a branch that keeps a reference to its record past the call sees it
change beneath it. Bounded concurrency, a record for each worker, and
clearing on return are what keep reuse safe (SEED-DRAFT-interchange-O12).

Table: The security topics, by the boundaries each bears on most.

| Topic | Browser | Other endpoints | Files | Between images | REPL | Origin |
|---|---|---|---|---|---|---|
| 1. The reader | Old adapters | — | Philo, older accessors | Received forms | Swank's replies | Impulse's codec |
| 2. Interning and exhaustion | Names and sizes of requests | Input events | — | Symbols, payload bounds | — | Keyword-only |
| 3. Names that select code | Systems, branches, actions | — | A system's definition | Branches called by `grow` | Evaluation itself | Control types |
| 4. Rebuilding runs code | — | — | — | Instances, `construct` | — | — |
| 5. Validation | The envelope | Decoded input | Forms Philo reads | Received forms | Replies' shapes | Impulse's grammar |
| 6. Authority and effect | Sessions, public pages | — | — | Carriers' authentication | Who may open it | Tiers |
| 7. What is rendered | Escaping, links, scripts | Control sequences | — | Received descriptions | Inspected values | — |
| 8. Integrity | — | — | Atomic writes, concurrency | Canonical logs | — | Handoff |
| 9. References | — | — | — | Remote references | Swank's numbers | — |
| 10. Failures | Error replies | — | — | Completions, restarts | The debugger | Structured errors |
| 11. Versions | The envelope's strictness | — | Unknown forms | Profiles, versions | Swank's version check | The handshake |
| 12. Personal data | Drafts in sessions | — | — | Logs, payloads | — | Handoff |
| 13. Reused memory | — | — | — | Exchange buffers | — | — |

## Prior Art

The five systems were read in their documentation and code, pinned in
"cites"; quotations were checked against them, and the lessons for Seed
are this Survey's reading, not their authors' claims. The fundamentals of
interchange — carriers, framing, encodings — are left to Vox's documents,
whose Survey already cites CBOR, Transit, EDN, Erlang's term format and
others.

### Smalltalk: Fuel, STON, Monticello, GemStone and Seamless

Pharo moves objects, code and references by different means, and each
shows a choice Seed must make.

**Object graphs.** Fuel serializes whole graphs, cycles and sharing
included, and carries classes by name: "If the graph you provide to
serialize contains classes, they will all be considered as 'global'. That
is, in serialization we just store its global name … Therefore, classes
have to be present in the image you are materializing" (Fuel, package
overview). Class changes are met by name: an added variable loads as nil,
a removed one is ignored, and a rename must be declared. Its authors
listed "Materializing from an untrusted stream is a possible security
problem" among their challenges, and validation "has not been implemented
yet" (SPE, 2014); a stream can even make the receiver send a message it
names to a global it names. STON, a text notation "based on JSON" that
"adds symbols as a primitive value, class tags for object values and
references", instantiates any class in the image whose name it reads.

**Code.** A file-out is evaluated as it is read — "the file can also
contain arbitrary code that will be executed when filed in" (Squeak wiki).
Monticello moved instead to *definitions*: "A version contains the
complete set of class and method definitions" (Deep Into Pharo), compared
and merged definition by definition; Tonel stores them a file per class,
with metadata in STON, in git.

**Shared objects.** GemBuilder for Smalltalk shares objects between a
client image and a GemStone repository in three forms: a *forwarder*, "a
simple object that knows only which object in the other space it is
associated with"; a *replicate*, which "copies some or all of the other
object's state"; and a *stub*, "a proxy that responds to a message by
becoming a replicate". Classes are mapped by name, and slots by name in any
order; methods are not copied. Identity is not assumed to last: GemBuilder
"cannot safely assume that a given server object will retain the same
object identifier (OOP) from one session to the next". Forwarders suit
"large collections", replicates "small objects, objects having visual
representations, and objects that are accessed often" (GBS User's Guide,
chapters 3 and 4).

**Remote objects.** Seamless proxies objects between images by default,
and copies numbers by value; strategies can be set per class. Its README
records "No garbage collection … SeamlessNetwork keeps all objects which
were transferred by reference" and "No security". Its author warned that
the more one relies on implicit proxies, "the more closer you are to
transparent distribution and its documented caveats (strong coupling,
latency, hard to debug)" (Papoulias, 2015).

**For Seed.** Send trees of values by default, and make sharing a choice.
Resolve classes and symbols only against what the receiver has
registered, never its whole namespace — Fuel's global send and STON's
lookup are the failure Vox's registered decoders avoid. Treat `fx` forms
as Monticello treats definitions: declarative, comparable, mergeable.
Make references explicit values, with a stated lifetime, rather than
transparent proxies.

### Glamorous Toolkit: Remote Phlow, LanguageLink and Lepiter

Glamorous Toolkit inspects objects in other runtimes — another Pharo
image, GemStone, Python, JavaScript — and shows them with views defined in
those runtimes. The views do not cross as objects: "the inspector builds
the list of views that the object defines on the remote side, serializes
those views, and brings them locally. Views can then communicate with the
remote object to bring more data as needed" (GT book, "Inspecting remote
objects using Remote Phlow"). A view specification "provides a declarative
UI specification for presenting data that can be easily serialised and sent
over the wire, including between applications written in different
languages" (`GtPhlowViewSpecification`, gtoolkit-remote): a kind, a title,
a priority, the selector of the method that defined it, its actions, and a
data source, with data "included in the response" or "available by
reference". Rows arrive in pages, on request; selecting one returns its
object as a further proxy. The one rationale the book gives is language
independence: "Having a specification format for views independent of how
phlow view objects are implemented in Glamorous Toolkit, means that the
remote system can be in a different language". Only some kinds of view can
cross — lists, columned lists and trees with typed columns, text, forwards
— and the receiver rebuilds a specification by looking up its class name
among all the image's globals, with no version field.

LanguageLink sends values by value and everything else as a proxy, an
identifier into a registry on the remote side, released by a finalizer on
the local side. A remote error arrives as a description — message,
trace, and the frame's variables printed — not as a live stack. Lepiter
stores each page as a JSON file with a schema version, migrates older
files, and keeps a snippet of an unknown type "capable of serialising
itself in the original json".

**For Seed.** Glamorous Toolkit is the closest precedent for SEED-O17: a
description of an interface crosses between images and is rendered by the
receiver, with its data fetched lazily by reference. It suggests what a
description should carry — kind, title, order, the data's transport — and
what it lacks: a version, and resolution of kinds through a registry
rather than the receiver's globals.

### Restful Objects

The Restful Objects specification exposes a domain model over HTTP as
JSON representations — objects, their members, actions, action results,
and the domain types themselves — linked by `rel` values, so that a
generic client can render any object. It offers two ways to send the
description: "The "simple" scheme inlines certain key domain type
information directly within the domain object representation. The
"formal" scheme, by contrast, defines separate 'domain type' resources"
(version 1.1 draft, §A2.1). Facts about one instance travel with it in
either scheme: hidden members are left out, disabled ones lose their links
and may give a reason, and choices and defaults are included. Its two
server implementations divided over the schemes — Apache Causeway supports
only the formal, the Naked Objects Framework only the simple — and the
Naked Objects client depends on extensions of its own to lay out tables and
menus. An object's identifier is its domain type and instance id; a
client refers back to it by its URL. An action's HTTP method follows its
semantics: "if the action is idempotent, then PUT … otherwise POST … if the
action is query-only … HTTP GET", which the server enforces, and an
argument can be sent for validation alone. The specification admits its
cost: rendering an object for editing "has to make a succession of
RESTful calls" (§A3.6); its critics object that exposing the domain model
couples clients to it (Öberg, 2010).

**For Seed.** Send what depends on the instance and the user with the
data, and only the type-level description apart. Choose one scheme. Mark
each branch's semantics — safe, idempotent, or neither — so that a caller
in another image knows whether it may retry (SEED-DRAFT-interchange-O3).
Keep a reference distinct from a copy.

### Swank

Swank is the protocol between Emacs, in SLIME or SLY, and a Common Lisp
image: length-prefixed s-expressions, read on the Lisp side under
`with-standard-io-syntax` with the package a request names
(`swank/rpc.lisp`, `read-form`). It is the working Lisp precedent for
three of Seed's questions.

**Names.** Most names cross as strings — completions, definitions — and are
resolved with `find-symbol`, so lookups intern nothing. But the requests
themselves are read with the full reader, `*read-eval*` at its standard
value, and evaluated: `slime-net-send`'s documentation says "The sexp will
be READ and EVAL'd by Lisp". Emacs is more careful in the other direction,
accepting only "conses, symbols, numbers, and strings without text
properties" (`slime.el`, `slime-net-read`).

**Failure.** A failed request returns only a printed condition,
`(:abort …)`. The real interface to failure is the debugger: the failing
thread stays inside the error's dynamic extent, sends Emacs the condition,
the restarts as "a pair of strings" each, and the frames, and waits; Emacs
chooses a restart by its position, and a stale choice is refused by a
check of the debugger's level ("If this has changed, ignore the request").
The restarts never cross; a choice does.

**References.** Objects that stay in the image are referred to by numbers
of three lifetimes: parts of the current inspector, dropped when it is
reset; presentations, kept in weak tables, so that a collected object is
reported missing; and SLY's backreferences into a REPL's history, held
until the history is cleared.

**For Seed.** Swank resolves names it receives as strings, with
`find-symbol`, and so interns nothing; how Seed's symbols should cross
between images — as keywords, as symbols of registered packages, or as
descriptors of package and name — is weighed in
SEED-DRAFT-interchange-O6. Swank's reading of its peer's messages with the
full reader is the practice to avoid, and Emacs's check of what it reads
the one to follow. Swank's debugger is one answer to where a remote
failure's restarts live: in the failing image, held open while the caller
chooses, with a check that refuses a stale choice; Impulse's structured
errors are the other (SEED-DRAFT-interchange-O2). Its three kinds of
numbered reference show that each kind of reference needs a stated
lifetime (SEED-DRAFT-interchange-O1). And Swank is more than prior art: it
is the protocol a REPL in Seed would speak ("A REPL through Swank").

### Jupyter

Jupyter's kernels and front ends exchange messages of five parts —
header, parent header, metadata, content, and binary buffers — whose
specification is versioned apart from the software, with a rule that
"Both sides should allow unexpected message types, and extra fields in
known message types, so that additions to the protocol do not break
existing code" (Messaging in Jupyter, specification 5.5).

**Several representations.** A displayed value is sent as a bundle keyed by
MIME type: "Each message can have multiple representations of the data;
it is up to the frontend to decide which to use and how". "A plain text
representation should always be provided", and front ends "should ignore
mime-types they do not understand". IPython calls every formatter it has
and lets the front end choose; JupyterLab ranks its renderers and marks
which are safe for untrusted output. An output that will be updated
carries a `display_id`, kept out of saved notebooks.

**Trust.** In the words of Jupyter's security documentation, "no code
should execute just because a user has opened a notebook that they did
not write": a notebook is trusted only if its
signature, a digest under the user's own key, matches, and otherwise its
HTML is sanitised and its JavaScript not run (Security in the Jupyter
Server).

**Widgets.** A widget's state is kept twice, in the kernel and in each
front end, and synchronised by messages; since protocol 2.1 the kernel
echoes each update so that front ends can tell their own speculative
changes from the kernel's order. Saved notebooks keep outputs cut loose
from the state that made them, and a study of notebooks on GitHub found
that "only 24.11% executed without errors and only 4.03% produced the same
results" (Pimentel et al., MSR 2019).

**For Seed.** Seed sends one description and renders it for the medium,
rather than every representation for the receiver to choose; but
Jupyter's plain fallback, and its rule of ignoring what is not understood,
are worth having (SEED-DRAFT-interchange-O8). Seed's server, which owns the
state the browser reports, avoids the two copies Jupyter's widgets must
reconcile. Identity for a live view and identity for what is stored are
different things, and Jupyter keeps them apart.

## Candidate Design Principles

Offered for the Plans that follow, not decided here.

1. **Trees of values by default.** What crosses is data unless a profile
   says otherwise; sharing, references and instances are explicit choices.
2. **Names resolved, never interned.** A symbol from outside the image is
   found, never created — whether it crosses as a keyword or as a package
   and a name resolved against what the receiver registered
   (SEED-DRAFT-interchange-O6); no boundary reads a peer's input with the
   Lisp reader.
3. **Descriptions cross; renderings do not.** Between images, interfaces
   travel as `fx` and `dx` forms, or as declared manifestations, and are
   rendered by the image nearest the medium.
4. **Results recomputed on arrival.** The results of passes over a tree
   are not sent; the receiver derives them again.
5. **References are values with a lifetime.** A reference to something
   that stays in another image says what it refers to, where, and for how
   long it holds.
6. **Failures carry their choices.** A remote failure arrives with what
   can be done about it — as restarts the failing image holds open for a
   stated time, or as a structured error on which the caller offers its
   own (SEED-DRAFT-interchange-O2) — and reveals no more than its
   receiver should see.
7. **Formats are versioned, and tolerance is chosen.** A format carries
   its version, apart from the version of what it carries; whether its
   readers keep, ignore or refuse what they do not understand is decided
   for each boundary.
8. **One vocabulary over the datum; several encodings.** A branch's
   vocabulary is its input's shape — implicit today in the plist its
   decode stages produce, declared if branches come to declare it
   (SEED-DRAFT-interchange-O12) — and JSON, form parameters and Vox
   are encodings that decode to it, as a plist, a structure or a scratch
   record are representations that hold it; safety comes from validating
   against the vocabulary, not from the encoding.
9. **Effect classes govern retries, replays and permissions.** What a
   request may do — nothing, the same thing again, or something new —
   decides whether it may be retried or replayed, and who may send it.

## Honest Limits

- The inventory is of revision `4cbf770`, and of the boundaries found by
  reading the code; a boundary used only by an old system may have been
  missed.
- The prior art was read for its application-level choices; its encodings
  and carriers were not examined, and are Vox's subject.
- Remote failures with restarts, references with lifetimes, and branch
  semantics are drawn from systems that solved them for one client and one
  server; Seed's branches calling one another across several images may
  meet problems none of them had.
- Several sources' claims were not confirmed: whether Restful Objects'
  version 1.1 was ever released, whether Causeway emits the entity tags
  the specification requires, and whether Fuel's latest versions validate
  untrusted streams.
- The media's endpoints other than the browser — a terminal, Lexter, a
  desktop toolkit — are described from Seed's side only; their protocols,
  Lexter's API and McCLIM's were not examined beyond what the documents
  cited say.
- The representations of a branch's input beyond the plist are sketched,
  not measured: how much a structure or a scratch record would save, and
  for which branches, is not known.
- A REPL through Swank is described as a possibility; Swank's protocol was
  read for this Survey, but no client was built or tried.
- The security considerations are topics, not an audit. Among what they
  name but did not examine: whether the server beneath Seed's HTTP
  service bounds a request's size, how Classic's composer treats Markdown,
  and whether any `x-` attribute is built from data.
- Seed as an orbital administered by Origin, and the handoff of its state
  across a restart, are left to a later document.

## Relationship to Other Work

- **The branch Survey (SEED-0009)** describes the stage model, the
  interlinks via Vox, effects shaped as Vox words, and the event log; this
  Survey places those among Seed's other boundaries.
- **Vox's Survey (VOX-DRAFT-vox)** describes Vox's words, payload profiles,
  encoding and carriers, and Seed's use of them from Vox's side; this
  Survey states what Seed would ask of Vox, and leaves the questions that
  belong to Vox there.
- **Impulse (ORIGIN-0004, ORIGIN-0006, ORIGIN-0008, ORIGIN-0012)** is
  Origin's control vocabulary, carried as Datum payloads in Vox words. Its
  prior-art evaluation (ORIGIN-0003) settled the effect ladder, the
  mandatory `describe`, errors as data and the separation of vocabulary
  from carrier that "Vocabularies and Formats" draws on; its rule of
  keyword-only symbols is one of the options SEED-DRAFT-interchange-O6
  weighs; and its handoff (ORIGIN-0012) is the model for carrying Seed's
  state across a restart.
- **Origin's Survey of the browser as an orbital (ORIGIN-0016)** records
  the privacy obligation that the twelfth security topic follows.
- **The form ontology's critique and prior art (SEED-0023, SEED-0024)**
  propose the shape of the tree that would cross between images; this
  Survey adds the constraint that its axes be expressible as Datum.
- **The interface-models Survey (SEED-0005)** and **the Smalltalk
  evaluation (SEED-0008)** place Seed among interface systems; this Survey
  reads some of the same systems — Smalltalk, Naked Objects — for their
  interchange.
- **The Classic interface Survey (SEED-0011)** and **the chart editing
  Survey (SEED-0012)** describe the bridge to Classic and the charts whose
  data would cross as arrays.
- **The keymapping architecture (SEED-0017)** defines the manifest the
  browser receives, and the key events into which every endpoint's input
  would be decoded.
- **The drawable interfaces evaluation (SEED-0021)** examines native and
  terminal media, among them Lexter in Seed's image; **Lexter's cell model
  (LEXTER-0016)** defines the records Seed would write through Lexter's
  API.
- **The CMS's Plan (SEED-0015)** designed the envelope, the drafts and the
  validation of submissions that the browser's boundary rests on.

## Open Questions

### SEED-DRAFT-interchange-O1 — How are references to objects in another image represented, and how long do they live?

A reference to something that stays in another image — a record being
edited, an object being inspected, a data source paged on request — needs
a form. Swank uses numbers of three lifetimes; Seamless and LanguageLink
use identifiers into a registry, released by finalizers or never;
Restful Objects uses URLs; GemStone warns that identifiers do not last
between sessions. Is a reference a Vox profile of its own, apart from a
copy? What does it name — an image, a branch, a key — and when is it
released?

### SEED-DRAFT-interchange-O2 — Who holds a failed call open while its caller chooses a restart?

Vox delivers a failure as a condition with restarts (VOX-DRAFT-vox,
"Completions"). Two designs answer the question, and both have
precedent:

- **The callee holds its restarts open**, as Swank's debugger does: the
  failing thread stays within the error, the caller is sent the restarts'
  descriptions, and its choice is carried out where the error happened.
  This allows recovery that only the callee can make — using another
  value, skipping one item of many — but the callee's image holds the
  computation and its resources while it waits, needs a limit on the wait
  and a way to refuse a stale choice, and assumes a peer that understands
  restarts.
- **The failure crosses as data**, as Impulse's answers do (ORIGIN-D24),
  and the caller's side turns it back into a condition with restarts of
  its own: retry, use a partial result, abort. Every request then has an
  answer and nothing waits, and any peer, Lisp or not, can take part; but
  recovery that needs the callee's state is lost.

Which should Vox's completions and Seed's calls between images follow,
and if both, which failures take which?

### SEED-DRAFT-interchange-O3 — How does a branch declare whether it is safe, idempotent, or has effects?

A caller in another image can retry, cache or replay a call only if it
knows what the branch does. Origin settled the classes for Impulse's
verbs: a ladder of safe, idempotent and effecting, with delivery —
synchronous or not — a second, independent dimension, and only safe and
idempotent verbs issued automatically (ORIGIN-0003, "The verb space: two
dimensions, not three"). Restful Objects marks each action in the same
terms and its servers enforce the mark. The browser's own messages fall
on the ladder:

Table: The browser's messages on Origin's ladder of effects, as this Survey reads them.

| Message | Effect class | Why |
|---|---|---|
| A request to render a view | Safe | It changes nothing |
| A report of drafts or focus | Idempotent | Reporting the same draft again leaves the same state |
| A list edit that moves a named item before another | Idempotent | Repeating the move leaves the same order |
| A list edit that adds or removes an item | Effecting | Each repetition adds or removes again |
| A submission | Effecting, as a rule | It writes a record; a submission that writes the same values again may be idempotent |

Should a branch, and each of its actions, declare its class — reported
by a `describe` (SEED-DRAFT-interchange-O9) — and should Seed enforce it,
for instance by refusing effects from a branch declared safe (SEED-0009,
"Effects and Transactions"), and by letting the client retry, and the log
replay, only what is safe or idempotent?

### SEED-DRAFT-interchange-O4 — Should the old grammar's adapters keep the rule against interning before they are retired?

The envelope never interns a client's names, but the old adapters, the
portal's view branch, and two old systems intern names or read values with
the Lisp reader ("The Browser"). They are to be retired with the old
grammar. Should they be made safe now, or is their retirement the fix?

### SEED-DRAFT-interchange-O5 — What version does each format carry?

Seed's envelope, its JSON, its files and, in time, its descriptions sent
between images carry no version. Jupyter versions its messages, its
notebooks and its widgets separately; Fuel separates the format's version
from the classes'; Glamorous Toolkit's view specifications carry none.
Which of Seed's formats need a version, and does a description name the
version of the vocabulary it uses?

### SEED-DRAFT-interchange-O6 — Which packages' symbols appear in what Seed sends between images?

Seed's forms carry keywords, but also, in places, symbols of other
packages, such as the Classic classes lenses describe
(`systems/demo.access/seed.lisp@4cbf770`); an inventory of which packages'
symbols occur in them has not been made. Three treatments are possible,
and none is free:

- **Keywords only**, as Impulse sends (ORIGIN-D31): other symbols are
  converted to keywords on sending and refused on receipt. Nothing needs
  registering, no package is exposed, nothing is interned, and validation
  is simple. But a name such as `classic.models.common:publication-article`
  loses its package: two classes of the same name in different packages
  collide, and each side needs a table from keywords back to classes — a
  registry under another name — so that the round trip loses fidelity
  and gains a table to keep in step.
- **Symbols of registered packages**, as Vox proposes (VOX-DRAFT-vox,
  "Payload profiles"): a symbol crosses with its package, and resolves
  if the receiver has registered that package. Names keep their identity
  and resolve directly; but the registry must be kept, images whose
  packages differ in version may disagree about a name, and a registry
  drawn too wide exposes symbols that were never meant to cross.
- **Descriptors of package and name**, never interned, resolved with
  `find-symbol` in registered packages only (VOX-DRAFT-vox-O3): a middle
  course that keeps identity and interns nothing, but still needs the
  registry, and leaves the receiver to decide what an unresolved
  descriptor means.

Which should Seed use for what it sends between images — and does the
answer differ for the vocabulary of its forms, where keywords suffice, and
for names of classes and functions, where they may not?

### SEED-DRAFT-interchange-O7 — What should a reader do with a form in a file that it does not know?

Lepiter keeps an unknown snippet as it was and writes it back unchanged;
nbformat preserves fields a version does not recognise. Seed's files hold
forms that Philo rewrites in ranges. Should a file carry a version, and
should a reader keep a form it does not understand, or refuse the file?

### SEED-DRAFT-interchange-O8 — Should every description carry a plain representation?

Jupyter requires `text/plain` in every bundle, so that any front end can
show something. A Seed description rendered for a medium that cannot show
it — a chart in a terminal — has no fallback. Should every manifestation
have a plain rendering, and is it the description's or the medium's?

### SEED-DRAFT-interchange-O9 — Does a branch describe itself to other images, and is its view's description that description?

Impulse's `describe` reports each leaf's type, effect class and access,
and is mandatory and free (ORIGIN-0003). A manifestation tree already says
much of this about a view: IS gives a value's type, BY its access and
modality, and each control names an action. Should a branch offer a
`describe` to callers in other images, and should it be its view's
declared description without the rendering, with the effect classes of
its actions added (SEED-DRAFT-interchange-O3)? This bears on how
`describe` relates to IS/AS/BY (SEED-O18).

### SEED-DRAFT-interchange-O10 — What bounds a request's size and depth at each boundary?

Vox bounds a Datum payload's depth, length and total size. Seed's HTTP
service sets no bound of its own on a request or an envelope, and whether
the server beneath it does was not examined; a JSON envelope's nesting is
bounded only by its parser. What limits should each boundary set, and
where — in the carrier, the decoder, or the vocabulary?

### SEED-DRAFT-interchange-O11 — What may a description received from another image make the receiver render or run?

A `dx` form from another image is built through `construct` and rendered
by the receiver, which so extends its trust to the sender's description.
Which of the ontology's terms may a received description use — links,
widgets, `:adapting` hooks, actions naming the receiver's branches — and
should a description be validated against the ontology's vocabulary,
before it is expressed, as Impulse validates each request against its
grammar (ORIGIN-D30)?

### SEED-DRAFT-interchange-O12 — Should a branch declare its input's shape, so that it can be held as a structure or a scratch record?

Every call to a branch now conses a fresh plist. A branch called at a
high rate could hold its input in a structure, or in a record allocated
once and reused, with no allocation at all ("Inside the Image"). Both need
the branch's input to be declared. Should a branch declare its input's
shape — the same declaration a `describe` would report
(SEED-DRAFT-interchange-O9) — and may it then choose its representation?
For a scratch record: what bounds the branch's concurrency, who clears the
record, and what stops its contents from outliving the call?

### SEED-DRAFT-interchange-O13 — What must each medium's endpoint escape, and how is its input decoded?

A terminal acts on control sequences in what it is sent, Lexter's API
takes cell records, and a desktop toolkit takes calls ("Media as
Endpoints"). Each needs a rule for what may reach it from data, as HTML
has Spinneret's escaping, and each returns input that must be decoded into
the envelope's vocabulary and the key events of SEED-0017. Where do these
encoders and decoders live — with the medium classes the critique would
move (SEED-O88) — and which of them must be written before a second
medium is?

### SEED-DRAFT-interchange-O14 — Who may open a REPL through Seed, to which images, and how are its replies read?

A REPL through Swank runs whatever it is sent, in Seed's own image or
another ("A REPL through Swank"). It is the tier of authority Origin keeps
apart from Impulse's vocabulary. Who may open it — and from which medium,
the browser included — to which images, on what authority, and with what
record of what was run? And how does Seed read Swank's replies: with a
hardened reader and a check of what it read, as Impulse reads requests,
and with what limits on their size?
