# Core app: System Settings (and the KCM page conventions)

> App ID: org.kde.systemsettings (also runs as Info Center, same binary, `SidebarMode::InfoCenter`: `systemsettings/app/main.cpp:38`).
> Lane: mixed. Widgets shell (KMainWindow + QStackedWidget + QDialogButtonBox) hosting a Kirigami/QML sidebar in a QQuickWidget; KCMs are QML (kcmutils) or legacy Widgets.
> Source: https://invent.kde.org/plasma/systemsettings @ 94379d5; Kirigami @ 7edc68a; Discover KCM @ 058463a; kcmutils source NOT cloned (kcmutils internals marked unverified). Date 2026-12-14.

## 1. Window
- Default size is font-derived: `qRound(93 * fontPt) x qRound(65 * fontPt)`, clamped to 90% of primary-screen available size (`systemsettings/app/SettingsBase.cpp:75-83`). At 10pt that is 930x650. Not stored as a constant.
- Minimum size = that same sizeHint, i.e. the default IS the minimum (`SettingsBase.cpp:118`, re-applied on screen change `:318`).
- Size/position restored via `setAutoSaveSettings()` (KMainWindow) (`SettingsBase.cpp:66`).
- Title "System Settings" (Info Center: "Info Center"); window icon `preferences-system` (Info Center `hwinfo`) (`SettingsBase.cpp:53-58`).
- No menubar and no window toolbar: the only chrome is a search field + hamburger button inside the sidebar header (`systemsettings/app/qml/CategoriesPage.qml:48-83`). Breeze separator under the window top suppressed with `_breeze_no_separator` (`SettingsBase.cpp:51`).
- Hamburger button: flat checkable `QQC2.ToolButton`, icon `application-menu`, tooltip "Show menu", pops a real QMenu below the button (`qml/HamburgerMenuButton.qml:11-28`).

## 2. Layout
- Two zones: fixed-width QML sidebar (left) + KCM host (right). Sidebar width is `setFixedWidth(rootImplicitWidth)` of the QML root, fallback 240 (`app/SidebarMode.cpp:620-635`). No user-draggable splitter.
- Sidebar implicitWidth: `gridUnit*15` (270px) single-column; `gridUnit*30` (540px) when wideScreen. wideScreen = page stack depth>1 AND window width > `gridUnit*70` (`qml/SideBarItem.qml:15-16`); then columns are `root.width/2` each (`:19`). So category list -> subcategory list drills as 2 columns.
- Sidebar uses View colour set (`CategoriesPage.qml:19-20`); header strip uses Header colour set with a 1px `Kirigami.Separator` below it and a shorter vertical separator inset `largeSpacing` top/bottom (`qml/Main.qml:32,49-54,68`).
- Sidebar header height = ToolButton implicit height + `smallSpacing*2`, pixel-snapped; header row spacing `smallSpacing` (`CategoriesPage.qml:26,41`).
- KCM host: `ModuleView` root layout margins 0 and spacing 0 (`app/ModuleView.cpp:151-152,486-487,493`); each KCM sits in a frameless `QScrollArea` (`ModuleView.cpp:269-270`).
- Bottom button bar uses style layout margins `PM_LayoutLeft/Top/Right/BottomMargin` (`ModuleView.cpp:488-491`); custom page title left margin hard-coded 18 (= gridUnit) to line up with QML page titles (`ModuleView.cpp:59-66`).
- Sidebar row: `Kirigami.IconTitleSubtitle` + trailing arrow `go-next-symbolic` at 0.7 opacity, 16px (`iconSizes.small`), only if the category has >1 child (`qml/CategoryItem.qml:29-36,105-114`; `CategoriesPage.qml:163-169`). Row spacing `smallSpacing` (`CategoryItem.qml:27`). Search-mode indent: `(depth-1)*iconSizes.smallMedium(22) + largeSpacing` (`CategoriesPage.qml:171`).
- "Changed from default" dot: `Kirigami.Badge`, Warning type, `largeSpacing` x `largeSpacing` (8px) (`CategoryItem.qml:38-45`).
- Status bar: none.

