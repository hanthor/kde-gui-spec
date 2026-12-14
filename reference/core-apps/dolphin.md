# Core app: Dolphin

> App ID: org.kde.dolphin. Lane: Widgets / KXmlGui (KXmlGuiWindow + KStandardAction + KHamburgerMenu).
> Source: https://invent.kde.org/system/dolphin @ 99a0f9c (clone dir `dolphin/`). Date: 2026-12-14.

## 1. Window
- Default size: `sizeHint()` = KXmlGuiWindow hint expanded to at least 760x550 ("Set a sane initial window size"): `dolphin/src/dolphinmainwindow.cpp:3180-3183`. No explicit setMinimumSize found (unverified beyond grep).
- Geometry persisted by `setupGUI(Save | Create | ToolBar, ...)` (KXmlGui autosave): `dolphin/src/dolphinmainwindow.cpp:220`. GUI file `dolphinui.rc` (version 50): `dolphin/src/dolphinui.rc:3`.
- Menubar HIDDEN on first run (`firstRun` -> `menuBar()->setVisible(false)`): `dolphin/src/dolphinmainwindow.cpp:229-231`. Replacement is a hamburger button as the LAST toolbar item: `dolphin/src/dolphinui.rc:119`; wired via KHamburgerMenu `setMenuBar`/`setShowMenuBarAction`: `dolphin/src/dolphinmainwindow.cpp:247-251`.
- Main toolbar order (noMerge): go_back, go_forward, view_settings, url_navigators (location bar fills), split_view, split_stash, toggle_search, hamburger_menu: `dolphin/src/dolphinui.rc:110-120`. Cut/copy/paste/zoom/view-mode actions are set to `priority="0"` (text-only/hidden-by-default under Default scheme): `dolphin/src/dolphinui.rc:121-141`.
- Location bar lives INSIDE the toolbar (a widget action), not a separate row: `dolphin/src/dolphinnavigatorswidgetaction.cpp` (class DolphinNavigatorsWidgetAction); toolbar areas restricted when navigators shown: `dolphin/src/dolphinmainwindow.cpp:2995`.
- Tabs: QTabBar subclass, movable + closable (close button default on): `dolphin/src/dolphintabbar.cpp:54-55`, `dolphin/src/settings/dolphin_generalsettings.kcfg:50-52`.

## 2. Layout
- Structure: central = tab widget -> DolphinTabPage -> 1 or 2 DolphinViewContainer (split view). Docks around it: Places (left, default), Folders (left), Information (right), Terminal (bottom): `dolphin/src/dolphinmainwindow.cpp:2405,2449,2490,2555`. All allowed Left|Right except Terminal (bottom): `:2395,2442,2547`.
- Dock title bars are custom (DolphinDockWidget) with a layout-lock toggle (icons object-locked/object-unlocked): `dolphin/src/dolphinmainwindow.cpp:2379-2381`.
- Per-view-container vertical stack (spacing 0, margins 0,0,0,0): message widget (KMessageWidget, Header position, closable) -> [url navigator if not in toolbar] -> filter bar -> view -> status bar: `dolphin/src/dolphinviewcontainer.cpp:100-110,166`.
- Status bar (custom widget, not QStatusBar): HBox margins (4,0,2,0), spacing 4: `dolphin/src/statusbar/dolphinstatusbar.cpp:146,426`. Contents: label (expanding), zoom label + slider (max width 15 avg chars), space-info (max width 25 avg chars), progress bar (max 20 avg chars): `:134-141,148-151`. Heights derived from font/slider/button max: `:128-137`.
- Item padding in file views is a literal 2 px (`const int padding = 2`); icons view item height = padding*3 + iconSize + lineSpacing; compact/details rows = padding*2 + max(iconSize, line height): `dolphin/src/views/dolphinitemlistview.cpp:219,243,255,268,279`.
- Icon sizes by zoom level: Small 16 / SmallMedium 22 / Medium 32 / Large 48 / Huge 64 then +16/level: `dolphin/src/views/zoomlevelinfo.cpp:23-43`. Default IconSize: Icons view SizeMedium (32), Details view SizeSmall (16); PreviewSize defaults Huge (Icons) / Large (Details): `dolphin/src/settings/dolphin_iconsmodesettings.kcfg:18-25`, `dolphin_detailsmodesettings.kcfg:18-25`.
- Information panel: preview min width = KIconLoader::SizeEnormous + SizeMedium (numeric value of SizeEnormous not verified here): `dolphin/src/panels/information/informationpanelcontent.cpp:63-66`.

