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
| KRunner runner (KF6) | System Settings `runner/systemsettingsrunner.cpp` @ `94379d5` | see "KRunner" below |
| KNewStuff | Dolphin service menus, Konsole, Kate snippets | see "KNewStuff" below |
| Service menus | Dolphin | docs `apps/dolphin/service-menus` |
| Plasma widgets, KWin effects | docs `docs/plasma/*` | out of scope here |
| Generators | Okular `okular_generators` namespace (`okular_part.json`) | document-format plugins |

## KRunner (KF6)

Class `KRunner::AbstractRunner` (`krunner/src/abstractrunner.h:50`): override
`match(KRunner::RunnerContext &)` (pure, `:97`, called from worker threads), `run(const RunnerContext&, const QueryMatch&)` (`:107`),
optionally `init()` (`:294`), `reloadConfiguration()` (`:133`), `mimeDataForMatch` (`:300`).
Build: `kcoreaddons_add_plugin(krunner_x SOURCES x.cpp INSTALL_NAMESPACE kf6/krunner)` linking `KF6::Runner`
(`systemsettings/runner/CMakeLists.txt:4`); factory `K_PLUGIN_CLASS_WITH_JSON(Cls, "x.json")`
(`systemsettingsrunner.cpp:28`); constructor `(QObject *parent, const KPluginMetaData &)`;
declare syntax with `addSyntax(u":q:"_s, i18n(...))` (`:33`); results are `KRunner::QueryMatch`
(`setText/Subtext/IconName/Id/Data/Relevance/CategoryRelevance/MatchCategory`, `:109-124`).
Metadata JSON: `KPlugin{Name,Description,Icon,License,Authors,EnabledByDefault,...}` plus
`X-Plasma-Runner-Unique-Results`, `X-Plasma-Runner-Weak-Results` (develop-kde-org
`docs/plasma/krunner/metadata.md`). **The develop.kde.org tutorial is KF5**
(`Plasma::AbstractRunner`, `kf5/krunner`, `find_package(KF5 ...)`: `docs/plasma/krunner/homefilesrunner/CMakeLists.txt`):
use the KF6 names above. Alternative with no C++: a D-Bus runner (`docs/plasma/krunner/metadata.md`, "DBus Runner Properties").

## KNewStuff

Widgets: `KNSWidgets::Button(text, "name.knsrc", parent)`, signal `dialogFinished(changedEntries)`; link
`KF6::NewStuffWidgets` (`dolphin/src/settings/contextmenu/contextmenusettingspage.cpp:68-70`, `dolphin/src/CMakeLists.txt:237`).
QML: `import org.kde.newstuff as NewStuff` with `NewStuff.Dialog` / `NewStuff.Button`
(`knewstuff/src/qtquick/qml/`, `src/tools/knewstuff-dialog/qml/dialog.qml:8-10`). Config file `name.knsrc`
installed to `${KDE_INSTALL_KNSRCDIR}` (`dolphin/src/CMakeLists.txt:639`), e.g.
`[KNewStuff3] ProvidersUrl=https://autoconfig.kde.org/ocs/providers.xml  Categories=...  TargetDir=...  Uncompress=archive|never
InstallationCommand=... UninstallCommand=...` (`dolphin/src/settings/contextmenu/servicemenu.knsrc`,
`konsole/data/konsole.knsrc`). Package name `find_package(KF6NewStuff)` (`kate/addons/snippets/CMakeLists.txt:1`).
Optional feature: guard with `QUIET`, as Kate does.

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
