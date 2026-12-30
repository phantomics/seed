---
id:            SEED-0032
title:         "The Frame Ontology: Prior Art"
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
reviewed:      2026-12-22
provenance:
  assistant:   claude-opus-5-5
relates-to:
  - SEED-0028
  - SEED-0017
  - SEED-0023
  - SEED-0024
  - SEED-0003
  - SEED-0004
  - SEED-0005
  - SEED-0006
  - SEED-0008
  - SEED-0015
  - SEED-0016
  - SEED-0029
  - SEED-0030
cites:
  - title:     "CLIM 2 Specification"
    locator:   "annotated copy at http://bauhh.dyndns.org:8000/clim-spec/: §8.1 Input Protocol, §27.2 Command Tables, §28.2 Defining and Creating Application Frames, §28.3 Application Frame Functions, §28.5 Frame Managers, §29.3 Composite and Layout Panes, §29.4 CLIM Stream Panes (consulted December 2026)"
    external:  true
  - title:     "McCLIM"
    locator:   "https://codeberg.org/McCLIM/McCLIM at commit c6dc3cef (2026-12-20): Toolkits/CLIM/frames/define-application-frame.lisp, frames.lisp, frame-managers.lisp; Toolkits/CLIM/panes/stream-panes.lisp; Applications/Clouseau/src/application.lisp; Documentation/Manual/extensions.texi"
    external:  true
  - title:     "Project Oberon: The Design of an Operating System, a Compiler, and a Computer"
    locator:   "N. Wirth and J. Gutknecht, revised edition 2013 (PDF of 2014-02-27), §2.2.2, §3.1–3.4, §4.1–4.6, https://people.inf.ethz.ch/wirth/ProjectOberon/PO.System.pdf"
    external:  true
  - title:     "Project Oberon sources"
    locator:   "https://people.inf.ethz.ch/wirth/ProjectOberon/Sources/: Display.Mod (NW 17.1.2019), Viewers.Mod (NW 15.9.2013), MenuViewers.Mod (NW 10.3.2013), Oberon.Mod (NW 22.12.2015), TextFrames.Mod (NW 11.2.2017), System.Mod (NW 20.6.2016), Edit.Mod, Draw.Mod, GraphicFrames.Mod, System.Tool (consulted December 2026)"
    external:  true
  - title:     "Eclipse Platform help: Perspective Extensions; Perspectives; Navigating the User Interface Using the Keyboard"
    locator:   "https://help.eclipse.org/latest/topic/org.eclipse.platform.doc.isv/reference/extension-points/org_eclipse_ui_perspectiveExtensions.html; org.eclipse.platform.doc.user: concepts/concepts-4.htm, tasks/tasks-9f.htm, tasks-9i.htm, tasks-9j.htm, concepts/accessibility/navigation.htm (consulted December 2026)"
    external:  true
  - title:     "Eclipse Platform UI"
    locator:   "https://github.com/eclipse-platform/eclipse.platform.ui at commit 3db7c627 (2026-12-21): bundles/org.eclipse.ui.workbench/eclipseui/org/eclipse/ui/IPageLayout.java, IPerspectiveFactory.java, IWorkbenchPart.java, internal/WorkbenchPage.java, internal/CycleViewHandler.java, internal/e4/compatibility/ModeledPageLayout.java; bundles/org.eclipse.ui/plugin.xml; bundles/org.eclipse.e4.ui.model.workbench/model/UIElements.ecore and ModelFragment.ecore; bundles/org.eclipse.e4.ui.workbench/schema/org.eclipse.e4.workbench.model.exsd; docs/Eclipse4_Model.md, docs/Eclipse4_RCP_FAQ.md"
    external:  true
  - title:     "Visual Studio Code documentation: Contribution Points; UX Guidelines: Views; Custom Layout; Accessibility; Profiles; Built-in Commands; Tree View"
    locator:   "https://code.visualstudio.com/api/references/contribution-points, /api/ux-guidelines/views, /docs/configure/custom-layout, /docs/configure/accessibility/accessibility, /docs/configure/profiles, /api/references/commands, /api/extension-guides/tree-view (consulted December 2026)"
    external:  true
  - title:     "Visual Studio Code"
    locator:   "https://github.com/microsoft/vscode at commit 4603dd4b (2026-12-22): src/vs/workbench/browser/layout.ts, workbench.ts, actions/navigationActions.ts, parts/views/viewPaneContainer.ts, parts/editor/editorCommands.ts; src/vs/workbench/services/layout/browser/layoutService.ts; src/vs/workbench/common/views.ts; src/vs/workbench/services/views/browser/viewDescriptorService.ts; src/vs/workbench/api/browser/viewsExtensionPoint.ts; src/vscode-dts/vscode.d.ts"
    external:  true
  - title:     "Turbo Handbook and Reference"
    locator:   "https://turbo.hotwired.dev/handbook/frames, /handbook/streams, /handbook/page_refreshes, /reference/frames, /reference/streams, /reference/attributes; sources in https://github.com/hotwired/turbo-site at commit f10a93c2 (2026-12-12)"
    external:  true
  - title:     "Turbo"
    locator:   "https://github.com/hotwired/turbo at commit 5fef20d5 (2026-12-12), version 8.0.23: src/core/frames/frame_controller.js, frame_renderer.js, src/elements/frame_element.js, stream_element.js, src/core/streams/stream_actions.js, src/core/renderer.js, src/core/bardo.js"
    external:  true
  - title:     "htmx documentation"
    locator:   "https://htmx.org/docs/, /attributes/hx-trigger/, /attributes/hx-swap-oob/, /attributes/hx-select-oob/, /attributes/hx-preserve/, /headers/hx-trigger/ (consulted December 2026); sources and src/htmx.js, version 2.0.11, in https://github.com/bigskysoftware/htmx at commit 51c3e67b (2026-11-18); htmx 4 documentation (What's New in htmx 4; hx-partial; HX-Trigger) on branch four at commit 6552d4c6 (2026-11-19); releases v4.0.0 (2026-08-28) and v4.0.2"
    external:  true
  - title:     "Accessible Rich Internet Applications (WAI-ARIA) 1.2"
    locator:   "W3C Recommendation, 6 June 2023, https://www.w3.org/TR/wai-aria-1.2/: §5.3.4 Landmark Roles; the roles landmark, main, navigation, region, form, complementary"
    external:  true
  - title:     "ARIA Authoring Practices Guide: Landmark Regions; Developing a Keyboard Interface; Window Splitter Pattern"
    locator:   "https://www.w3.org/WAI/ARIA/apg/practices/landmark-regions/, /practices/keyboard-interface/, /patterns/windowsplitter/ (consulted December 2026)"
    external:  true
  - title:     "Microsoft Learn: Keyboard interactions; Keyboard accessibility"
    locator:   "https://learn.microsoft.com/en-us/windows/apps/design/input/keyboard-interactions, section F6 key, and https://learn.microsoft.com/en-us/windows/apps/design/accessibility/keyboard-accessibility, section Keyboard navigation between application panes with F6 (consulted December 2026)"
    external:  true
  - title:     "Keyboard conventions of GNOME, Chrome and NVDA"
    locator:   "GNOME Human Interface Guidelines, Keyboard, https://developer.gnome.org/hig/reference/keyboard.html; Chrome keyboard shortcuts, https://support.google.com/chrome/answer/157179; NVDA User Guide, Single Letter Navigation, https://download.nvaccess.org/documentation/userGuide.html (consulted December 2026)"
    external:  true
  - title:     "Spec 2"
    locator:   "https://github.com/pharo-spec/Spec at commit 9cb7cef0 (2026-12-21): src/Spec2-Core/SpPresenter.class.st, SpAbstractPresenter.class.st, SpApplication.class.st; src/Spec2-Layout/SpExecutableLayout.class.st, SpBoxLayout.class.st, SpPanedLayout.class.st; src/Spec2-Adapters-Morphic/SpMorphicLayoutAdapter.class.st"
    external:  true
  - title:     "Application Building with Spec 2.0"
    locator:   "Books on Demand, 2024; sources at https://github.com/SquareBracketAssociates/BuildingApplicationWithSpec2 at commit df2c4d46 (2026-11-24): chapters Layouts, Dynamic Presenters, Managing Windows, Commander, Tips"
    external:  true
  - title:     "i3: User's Guide; Layout saving in i3"
    locator:   "https://i3wm.org/docs/userguide.html (§3 Tree, §4.14, §4.18, §6.3–6.14) and https://i3wm.org/docs/layout-saving.html (consulted December 2026)"
    external:  true
  - title:     "i3"
    locator:   "https://github.com/i3/i3 at commit 8a97b0fe (2026-11-01): include/data.h, src/load_layout.c, src/manage.c, src/restore_layout.c, src/util.c, src/con.c, i3-save-tree, docs/ipc"
    external:  true
  - title:     "sway"
    locator:   "sway(5) for sway 1.12, https://man.archlinux.org/man/sway.5.en (consulted December 2026); https://github.com/swaywm/sway at commit c7aa14ea (2026-12-19): sway/commands.c, sway/sway-ipc.7.scd"
    external:  true
  - title:     "xmonad and xmonad-contrib"
    locator:   "https://github.com/xmonad/xmonad at commit 4bf95005 (2026-12-13): src/XMonad/Core.hs, Layout.hs, StackSet.hs, ManageHook.hs, Operations.hs; https://github.com/xmonad/xmonad-contrib at commit 56a97e0d (2026-12-13): XMonad/Layout/PerWorkspace.hs, Renamed.hs, ComboP.hs, XMonad/Actions/Navigation2D.hs, SpawnOn.hs, XMonad/Hooks/ManageDocks.hs"
    external:  true
  - title:     "Hyprland"
    locator:   "https://github.com/hyprwm/Hyprland at commit f8f94256 (2026-12-21): src/layout/, src/workspace/HLWorkspace.hpp, example/layouts/manual.lua; wiki sources at https://github.com/hyprwm/hyprland-wiki at commit bb9e9355 (2026-12-19): layouts, window and workspace rules, dispatchers"
    external:  true
  - title:     "JupyterLab documentation: Common Extension Points; Workspaces"
    locator:   "https://jupyterlab.readthedocs.io/en/latest/extension/extension_points.html (Jupyter Front-End Shell, Left/Right Areas) and https://jupyterlab.readthedocs.io/en/latest/user/workspaces.html, for JupyterLab 4.7 (consulted December 2026)"
    external:  true
  - title:     "JupyterLab"
    locator:   "https://github.com/jupyterlab/jupyterlab at commit 9ae268ff (2026-12-21): packages/application/src/shell.ts, packages/application/src/layoutrestorer.ts, packages/application-extension/src/index.tsx, packages/application-extension/schema/shell.json and commands.json"
    external:  true
  - title:     "Lumino"
    locator:   "https://github.com/jupyterlab/lumino at commit 6586ee6a (2026-11-26): packages/widgets/src/dockpanel.ts, packages/widgets/src/docklayout.ts"
    external:  true
  - title:     "Qt 6 reference: QMainWindow; QDockWidget; Keyboard Focus in Widgets"
    locator:   "https://doc.qt.io/qt-6/qmainwindow.html, https://doc.qt.io/qt-6/qdockwidget.html, https://doc.qt.io/qt-6/focus.html (consulted December 2026)"
    external:  true
  - title:     "Qt Base"
    locator:   "https://github.com/qt/qtbase at commit c43cf7ec (2026-12-22): src/widgets/widgets/qmainwindow.cpp, qmainwindowlayout.cpp, qdockarealayout.cpp, qtoolbararealayout.cpp, qdockwidget.cpp; src/widgets/accessible/qaccessiblewidgets.cpp; tests/manual/examples/widgets/mainwindows/mainwindow/mainwindow.cpp"
    external:  true
  - title:     "GNU Emacs Lisp Reference Manual: Windows"
    locator:   "https://www.gnu.org/software/emacs/manual/html_node/elisp/Windows.html, for Emacs 31.1.50: §29.1 Basic Concepts, §29.2 Windows and Frames, §29.12 Cyclic Ordering, §29.13 Buffers and Windows, §29.15.1 Choosing a Window, §29.17 Dedicated Windows, §29.19 Side Windows, §29.21 Windows and Point, §29.28 Window Configurations, §29.29 Window Parameters (consulted December 2026)"
    external:  true
  - title:     "GNU Emacs Manual: Window Convenience; Tab Bars"
    locator:   "https://www.gnu.org/software/emacs/manual/html_node/emacs/Window-Convenience.html and Tab-Bars.html, §22.7 and §23.17 (consulted December 2026)"
    external:  true
  - title:     "GNU Emacs"
    locator:   "https://github.com/emacs-mirror/emacs at commit 14420f78 (2026-12-21): lisp/window.el, lisp/windmove.el, lisp/tab-bar.el"
    external:  true
  - title:     "Zellij documentation"
    locator:   "https://zellij.dev/documentation/ (Layouts, Creating a Layout, Swap Layouts, Including Configuration in Layouts, Session Resurrection, Possible Actions, CLI Actions, Plugin API – Commands, Pipes, Loading Plugins, Plugin Aliases), release 0.46.1 (consulted December 2026)"
    external:  true
  - title:     "Zellij"
    locator:   "https://github.com/zellij-org/zellij at commit d4dbd0aa (2026-12-21): zellij-utils/src/input/layout.rs, zellij-utils/src/kdl/kdl_layout_parser.rs, zellij-utils/src/session_serialization.rs, zellij-server/src/tab/layout_applier.rs, zellij-server/src/tab/swap_layouts.rs, zellij-server/src/panes/active_panes.rs"
    external:  true
  - title:     "Jetpack Compose material3-adaptive and window-core"
    locator:   "https://github.com/androidx/androidx at commit 7f825b6d (2026-12-30): window/window-core/src/commonMain/kotlin/androidx/window/core/layout/WindowSizeClass.kt; compose/material3/adaptive/adaptive-layout/src/commonMain/kotlin/androidx/compose/material3/adaptive/layout/PaneScaffoldDirective.kt, AdaptStrategy.kt, PaneAdaptedValue.kt, ThreePaneScaffoldValue.kt, ThreePaneScaffold.kt, Pane.kt; compose/material3/adaptive/adaptive-navigation/.../ThreePaneScaffoldNavigator.kt; compose/material3/material3-adaptive-navigation-suite/.../NavigationSuiteScaffold.kt"
    external:  true
  - title:     "Android Developers: Use window size classes; Build a supporting pane layout; List-detail layout; Build adaptive navigation"
    locator:   "https://developer.android.com/develop/adaptive-apps/guides/use-window-size-classes and /build-a-supporting-pane-layout (updated 2026-12-09); https://developer.android.com/develop/ui/compose/layouts/adaptive/list-detail and /build-adaptive-navigation (consulted December 2026)"
    external:  true
  - title:     "CSS Grid Layout Module Level 2"
    locator:   "W3C Candidate Recommendation Draft, 26 March 2025, https://www.w3.org/TR/2025/CRD-css-grid-2-20250326/: §1.1.2, §4, §7.3, §8.2"
    external:  true
  - title:     "CSS Conditional Rules Module Level 5; CSS Containment Module Level 3"
    locator:   "W3C Working Drafts, 30 October 2025, https://www.w3.org/TR/css-conditional-5/ (container-type, container-name, @container, container units), and 18 August 2022, https://www.w3.org/TR/2022/WD-css-contain-3-20220818/"
    external:  true
  - title:     "CSS Display Module Level 4"
    locator:   "W3C Working Draft, 3 December 2026, https://www.w3.org/TR/2026/WD-css-display-4-20261203/: §5, reading-flow and reading-order"
    external:  true
  - title:     "Resize Observer"
    locator:   "W3C Working Draft, 11 February 2020, https://www.w3.org/TR/2020/WD-resize-observer-1-20200211/"
    external:  true
  - title:     "MDN: Container queries; @container; grid-template-areas; reading-flow; ResizeObserver"
    locator:   "https://developer.mozilla.org/ (consulted December 2026)"
    external:  true
  - title:     "jsdom"
    locator:   "https://github.com/jsdom/jsdom at commit dc191bab (2026-12-30): README.md, Unimplemented parts of the web platform; lib/jsdom/living/interfaces.js"
    external:  true
