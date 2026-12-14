# Audit: Gwenview

> **App ID**: org.kde.gwenview - **Lane**: Widgets/KXmlGui
> **Source**: https://invent.kde.org/graphics/gwenview @ `ec8b5fd` - **Audited**: 2026-12-14
> **Files**: 0 `.qml` / 17 `.ui` / 2 rc / 2 `.kcfg` / 1 metainfo

## Architecture

```
app/MainWindow (mainwindow.cpp)  KXmlGuiWindow
 +- central splitter: SideBar (:185,:251) | contentWidget (QStackedWidget views :187,:261)
 +- FullScreenContent overlay (:188,:244)
 +- importer/ separate tool (own main.cpp, KConfigDialog)
 lib/ gwenviewconfig.kcfg
```
ASCII diagram of the layout is documented in-source at `mainwindow.cpp:157`.

## Key patterns

### Contextual sidebar with toggle
- `mToggleSideBarAction`/`mToggleOperationsSideBarAction` (`mainwindow.cpp:207-208`, `:478-479` `KToggleAction`): HIG "contextual tool views"; tabbed sidebar for contextual navigation.

### Full-screen state machine
- `KStandardAction::fullScreen` (`:421`), custom shortcuts appended (`:422-424`), explicit `leave_fullscreen` action with `view-restore` icon and `i18nc("@action", "Exit Full Screen")` (`:428-430`), saved `MainWindowState` before fullscreen (`:226`).

### Hamburger menu
- `mainwindow.cpp:553-556` `KStandardAction::hamburgerMenu(nullptr, nullptr, actionCollection)` + `setShowMenuBarAction` + `setMenuBar` (declared `:219`).

### Settings
- `app/configdialog.cpp:45` `KConfigDialog(parent, "Settings", GwenviewConfig::self())`; importer `importer/importerconfigdialog.cpp:62`. Two kcfg: `lib` (`CMakeLists.txt:273`) and `importer` (`:42`).

### Viewer (not editor) state policy
- Opens recent files via `KStandardAction::openRecent` (`:380`): matches HIG guidance to show recents in viewers instead of restoring state.

### Bootstrap
- `app/main.cpp:189` `initTheme`, `:209` domain.

## Findings

Share action uses `KToolBarPopupAction` (`:217`). UI forms are Designer `.ui` files (17). No Kirigami.