## 3. Typography
- No custom fonts in chrome (all system default). Exception: empty-folder placeholder = QLabel, font point size x1.3 ("match a level 2 Heading"), centered, word-wrapped, opacity 0.5 via QGraphicsOpacityEffect to "match QML placeholder": `dolphin/src/views/dolphinview.cpp:3040-3049`.
- File view fonts configurable per view mode (default `QFont()`): `dolphin/src/settings/dolphin_iconsmodesettings.kcfg:16`.

## 4. Icons (all checked against reference/icons-breeze.txt unless flagged)
- Panels: Information `documentinfo`, Folders `folder`, Terminal `dialog-scripts`, Places `compass`, panels menu `view-sidetree`: `dolphin/src/dolphinmainwindow.cpp:2403,2447,2488,2553,2618`. All ok.
- View modes: Icons `view-list-icons`, Compact `view-list-details`, Details `view-list-tree`, Columns `view-file-columns`: `dolphin/src/views/dolphinviewactionhandler.cpp:811,822,833,844` (source TODO admits Compact/Icons naming is "wrong (?)"). Also `view-sort`, `view-visible` (hidden files), `view-preview`: `:300,387,282`. All ok.
- Split: `view-split-left-right`, `view-left-close`, `view-right-close`, `folder-stash`, `swap-panels`: `dolphin/src/dolphinmainwindow.cpp:2973,2909,2918,2090,1946`. ok.
- Misc: `tab-new`, `tab-close`, `window-new`, `bookmark-new`, `view-filter`, `quickwizard` (selection mode), `edit-select-invert`, `process-stop`, `kompare`, `filelight`, `search`, `view-hidden`: `:1847,1866,1844,1858,1958,2013,2040,2110,2215,2221,2230,2572`. All ok.
- Settings page icons: `dolphin-settings-interface` and `dolphin-settings-view` are app-private (NOT in Breeze list; fall back to `org.kde.dolphin` / `preferences-desktop-icons`): `dolphin/src/settings/dolphinsettingsdialog.cpp:47,53`. `preferences-desktop-menu-edit`, `user-trash`, `preferences-desktop-locale` ok (`:71,81,91`).

## 5. Menus & dialogs
- Menubar order: File, Edit, View, Go, Tools, Settings, (Help auto): `dolphin/src/dolphinui.rc:4-84`.
- File: New menu, New Window, New Tab, Close, Undo Close Tab | Add to Places | Rename, Duplicate, Move to Trash, Delete | Show Target | Properties: `:5-22`.
- Edit: Cut, Copy, Copy Location, Paste | Filter Bar, Find | Selection mode, copy/move to inactive view, Select All, Invert: `:23-37`.
- View: zoom in/reset/out | Sort, Group, View Mode, Additional Info, Preview, Hidden, Admin | restore/view props | Split menu items, Redisplay, Stop | Panels, Location Bar submenu: `:38-68`.
- Settings menu is almost empty in-file (only window color scheme); standard Configure/shortcut/toolbar items are merged by KXmlGui: `:81-83`.
- File-item context menu order: (open actions) ... Cut, Copy, [Copy Location], Paste | Rename, Duplicate | Add to Places | Move to Trash, Delete | service/plugin actions | Properties: `dolphin/src/dolphincontextmenu.cpp:404-446,547-560`. Empty-area menu: Create New submenu, Paste, Add to Places | Sort By, View Mode | service actions | Properties: `:363-396`. Trash menu adds Empty Trash (`edit-delete`): `:152`.
- Settings dialog: KPageDialog, FaceType List (Tabbed on phone), buttons Ok|Apply|Cancel|RestoreDefaults, title "Configure": `dolphin/src/settings/dolphinsettingsdialog.cpp:41-42,109-111`. Unsaved-changes prompt with i18n "Warning": `:168-169`.
- Quit-with-multiple-tabs confirmation uses a 3-button box (Quit / Close Current Tab / Cancel), custom KGuiItems with `application-exit` and `tab-close`: `dolphin/src/dolphinmainwindow.cpp:652-653`.

