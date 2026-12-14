---
name: component-kcm-module
description: QML KCM (System Settings module) using KQuickConfigModule, kcmutils_add_qml_kcm and SimpleKCM. Read when adding a page to System Settings or a plugin-style settings module.
---

# QML KCM (verified against develop.kde.org docs sources, `docs/features/kcm`)

Layout: `CMakeLists.txt`, `src/{CMakeLists.txt,timesettings.{h,cpp},kcm_time.json,ui/main.qml}`.

```cmake
# src/CMakeLists.txt
kcmutils_add_qml_kcm(kcm_time)
target_sources(kcm_time PRIVATE timesettings.cpp timesettings.h)
target_link_libraries(kcm_time PRIVATE Qt::Quick KF6::CoreAddons KF6::KCMUtils KF6::I18n)
# root: find_package(KF6 REQUIRED COMPONENTS Config CoreAddons KCMUtils I18n)
```
```cpp
#include <KQuickConfigModule>
class TimeSettings : public KQuickConfigModule { Q_OBJECT public:
    TimeSettings(QObject *parent, const KPluginMetaData &data); };
K_PLUGIN_CLASS_WITH_JSON(TimeSettings, "kcm_time.json")
TimeSettings::TimeSettings(QObject *parent, const KPluginMetaData &data)
    : KQuickConfigModule(parent, data) { setButtons(Help | Apply | Default); }
```
```qml
import org.kde.kcmutils as KCMUtils
KCMUtils.SimpleKCM { QQC2.Label { text: i18n("Time settings example") } }
```
`kcm_time.json` keys: `KPlugin.Name`, `Description`, `Icon`, `FormFactors`
(`desktop`, `handset`, `tablet`, `mediacenter`), `X-KDE-Keywords`,
`X-KDE-System-Settings-Parent-Category`.

Root choices: `SimpleKCM`, `ScrollViewKCM` (lists), `GridViewKCM` (grids);
sub-pages with `kcm.push("Other.qml")` / `kcm.pop()`.
Test: `kcmshell6 kcm_time`; list: `kcmshell6 --list`.
With KConfigXT derive from `KQuickManagedConfigModule` (renamed from
`KQuickAddons::ManagedConfigModule` in KF6: docs `configuration/porting_kf6.md:25`;
the `kconfig_xt` page still shows the old name). Generate the config with
`PARENT_IN_CONSTRUCTOR MUTATORS GENERATE_PROPERTIES` and expose it as a constant
`Q_PROPERTY`. Load instances with `KQuickModuleLoader` (porting page).
New KCMs must be QML; Widgets KCMs cannot load in plasma-settings (docs).
System Settings itself loads KCMs with `KCModuleLoader::loadModule`
(`systemsettings/app/ModuleView.cpp:287`).
