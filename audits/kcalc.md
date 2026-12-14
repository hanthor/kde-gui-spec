# Audit: KCalc

> **App ID**: org.kde.kcalc - **Lane**: Widgets/KXmlGui (single-class main window)
> **Source**: https://invent.kde.org/utilities/kcalc @ `cab4c71` - **Audited**: 2026-12-14
> **Files**: 0 `.qml` / 5 `.ui` / 1 rc / 1 `.kcfg` / 1 appdata (`org.kde.kcalc.appdata.xml`)

## Key patterns

### Minimal KXmlGui rc merged with standard menus
- `kcalcui.rc` (`version="22"`) only adds a `Settings` menu with mode actions (`mode_simple/science/statistics/numeral`), `show_history`, `show_constants`, `show_bitset`; everything else comes from `setupGUI` defaults + `KStandardAction` (`kcalc.cpp:170` quit, `:173` undo, `:224` preferences).

### KConfigDialog with Designer pages
- `kcalc.cpp:1700-1756` reuse via `KConfigDialog::showDialog("settings")`, pages `General`, `Fonts`, `Colors`, `Constants` added with icons and page titles; widget `kcfg_Precision` (`:1711`); `settingsChanged -> updateSettings` (`:1756`).

### Settings schema with computed defaults
- `kcalc.kcfg`: `<include>KColorScheme</include>`, `<default code="true">defaultColor</default>` where defaults derive from the active `KColorScheme`; `FollowSystemTheme` Bool default true. `kcalc_settings.kcfgc`: `ClassName=KCalcSettings, Singleton=true, Mutators=true, UseEnumTypes=true`. Config migration: `kcalcrc.upd` installed to `kconf_update` (`CMakeLists.txt:161`).

### Bootstrap order
- `kcalc.cpp:2948` `KIconTheme::initTheme()`, `:2968` domain, `:2970-3010` `KAboutData` incl. `addLicense(KAboutLicense::GPL_V3)` (`:2983`).

### CMake quality gates
- `CMakeLists.txt:16-27` KDEInstallDirs, KDECMakeSettings, KDEGitCommitHooks, KDEClangFormat, ECMDeprecationSettings, ECMAddTests; `:132-133` `ecm_install_icons`; `:158-160` desktop/appdata/kcfg install; `:172` `ki18n_install(po)`; optional DocTools (`:55,:174`).

## Findings

Appdata still uses the legacy `.appdata.xml` name and `<id>org.kde.kcalc.desktop</id>`
(`org.kde.kcalc.appdata.xml:3`). Flathub manifest (separate repo) sets `rename-icon: accessories-calculator`
matching the desktop file `Icon=accessories-calculator` (`org.kde.kcalc.desktop:78`).
