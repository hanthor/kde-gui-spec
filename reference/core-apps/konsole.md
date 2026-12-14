# Core app: Konsole

> App ID: org.kde.konsole (desktop Icon=utilities-terminal, `konsole/desktop/org.kde.konsole.desktop:5`). Lane: Widgets/KXmlGui (KXmlGuiWindow + QTabWidget + QSplitter).
> Source: https://invent.kde.org/utilities/konsole @ d3cc8ff (clone `konsole`). Extracted 2026-12-14.

## 1. Window
- Class `MainWindow : KXmlGuiWindow`; `setupGUI(ToolBar | Keys | Save | Create, "konsoleui.rc")` (`konsole/src/MainWindow.cpp:153-156`). `setAutoSaveSettings()` persists toolbar/menu state and geometry (`MainWindow.cpp:1144`).
- Default size is NOT a fixed window size: on first show (or when remember-size is off / no saved geometry) it calls `resize(sizeHint())` after clearing WindowMaximized (`MainWindow.cpp:1285-1299`). The size comes from the terminal profile: `TerminalColumns` default 110, `TerminalRows` default 28 (`konsole/src/profile/Profile.cpp:84-85`) i.e. 110x28 character cells, plus chrome. No explicit setMinimumSize found in MainWindow.cpp (grep, none).
- Menubar is OFF by default: shipped `konsole/data/konsolerc:1-2` has `[MainWindow] MenuBar=Disabled`. A `KStandardAction::hamburgerMenu` is created and bound to the menubar + the "show-menubar" action (`MainWindow.cpp:159-162`); `updateHamburgerMenu` builds the menu (`MainWindow.cpp:532`). Show-menubar shortcut Ctrl+Shift+M (`MainWindow.cpp:470`).
- Main toolbar (`mainToolBar`, index 0): only `new-tab`, `split-view` (`konsole/desktop/konsoleui.rc:60-65`). Whether it is shown by default: unverified.
- Frameless option: `Qt::FramelessWindowHint` toggled (`MainWindow.cpp:1224`).

## 2. Layout
- Central widget = ViewManager's widget (`MainWindow.cpp:140`): a `ViewSplitter` containing `TabbedViewContainer` (QTabWidget) containing nested splitters of `TerminalDisplay`.
- No sidebars, no dock widgets, no status bar (none created; grep of MainWindow.cpp for statusBar returns nothing).
- ViewSplitter margins 0, spacing 0 (`konsole/src/widgets/ViewSplitter.cpp:61-62`). Handle width by setting: Large 10, Medium 5, Small 1 px (`ViewSplitter.cpp:70-78`).
- Tab container: `setDocumentMode(true)`, `setMovable(true)`, `setChangeCurrentOnDrag(true)` (`konsole/src/widgets/ViewContainer.cpp:80-82`); corner-widget layout margins 0 / spacing 0 (`ViewContainer.cpp:280-281`); close buttons via `tabBar()->setTabsClosable` per setting (`ViewContainer.cpp:298`); tab bar auto-hides when only one tab (`ShowTabBarWhenNeeded`, `ViewContainer.cpp:264`, default `konsole/src/settings/konsole.kcfg:126`); tab title elide = ElideLeft (`konsole/src/widgets/DetachableTabBar.cpp:30`).
- Terminal margin: profile `TerminalMargin` default 1 px (`Profile.cpp:86`); content rect inset by `_margin` (`konsole/src/terminalDisplay/TerminalDisplay.cpp:1214-1218`).
- Per-split header bar (TerminalHeaderBar): margins 0, spacing 0, icon labels fixed 20x20, status pixmaps 16x16 (`konsole/src/widgets/TerminalHeaderBar.cpp:35-36,42,53,59-63`).
- Search bar (IncrementalSearchBar): layout margins 4,4,4,4, spacing 0 (`konsole/src/widgets/IncrementalSearchBar.cpp:168-169`).
- Resize hint popup: QLabel centered, stylesheet `palette(window)`, 1px `palette(dark)` border (`TerminalDisplay.cpp:718-720`).
- Tab activity badge: layout margins (8,0,6,0), spacing 6, color swatch 10x10 (`ViewContainer.cpp:912-915`).

## 3. Typography
- Terminal font = `QFontDatabase::FixedFont` system fixed font by default (`Profile.cpp:293`); line spacing 0 (`Profile.cpp:101`). Everything else is stock Qt widget fonts; no custom heading/dim styles found.
- Default tab title formats: local `%d : %n`, remote `(%u) %H` (`Profile.cpp:73-75`).

## 4. Icons (all checked against icons-breeze.txt)
- tab-new (New Tab menu `MainWindow.cpp:433`, tab-bar corner button `ViewContainer.cpp:85`, header "move to new tab" `TerminalHeaderBar.cpp:89`); tab-duplicate (clone tab, `MainWindow.cpp:442`); window-new (`:449`); window-close (`:456`); tab-close (`ViewContainer.cpp:95,144`, `TerminalHeaderBar.cpp:100`); tab-detach (`ViewManager.cpp:227,239`; `ViewContainer.cpp:133`).
- view-split-left-right / view-split-top-bottom (`ViewManager.cpp:125-201`); `view-split-auto` (`ViewManager.cpp:147,173`) is MISSING from icons-breeze.txt (flag).
- view-fullscreen (`ViewManager.cpp:321,330`; also reused as fake "expand" in header `TerminalHeaderBar.cpp:77`, commented "VDG input?").
- Settings menu: preferences-desktop-color (colour scheme, `MainWindow.cpp:490`), settings-configure with `configure` fallback (`:504`). Hamburger submenus: visibility, bookmarks, plugins, configure (`:572-590`).
- Header/tab status: object-locked (read-only), irc-voice (copy input), system-suspend (silence), dialog-information (activity), notifications (bell) (`TerminalHeaderBar.cpp:59-63`, `ViewContainer.cpp:781-796`).
- Search tabs: quickopen (`ViewContainer.cpp:90`). Rename: edit-rename (`:139`). Search bar: format-text-superscript (case), configure, dialog-close, go-top/go-bottom/go-up/go-down (`IncrementalSearchBar.cpp:99-193`).
- Profile favourite overlay emblem-favorite (`MainWindow.cpp:667`). Settings page icons: utilities-terminal, preferences-desktop-theme, memory, preferences-tabs, folder-temp, image-jpeg (`MainWindow.cpp:1087-1115`). All present except view-split-auto.

