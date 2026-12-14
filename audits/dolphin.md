# Audit: Dolphin

> **App ID**: org.kde.dolphin - **Lane**: Widgets/KXmlGui
> **Source**: https://invent.kde.org/system/dolphin @ `6d41ba7` - **Audited**: 2026-12-14
> **Files**: 0 `.qml` / 0 `.ui` / 3 rc / 13 `.kcfg` / 1 metainfo (`src/org.kde.dolphin.appdata.xml`)

## Architecture

```
DolphinMainWindow : KXmlGuiWindow (src/dolphinmainwindow.cpp)
 +- menubar + toolbar from dolphinui.rc (+ dolphinuiforphones.rc)
 +- KHamburgerMenu bound to the menubar (:248-254) and to context menus (dolphincontextmenu.cpp:71)
 +- tabs / split views, dock panels: places (KFilePlacesView-derived), information, folders
 +- settings: KPageDialog (settings/dolphinsettingsdialog.cpp:33) + KCModules (settings/kcm/)
```

## Key patterns

### Hamburger + hideable menubar
- `dolphinmainwindow.cpp:248-254` `KHamburgerMenu` from `KStandardAction::HamburgerMenu`; `setMenuBar`, `setShowMenuBarAction`, `hideActionsOf(toolBar())`, legacy-config migration `GeneralSettings::version() < 201`; `dolphinui.rc:119` places `hamburger_menu`.

### Phone UI via alternative rc
- `:219-220` `KRuntimePlatform::runtimePlatform().contains("phone")` -> `setupGUI(Save | Create | ToolBar, "dolphinuiforphones.rc")`.

### Many small KConfigXT files, one per concern
- 13 `.kcfg` (general, view modes, contextmenu, versioncontrol, panels, search): `settings/dolphin_generalsettings.kcfg:10` `<kcfgfile name="dolphinrc"/>`; per-file `.upd` and scripts for migrations (`settings/*.upd`, `dolphin_replace_view_mode_with_view_settings_in_toolbar.py`).

### Settings dialog + KCModules shared with System Settings
- `KPageDialog` (`dolphinsettingsdialog.cpp:33`), `KCModule` pages (`settings/kcm/kcmdolphingeneral.cpp:25`, `kcmdolphinnavigation.cpp:19`, `kcmdolphinviewmodes.cpp:24`).

### Config watching and session state
- `KConfigWatcher` for service menu changes (`dolphinmainwindow.cpp:272`); `saveProperties/readProperties` (`:824,:829`); `KSharedConfig::openConfig()->group("MainWindow")` (`:1348`).

### Main bootstrap
- `src/main.cpp:113` `KIconTheme::initTheme()`, `:133` domain, `:135-171` `KAboutData`, `:172` `KCrash::initialize()`, `:174-187` CLI (`--select --split --new-window --daemon --sudo`), `KDBusService` included `:27`; `xi18ndc` for rich help text `:100`.

## Findings

Reference for "medium app with menubar plus hamburger". Extensibility: service menus (docs `apps/dolphin/service-menus`), version-control plugins (`DolphinVcsConfig.cmake.in`).