---

# The Frame Ontology: Prior Art

This evaluation compares Seed's screen frame — the portal's sidebar, its
menus, and the layouts of panes in which branches show their views — with
the frames of fourteen systems that arrange regions of a screen: CLIM's
application frames, Pharo's Spec 2, Qt's main window, the workbenches of
Eclipse and VS Code, JupyterLab with Lumino, Emacs's windows and frames,
Zellij, the tiling window managers, Oberon's tracks and viewers, Turbo
Frames and htmx, the landmarks of WAI-ARIA, Material's adaptive layouts,
and CSS Grid with container queries. It informs the Plan that
moves the frame into the new grammar (SEED-0028, "Problem", stage 5), and
asks of each system the questions that Plan must answer: whether a layout
is declared as data, how its regions are named, how a region's content is
supplied and refreshed, how an extension contributes a region, how the
keyboard moves between regions, how layouts are switched and kept, and how
one layout takes the arrangement suited to the space it has.

## Method

**The target** is Seed's frame at revision `fe3018c`: the portal's `:view`
and `:base` branches in `portals/portal.demo1/seed.lisp`; the aspects
that systems return from their `:summary` branches, and their making into
components by `modulate/modulate.lisp:amake@fe3018c`; the components that
render them, in the old grammar (`modulate/modulate.lisp`); and what the
client relies on in their markup (`platform/browser/pla.browser.maple/maple.lisp`).
The keymapping architecture (SEED-0017) has designed what the frame must
give section movement — declared sections, a landmark for each, each
keeping its own point (SEED-D63 to SEED-D65, SEED-D70, SEED-D71) — and the
form ontology's Plan (SEED-0028) what it must move: the frame, its list of
branches and its pane layouts into `modulate2`, and the medium classes and
`render` out of `modulate` (SEED-O88). The Logs of the ontology (SEED-0003,
SEED-0004) and of the CMS and charts (SEED-0016, SEED-0030) record how the
frame reached its present shape.

**The systems** were chosen for the questions they answer, in six kinds:

- **Interface toolkits with named layouts:** CLIM, the nearest prior art
  in Lisp, whose application frames declare their panes and several named
  layouts; Pharo's Spec 2, whose presenters declare layouts as objects;
  and Qt's main window, whose docks are kept by name and their state
  saved.
- **Workbenches:** Eclipse, whose perspectives are named layouts of
  views, contributed to by plugins; VS Code, whose extensions declare
  their views in a manifest; and JupyterLab, a workbench in the browser,
  as Seed's frame is.
- **Editors and terminals:** Emacs, which keeps buffers, the content,
  apart from windows, the regions; and Zellij, whose layouts are files of
  data.
- **Window managers:** i3 and sway, xmonad and Hyprland, which arrange
  every window of a screen by rule; and Oberon, whose tracks and viewers
  are the historical model of a tiled screen of texts that are also
  commands.
- **The web's own means:** Turbo Frames and htmx, which load and reload a
  page's regions by requests of their own, as Seed's panes do; and the
  landmarks of WAI-ARIA, the vocabulary by which assistive technology
  moves between a page's regions.
- **Layouts that adapt to their space:** Material's adaptive layouts,
  whose panes change between classes of window size, two becoming one at
  a time; and CSS Grid with container queries and `ResizeObserver`, the
  web's means of one declaration taking several geometries. These two,
  and the scenario S5, were added in a revision, when the frame's Plan
  turned from rows and columns to divisions arranged by the space they
  have; the renditions before them are not walked through S5, and the
  Synthesis draws what they bear on it.

**What was already known.** The interface-models Survey (SEED-0005) places
CLIM's presentations and WAI-ARIA's roles in the landscape, and names
Oberon among image-based systems; the editor-models evaluation (SEED-0006)
scores Emacs and VS Code as editors, at the level of whole systems; and the
Smalltalk evaluation (SEED-0008) reads Pharo as a whole. The form
ontology's prior art (SEED-0024) reads Magritte, JSON Forms, Causeway,
Cells and K for the classes of forms. This evaluation goes narrower: it
reads each system for how it arranges and addresses the regions of a
screen, and does not repeat what those documents say.

**The evidence standard.** Each system was read in its primary sources —
its documentation, specification, papers and code, code pinned at a commit
in "cites" — and quotations were checked against them. What could not be
confirmed in a primary source is marked "not confirmed". The mappings to
Seed are the evaluator's reading, not the sources' claims. The reading
was divided among assistants working in parallel, each returning its
renditions with their sources; the evaluator checked what they cite and
wrote the document.

**Left unexamined:** Genera's Dynamic Windows, whose program frameworks
arranged panes in named configurations, since CLIM's layouts, which
descend from them, are examined; Plan 9's Acme, whose windows' tag lines
of commands descend from Oberon's menus, since Oberon is examined;
Phoenix LiveView's nested views, and the frames of other web frameworks;
tiling within a single application other than
those named, such as Golden Layout or dockview; the layouts of
dashboards; mobile platforms other than Material's, such as iOS's size
classes and split views; and performance, beyond what the sources
report.

## The Shared Scenario

**S1 — Switching layouts.** A system offers several layouts of panes: the
financial charts' `abcd` a start layout, of a welcome page and the list of
analyses, and a chart layout of two panes, the chart and its figures'
entities, where the figures' form is. The user switches between them from
the frame's menu.

**S2 — Reloading one pane.** An action in one pane changes what another
shows: a figure drawn on the chart is saved, and the figures' form, in its
own pane, is reloaded alone, the rest of the page kept as it is
(SEED-D157).

**S3 — Moving between sections by keyboard.** A keyboard user moves from
the frame's menu of layouts to a pane's work area, works there, and moves
back, landing where they were in each (SEED-D63, SEED-D71).

**S4 — An add-on's pane.** An add-on, such as the financial charts'
(SEED-0029), contributes a pane to a system's layout, or a region to the
frame, without that layout being written again.

**S5 — One layout at several sizes.** The chart's layout at full size: the
chart in a slice at least three quarters of the height, its list of
entities below it, which the user may reduce to a strip or hide; on a
phone, one of the two at a time. One declaration should serve both.

## The Rubric

Table: The qualities each system is judged against, and what "strong" means for each.

| Code | Quality | What "strong" means |
|---|---|---|
| G1 | Layout as data | The arrangement of regions is declared as data, apart from what fills them, and other parts — keyboard navigation among them — can read it |
| G2 | Region identity | Regions are named, and their names hold across rebuilds, switches of layout and sessions, so that what belongs to a region — its focus, its content — finds it again |
| G3 | Content attached to a region | A region's content comes from a source of its own — a request, a process, a buffer — and is loaded, and refreshed, without rebuilding the rest |
| G4 | Contribution from outside | An extension contributes a region, or places content in an existing layout, without the layout's declaration being edited |
| G5 | Movement between regions | The keyboard moves among regions, each remembering its focus, and the regions are marked for assistive technology |
| G6 | Switching and persistence | Several layouts are switched at run time, and the current layout, with any rearrangement, is kept and restored |
| G7 | Cost | The vocabulary is small, and the machinery no larger than the problem needs |

## Rendition: CLIM's Application Frames

CLIM's *application frame* holds an application's state, its commands and
a tree of *panes*, and declares, apart from them, the layouts in which the
panes are arranged. It was read in the CLIM II specification — §28.2 and
§28.3 on frames, §28.5 on frame managers, §29.3 and §29.4 on layout and
stream panes, §27.2 on command tables and §8.1 on input — and in McCLIM,
which has moved from GitHub to Codeberg, at commit `c6dc3cef`: its frames
in `Toolkits/CLIM/frames/`, its panes in `Toolkits/CLIM/panes/`, and one
application, the inspector Clouseau.