## 3. Typography
- Sidebar section headers: `Kirigami.ListSectionHeader` (`CategoriesPage.qml:141`). Row text = IconTitleSubtitle default (no bold).
- Sub-page title (drill-in header): `Kirigami.Heading level: 3` plain text (`qml/SubCategoryPage.qml:100-104`); back button label "Back" (`:74`).
- Intro page (no module selected): "Plasma" `Heading level 1` Bold + "System Settings" `Heading level 1` beside the 128px (`iconSizes.enormous`, `kirigami/src/platform/units.cpp:353-356`) `preferences-system` icon and a 32px (`iconSizes.medium`) Plasma mask logo (`qml/IntroPage.qml:25-53`).

## 4. Icons (all verified in icons-breeze.txt)
- Window `preferences-system`, Info Center `hwinfo`; hamburger `application-menu`; back `go-previous-symbolic` (RTL variant `go-previous-symbolic-rtl`, exists), forward arrow `go-next-symbolic`; empty search `edit-none` (`CategoriesPage.qml:105`).
- Hamburger actions: `draw-highlight` (Highlight Changed Settings), `view-hidden` (Show Hidden/Irrelevant), `tools-report-bug` (`SettingsBase.cpp:145,168`; `show_irrelevant_modules` icon `view-hidden` set nearby). Auth-required Apply swaps to `dialog-password` (`ModuleView.cpp:674`).
- Category icons (`categories/*.desktop`): Appearance & Style `preferences-desktop-theme-global`, Text & Fonts `preferences-desktop-font`, Workspace `preferences-desktop`, Apps & Windows `applications-all`, Window Management `preferences-system-windows`, Session `preferences-system-login`, Connected Devices `preferences-desktop-peripherals`, Input & Output `preferences-desktop-mouse`, Display `preferences-desktop-display`, Multimedia `preferences-desktop-multimedia`, Disks `preferences-system-disks`, Security & Privacy `preferences-security`, Language & Time `preferences-desktop-locale`, Default Apps `preferences-desktop-default-applications`, Personalization `preferences-desktop-user`, System `preferences-system`.

## 5. Menus & dialogs
- Hamburger menu order (fixed list): Highlight Changed Settings (checkable), Show Irrelevant/Hidden Modules (checkable), Report a Bug in the Current Page…, Report a Bug…, Help Contents, About System Settings, About KDE (`app/SidebarMode.cpp:274-281`; Quit action exists but is NOT in this list, `SettingsBase.cpp:137`). Page-specific bug action replaces the generic one (`SettingsBase.cpp:172-176`).
- KCM bottom bar (QDialogButtonBox, Horizontal): Apply, Restore Defaults, Reset, Help via KStandardGuiItem (`ModuleView.cpp:172-186`); Reset tooltip "Reset all current changes to previous values" (`:186`). Buttons are shown per-KCM via `ConfigModule.buttons` mask.
- Unsaved-changes prompt when leaving a page: title "Apply Settings", buttons Apply / Discard / Cancel, default warning icon, text "The current page has unsaved changes." (`ModuleView.cpp:373-379`).
- Context menu: none on rows (unverified for the sidebar; not found).

## 6. Empty states / feedback
- Search no-hit: `Kirigami.PlaceholderMessage` icon `edit-none`, text "No items matching your search", width = parent - `gridUnit*4`, fades with `longDuration` InOutQuad (`CategoriesPage.qml:90-107`).
- Intro page shown until a module loads (`qml/IntroPage.qml`). Disabled-by-search category rows are non-hoverable (`CategoriesPage.qml:173-174`).

