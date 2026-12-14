---
name: reference-core-app-conventions
description: The recurring numbers and patterns ("house style") measured across ten KDE core apps (Dolphin, Kate, Okular, Gwenview, System Settings, Discover, Konsole, Spectacle, KCalc, Elisa), with confidence levels and a table of where practice disagrees with the written HIG. Read when you need to decide a window size, spacing, sidebar width, empty state, settings layout or hamburger/menubar behaviour and want what the core apps actually do.
---

# Core-app conventions (house style)

Evidence: one file per app in `reference/core-apps/` (cited `path:line` at the commit in each
file's header; all clones fetched 2026-12-14). "n/10" = number of the ten apps that do it.
Confidence: **H** = >= 5 apps agree or one authoritative source, **M** = 3-4 apps,
**L** = 1-2 apps (do not turn into a rule). Widgets pixel values come from Breeze
(`tokens/breeze-metrics.md`); QML values from `tokens/units.md` (gridUnit 18; spacing 4/6/8).

## Window and chrome

| Convention | Evidence | Conf |
|-----------|----------|------|
| Default window about 900-1000 x 650-700 logical px: Widgets apps compute `sizeHint()` with a floor and often 60% of the screen (Dolphin floor 760x550; Kate max(800x600, 60%); Okular floor 1000x700 / 60%; Gwenview floor 1020x700); QML apps use gridUnit multiples (Elisa 50x36 = 900x648, min 34x17; Discover 52x39 = 936x702, min 17x17); System Settings 93x65 x font-pt (930x650 at 10 pt), clamped to 90% of screen | `core-apps/{dolphin,kate,okular,gwenview,elisa,discover,systemsettings}.md` section 1 | H |
| Window geometry/state saved automatically (`setupGUI(Save...)` or a saved state group) | every KXmlGui app; Discover `DiscoverObject.cpp:795-808` | H |
| Menubar hidden or absent: Dolphin, Konsole (hidden by default + hamburger), System Settings, Discover, Spectacle (none). Present: Gwenview, KCalc; Kate and Okular keep it toggleable (their default visibility was not verified) | 5/10 hide or lack it | M |
| Hamburger button is last toolbar item, icon `application-menu` (`KStandardAction::HamburgerMenu`, `kconfigwidgets/src/kstandardaction_p.h:138`) | Dolphin, Kate (own `hamburgerBar` toolbar), Okular, Gwenview, Konsole, System Settings (in the sidebar search row); Elisa uses `open-menu-symbolic` | H |
| Toolbars keep a few actions; the rest use `priority="0"` so they hide/compact when narrow (Dolphin cut/copy/paste/zoom; Okular zoom and sidebar toggle) | Dolphin `dolphinui.rc:121-141`, Okular `part.rc:121-123` | L |
| Top-level menu order File, Edit, View, Go, (app-specific), Tools, Settings, Help; Settings ends with Configure items merged by KXmlGui | Dolphin, Kate (Go before View), Okular | M |
| No status bar in 6/10; where present it is custom (Dolphin margins 4,0,2,0 spacing 4; KCalc indicator labels; Gwenview per-mode, F3) | see apps | M |

## Layout and spacing

| Convention | Evidence | Conf |
|-----------|----------|------|
| Content containers (view stacks, splitters, KCM host) use margins 0 and spacing 0; chrome inside them supplies its own padding | Dolphin `dolphinviewcontainer.cpp:100`, Kate `katemdi.cpp:1592-1632` / `kateviewspace.cpp:66`, Okular `part.cpp:426-427`, Gwenview `mainwindow.cpp:256-269`, Konsole `ViewSplitter.cpp:61-62`, System Settings `ModuleView.cpp:151-152`, Elisa main stack | H |
| Where Widgets apps need standard margins they ask the style (`PM_Layout*Margin`, `PM_ToolBarItemMargin`: Gwenview `browsemainpage.cpp:92-112`, System Settings `ModuleView.cpp:488-491`), i.e. Breeze 10 (window) / 6 (child) / spacing 6 | Gwenview, System Settings | M |
| Kirigami apps: Spectacle `mediumSpacing` (6) default gap, dialog padding and column gap `mediumSpacing*4` = 24; Discover `largeSpacing` (8) card/drawer padding; Elisa `smallSpacing` (4) in toolbars and 0 elsewhere | Spectacle `DialogPage.qml:26,70-72`, Discover `BasicAbstractCard.qml:27`, Elisa `NavigationActionBar.qml:252` | M |
| Sidebar widths: System Settings `gridUnit*15` (270) single column, `gridUnit*30` two-column when window > `gridUnit*70`; Discover default `gridUnit*14` (252) user-resizable and persisted; Elisa `gridUnit*12` collapsing to icons-only 38 px; Okular default dock 200 (panel 90-600); Kate toolview min 160x160 | per-app section 2 | M (range 12-15 gridUnit for QML sidebars) |
| Sidebar tab/icon size is 22 (`iconSizes.smallMedium`): Okular, Gwenview, Elisa (collapsed); Kate uses 32 for its MDI strips | | M |
| Splitter handles are thin: Breeze 1 px; Konsole configurable 1/5/10 px | `breezemetrics.h:169`, `ViewSplitter.cpp:70-78` | L |
| Tabs: document mode and/or movable and closable (Konsole auto-hides the bar with one tab) | `ViewContainer.cpp:80-82`, `katetabbar.cpp:39-48`, `shell.cpp:229,232`, `dolphintabbar.cpp:54-55` | M |
| Icon zoom steps 16, 22, 32, 48, 64 (+16 per step after) | Dolphin `zoomlevelinfo.cpp:23-43`; same as `Units.iconSizes` | M |

## Typography and colour

| Convention | Evidence | Conf |
|-----------|----------|------|
| System font everywhere; no custom chrome fonts. Exceptions are deliberate: KCalc display bold 1.4x, Konsole fixed font | Dolphin, Kate, Okular, Gwenview, Konsole, KCalc | H |
| QML headings use `Kirigami.Heading` levels 1-4 only: level 1 for a screen/track title (Elisa), level 2 for item names in cards (Discover), level 3 for dialog/page sections (Spectacle, System Settings sub-page), level 4 for compact titles (Elisa) | `HeaderBar.qml:435`, `ApplicationDelegate.qml:121`, `CaptureOptions.qml:8-40`, `SubCategoryPage.qml:100` | M |
| Secondary text is dimmed by raw `opacity 0.75` in Discover and Elisa (`Theme.qml:54`); Widgets empty-state labels use font x1.3 and opacity 0.5 (Dolphin, Kate) | | L (HIG prefers theme roles; do not copy blindly) |
| Theme colours only; the one hard-coded exception (Elisa header `#eff0f1`) sits over an always-dark image | `Theme.qml:52` | H |

## Icons

| Convention | Evidence | Conf |
|-----------|----------|------|
| Split view `view-split-left-right`/`-top-bottom`; tabs `tab-new`, `tab-close`, `tab-detach`; panels `view-sidetree`, `documentinfo`, `folder`, `compass` | Dolphin, Kate, Konsole | M |
| View modes Dolphin `view-list-icons`/`view-list-details`/`view-list-tree`/`view-file-columns`; Gwenview `view-list-icons` | | M |
| App-private icons exist (`dolphin-settings-interface`, `preferences-kcalc-constants`) and are not in Breeze; fall back to app icon or generic | `dolphinsettingsdialog.cpp:47,53` | L |
| `emblem-synchronizing`, `view-split-auto` are used but absent from the catalog: always give a fallback | Okular `part.cpp:3221`, Konsole | L |

## Menus, dialogs, feedback, settings

| Convention | Evidence | Conf |
|-----------|----------|------|
| Settings = `KPageDialog`/`KConfigDialog` with List (Kate FlatList) face: Dolphin, Kate, Okular, Gwenview, Konsole, Spectacle, KCalc (7/10); buttons OK/Apply/Cancel (+ Restore Defaults / Help) | `dolphinsettingsdialog.cpp:41-42,109-111`, `kateconfigdialog.cpp:64-72`, `preferencesdialog.cpp:41-63` | H |
| System Settings KCMs: `SimpleKCM`/`ScrollViewKCM`/`GridViewKCM` roots, button bar Apply / Restore Defaults / Reset / Help; leaving with unsaved changes prompts Apply/Discard/Cancel | `systemsettings.md` | M (one host) |
| Inline feedback via `KMessageWidget` at Header position in Widgets (Dolphin, Okular, Gwenview), `Kirigami.InlineMessage` in QML (Spectacle) | | M |
| Empty state: QML apps use `Kirigami.PlaceholderMessage` (Discover icon `edit-none` text "Nothing found", Elisa `view-media-playlist`/`edit-none`); Widgets apps hand-roll a centered dim label | `BrowsingPage.qml:51`, `AbstractDataView.qml:206`, `dolphinview.cpp:3040-3049` | M |
| Confirmation dialogs on close with several tabs offer three labelled buttons, e.g. Quit / Close Current Tab / Cancel | Dolphin `dolphinmainwindow.cpp:652-653`, Konsole | L (2 apps) |
| Function-key panel toggles: F9 sidebar/places/playlist (Dolphin, Elisa), F7 (Okular, Dolphin folders), F11 fullscreen; terminals use Ctrl+Shift for app shortcuts | per-app section 7 | M |

## HIG vs practice (disagreements)

| HIG says (`reference/hig/...`) | Core apps do | Apps | Guidance for new apps |
|---|---|---|---|
| Hamburger icon `open-menu` (HIG icons page); `application-menu` (layout page `layout-and-navigation.md:91`) | `application-menu` everywhere except Elisa `open-menu-symbolic`; `open-menu` itself is not in Breeze | all | use `application-menu` |
| Hamburger menu button on the toolbar, replacing the menubar (`:61`) | Spectacle: three toolbar menu buttons, no hamburger; Discover: drawer only; System Settings: hamburger in the sidebar search row; Gwenview keeps the menubar plus hamburger (Kate, Okular default unverified) | 4 | follow HIG for a simple app; a dense tool may keep the menubar |
| Do not put Quit in the hamburger (`:93`) | System Settings complies; Elisa unverified | - | comply |
| Sidebar "visible on demand or first page in a stack" (`:59`) | Persistent resizable sidebars (Discover, Elisa, Kate, Okular, Gwenview) | 5 | persistent sidebar is fine on desktop; modal only when narrow |
| Use `Kirigami.FormLayout` for config pages (`powerful-when-needed.md:25`) | Newest KCM (Discover) uses `Kirigami.Form`/`FormGroup`/`FormEntry`; KCalc/Kate use QGroupBox pages; Elisa a FormLayout in a Window | 3 | FormLayout or FormCard; avoid nested QGroupBox |
| Apply settings immediately (`:27`) | System Settings has Apply/Reset buttons; most KPageDialog apps have OK/Apply/Cancel | 8 | immediate apply for new apps; button bar only for KCM-style hosts |
| Sizes via gridUnit multiples (`layout-and-navigation.md:44`) | Widgets apps use `sizeHint` floors in pixels; System Settings scales window by font point size | 5 | QML: gridUnit multiples; Widgets: sizeHint/layouts |
| Use theme colours and units, not pixels | Konsole, System Settings, Dolphin use literal 2/4/6/10/16/18/20 px in places | 3 | still use tokens/layout defaults |
| Placeholder messages for empty states | Dolphin, Kate, Okular, Gwenview, Spectacle use plain labels or custom widgets | 5 | QML: `PlaceholderMessage`; Widgets: icon-less dim label is acceptable precedent |
| Standard shortcuts | Konsole replaces Ctrl with Ctrl+Shift (terminal) | 1 | only when a terminal-like surface owns Ctrl keys |
| (Community) i18n contexts use `@major:minor` | 18 of ~2,650 marker contexts in these apps use an unknown major (`@tooltip`, `@menu`, `@add`...); `@title:dialog` is in practice but not in the guide's table | many | lint rule `unknown context marker` |

## Lint rules fed back (>= 3 apps agree or the source states it)

- `i18n: unknown context marker` (guide table + the 18 defects found in these apps).
- `KF5 leftovers in a KF6 app` (docs KRunner tutorial still KF5; source is KF6).
- No rule was added for window size, spacing or sidebar width: values vary 2-3x between apps,
  so they are guidance in `skills/kde-look-and-feel`, not lintable.