**G1 — Layout as data: partial.** `define-application-frame` keeps the
panes, "an alist that specifies names and panes", apart from the layouts,
a list of named arrangements in which "the name of a named pane can be
used wherever a pane may appear" (§28.2.1). That is the division Seed
needs between what fills a region, a branch, and how regions are
arranged, its sections. The vocabulary of arrangement is small —
`vertically`, `horizontally`, `tabling`, `scrolling` and a few more, with
sizes as fractions, `:fill` or `:compute`. But a layout may hold
*layout-code*, "lisp code that generates a pane", and McCLIM compiles every
layout into one `ecase` on the current layout's name
(`generate-layout-constructor`, in `define-application-frame.lisp`); the
quoted forms are kept and never read. Other code may ask for the names of
the layouts and the panes in use, but cannot walk an arrangement.

**G2 — Region identity: partial.** Panes are named by symbols, found by
`find-pane-named` and redisplayed by name (§28.3); the same names serve
every layout, so that a name holds across a switch. The pane does not:
switching the layout in McCLIM disowns the frame's panes and makes new
ones (`disown-frame-panes`, in `frame-managers.lisp`), so that a pane's
history, scroll and focus are lost and only its name remains. Clouseau
keeps its panes' state in the frame for that reason, and hands it to each
pane as it is made.

**G3 — Content attached to a region: strong, within one process.** Each
stream pane has a *display function* of the frame and the pane, and a
*display time*: `:command-loop`, to clear and run it again "after each
time a frame command is executed"; `t`, to display once until the pane is
marked as needing it; and `nil`, to display on request (§29.4).
`redisplay-frame-pane` refreshes one pane by name, and incremental
redisplay redraws only what changed. The source is a function of the
frame's state, run in the same process, not a request of its own; but the
pane is refreshed alone and addressed by its name, as Seed's panes are.

**G4 — Contribution from outside: weak.** A frame's layouts are closed in
its definition, and a subclass that gives its own replaces them whole.
The specification leaves embedding open: "How does one write a frame that
supports an embedded frame...?" (§28.5.1). Commands, not panes, are what an
extension adds: command tables inherit from others, and a command is
added with its menu item and keystroke (§27.2).

**G5 — Movement between regions: weak.** Keystrokes go to the port's
keyboard focus (§8.1), held by the display connection, not by a frame.
McCLIM gives focus to an interactor pane on a click, by code its comment
calls "a hack to get keyboard focus (click-to-focus) roughly working"
(`stream-panes.lisp`); no code was found that moves focus among panes by
key, or remembers it for each.

**G6 — Switching and persistence: partial.** A frame's layout is switched
at run time by setting its current layout, after which each pane is to
"be displayed to the degree necessary" (§28.3); Clouseau switches between
two layouts by a command bound to a key. The user may resize panes, but
neither that nor the layout chosen is kept.

**G7 — Cost: partial.** The vocabulary of panes and layouts is small and
well chosen; behind it stand frame managers, ports, sheets, a protocol of
two passes composing and allocating space, and the command loop, from
whose top level a change of layout escapes by a condition.

**Scenario walk-through.** S1: a command sets the frame's current layout
to the chart's; the panes are made again and display themselves from the
frame's state. S2: the chart's command changes the frame's state and
marks the figures' pane, by name, as needing display, and that pane
alone runs its display function. S3: no keyboard path between panes, and
no memory of where the user was. S4: unsupported for panes; an add-on
adds commands to an inherited command table, or restates every layout in
a subclass.

**Steal:** panes and layouts declared apart, joined only by the panes'
names; named layouts switched by setting one value; a pane's display
time, and its redisplay by name, as the model of which panes reload
after an action. **Reject:** layouts written as code, kept as forms no one
reads; regions made again on a switch, so that their state must be kept
elsewhere — the name, not the object, should carry it.

## Rendition: Pharo's Spec 2

Spec 2 is the interface framework of Pharo: an interface is made of
*presenters*, each holding its subpresenters and given a *layout*, an
object of a class of layouts, which *adapters* render for a backend,
Morphic or GTK. It was read in `pharo-spec/Spec` at commit `9cb7cef0` —
`SpPresenter`, `SpAbstractPresenter` and `SpApplication`, the layouts of
`Spec2-Layout`, and the Morphic adapter of layouts — and in the book
*Application Building with Spec 2.0* (2024), from its sources at commit
`df2c4d46`. A presenter "must at least define `initializePresenters` and
`defaultLayout`", and may define more layouts, set by `layout:`.

**G1 — Layout as data: partial.** Layouts are objects apart from
presenters — "In Spec, layouts are represented by instances of layout
classes" — a box, a pane split in two, a grid, an overlay, tabs, a frame
and a scroll, each keeping its children with their constraints, which
other code may read. But a layout is executable, not data: its children
may be live presenters or blocks, and Spec 2 gave up the interpreted
layouts of Spec 1 on purpose, its layouts now refusing to be written out
— "This layout is executable then it will not be interpreted"
(`SpExecutableLayout`). Nothing read saves a layout.

**G2 — Region identity: partial.** A child may be named by a symbol,
"matching the name of the instance variable who will contain the element
to add" (`SpBoxLayout`), resolved when the layout is built. The name is a
slot of the presenter that owns the layout, and so holds across its
layouts, each naming the same slots; but names are local to one class of
presenter, a child added directly has none, and nothing ties a name to a
session.

**G3 — Content attached to a region: partial.** A region's content is a
subpresenter in the same image, which updates its own widget from its
observed slots; one child may be replaced alone, keeping its constraints.
There is no content from a separate source, nor loading on demand, and
"Every change to a layout triggers a recalculation".

**G4 — Contribution from outside: weak.** No means was found for one
package to put a presenter into another's layout; the extension the book
describes adds commands to menus and toolbars, by a pragma.

**G5 — Movement between regions: weak.** Tab moves "from widget to widget
according to the keyboard focus order", by default the order in which
widgets were added; entering a composite focuses its first presenter, not
the last one used. No cycling between regions, memory of focus or roles
of accessibility were found.

**G6 — Switching and persistence: partial.** Switching is first-class: the
layout is an observed slot, and setting it rebuilds the presenter's
adapters while its subpresenters, and their state, survive — "in Spec 2.0
all the layouts are dynamic". Nothing saves the current layout or what
the user rearranged.

**G7 — Cost: strong.** Some eight classes of layout cover what the book
builds; the weight is in the adapters for each backend, which Seed,
rendering HTML alone, does not need.

**Scenario walk-through.** S1: the frame's presenter holds the menus and
the panes in its slots, and choosing a layout sets `layout:` to the
chart's; the same subpresenters appear in their new places. S2: the
figures' presenter observes the model the chart changes and updates
itself, or is replaced alone in the layout. S3: Tab walks every widget of
every pane in one order; returning lands on a composite's first widget.
S4: no seam; the host would have to offer one.

**Steal:** layouts apart from content, children named, so that the same
named content survives a switch; the current layout an observed value,
whose change rebuilds what it must; a new layout built whole and set,
rather than patched. **Reject:** layouts as executable objects holding
live instances and blocks, which cost Spec 1's layouts their being data;
a flat order of Tab as the only movement.

## Rendition: Qt's Main Window

`QMainWindow` is the application window of Qt Widgets: a menu bar, four
areas for toolbars, four for *dock widgets* around a central widget, and
a status bar. A `QDockWidget` wraps any widget in a title bar, to be
docked, tabbed with others or floated. It was read in Qt 6's reference
pages for `QMainWindow`, `QDockWidget` and keyboard focus, and in the
source, `src/widgets/widgets/` in `qtbase` at commit `c43cf7ec`, with the
manual's example of a main window.

**G1 — Layout as data: weak.** The areas are a fixed enumeration — four
for docks, four for toolbars, and the "center area that can be occupied
by any kind of widget" — with `setCorner` deciding which dock area owns
each corner. The arrangement is made by calls: add a dock to an area,
split one dock beside another, tabify two. Its only form as data is what
`saveState` returns, "a versioned binary blob that describes the toolbar
and dock widget layout, including a recursively nested tree structure for
split and tabbed dock areas", which no other part can read, and no
author can write beforehand.

**G2 — Region identity: strong.** Identity is a dock's object name: "The
objectName property is used to identify each QToolBar and QDockWidget.
You should make sure that this property is unique". Saving warns of a
dock without one, and restoring matches saved entries to docks by name
(`qdockarealayout.cpp`). A saved dock that is absent is kept as a
*placeholder*, holding its name, its visibility and its place, so that
its slot outlives it.

**G3 — Content attached to a region: partial.** A dock wraps its child, any
widget, which updates itself; repainting one dock rebuilds nothing else.
There is no content from a source of its own, nor loading on demand,
though a dock's signal on being shown or hidden would let an application
load it then.

**G4 — Contribution from outside: partial.** Any code holding the window
may add a dock, which may be limited to some areas, and to what the user
may do with it. What arrives late is placed by its saved state: the
source's guidance is that "For a dock widget that is created later, call
restoreDockWidget() rather than addDockWidget(): it places the dock widget
as the restored state describes", and returns false if the state has no
place for it (`qmainwindow.cpp`). With placeholders, a dock a plugin makes
later takes back its place. There is no registry or rank of contributors;
every dock has an action to show or hide it, gathered in a menu.

**G5 — Movement between regions: weak.** Nothing in the framework moves
the keyboard between docks: Tab "moves the keyboard focus to the next
widget in a circular per-window list", and docked docks share their
window's one memory of focus — "If the focus has been in this window
before, then the last widget to have focus should regain it" — while a
floating dock, a window of its own, keeps its own. For accessibility, a
dock is a pane when docked and a window when floating.

**G6 — Switching and persistence: partial.** State is saved and restored
with a version, and a mismatched version leaves the window as it is; the
documentation advises against restoring state from an untrusted source,
since its fields "are not bounds-checked". Named layouts are not a notion
of the framework: the manual's example saves and loads the state to a
file of the user's choosing, so that to switch is to restore another
blob.

**G7 — Cost: strong in vocabulary, large within.** The vocabulary is
small and memorable — a central widget, eight areas, corners, three ways
to place a dock, a handful of options and of features, and one key of
identity — over some seven thousand lines of layout code.

**Scenario walk-through.** S1: a saved state for each named layout,
restored from the menu; every pane must already exist as a dock with its
name, or be placed after with `restoreDockWidget`. S2: the figures' form
is its own dock, updated by a signal from the chart. S3: nothing; Tab
walks one chain through every dock, and returning lands where the chain
says. S4: the plugin makes a dock with its name, and restores it to its
saved place, or adds it to an area if it has none.

**Steal:** one rule of identity — every region has a unique, stable name,
and saving says when one lacks it; placeholders, keeping the slot of a
region whose owner is absent, so that an add-on loaded later, or a pane
absent from one layout, has its place again; a version on saved state.
**Reject:** a saved state no one can read; movement between regions left
to each application.

## Rendition: The Eclipse Workbench

Eclipse arranges its window in *perspectives*: named layouts of views
around a shared editor area, switched at run time. In its third version, a
plugin registers a perspective and builds it in Java, by
`IPerspectiveFactory.createInitialLayout`; other plugins extend it in their
`plugin.xml` by the extension point `org.eclipse.ui.perspectiveExtensions`.
In its fourth, the whole workbench is a model, saved as XMI, of
perspective stacks, sash containers, part stacks, placeholders, a shared
area and parts, to which plugins contribute *model fragments*; the older
factories are translated into it. It was read in the platform's help —
the reference for perspective extensions, and the user guide on
perspectives and on navigating by keyboard — and in
`eclipse.platform.ui` at commit `3db7c627`: `IPageLayout.java`,
`WorkbenchPage.java`, `CycleViewHandler.java` and the compatibility
layer's `ModeledPageLayout.java`; the model's `UIElements.ecore` and
`ModelFragment.ecore`; the schema of model fragments; and the guides to
the model in `docs/`.

**G1 — Layout as data: strong in the model, code in the factories.** In
the fourth version the arrangement is a typed tree that can be saved:
sash containers and part stacks, each element carrying its weight in its
container, whether it is rendered and shown, and its selected child; a
placeholder refers to the shared element it stands for, and the editor
area is shared among perspectives (`UIElements.ecore`). Other code reads
it: the handler that cycles views finds the parts of the current
perspective by querying the model (`CycleViewHandler.java`). A perspective
is still declared in Java, though, by creating folders at a ratio
relative to another part and adding views to them, which
`ModeledPageLayout` turns into the model.