## 7. Shortcuts
- Standard only: Quit via KStandardActions (`SettingsBase.cpp:137`). Launcher shortcut Meta+I (`app/systemsettings.desktop` `X-KDE-Shortcuts=Tools,Meta+I`). Search field is auto-focused (`CategoriesPage.qml:51`); Down arrow moves into list, Enter/Return/Right activates (`:195-207`).

## 8. Settings layout (KCM page conventions)
- Choose root by content: `SimpleKCM` (default), `ScrollViewKCM` (vertically scrolling lists), `GridViewKCM` (grid of selectable items) (`dko/content/docs/features/configuration/kcm.md:99-101`). KCM pages can push sub-pages, each also a KCM base type (`kcm.md:104-110`). kcmutils sources are not in clones; internal padding unverified.
- Real-world: Discover's KCM root is `SimpleKCM`, declares `ConfigModule.buttons: Default | Apply`, `implicitWidth gridUnit*38`, `implicitHeight gridUnit*35` (`discover/kcm/ui/main.qml:12-32`). Knewstuff's page uses `GridViewKCM` (`knewstuff/src/qtquick/qml/Page.qml:31`).
- Form body is newly `Kirigami.Form` > `FormGroup` > `FormEntry{title, contentItem, subtitle, trailingItems}` with `ContextualHelpButton` and `SettingStateBinding{configObject, settingName}` for the changed-from-default dot (`discover/kcm/ui/main.qml:34-67`). Entry titles end with a colon: "Update software:" (`:37`); radio groups: first entry has title, siblings have none (`:36-51`).
- Classic alternative still in HIG: `Kirigami.FormLayout` (`reference/hig/powerful-when-needed.md:25`). Metrics (`kirigami/src/layouts/FormLayout.qml`): wide (2-column) when `width >= wideImplicitWidth` (`:75`); rowSpacing `smallSpacing` (4), columnSpacing `largeSpacing` (8) (`:139-140`); narrow-mode width capped `min(implicit, gridUnit*32, width)` = 576px (`:148`). Labels right-aligned in wide mode (`:164`).
- Flat `FormGroup` metrics: inner margins `largeSpacing`, default spacing `largeSpacing+smallSpacing` (12) (`kirigami/src/forms/flat/FormGroup.qml:30,41`); label min width `gridUnit*10` + `largeSpacing*2` (`flat/FormEntry.qml:20`).
- Immediate vs apply: KCMs defer to the window's Apply/Reset/Defaults bar; the shell tracks `needsSaveChanged`, `representsDefaultsChanged` (`ModuleView.cpp:291-293`).

## 9. Distinctive conventions
- Sidebar is a drill-in two-level list (categories -> KCMs) that goes side-by-side only above 70 gridUnits; search flattens the tree and indents by depth.
- "Highlight Changed Settings" mode shows warning badges on rows and per-setting markers.
- Aux action on a row can be a Switch (checkable) or icon-only ToolButton (`CategoryItem.qml:47-103`).
- Page title in header uses same 18px left inset as sidebar page titles; keep content aligned to gridUnit.

## HIG vs practice
- HIG: use a hamburger menu button on the toolbar (`reference/hig/layout-and-navigation.md:61`). Practice: no toolbar; hamburger sits inside the search row of the sidebar (`CategoriesPage.qml:72`).
- HIG: Quit/standard window actions out of hamburger (`layout-and-navigation.md:93`) - consistent (Quit absent from the list, `SidebarMode.cpp:274`).
- HIG: "apply newly-saved settings immediately" (`powerful-when-needed.md:27`). Practice: Apply/Reset/Restore Defaults button bar (`ModuleView.cpp:172-184`).
- HIG says FormLayout for config pages (`powerful-when-needed.md:25`). Newest in-tree KCM (Discover) uses `Kirigami.Form/FormGroup/FormEntry` instead (`discover/kcm/ui/main.qml:34`).
- Hard-coded 18px and font-scaled window size contradict the "units not pixels" rule (`ModuleView.cpp:63`, `SettingsBase.cpp:79`).
