# Audit: Elisa

> **App ID**: org.kde.elisa - **Lane**: Kirigami/QML + C++ (own models, MPRIS)
> **Source**: https://invent.kde.org/multimedia/elisa @ `f4f0b28` - **Audited**: 2026-12-14
> **Files**: 59 `.qml` / 0 `.ui` / 0 rc / 1 `.kcfg` / 1 metainfo

## Architecture

```
Kirigami.ApplicationWindow (src/qml/ElisaMainWindow.qml:23)  minimumWidth gridUnit*(mobile?17:34) (:209)
 +- HeaderBar (desktop, loader) | footer bar (mobile loader :130, :253)
 +- ContextView / ContentView / MediaPlayListView (playlist drawer, interactive on mobile :161)
 +- src/qml/mobile/ (separate mobile pages), shared/
 +- NativeGlobalMenu.qml, NativeTrayMenu.qml, PlatformIntegration.qml (desktop integration)
```

## Key patterns

### Separate mobile layout inside one app
- `ElisaMainWindow.qml:70,130,156,161,253,390` branch on `Kirigami.Settings.isMobile`; mobile files under `src/qml/mobile/`.

### Safe-area insets
- `ElisaMainWindow.qml:260-263` `mainWindow.SafeArea?.margins.*` only when mobile.

### Theming sub-regions
- `MediaPlayListView.qml:33-34,123-124` `Theme.colorSet: View/Window` + `inherit: false`; `DurationSlider.qml:79` tabular numbers via `Kirigami.Theme.defaultFont.features`.

### Settings
- `src/CMakeLists.txt:213` `kconfig_add_kcfg_files(elisaLib_SOURCES ../src/elisa_settings.kcfgc GENERATE_MOC)`; UI in `ConfigurationDialog.qml`/`SettingsForm.qml`.

### Media integration
- `src/mpris2/mpris2.cpp:35` MPRIS2 service; cover art via `KFileMetaData` (`mpris2/mediaplayer2player.cpp:22-25,435-448`); tag writing `filewriter.cpp:17-33` (KFileMetaData writers).

### Entry point
- `src/main.cpp:93` `setApplicationDomain("elisa")`, `:97` `KAboutData`.

## Findings

Own `Theme.qml` in `src/qml/` (not read: unverified whether it conflicts with `Kirigami.Theme`). Many own controls
(`ButtonWithToolTip.qml`, `FlatButtonWithToolTip.qml`, `LabelWithToolTip.qml`, `RatingStar.qml`):
HIG says prefer standard controls; they exist for tooltip/accessibility behavior (reason unverified).