**G2 — Region identity: strong.** Every element of the model has an id,
which the model's guide asks to be "human-readable", and to be kept when
migrating. Perspectives, folders, views and placeholders are addressed by
id; the editor area by a fixed one. What an element keeps between
sessions is a map of strings to strings on the element, keyed by it. A
perspective already open is found again by its id.

**G3 — Content attached to a region: strong.** The layout names a view;
its content is another contribution, the view's class, which creates and
refreshes its own controls. A *placeholder* "is used to define the
position of a view before the view appears. Initially, it is invisible;
however, if the user ever opens a view whose compound id matches the
placeholder, the view will appear at the same location"
(`IPageLayout.java`). Content comes from objects in the process, not from
requests.

**G4 — Contribution from outside: strong, with a catch.** The extension
point "is used to extend perspectives registered by other plug-ins": a
plugin adds views to a perspective it names, or to all, each placed
relative to another by id — stacked with it, or to its left, right, top
or bottom — and "Optional additions by other plug-ins are appended to the
initial definition". Placeholders, with wildcards, reserve slots for views
a perspective does not know. In the fourth version, a fragment names a
parent element by id and a position among its children. The catch is
that additions are merged only when a perspective is made or reset: a
perspective already saved does not gain the views of a plugin installed
since, until the user resets it (`WorkbenchPage.java`), and the guide to
the model says that changed models and fragments "will be ignored" once
state has been saved. The schema of model fragments says of itself,
"This is not an API."

**G5 — Movement between regions: partial.** Ctrl+F6, Ctrl+F7 and Ctrl+F8
cycle to an editor, a view and a perspective. Each opens a list, ordered
by when each was last used, from which the user picks; the help says
they "recall the last thing selected to allow for rapid cycling back and
forth between two items". Each part, when activated, is asked to put the
focus in one of its controls. The widgets are the platform's own, and
accessible as such; there are no landmarks, and no key that moves from
region to region in their places.

**G6 — Switching and persistence: strong.** Perspectives are named
layouts, switched from a menu or by key. The user's changes to one are
kept, and may be saved under a new name, which then appears among the
perspectives; resetting a perspective makes it again from its factory and
its extensions. The whole model is saved when the workbench closes.

**G7 — Cost: weak.** The vocabulary of the factories is small — add a
view, make a folder, add a placeholder, each relative to another at a
ratio — but it runs on a compatibility layer over a large model of
EMF, with snippets, placeholders, shared areas, tags, two means of
contribution, and fragments ordered by their dependencies.

**Scenario walk-through.** S1: the user opens the chart's perspective; its
model is selected, or made from a saved copy or from its factory, and the
shared area stays, as Seed's sidebar does across layouts. S2: one view
tells another to refresh, by the selection service or an event, and only
that part redraws. S3: Ctrl+F7 lists the views, the last used first, and
the part chosen puts its focus where it chooses; no key moves to the next
region in place. S4: the add-on's `plugin.xml` extends the chart's
perspective with its view, below the chart's at a ratio, or fills a
placeholder the perspective reserved; a user whose perspective is already
saved sees it only after a reset.

**Steal:** the perspective: a named layout switched from a menu, its
declaration kept apart from the user's saved copy of it, with operations
to save it under a name and reset it; placement by id, a contributor
naming the region it joins, or filling a slot reserved for it; navigation
reading the same model. **Reject:** saved state that shadows changed
declarations and new contributions — what the user changed should be
kept as differences from the declaration, so that a new add-on's pane
still appears; ratios of geometry; a framework of models; a list of
recent parts in place of movement between regions.

## Rendition: The VS Code Workbench

VS Code's window, its *workbench*, is a fixed set of *parts* — the
activity bar, the sidebar, the editor, the panel, the secondary sidebar,
the status bar and others — laid out in a grid. Extensions add *view
containers* and *views* to it, declared as JSON in their manifests. It
was read in the extension API's reference of contribution points, its
guidelines on views, the user guides on layout, accessibility and
profiles, and in `microsoft/vscode` at commit `4603dd4b`:
`src/vs/workbench/browser/layout.ts`, the layout service, `common/views.ts`
and the service of view descriptors, the navigation actions, `workbench.ts`,
the view pane container, and the extension point of views.

**G1 — Layout as data: partial.** An extension declares its regions as
data: view containers by location, and views by container, each with an
id, a name and a `when` clause of visibility. The workbench builds its
grid from a serialisable tree of leaves, each naming a part, mapped to
widgets by name (`createWorkbenchGrid`, in `layout.ts`); but that tree is
computed in code from stored sizes and flags, over a closed set of parts.
The editor area alone has a layout as data an extension may read and
set: `vscode.setEditorLayout` takes a tree of groups by orientation, and
`vscode.getEditorLayout` returns one "in the same format" — groups known by
their places, without names.

**G2 — Region identity: strong.** Parts, containers and views have stable
ids, and what is saved is keyed by them. A view's id is to be "unique
across all views", with the extension's id within it; a contributed
container is registered under the extension's namespace. Where the user
has moved containers and views is saved as JSON under one key of the
profile's storage, keeping entries even for extensions not installed
(`views.ts`); each view's state — hidden, order, collapsed, size — is
keyed by its id.

**G3 — Content attached to a region: strong.** The extension supplies each
view's content apart from its declaration, by a provider of a tree or of
a web view. Both are lazy: opening a view activates its extension, and a
web view's provider is called "when a view first becomes visible". Each
view refreshes alone, a tree's provider firing an event that its data has
changed; nothing else is rebuilt.

**G4 — Contribution from outside: strong, within fixed places.** An
extension adds a view to a container by naming its id — the explorer's,
source control's, another extension's — and never edits the container. It
may add containers only to the activity bar and the panel: "At present,
you can contribute them to the Activity Bar (`activitybar`) and Panel
(`panel`)"; no extension adds a part, or changes the grid. The guidelines
ask contributors to "Limit the number of Views created as other
extensions can contribute in the same View Container."

**G5 — Movement between regions: partial.** F6 moves the focus to the next
part and Shift+F6 to the previous (`navigationActions.ts`), and the
accessibility guide recommends them for moving across the workbench.
Returning to a part returns to the pane last focused in it
(`viewPaneContainer.ts`). But the order of the cycle is written by hand, in
a `switch` apart from the grid, and few parts are landmarks: the editor
is `main` and the status bar `status`, while the sidebar, the panel and
the activity bar are given no role, "to make screen readers less chatty"
(`workbench.ts`).

**G6 — Switching and persistence: partial.** "VS Code will remember the
layout of views and panels across your sessions": views and containers are
moved by dragging or by commands, and reset to their defaults. There are
no named layouts; the nearest are *profiles*, which switch settings,
extensions and layout together. The source holds a newer internal
interface that takes the arrangement of the sidebar, panel and secondary
sidebar as one value of JSON, applied at once (`layout.ts`); whether any
feature yet uses it was not confirmed.

**G7 — Cost: partial.** The vocabulary an extension sees is small — a
container, a view, a location — and the engine large: `layout.ts` alone is
over four thousand lines, its parts, order of movement and roles written
by hand.

**Scenario walk-through.** S1: no equivalent but switching profiles, or
the editor area's layout. S2: a command in one view fires the other's
provider's event, and only that view renders again. S3: F6 moves from the
sidebar to the editor and around, Shift+F6 back; returning to the sidebar
lands on its pane last focused. S4: the extension declares its view in a
container by id, and registers its provider; no one else changes
anything. A region of the frame itself it cannot add.

**Steal:** a stable, namespaced id for every region, keying all that is
saved of it; a contributor naming the region it joins by id; a provider
for each view, with its own event to refresh; a cycle among regions, each
returning to where its focus was. **Reject:** a cycle's order written apart
from the layout, which section movement should read instead; a closed set
of parts.

## Rendition: JupyterLab and Lumino

JupyterLab is a workbench in the browser, as Seed's portal is. Its shell,
`LabShell`, is a tree of widgets from Lumino, its toolkit, with a fixed
set of named areas, and Lumino's `DockPanel` arranges its main area. It
was read in its extension developer guide ("Common Extension Points") and
its user guide ("Workspaces"), for JupyterLab 4.7, and in the source:
`packages/application/src/shell.ts` and `layoutrestorer.ts` and the
application extension's plugins and settings, at commit `9ae268ff`, and
Lumino's `dockpanel.ts` and `docklayout.ts` at commit `6586ee6a`.

**G1 — Layout as data: partial.** The shell's areas are fixed in code — a
closed set, `main`, `header`, `top`, `menu`, `left`, `right`, `bottom` and
`down`, built by the shell's constructor. Within the main area, the
arrangement is a tree of data: Lumino's layout configuration is of *tab
areas*, holding widgets and the current one, and *split areas*, holding an
orientation, children and their sizes, which `saveLayout` produces and
`restoreLayout` takes. That tree holds widgets, not names, until the
layout restorer writes it as JSON with each widget replaced by its name;
so it is a snapshot of what the user arranged, not a declaration an
author writes. The nearest to a declaration is a setting that moves a
kind of widget to another area, one widget at a time.

**G2 — Region identity: strong.** Areas have fixed names, and every widget
added to them must have an id: the shell refuses one without, logging
"Widgets added to app shell must have unique id property." A widget kept
across sessions is given "a persistent unique name", its tracker's
namespace and its own name. The guide states what happens otherwise: a
sidebar's section without an id "gets a new generated ID in every
session", so that the workspace saves its title instead.

**G3 — Content attached to a region: strong.** Each widget keeps and
updates its own content; nothing above it is rebuilt. A widget is
restored not from its content but by running again the command that
opened it, with its arguments — a document reopened by `docmanager:open`
with its path and factory — and the restorer warns that such a command
"must return a promise that only resolves when the widget has been
created and added to the plugin's widget tracker". Loading is the
client's, by command, not a request per region.

**G4 — Contribution from outside: strong.** Any plugin adds a widget to an
area by `app.shell.add`, with a rank ordering it among others; the guide
reserves ranks for each kind of contributor — "0-500: reserved for
first-party JupyterLab extensions", "501-899: reserved for third-party
extensions", and 900 by default. The user's own setting of where a kind
of widget goes outranks the plugin's choice. Widgets added before the
layout is restored wait for it.

**G5 — Movement between regions: partial.** The landmarks are there: the
shell gives its menu the role of navigation, its top bar banner, its
bottom contentinfo, its sidebars complementary and its dock main, each
labelled ("main menu", "main sidebar", "Main Content"), and a skip link,
"Skip to main panel". But activating an area by key is built for the main
area alone: for every other, the shell logs that its activation is "not
yet implemented". Keys move among the main area's tab bars, and toggle a
sidebar's items by number; no key moves from landmark to landmark, and no
area's remembered focus was found.

**G6 — Switching and persistence: strong.** The layout is saved whenever
it changes, under one key of the state database. Whole arrangements are
*workspaces* — "A JupyterLab Workspace defines the layout and state of the
user interface" — named, addressed by URL and exported as JSON; and the shell's two modes,
many documents or one, each keep their own arrangement, the other cached
while one is shown. A saved widget that does not come back is dropped.

**G7 — Cost: weak.** The vocabulary is moderate — eight areas, a rank,
and the ways of inserting into the dock — and the machinery large: the
shell alone is some 88 KB of source, and restoring it takes trackers with
namespaces, the command registry, the state database and a lifecycle of
seven steps.

**Scenario walk-through.** S1: a workspace opened, or a saved tree
restored into the dock, which unparents the widgets the tree does not
hold; a layout chosen by the application, not the user, has no form but a
workspace's file. S2: the figures' form is a widget of its own, updated
from a model it shares with the chart's, on the client. S3: the skip link
reaches the main area, and a numbered key a sidebar's item; no key moves
between regions, and none returns to where the user was. S4: the add-on
adds its widget to an area with a rank, and registers it with the
restorer, so that its place survives a reload.