## 6. Empty states / feedback
- Empty view text variants: "Folder is empty", "No items matching the filter/search", "Trash is empty", "No recently used items", "No tags", "No shared folders found", "No storage found on this device", etc. (no icon, text only): `dolphin/src/views/dolphinview.cpp:3057-3091`. "Loading…" / "Loading canceled" reuse the same label: `:3023,3115`.
- Inline feedback via KMessageWidget (Warning/Error/Information) at Header position: `dolphin/src/dolphinviewcontainer.cpp:97-99,881,1242`. Disabled-action clicks surface their reason as a Warning message: `dolphin/src/dolphinmainwindow.cpp:204-206`. Root run warning text "Running Dolphin as root can be dangerous. Please be careful.": `dolphinviewcontainer.cpp:112`.
- Status bar texts: "Loading folder…", "Sorting…", "Searching…", "No items found.", summary "%1, %2 (%3)": `dolphinviewcontainer.cpp:241,244,810,830`, `views/dolphinview.cpp:799`.

## 7. Shortcuts (non-standard)
- Ctrl+1/2/3/4 view modes (`dolphin/src/views/dolphinviewactionhandler.cpp:810-843`; note the same variable reuse, 2=Compact); F12 preview (`:283`); Ctrl+0 zoom reset (`:265`); Alt+Return properties (`:167`); Ctrl+D duplicate (`:153`); Ctrl+Alt+C copy path (`:175`).
- F3 split, Shift+F3 pop out, Ctrl+Shift+F3 move to tabs, Ctrl+F3 focus other view, Shift+F5/F6 copy/move to other view, Ctrl+S stash (`dolphin/src/dolphinmainwindow.cpp:2066,2083,2075,1947,1928,1940,2087`).
- Panels: F9 Places, F7 Folders, F11 Information, F4 Terminal, Ctrl+P focus places, Shift+F4 open terminal: `:2553,2447,2403,2488,2612,2247`.
- F6 editable location, Ctrl+L / Alt+D replace location, Ctrl+I or / filter bar, Space = toggle selection mode, Ctrl+Shift+F search, Ctrl+Shift+T undo-close-tab, Backspace = back: `:2120,2131,1959,2015,2231,2161,2149`.

## 8. Settings layout
- Left list pages in order: Interface, View, Context Menu, Trash (conditional), User Feedback (conditional): `dolphin/src/settings/dolphinsettingsdialog.cpp:46,52,70,80,90`.
- Interface tabs: Folders & Tabs, Previews, Confirmations, Panels (QTabWidget inside page): `dolphin/src/settings/interface/interfacesettingspage.cpp:34-49`. Status/location bar options sit in these pages.
- View tabs: General, Content (display), Icons, Compact, Details, Columns (with icons description/view-list-icons/view-list-details/view-list-tree/view-file-columns): `dolphin/src/settings/viewmodes/viewsettingspage.cpp:31-58`.

## 9. Distinctive conventions
- Menubar off by default + hamburger; toolbar uses location bar as stretch element; panel toggles are dock widgets with F-key shortcuts; status bar is hand-built with 4px margins; view-mode state is per-folder (ViewProperties).
- Selection mode (Space) shows a bottom bar of actions instead of relying on modifier keys: `dolphin/src/selectionmode/`, `dolphin/src/dolphinmainwindow.cpp:2006-2015`.

## HIG vs practice
- HIG says prefer simple toolbars; Dolphin hides cut/copy/paste/zoom via `priority="0"` rather than omitting actions: `dolphin/src/dolphinui.rc:121-141`.
- Empty state is a plain QLabel at 50% opacity with no icon or action, not the HIG placeholder-with-icon pattern; it hand-emulates Kirigami.PlaceholderMessage: `dolphin/src/views/dolphinview.cpp:3034-3049`.
- Icon names for Compact/Icons views are swapped vs. semantic names (own TODO): `dolphin/src/views/dolphinviewactionhandler.cpp:822`.
- Settings uses sidebar list + inner QTabWidget (two-level nav) -- deeper than HIG single-level guidance: `dolphin/src/settings/interface/interfacesettingspage.cpp:34-49`.
