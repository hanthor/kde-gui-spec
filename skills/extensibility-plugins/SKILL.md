---
name: kde-extensibility-plugins
description: Plugin and extension points in the KDE ecosystem - KPluginFactory, KCoreAddons plugins, Kate/KTextEditor plugins, KParts, KCMs, KRunner runners, KNewStuff. Use when making an app extensible or writing a plugin for an existing KDE app.
---

# Plugins

HIG (powerful-when-needed): the best KDE apps are modular; plugins let users self-satisfy;
KNewStuff fetches user-provided content from the KDE Store.

## Mechanisms (verified in source)

| Mechanism | Example | How |
|-----------|---------|-----|
| KTextEditor plugin | Kate `addons/search` | `kcoreaddons_add_plugin(name INSTALL_NAMESPACE "kf6/ktexteditor")` (`kate/addons/CMakeLists.txt:3`); class `KTextEditor::Plugin`; `K_PLUGIN_FACTORY_WITH_JSON(Factory, "x.json", registerPlugin<MyPlugin>();)` (`SearchPlugin.cpp:163`); `createView(KTextEditor::MainWindow*)` (`:179`); adds tool views and an `ui.rc` merged into the host (`addons/search/ui.rc`, `<gui name=".." library="..">`); metadata JSON `katesearch.json` (`KPlugin.Description`, ...) |
| KParts | Okular part | `K_PLUGIN_FACTORY_WITH_JSON(OkularPartFactory, "okular_part.json", registerPlugin<Okular::Part>();)` (`okular/part/part.cpp:188`) + `part.rc`; shell hosts it (`shell/shell.cpp:181`, `KParts::MainWindow`) |
| QML KCM | `components/kcm-module.md` | `kcmutils_add_qml_kcm`, `K_PLUGIN_CLASS_WITH_JSON` |
| Widgets KCM | Dolphin `settings/kcm/kcmdolphingeneral.cpp` | `KCModule` (legacy, not for plasma-settings) |
| KRunner runner | System Settings `runner/systemsettingsrunner.cpp` | `KRunner::AbstractRunner`, `match(RunnerContext&)` |
| Service menus | Dolphin | docs `apps/dolphin/service-menus` |
| Plasma widgets, KWin effects | docs `docs/plasma/*` | out of scope here |
| Generators | Okular `okular_generators` namespace (`okular_part.json`) | document-format plugins |

## Steps for a host app

1. Define a small plugin interface (QObject with `createView`/`initialize`).
2. Discover with `KPluginMetaData::findPlugins("myapp/plugins")`; load with
   `KPluginFactory::instantiatePlugin<T>(metaData)` (API names: standard KCoreAddons, not
   re-verified here).
3. Let plugins contribute actions via XMLGUI (`KXMLGUIClient`) so shortcuts and toolbars
   customize automatically.
4. Give users a plugin configuration page (Kate: `kateconfigplugindialogpage.cpp`).
5. Settings of plugins use KConfigXT too (`skills/settings-kconfig`).

## Rules

Plugins follow all HIG rules (icons, text, i18n with their own translation domain
`translationDomain="katesearch"` in the rc). Keep plugin IDs stable; namespacing folder
decides discoverability.