**Steal:** a stable id, given by the author, required of every region
and pane, and everything saved keyed by it — a generated id is not
saved; a pane restored by running again what loaded it, which for Seed's
panes is already their request; a landmark and a label for every
region; contributions ordered by rank. **Reject:** the restorer's
lifecycle and the trackers' namespaces; landmarks and a skip link without
movement into every region, which JupyterLab's own unimplemented areas
show to be a half-finished state.

## Rendition: Emacs's Windows and Frames

GNU Emacs divides each frame into tiled windows, and keeps what they show
apart from them: a *buffer* holds content and has a name; a *window* is
"an area of the screen that can be used to display a buffer"; and
`set-window-buffer` and `display-buffer` join the two at run time. It was
read in the Emacs Lisp Reference Manual's chapter on windows, as
published for Emacs 31.1.50, the Emacs Manual's sections on windows and
tab bars, and `lisp/window.el`, `lisp/windmove.el` and `lisp/tab-bar.el`
at commit `14420f78`.

**G1 — Layout as data: partial.** No language declares a layout: one is a
tree made at run time by splitting windows. "Windows on the same frame are
organized into a window tree, whose leaf nodes are the live windows", each
inner node a vertical or a horizontal combination. `window-tree` gives it
to other code, its leaves window objects; `window-state-get` gives it as
data, a tree of combinations and leaves with their sizes, their
persistent parameters and each leaf's buffer, point and scroll, which,
made writable, "can be also stored on disk and read back in a new
session". A layout is serialised after the fact, never declared. The
nearest to a declaration is a set of placement rules putting buffers in
side windows, from which the manual builds a whole frame, as the buffers
are shown ("Frame Layouts with Side Windows").

**G2 — Region identity: partial.** A window has no name: "Two windows are
identical if and only if they are represented by the same Lisp object".
Restoring a saved configuration keeps that identity within a session;
"`window-state-put` never does that", so a layout read back from disk is
of new windows, which recover only the parameters
`window-persistent-parameters` lists. Side windows are addressed by their
side and slot, parameters made persistent for them. Buffers, the content,
have names and keep them: in Emacs the content carries identity, and the
region does not.

**G3 — Content attached to a region: strong.** Content lives in buffers,
filled and changed apart from any window: a process writing into a
buffer changes it, and redisplay redraws the windows showing it, and no
others. Several windows may show one buffer, and "Each window has its own
value of point". A window *dedicated* to its buffer refuses any other.
Nothing is loaded lazily: a buffer exists before it is shown.

**G4 — Contribution from outside: strong.** A package does not edit a
layout: it asks for its buffer to be displayed, and where it goes is
decided by rules, in a fixed order — "`display-buffer-overriding-action`",
"`display-buffer-alist`", the caller's action, "`display-buffer-base-action`"
and "`display-buffer-fallback-action`" (§29.15.1). `display-buffer-alist`
pairs a condition on the buffer with an action, such as
`display-buffer-in-side-window` with a side and a slot. Placement is
policy, owned by the user and kept apart from the content contributed;
its weakness is that the rules match buffers by name or mode, which a
contributor must publish.

**G5 — Movement between regions: partial.** `other-window` cycles through
the windows in "a depth-first traversal of each frame's window tree",
skipping any whose `no-other-window` parameter is set; windmove moves to
the window in a direction. Each window keeps its own point, so a region
remembers where the user was without more machinery. There are no
landmarks, and no grouping of windows above the window for movement.

**G6 — Switching and persistence: strong.** Window configurations save and
restore a frame's layout within a session, and winner-mode undoes changes
to it; `window-state-get` and `window-state-put` carry one between
sessions. With the tab bar, "Each tab on the Tab Bar represents a named
persistent window configuration of its frame": `tab-bar.el` keeps each
tab's window state and configuration, and the desktop file records them.

**G7 — Cost: weak.** Twenty and more action functions, dozens of keys of
their alists, and five sources of actions in order: the manual warns that
"action functions always use the first association of a key they find",
and gives a section to teaching it. The machinery is general and proven,
and far larger than Seed's problem.

**Scenario walk-through.** S1: a tab switched, its saved state replacing
the frame's window tree, the buffers untouched. S2: the figures' buffer
changed, and only its windows redrawn; no layout is touched. S3: windmove
or `other-window` reaches the pane's window, and its point returns the
user where they were; a menu in a side window is skipped or reached by
repeating the command, and there is no movement by group. S4: the add-on
displays its buffer, and a rule places it in a side window at a slot;
no one edits the layout.

**Steal:** content and region kept strictly apart, content named; rules
of placement kept apart from the layout, so that an add-on contributes
content and a declaration decides its region; each region keeping its
own point. **Reject:** regions known only as objects, whose identity a
restore loses; the order of five sources of actions and their large
vocabulary.

## Rendition: Zellij

