# Audit: Okular

> **App ID**: org.kde.okular - **Lane**: Widgets/KXmlGui + KParts, plus a separate Kirigami mobile app
> **Source**: https://invent.kde.org/graphics/okular @ `518e5cc` - **Audited**: 2026-12-14
> **Files**: 17 `.qml` (mobile) / 6 `.ui` / 3 rc / 4 `.kcfg` / 16 metainfo (generators)

## Architecture

```
shell/   Shell : KParts::MainWindow (shell/shell.cpp:181)   hosts the part
part/    Okular::Part : KParts::ReadOnlyPart                the real UI (part.rc)
core/    document model, generators/ (format plugins, namespace okular_generators)
mobile/app/ui/   Kirigami.ApplicationWindow (Main.qml:16) for Plasma Mobile / Android
```

## Key patterns

### KParts split
- `part/part.cpp:188` `K_PLUGIN_FACTORY_WITH_JSON(OkularPartFactory, "okular_part.json", registerPlugin<Okular::Part>();)`; `okular_part.json` `KParts.PluginNamespace: okular_generators`; `part/part.rc` (`<gui name="okular_part" version="56">`) contributes menus; the Part can be embedded in other apps (e.g. Kontact).

### Standard actions in the shell
- `shell/shell.cpp:563-579` `open`, `openRecent`, `print`, `close`, `quit`, `showMenubar`; `:266` `setupGUI(Keys | ToolBar | Save)`.

### Settings
- `CMakeLists.txt:404,569` `kconfig_add_kcfg_files` for core and part; `conf/okular.kcfg:7` `<kcfgfile arg="true"/>` (config file chosen at construction); `conf/settings_mobile.kcfgc` separate mobile settings class.

### Mobile as a different shell, same core
- `mobile/app/ui/Main.qml:16` ApplicationWindow, `OkularDrawer.qml:14` `Kirigami.OverlayDrawer`, `WelcomeView.qml:24` gridUnit-sized layout, `Thumbnails.qml:16` header via `AbstractApplicationHeader`.

### Per-format metadata
- 16 metainfo files for generators (`generators/*`), each a separate AppStream component.

## Findings

Mobile QML still uses versioned imports (`import org.kde.kirigami 2.17 as Kirigami`, `Main.qml:12`;
`Thumbnails.qml:10`) and `Kirigami.AbstractApplicationHeader`: legacy style; new code uses
unversioned imports (`reference/anti-patterns.md`). Shell `KHamburgerMenu` use: not found by grep (unverified).