## 5. Menus & dialogs
- Menubar order (merged): File, Edit, View, Bookmarks(action "bookmark"), Settings, Plugins, Help (`konsole/desktop/konsoleui.rc:5-59`).
- File: new-window, new-tab, clone-tab | session ops (save-as, autosave, stop-autosave | print | open-browser, close-session) | close-window (`konsoleui.rc:6-15`, `konsole/desktop/sessionui.rc:6-14`).
- Edit: copy, paste | select-all, select-mode | copy-input-to, send-signal, rename-session, zmodem-upload | find, find-next, find-prev (`sessionui.rc:16-30`).
- View: Split View submenu (left-right, top-bottom, next-tab variants, close-active/other, expand/shrink, maximize, equal-size) | detach-tab, detach-view, save-layout, load-layout (`konsoleui.rc:19-39`).
- Settings: manage-profiles, show-menubar, colour-scheme menu | full-screen | configure-shortcuts, configure-notifications, configure-settings (`konsoleui.rc:41-52`).
- Terminal context menu `session-popup-menu` order: copy variants (4), paste, web-search, open-browser | Split View submenu | set-encoding, clear-history, adjust-history | read-only, allow-mouse-tracking | switch-profile, edit-current-profile (`sessionui.rc:55-80`).
- Tab context menu: Detach Tab, Configure or Rename Tab..., Close Tab (`ViewContainer.cpp:133-144`).
- Close confirmation: `KMessageBox::warningTwoActionsCancel`, title "Confirm Close", buttons "Close &Window" (window-close) / "Close Current &Tab" (tab-close) / Cancel (`MainWindow.cpp:911-922`).

## 6. Empty states / feedback
- No placeholder messages (QWidgets app). Feedback: tooltips ("Open a new tab", "Search Tabs", "Close this tab", `ViewContainer.cpp:86,91,96`), terminal-size hint popup (`TerminalDisplay.cpp:713`), tab badges/icons for activity/silence/bell, KNotification events configured via "configure-notifications" (`konsoleui.rc:50`).

## 7. Shortcuts
- Deliberately NOT Ctrl+letter: `ACCEL = Ctrl+Shift` on non-macOS so terminal apps keep plain Ctrl (`konsole/src/Shortcut_p.h:17-26`). New Tab Ctrl+Shift+T, New Window Ctrl+Shift+N, Quit Ctrl+Shift+Q, Show Menubar Ctrl+Shift+M, Settings Ctrl+Shift+F10, Fullscreen F11 (`MainWindow.cpp:434-510`); Detach tab Ctrl+Shift+H, Next/prev view Ctrl+Shift+]/[ (`ViewManager.cpp:213-235`); Split left-right Ctrl+( , top-bottom Ctrl+) (`ViewManager.cpp:135,142`); Expand/shrink view Ctrl+Shift+Arrows (`:264-282`); Move tab Ctrl+Alt+Arrows (`:339-353`). `correctStandardShortcuts()` replaces standard ones (`MainWindow.cpp:166`).

## 8. Settings layout
- `ConfigurationDialog : KPageDialog`, `setFaceType(List)`, buttons RestoreDefaults|Ok|Apply|Cancel (`konsole/src/settings/ConfigurationDialog.cpp:33-35`). Pages in order: General, Profiles, Memory, Tab Bar / Splitters, Temporary Files, Thumbnails (`MainWindow.cpp:1085-1117`).
- Profile editor (`EditProfileDialog`, also List face, `konsole/src/widgets/EditProfileDialog.cpp:74`): General, Tabs, Appearance, Scrolling, Keyboard, Mouse, Advanced (`:100-193`).

## 9. Distinctive conventions
- Hamburger replaces menubar by default but the full KXmlGui menubar remains toggleable.
- Chrome is zero-margin/zero-spacing so terminal content hits edges; only 1px terminal margin.
- Per-pane header bar with 16px status icons plus close/expand/new-tab buttons.
- Per-profile window geometry: size derived from 110x28 cells rather than pixels.

## HIG vs practice
- Ctrl+Shift instead of Ctrl for New Tab/Window/Quit/Copy etc. (`Shortcut_p.h:17-26`); HIG says use standard shortcuts (see reference/hig/getting-input.md; not re-verified).
- Uses a made-up icon for "expand" (`TerminalHeaderBar.cpp:77` comment "fake 'expand' icon") and a non-existent theme icon `view-split-auto`.
- Hard-coded stylesheet and literal pixel sizes (20, 16, 10, 8/6) rather than style metrics (`TerminalDisplay.cpp:720`, `TerminalHeaderBar.cpp:42`, `ViewContainer.cpp:912-915`).
- Menubar hidden by default with hamburger (`konsole/data/konsolerc:2`), consistent with HIG for simple-by-default but unusual for a power tool.
- Close-confirmation dialog uses three custom-labelled buttons (Close Window / Close Current Tab / Cancel) rather than a plain Yes/No.