Zellij is a terminal workspace, written in Rust, whose layouts are files
in KDL that "define an arrangement of Zellij panes and tabs". It was read
in its documentation (Layouts, Creating a Layout, Swap Layouts, Session
Resurrection, the actions, and the plugins' API), at release 0.46.1, and
in its source at commit `d4dbd0aa`.

**G1 — Layout as data: strong.** A layout is a KDL document of panes and
tabs, with templates of each: panes nest as containers, each split
`vertical` or `horizontal`, each sized by a percentage or a fixed size.
`KdlLayoutParser` (`zellij-utils/src/kdl/kdl_layout_parser.rs`) reads it
into a serialisable `Layout` (`zellij-utils/src/input/layout.rs`), whose
tree is `TiledPaneLayout`; `zellij action dump-layout` prints the current
one, and a plugin may ask for it as KDL. Each leaf names what fills it —
a command, a file to edit, or a plugin by its address — so that
arrangement and content are declared in one place, the content by
reference.

**G2 — Region identity: weak.** A pane's `name` only changes its title.
Its identity at run time is a counter — "`terminal_1` is a different pane
than `plugin_1`" — which does not survive a restored session. When a
different layout is applied to running panes, each is matched to a slot
by what it runs (`Run::fills_same_layout_slot`, in `layout.rs`, used by
`zellij-server/src/tab/layout_applier.rs`), and else by its position;
panes left over are "laid out in an unspecified manner". In effect a slot
is known by its content, as a Seed pane is known by its branch. Tabs have
names, and swap layouts may be applied by theirs.

**G3 — Content attached to a region: strong.** Each pane has a source of
its own: a terminal running a shell or a command, a file being edited, or
a WebAssembly plugin loaded from an address. A command may wait to run
until the user asks (`start_suspended`), and one pane's command is rerun,
or its plugin reloaded, alone; plugins redraw themselves as messages
arrive.

**G4 — Contribution from outside: partial.** A plugin may open a pane
beside itself, open tabs from a layout it writes, or override a tab's
layout; and plugin aliases let a layout name a role, filled by whatever
the configuration binds to it, so that a replacement needs no layout
edited. No one, though, may place a pane into a slot of another's layout:
a template's `children` is a slot within its own file only.

**G5 — Movement between regions: partial.** Focus moves by direction,
across into the next tab at the screen's edge, to the next or previous
pane — "(order not guaranteed)" — and back to the pane focused before.
Each tab remembers its focused pane for each client
(`zellij-server/src/panes/active_panes.rs`), and each terminal its
cursor; a layout may say which pane is focused first. No accessibility
semantics were found in the pages read.

**G6 — Switching and persistence: strong.** A tab may carry several
*swap layouts*, each with constraints on the number of panes it fits,
which the user cycles or chooses by name, and to which Zellij turns when
panes are added or closed. Every session is serialised, by default "every
60 seconds", to a layout in the same KDL: saved sessions "can be loaded
with `zellij --layout session-layout.kdl` just like any other layout. They
are intentionally Human readable"; the split tree is rebuilt from the
panes' geometry, so that what the user rearranged is kept
(`zellij-utils/src/session_serialization.rs`).

**G7 — Cost: partial.** The core is small — panes and tabs, a direction, a
size, and what each runs — but a pane's properties number some two dozen
and growing, layouts may carry keybindings, and fitting panes to the
slots of another layout is a heuristic ending in "unspecified".

**Scenario walk-through.** S1: the system's layouts as swap layouts, or
layout files applied over the tab; panes running what a slot asks for
move to it, and the rest close. S2: the chart's plugin sends the figures'
plugin a message, and that plugin redraws itself alone. S3: focus moved by
direction, or back to the pane last focused, returns to the pane's own
cursor; nothing groups panes for movement, and there are no landmarks.
S4: the add-on, as a plugin, opens a pane beside itself, or fills a role
an alias names; it cannot enter another layout's slot unless that layout
names it.

**Steal:** a small declared tree whose leaves name their content's source
— in Seed, a branch; the saved state written in the same language as the
authored layout, so that a session's layout may be read, edited and
loaded; slots matched by their content when layouts are switched; roles
named in a layout and bound elsewhere. **Reject:** a title for a name and
counters for identity; cycling whose order is not guaranteed; slots
fitted by heuristic; a list of pane properties without end, and
keybindings carried in the layout.

## Rendition: Tiling Window Managers

A tiling window manager arranges the windows of independent programs in
regions that do not overlap: the layout is the manager's, and the content
belongs to processes that draw themselves — the division Seed has between
its frame and its panes' bodies. The members examined differ in what a
layout is. i3, with sway after it, keeps a *tree of containers* the user
edits; xmonad, a *value* in Haskell, an algorithm from a list of windows
to rectangles; and Hyprland, named *algorithms* chosen for each
workspace. They were read in i3's user's guide and "Layout saving in i3",
and its source at commit `8a97b0fe`; sway's manual, sway(5) for 1.12, and
its source at commit `c7aa14ea`; xmonad's source, whose comments are its
documentation, at commit `4bf95005`, and xmonad-contrib's at `56a97e0d`;
and Hyprland's source at commit `f8f94256` and its wiki's sources at
`bb9e9355`, the published wiki's old addresses being gone.

**G1 — Layout as data: strong for i3, partial for the others.** "i3 stores
all information about the X11 outputs, workspaces and layout of the
windows on them in a tree", each container split horizontally or
vertically, stacked or tabbed (`include/data.h`); other programs read the
whole tree as JSON (`GET_TREE`), and `i3-save-tree` writes a layout to a
file, which `append_layout` reads back. sway exposes the same tree. An
xmonad layout is a value that can be printed and read back, but it
describes an algorithm, such as a master area and a stack, not named
regions; a Hyprland layout is the name of an algorithm, and its *dwindle*
splits are, its wiki says, "NOT PERMANENT".

**G2 — Region identity: partial.** i3's *marks* label containers, to be
focused, moved to and swapped by name, and are saved with a layout; sway
makes them unique, since "they act as a unique identifier". Workspaces
are named in i3 and sway. Containers themselves have only ids at run
time; xmonad's regions have no names at all, a workspace being "just a
tag, a layout, and a stack"; and Hyprland names workspaces and windows,
not the regions of a layout.

**G3 — Content attached to a region: strong.** In i3 a layout may exist
before its content: after `append_layout`, "i3 will open placeholder
windows for all the windows that were specified in the layout file", each
with criteria — a window's class, instance, role or title — that a window
opened later must match to be *swallowed* into it. A placeholder is filled
once: its criteria are removed when a window takes it, and "the first
swallowed window wins" (`src/manage.c`). In every member, content belongs
to another process, which repaints itself; the manager never draws a
neighbour again when one window changes.

**G4 — Contribution from outside: strong.** Rules place what independent
programs open, without editing any layout: i3 and sway assign windows
matching criteria to workspaces, or run a command for each, such as moving
it to a mark — so that a rule drops a newcomer into a named region of an
existing layout; xmonad composes rules from matches and actions, and its
contributed layouts send matching windows to a part of a layout, or
reserve an edge for docks; Hyprland applies window rules, and its plugins
register layouts. All of these, though, are lines in the user's one
configuration, not something the contributing program declares.

**G5 — Movement between regions: strong, without accessibility.** i3 moves
the focus by direction, to the parent or a child — "sets the focus to the
last focused child container" — to the next or previous, or to a mark;
each container keeps a stack of focus, which the tree reports. xmonad
keeps a zipper for each workspace, remembering its focused window, and
contributed modules move by direction; Hyprland's workspaces remember
their last focused window. None cycles among top-level regions as such;
a mark focused by name comes closest. Accessibility's roles do not apply
to window managers.

**G6 — Switching and persistence: partial.** Switching is rich: a
container's layout is changed by command, and a workspace holds a whole
arrangement with its focus; xmonad's layouts are combined into a choice
cycled, or jumped to by name; Hyprland's are set by rules for each
workspace. Persistence is uneven: i3 keeps its tree across a restart, and
across sessions only by a saved file that "is NOT useful until you
manually modify it"; sway has no `append_layout`; xmonad saves its
layouts as text, and falls back to the configured layout when one no
longer reads; Hyprland saves none.

**G7 — Cost: partial.** i3's vocabulary is the smallest — four layouts of
containers, workspaces, marks, and one language of criteria shared by
commands, rules and placeholders; xmonad's is elegant but asks for
Haskell's types; and Hyprland's configuration is large, and has moved to
Lua.

**Scenario walk-through.** S1: in i3, a workspace for the chart's layout,
or a layout file appended to an empty one, its three placeholders filled
as their windows open; in xmonad, a jump to the chart's layout by name,
keeping every window. S2: no manager touches another window; the
figures' process redraws its own. If it restarts, though, its new window
does not return to an i3 placeholder already filled: a rule moving it to
a mark must. S3: focus moves by direction, or to the menu's mark by name,
and returning to a container descends its stack to the window last used.
S4: the add-on's window arrives with its class, and a rule moves it to a
mark, or fills a placeholder; in xmonad, the add-on's module exports a
rule the user composes in.

**Steal:** i3's layout file — a declared tree whose leaves name their
content by criteria, filled as it arrives; marks as stable names of
regions, to which both movement and rules of placement refer; a stack of
focus in every container; xmonad's saved layout as readable text, falling
back to the declared one when it no longer reads. **Reject:** placeholders
consumed by their first filler — Seed's panes are slots that load again,
not placeholders filled once; layouts as algorithms whose regions have no
identity; a surface of configuration the size of Hyprland's.

## Rendition: Oberon's Tracks and Viewers

Oberon, the system Wirth and Gutknecht built at ETH Zürich from 1986,
tiles its screen into vertical *tracks*, each a stack of *viewers*, each
viewer a frame of frames. It was read in *Project Oberon*'s revised
edition of 2013 — §2.2.2 on commands, §3.1 to §3.4 on tasks, commands and
tools, and §4.1 to §4.6 on the display system — and in the edition's
sources, identified by the versions their headers give: `Display.Mod`,
`Viewers.Mod`, `MenuViewers.Mod`, `Oberon.Mod`, `TextFrames.Mod`,
`System.Mod`, `Edit.Mod`, `Draw.Mod`, `GraphicFrames.Mod` and
`System.Tool`. The first edition, of 1992, was not consulted.

**The model.** Everything on the screen is a frame, a record of its
sibling, its first child, its rectangle and a handler of messages, whose
base type is open to extension. A viewer adds only a state — displayed,
filler, closed or suspended — and a track the tracks it covers. `Viewers`
keeps a ring of tracks, each a ring of viewers headed by a *filler*, which
"serves as background filling up the track at its top end" (§4.4.1). To
open a viewer is to split the one at a point and open the new one in its
lower part; neighbours are told to restore, modify or suspend themselves.
Tiling was chosen over overlapping windows because "the algorithm of
reusing the area of a closed viewer is simpler and more uniform" (§4.1).
A track may be laid over others, suspending their viewers, for "quick
temporary context switching" (§4.1), and closed to restore them intact. At
start, the screen is a *user track* of five eighths of its width and a
*system track* of three, the latter holding the log and the system's tool
text.

**Placing a viewer.** A command asks `Oberon.AllocateUserViewer` or
`AllocateSystemViewer` for a place — the star-shaped *pointer*, if the
user has set it, and otherwise the filler, the bottom viewer or the
tallest — and opens a menu viewer there. "Oberon normally splits the
largest existing viewer in a given track into two halves of equal size.
As an advantage of this latter allocation strategy we note that existing
contents are kept stable" (§4.1).

**Menus and commands.** A menu viewer has exactly two frames, a menu and
its main contents, and "Absolutely nothing is fixed about the contents of
the two descendant frames" (§4.3); it routes the mouse to the frame
beneath it and keystrokes to both, under "strict parental control"
(§4.4.2). The menu is an ordinary text: a name and the commands for that
viewer, such as `System.Close System.Copy System.Grow Edit.Search
Edit.Store`. A command is an exported procedure without parameters,
named as module and procedure; clicking it with the middle button loads
the module and calls it, with the context in `Oberon.Par` — the viewer,
the frame, the text and the position it was called from. `System.Close`
closes its own viewer when called from that viewer's menu, and the viewer
marked with the star otherwise. Since menus and tool texts are text, they
"can be customized 'on the fly'" (§3.4), and a command works the same
from a menu, a tool or any text.

**G1 — Layout as data: weak.** Nothing declares an arrangement: the
layout is whatever the rings of tracks and viewers have become, private
to `Viewers` and reached by position. Only the proportions of the two
tracks at start are fixed — and the menus, which show that a viewer's
bank of controls can be plain data.

**G2 — Region identity: weak.** Viewers have no names: they are found by
a point on the screen, or by the star. The first word of a menu names a
viewer for people, not for the system. A viewer keeps its frames and
state while suspended or recalled, but nothing survives a restart.

**G3 — Content attached to a region: strong.** A viewer shows a document —
a text, a graph — that exists apart from it. A change to a document is
broadcast to every viewer, and each frame acts only if it shows that
document: broadcasting "is an interesting implementation of the famous MVC
... pattern that dispenses models from 'knowing' (registering) their
views" (§4.2). Each frame redraws itself; nothing else is rebuilt.

**G4 — Contribution from outside: strong.** With no declaration to edit,
any module's command opens a viewer in either track, with any kind of
frame as its contents, as the drawing editor does: `Viewers` is "a
manager of black boxes" (§4.4.1). What is contributed is placed by
position and heuristic, in no named slot.

**G5 — Movement between regions: weak.** One viewer has the focus, and
keystrokes go to it; focus passes by a click of the mouse. The keyboard
can mark the viewer beneath the mouse with the star, but not move between
viewers, and a text frame removes its caret when it loses focus, to be
placed again by a click.

**G6 — Switching and persistence: weak.** There are no named layouts; the
nearest to a switch is a track laid over others and closed again, which
restores them as they were. The user rearranges viewers by dragging their
menus; nothing saves the arrangement.

**G7 — Cost: strong.** `Viewers.Mod` and `MenuViewers.Mod` are some two
hundred lines each; the vocabulary is frames, viewers, tracks, fillers,
three messages of change, and a menu beside a main frame.

**Scenario walk-through.** S1: no menu of layouts; a command lays a track
over the user track and opens the chart's three viewers in it, and closing
the track returns the start as it was. S2: drawing a figure changes the
graph, and every frame showing it redraws itself — the reload is keyed by
the document changed, not by the pane that shows it. S3: by the mouse
only; the caret is placed again. S4: the add-on's module has a command
that opens its viewer, listed in a tool text; nothing on the screen is
edited.

**Steal:** a pane's banks as lists of named commands, each told the pane
it was called from, as `Oberon.Par` tells a command its viewer; refresh
addressed to what changed, the document, rather than to the panes that
show it; a layout laid over another and lifted off intact. **Reject:**
regions without names, found by position; focus by mouse alone;
contributed panes placed by heuristic.

## Rendition: Turbo Frames and htmx

Turbo Frames and htmx are the web's own means of a page of regions loaded
by requests of their own. A `<turbo-frame id>`, in Hotwire's Turbo,
captures the links and forms within it and replaces only itself from the
response: "Turbo Frames allow predefined parts of a page to be updated on
request". htmx gives any element a request and a swap by its `hx-`
attributes; Seed already uses it, at version 1.9.12, each pane's body
posting when it loads and posting again on a `reload` event. Turbo was
read in its handbook and reference, at commit `f10a93c2` of the site's
source, and in its library at commit `5fef20d5`, version 8.0.23; htmx in
its documentation and `src/htmx.js` at commit `51c3e67b`, version 2.0.11,
and in the documentation of version 4, released in August 2026, at commit
`6552d4c6`.

**G1 — Layout as data: weak.** Neither declares a layout. The arrangement
is where the frames, or the elements with requests, sit in the HTML the
server renders, so that the markup is both the layout and its content,
learnt by querying the document. Each element's attributes are data about
its own request — its address, its trigger, its target — not about the
regions of the page.

**G2 — Region identity: strong for Turbo, partial for htmx.** A frame's id
is its whole identity: "Each element must have a unique ID, which is used
to match the content being replaced", and a response without the frame
expected "is considered an error" (`frame_controller.js`). htmx relies on
ids where it needs them — an out-of-band swap finds the element of the
same id, an element preserved across swaps "must" have "an unchanging
`id`", and a swap restores the focus to the element of the id that had it
— but never requires them, and its targets may be relative selectors,
naming a region by its place.

**G3 — Content attached to a region: strong.** This is what both are for.
A frame with a source loads it when it appears, or, lazily, when it
becomes visible; frames are "ideal for separating segments that change on
different timescales and for different audiences"; and a frame's
`reload()` "reloads the frame element from its" source. An htmx element
triggered on `load` — "useful for lazy-loading" — loads itself; one
listening for an event from elsewhere reloads alone; the server may raise
that event in its response's `HX-Trigger` header, aimed at an element;
and a response may carry fragments for other regions, swapped *out of
band*. Turbo's Streams change any element by id from a response or a
socket, but none of their actions reloads one frame from its source.

**G4 — Contribution from outside: partial.** A Stream, or an out-of-band
swap, may append a new region to a container whose id it knows, which
then loads itself; events let a pane listen for a change without the
layout naming it. There is no registry of regions: what is contributed is
a message aimed at a selector, not a declaration. An htmx trigger's source
selector "is only evaluated once", so that a listener bound to an element
a switch of layout replaces is lost.

**G5 — Movement between regions: weak.** Neither has landmarks, movement
between regions, or a region's memory of focus. Turbo marks a loading
frame `aria-busy`, and focuses an autofocus element after rendering; htmx
restores the focus by id after a swap, so that a pane whose controls have
stable ids keeps the focus across its reload.

**G6 — Switching and persistence: weak.** A frame's navigation may be
pushed into the browser's history, and so may an htmx request; rendering
that address again is the application's work. Neither has layouts to
switch, or a user's arrangement to keep. htmx 4 has dropped its cache of
pages in local storage.

**G7 — Cost: strong.** Turbo's frame is one element with some nine
attributes, and eight actions of Streams; htmx's few attributes and
headers for regions Seed already loads. To use Turbo's frames, Seed would
take all of Turbo beside htmx.

**Scenario walk-through.** S1: the menu's item targets the main area,
whose response holds the row of panes, each loading itself — Seed's
pattern now. S2: the client triggers the figures' reload, as Seed's
`seed-reload-view` does; or the chart's response names the region to
reload in a header, or carries the new form out of band, moving the
decision to the server. S3: nothing but the focus restored by id. S4: the
add-on's response appends its pane to a container whose id it knows, or
fills a named, empty slot; the layout cannot know the pane is there.

**Steal:** a region's id as its identity, a response lacking it an error;
`aria-busy` on a region loading; a region's own `reload`; reloads named
by the server, in a response's header, for the views an action makes
stale; stable ids on controls, so that a pane's reload keeps the focus.
**Reject:** a layout that exists only as markup; relative selectors, or
bindings made once, in place of regions' names; a second library of
hypermedia beside htmx. htmx 4 changes the order of out-of-band swaps,
merges its trigger headers into one fired after the swap, and makes
inheritance explicit: an upgrade from 1.9 is a step of its own.

## Rendition: WAI-ARIA's Landmarks and the Authoring Practices

WAI-ARIA 1.2, a W3C Recommendation of June 2023, defines the *landmark*
roles — banner, complementary, contentinfo, form, main, navigation,
region and search — and the ARIA Authoring Practices Guide (APG) how to
use them and how a keyboard interface should behave. A landmark is "A
perceivable section containing content that is relevant to a specific,
author-specified purpose and sufficiently important that users will likely
want to be able to navigate to the section easily and to have it listed in
a summary of the page". It was read in the specification's landmark roles
(§5.3.4) and their entries, the APG's practices "Landmark Regions" and
"Developing a Keyboard Interface" and its pattern "Window Splitter", and,
for the convention of F6, Microsoft's guidance for Windows applications,
GNOME's guidelines, Chrome's list of shortcuts and NVDA's user guide.
ARIA is a vocabulary for what a page has, not a system that lays one out:
G1, G3, G4 and G6 do not apply, except as noted.

**G1 — Layout as data: not applicable.** ARIA names regions that exist; it
arranges nothing. The tree of landmarks is, though, a picture of the
layout that assistive technology reads, and the APG's first step is to
"Break the page into perceivable areas of content", with "a portlet in a
portal application" among its examples. Seed's sections are what to make
that tree from.

**G2 — Region identity: partial.** A landmark's identity is its accessible
name, for people, not a key for machines. A `region` must have one:
"Authors MUST give each element with role region a brief label". Names
must differ — "If a specific landmark role is used more than once on a
page, provide each instance of that landmark with a unique label" — and
"Do not use the landmark role as part of the label". For Seed, each pane's
label, its branch's title, must be unique in the frame, while the name
that state is kept by stays apart from it.

**G3, G4 and G6 — not applicable,** but for three points. `aria-busy`
marks a region loading. An add-on's pane is one more labelled region,
whose label must be unique. And when choosing an item "causes a network
request and possibly a page refresh", letting the choice follow the focus
"can be devastating to the experience for keyboard and screen reader
users": a menu of layouts should switch on Enter, not on an arrow; and
when an element with the focus is removed, the focus is lost to the
body, so a switch of layout must place it.

**G5 — Movement between regions: strong, as semantics.** "Assistive
technologies SHOULD enable users to quickly navigate to landmark regions";
screen readers do, NVDA by a letter. Within a page, Tab moves between
components and the arrows within one; on returning to a component, the
focus may go to "The element that had focus the last time the composite
contained focus", which a *roving tabindex* implements — Seed's per-pane
places (SEED-D71) are this convention. For moving between regions, the
APG names F6 only in its splitter pattern, "Cycle through window panes";
Microsoft's guidance says F6 moves between "panes or important sections",
which "are often related to landmarks and headings, but do not need to
correspond directly". Chrome, though, binds F6 to its own toolbars and
address bar, and whether a page may take it was not confirmed.

**G7 — Cost: strong.** Eight roles and a name, most given by HTML's own
elements; the machinery is the management of focus Seed needs anyway.

**Scenario walk-through.** S1: the menus are labelled navigation
landmarks; a layout is chosen on Enter, and the focus placed after the
switch, never left to the body. S2: the pane reloading is marked busy,
and the focus returned to the control that had it. S3: each pane a region
labelled by its header; a pair of keys cycles among the regions, each
returning to the element last focused in it; screen readers' own commands
move among them too. S4: the add-on's pane is one more labelled region,
and joins the cycle, which is made from the regions present.

**Steal:** a landmark for every section, made from the sections' data —
navigation for the menus, main for the area of the layout, a labelled
region for each pane; re-entry by roving tabindex; a pair of keys
cycling among sections, coarser than the landmarks if need be. **Reject:**
F6 alone, which the browser takes; a menu whose choice follows the arrow
keys when each choice is a request.

## Rendition: Material's Adaptive Layouts

Material Design 3 changes a layout with the size of its window: it
classes widths and heights, gives *canonical layouts* — list and detail,
a main pane with a supporting one, a feed — and says how each changes
between classes, two panes becoming one at a time. Its navigation changes
too: a bar at the bottom of a phone, a *rail* of icons along the edge of a
larger window, a drawer beside the widest. It was read in Jetpack
Compose's implementation, `material3-adaptive` and `window-core` in
`androidx` at commit `7f825b6d` — `WindowSizeClass.kt`, the layout
package's `PaneScaffoldDirective.kt`, `AdaptStrategy.kt`,
`PaneAdaptedValue.kt`, `ThreePaneScaffoldValue.kt`, `ThreePaneScaffold.kt`
and `Pane.kt`, the navigator, and `NavigationSuiteScaffold.kt` — and in
Android's guides to window size classes and the supporting pane layout.
Material's own site builds its pages in the browser and could not be
read directly; what is said of its guidance rests on the code and the
guides.

**G1 — Layout as data: partial.** What changes with size is data: a
*directive* — how many panes fit across and down, the spacing between
them, their preferred sizes — and, for each pane, a *strategy* for when
there is no room for it, from which a pure function computes each pane's
state, a value that "can be used as a unique representation of the current
layout structure" (`ThreePaneScaffoldValue.kt`). The shape itself is not
declared: three roles in one of two fixed orders, side by side.

**G2 — Region identity: strong, in a fixed vocabulary.** The three roles —
list, detail and extra, or main, supporting and extra — name the panes,
and each pane's saved state is keyed by its role, so that it survives the
pane being hidden or the window changing class (`Pane.kt`). There are only
the three.

**G3 — Content attached to a region: partial.** Each role has a slot of
its own, recomposed alone when its state changes; where its content comes
from is the application's.

**G4 — Contribution from outside: weak.** The scaffold takes its three
panes as parameters; nothing lets an extension add a pane.

**G5 — Movement between regions: partial.** Each pane is a group of focus
and of traversal, titled for screen readers; a hidden pane refuses the
focus and has its semantics cleared, "so no children can get the a11y
focus" (`Pane.kt`); and the scaffold may move the focus to the pane the
user navigated to (`ThreePaneScaffold.kt`). No return to the element last
focused within a pane, and no key moving between panes, was found.

**G6 — Switching, persistence, and one declaration at several sizes:
strong.** Widths are classed compact below 600 dp, medium to 840, expanded
to 1200, large to 1600 and extra-large beyond, and heights apart, from 480
and 900 (`WindowSizeClass.kt`); the bounds are data, and its comment allows
that "developers or UI systems may decide to create their own break
points". A class gives a directive — one pane across in compact and medium
widths, two in expanded, three in the largest — and each pane beyond the
room becomes *hidden*, the default, *reflowed* under another where a tall
single column allows it, or *levitated* as a sheet. So "In small windows,
only one pane is visible at a time, switching as users navigate", and a
navigator keeps which. Between two panes side by side, a draggable split
snaps to anchors, as a proportion. Navigation adapts with it: a bar on a
compact window, otherwise a *collapsed rail*, a strip of icons at the
window's edge (`NavigationSuiteScaffold.kt`).

**G7 — Cost: partial.** The core is small — classes of width and height,
three roles, four states of a pane, three strategies, a directive of some
eight fields — and around it is much more: motion, a predictive gesture
back, hinges, levitation, resizing by drag. All of it is still marked
experimental.

**Scenario walk-through.** S1: no menu of layouts; navigation between
destinations, each with its scaffold. S2: a slot recomposed alone. S3:
panes are groups, the hidden ones unreachable, the focus moved to the pane
navigated to; a return to where the user was is not found. S4: not
supported. S5: the supporting pane layout, the chart its main pane and its
entities its supporting one: side by side in an expanded window — Material
has no arrangement of one pane above another at full size, only as a
fallback for a tall single column — and one at a time on a phone, the list
hidden until the user goes to it. A least share exists only as an anchor
of the split between two panes side by side; and no pane may be brief: the
strip of icons is navigation's alone.

**Steal:** the arrangement in effect computed by a pure function from the
room there is and each member's strategy, and kept as a value that may be
compared — Seed's reference resolver; a member's strategy when room runs
out — hidden, or placed under another; the member shown one at a time
chosen by where the user last went; hidden members refusing the focus and
hidden from assistive technology, not only from sight; breakpoints as
data, heights apart; the ladder of bar, collapsed rail and drawer as the
model of brief. **Reject:** classes decided by the window alone; a fixed
shape of three panes, side by side; no seam for an extension.

## Rendition: CSS Grid, Container Queries and ResizeObserver

The web's own means of one declaration taking several geometries are CSS
Grid's named areas, rearranged by media or container queries, and, on the
script's side, `ResizeObserver`. They were read in CSS Grid Layout Level 2
(Candidate Recommendation Draft, March 2025), CSS Conditional Rules Level
5 (Working Draft, October 2025), which now holds container queries, CSS
Containment Level 3, CSS Display Level 4 (Working Draft, December 2026)
and Resize Observer (Working Draft, February 2020), with MDN's pages on
each; and in jsdom's README and interfaces at commit `dc191bab`, for what
the client's tests can see.

**G1 — Layout as data: partial.** `grid-template-areas` is a map of named
regions, which "provides a visualization of the structure of the grid",
its sizes given apart, by fractions and least sizes. But it lives in the
style sheet: script reads it only as computed style, and cannot tell
which query's rules are in effect.

**G2 — Region identity: strong.** Areas are named and items placed by
name, so that redefining the grid at another size lets an author "avoid
rewriting rules for grid items as the grid's definition changes". Nothing
is kept across sessions.

**G3 — Content attached to a region: not applicable.** CSS places content;
it loads none.

**G4 — Contribution from outside: partial.** Another style sheet may place
a new element in an existing area by its name; a new area needs the
template written again.

**G5 — Movement between regions: weak.** Rearranging a grid's items
"does not affect the default traversal order of sequential navigation
modes", and authors must use placement "only for visual, not logical,
reordering of content": the order of the document is the order of speech
and of the keyboard. CSS Display Level 4's `reading-flow` would
let the visual order lead, but is experimental and little supported. No
region remembers its focus, and there are no landmarks.

**G6 — Switching, persistence, and one declaration at several sizes:
partial.** Media queries answer the window's size; container queries an
element's, a container named so that a query may choose it — the
specification's example has the same object answering "their own
container context" in a main area and a sidebar. But an element's query
answers only an *ancestor's* size — the container "is selected from among
the element's ancestor query containers" — so that a division cannot
rearrange itself by its own size without an element inside it, and a
query of height needs a container whose height does not come from its
content. `ResizeObserver`, "an Element's counterpart to window.resize
event", reports an element's own size to script, which may set an
attribute on that element for its styles to select by. Nothing keeps a
choice, or switches a layout, without script.

**G7 — Cost: strong.** Native, with a small vocabulary, all of it long
supported; but jsdom keeps layout "outside the scope of jsdom", and at the
commit read has no `ResizeObserver` at all, so that a test of the client
must supply sizes itself.

**Scenario walk-through.** S1: an attribute or class selecting another
template; remembering it is script's. S2: not applicable. S3: Tab follows
the document, not the geometry; a return to where the user was is
script's. S4: a new element placed in an existing area by its name. S5: a
division whose size an observer classes, its attribute selecting a
template of the chart above its entities, at least three quarters by a
least size, or of one area alone, the other hidden; which member is shown
one at a time, and which is brief, are state, and script's.

**Steal:** named areas as the target into which divisions are written,
members placed by name; fractions and least sizes for shares; an
observer on each division, setting its class on the division itself,
which sidesteps the rule that a query answers only an ancestor; the rule
that geometry must not reorder what the keyboard and speech follow, which
is why section movement reads the arrangement as data. **Reject:**
container queries as the only means: they answer only an ancestor, script
cannot read which applies, and jsdom cannot evaluate them; reordering by
placement.

## Rendition: Seed

Seed's frame as it stands at `fe3018c`, scored on the same rubric.

**G1 — Layout as data: weak.** A system's `:summary` branch returns a list
of *aspects*, objects naming a layout's panes, their titles, roles and
control banks (`modulate/modulate.lisp:amake@fe3018c`). That is close to a
declaration, but its arrangement is not in it: `amake` writes each layout
as a horizontal series of even columns, and each pane as a column of
three rows, one for each part, in code. The
aspects are read by `amake` alone, and by the portal for their names.
Keymapping designed the declaration the frame lacks — sections and their
arrangement as a small tree of rows and columns, which section movement
reads (SEED-D63) — and nothing builds it.

**G2 — Region identity: partial.** A pane is named for its branch: its root
carries the system, the branch and a region (SEED-D31, SEED-D101), which
the client reads to address it, reload it and gather its fields. Its body
is identified as `branch-` and the branch's name. A layout, though, is
chosen by its position in the `:summary` list: the menu posts an index,
kept in the session as the system's `:view-point`, so that layouts added
or reordered move what an index names. The point each pane remembers is
kept by the client on `#main`, by the pane's path (SEED-D71).

**G3 — Content attached to a region: strong.** Each pane's body loads its
branch's view by a request of its own, posted when the body loads, and is
reloaded alone by a `reload` event (SEED-D157); the control banks are
rendered with the frame, in the portal's request. A change the client
cannot place falls back to refreshing the whole page (SEED-D44).

**G4 — Contribution from outside: weak.** A system's `:summary` lists its
own panes, and nothing else may add one. The financial charts' add-on
contributes a renderer to `modulate2` (SEED-D166), and the branch that
shows the chart is `abcd`'s, in a pane `abcd` declares.

**G5 — Movement between regions: partial.** Within a pane, the keyboard
moves along a row of its control banks and its work area (SEED-D70), and
each pane's point is remembered (SEED-D71). Between regions, nothing yet:
Tab is left to the browser until section movement arrives (SEED-0017,
"Roadmap"), and neither the menus nor the panes are marked as landmarks.

**G6 — Switching and persistence: partial.** A system's layouts are
switched from the frame's menu, the choice kept in the session for its
life. Nothing is rearranged by the user, so there is nothing more to keep.

**G7 — Cost: weak.** The frame and its panes take some six hundred lines
of the old grammar — series, frames, aspects and the furnishing of roles
— with the new grammar's views inside them, joined by the hooks of
SEED-D17; and almost none of it is under test: one test renders a pane.

**Scenario walk-through.** S1: the menu posts the layout's index, and the
portal renders the frame again with the new layout. S2: strong, by the
reload of one pane's body (SEED-D157). S3: within a pane only; between the
menu and a pane, the browser's Tab. S4: absent. S5: absent: a layout has
one geometry, even columns, at every size.

## Comparison

Table: The fourteen systems and Seed against the rubric, in brief.

| System | G1 Layout as data | G2 Identity | G3 Content | G4 From outside | G5 Movement | G6 Switching | G7 Cost |
|---|---|---|---|---|---|---|---|
| CLIM | Partial: panes and layouts apart; layouts as code | Partial: names hold, panes are made again | Strong in one process: displayed by name | Weak: commands only | Weak: focus by click | Partial: named layouts, none kept | Partial |
| Spec 2 | Partial: layouts as executable objects | Partial: the slots' names | Partial: a child replaced alone | Weak | Weak: one order of Tab | Partial: the layout an observed slot | Strong |
| Qt's main window | Weak: calls, and a blob no one reads | Strong: object names, and placeholders | Partial | Partial: late docks to their saved places | Weak | Partial: saved state with a version | Strong in vocabulary |
| Eclipse | Strong in the model; factories in code | Strong | Strong, with placeholders | Strong, but saved state shadows it | Partial: lists of recent parts | Strong: perspectives, saved and reset | Weak |
| VS Code | Partial: views declared; the grid in code | Strong: namespaced ids | Strong: providers, loaded lazily | Strong, in fixed places | Partial: F6, its order by hand | Partial: no named layouts | Partial |
| JupyterLab | Partial: fixed areas; the dock's tree saved | Strong: ids required | Strong: restored by command | Strong: by rank | Partial: landmarks, one reached by key | Strong: workspaces | Weak |
| Emacs | Partial: a tree, saved after the fact | Partial: windows anonymous | Strong: buffers | Strong: rules of display | Partial: each window's own point | Strong | Weak |
| Zellij | Strong: KDL | Weak: titles and counters | Strong: each pane its process | Partial: roles by alias | Partial | Strong: saved as KDL | Partial |
| Tiling managers | Strong for i3: a tree as JSON | Partial: marks | Strong: placeholders, filled once | Strong: rules | Strong, without accessibility | Partial | Partial |
| Oberon | Weak | Weak: by position | Strong: broadcast by document | Strong, placed by heuristic | Weak: by mouse | Weak | Strong |
| Turbo and htmx | Weak: markup | Strong for Turbo, partial for htmx | Strong: a request for each region | Partial: messages to ids | Weak | Weak | Strong |
| WAI-ARIA | Not applicable | Partial: unique labels | Not applicable | Not applicable | Strong, as semantics | Not applicable | Strong |
| Material's adaptive layouts | Partial: the adaptation as data; a fixed shape | Strong, in three roles | Partial | Weak: three fixed panes | Partial: hidden panes unfocusable | Strong at several sizes: classes, strategies, states | Partial |
| CSS Grid, container queries | Partial: named areas, in the style sheet | Strong: areas by name | Not applicable | Partial: placed by area | Weak: geometry does not reorder focus | Partial: by an ancestor's size; no state | Strong |
| Seed at `fe3018c` | Weak | Partial: panes by branch, layouts by index | Strong | Weak | Partial: within a pane | Partial | Weak |

## Synthesis

No system is strong on every quality; the best answer to each of the
frame's questions is found in one or two of them, and the answers fit
together.

**Content and arrangement apart, joined by names.** CLIM declares a
frame's panes apart from its layouts, which name them; Emacs keeps
buffers apart from the windows that show them; Spec 2 names a layout's
children by the presenter's slots; i3's placeholders name their content
by criteria; Eclipse places views by id. Seed already has the division:
a pane's content is its branch's view, loaded by its own request, and
what the frame lacks is a declaration of the arrangement over names.
Sections, as keymapping designed them (SEED-D63), are that declaration: a
tree of rows and columns whose leaves name branches, and regions such as
the menus, which keymapping's architecture already sketches in Seed's
own form, as a `defsections` (SEED-0017, "Appendix D — Section movement,
traced"). Zellij shows that a slot may be known by what fills it, as a
Seed pane is by its branch; a name of its own is needed only where one
branch appears twice.

**A layout as inert data.** CLIM's layouts may be code, compiled into one
form, their quoted source kept and never read; Spec 2 made its layouts
executable and now refuses to write them out. Zellij's KDL, i3's tree and
Eclipse's model are data, and Eclipse's cycling of views reads the same
model that lays them out. VS Code shows the cost of not doing so: its F6
order is written by hand, apart from its grid. Seed's sections should be
plain data, read by the portal to render the frame and by section
movement to move among it, and writable, as the axes are (SEED-0028,
"Phase B", B1; SEED-0026, "Between Images: Vox"), so that no order is
kept twice.

**Names given by the author, required, keying what is kept.** JupyterLab
refuses a widget without an id and saves a generated one by its title
instead; Qt warns of a dock without a name when it saves; VS Code and
Eclipse key every saved state by id; Turbo treats a response without the
region it expects as an error. Seed names panes by their branches, but
chooses layouts by their positions in a list, kept in the session as an
index, so that a layout added moves what the index names. A layout
should be chosen and kept by its name. A region's label for assistive
technology, which must be unique in the frame, is apart from its name.

**Named layouts, and what the user changes kept apart.** Eclipse's
perspectives are the nearest model of Seed's layouts: named, switched from
a menu, sharing an area across switches as Seed's sidebar is shared. Its
lesson is also a warning: a perspective saved by the user shadows its
declaration, so that a plugin installed since adds nothing until the
user resets it. Qt keeps a placeholder for a region whose owner is
absent; xmonad falls back to the declared layout when a saved one no
longer reads. Seed lets no one rearrange a layout today; if it comes to,
what the user changes should be kept as differences from the
declaration, which stays the authority. Across a switch, CLIM and Spec 2
keep a pane's name, and what belongs to it should be keyed by that name,
as Seed's places are (SEED-D71); McCLIM, which makes panes again, keeps
their state in the frame for that reason.

**Contribution by placement, not by editing.** Emacs's rules of display,
i3's rules moving a window to a mark, Eclipse's extensions placing a view
beside one it names or into a placeholder, VS Code's views added to a
container by id and JupyterLab's widgets added to an area by rank all let
an extension contribute a region without the layout being written again.
For Seed, an add-on would name the layout and the region it joins, and
its place among others — by rank, or by a slot the layout reserves.
Oberon and the window managers place by position or by the user's rules;
Seed's layouts belong to their systems, so the placement should be
declared, by name.

**Refresh as it is, and named by the server.** Seed's panes, each loaded
and reloaded by its own request, are already as strong as the web's own
frames; Turbo's `reload()` and htmx's events are its shape. Oberon
addresses a change to the document changed, and every view showing it
redraws; htmx lets a response name, in a header, the views an action
makes stale. Either would move the decision of what to reload from the
client (SEED-D157) to where the change is known.

**Movement between sections, with memory and landmarks.** VS Code's F6,
each part returning to the pane last focused in it, the APG's roving
tabindex returning to "The element that had focus the last time", and
i3's stack of focus in each container are the convention section movement
designed (SEED-D63, SEED-D71). JupyterLab warns of the half-finished
state: landmarks given to every area, and a key that reaches only one.
VS Code gives some parts no role, to make screen readers "less chatty";
Chrome takes F6 for its own toolbars. Each section should be a landmark —
navigation for the menus, main for the layout's area, a labelled region
for each pane — and movement should follow the sections' declaration.
The menu of layouts should switch on Enter, since each choice is a
request, and the focus should be placed after a switch; a pane loading
is marked busy, and htmx's restoring of the focus by id — read at 2.0.11,
and found in 1.9.12, the version Seed loads, as well — keeps it across a
pane's reload if its controls have stable ids.

**Banks of commands told their pane.** Oberon's menus are texts of
commands, each told the viewer it was called from, and `System.Close`
acts on its own viewer from its menu, and on the marked one from
elsewhere. Seed's banks are controls built in their branch's context
(SEED-D43, SEED-D45); declared with their pane, they would need nothing
more.

**One declaration at several sizes.** Rows and columns fix one geometry.
i3 makes a container's arrangement a property it may change — split
either way, tabbed or stacked; Eclipse sets stacks, one part shown,
beside containers of parts side by side; Zellij turns to the swap layout
whose constraints fit; JupyterLab keeps a mode of one document at a time.
Material makes the change by size its subject: classes of width and
height, as data; a directive of how many panes fit; and for each pane a
strategy when room runs out — hidden, or placed under another — from which
a pure function computes the arrangement in effect, so that two panes
become one at a time on a phone. Seed's layouts should declare how a
division's members are arranged — the direction they run when there is
room, and how they change in a small space — and leave the geometry to the
medium, resolved for each division's own space, not the window's, as
Material does for the window alone. CSS can choose geometry by size, but a
container query answers only an ancestor, script cannot read which
applies, and jsdom lays nothing out: an observer on each division,
setting its class as an attribute for the styles to select by, lets the
client, its tests, and section movement know the arrangement in effect.
The specification's rule that geometry must not reorder what the keyboard
follows confirms that section movement should read that arrangement as
data. Material hides a pane from assistive technology, not only from sight,
and its strip of icons — the collapsed rail, between the bar and the
drawer — is a state between shown and hidden that Material gives to
navigation alone; Seed may give it to any member, as *brief*.

**A small vocabulary.** i3's four layouts, Oberon's frames and viewers,
Zellij's panes and tabs and Turbo's one element show how little a frame
needs; Eclipse's model, JupyterLab's restorer and Emacs's actions show
how much it can grow. Seed's sections need rows and columns, a pane
naming its branch and its banks, the menus as regions, a name for each,
and perhaps a size.

**Questions for the Plan.** The reading leaves these for the frame's
Plan to decide, or to carry: whether an add-on joins a system's layout by
a slot the layout reserves or by naming a region and a rank; whether the
server should name the views an action makes stale, which concerns the
client's Plan too (SEED-O132); whether every pane should be a landmark,
or fewer; which keys move between sections, now that the browser takes
F6, which is keymapping's (SEED-0017); and when to move from htmx 1.9 to
version 4, whose out-of-band swaps and trigger headers changed, which is
a step of its own.
