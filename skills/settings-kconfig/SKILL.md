---
name: kde-settings-kconfig
description: Persist app settings and window state with KConfig/KConfigXT (.kcfg + .kcfgc), generated C++ classes, QML bindings, kconf_update. Use when adding, migrating, or auditing settings storage in a KDE app (replaces QSettings/JSON).
---

# Settings with KConfigXT

Single source of truth: a `.kcfg` XML schema generates a C++ class; the file lives at
`~/.config/<kcfgfile>`. Source: docs `features/configuration/kconfig_xt.md`; examples
KCalc, Dolphin (13 kcfgs), NeoChat.

## 1. Schema

```xml
<kcfg xmlns="http://www.kde.org/standards/kcfg/1.0" ...>
  <kcfgfile name="myapprc"/>
  <group name="General">
    <entry name="Width" type="Int"><label>Width of the main window.</label><default>600</default></entry>
    <entry name="Platform" type="Enum"><choices><choice name="Linux"/><choice name="Windows"/></choices><default>0</default></entry>
    <entry name="ForeColor" type="Color"><default code="true">defaultColor</default></entry>
  </group>
</kcfg>
```
Types (docs): String, Url, StringList, Font, Rect, Size, Color, Point, Int, UInt,
Bool, Double, DateTime, Int64, UInt64, Password; special: Path, Enum, IntList,
PathList. Enums are stored as strings, so adding values stays compatible. Use
`<min>/<max>`, `<emit>`, `<label>` (+ `SetUserTexts=true`), `<default code="true">`
for computed defaults (not persisted unless changed).
Keep config key names stable: they are user data.

## 2. Code generation (CMake)

```cmake
# modern (NeoChat src/app/CMakeLists.txt:237)
kconfig_target_kcfg_file(myapp FILE myapp.kcfg CLASS_NAME MyConfig
    MUTATORS GENERATE_PROPERTIES DEFAULT_VALUE_GETTERS SINGLETON QML_REGISTRATION)
# legacy kcfgc file (KCalc: ClassName=KCalcSettings, Singleton=true, Mutators=true)
kconfig_add_kcfg_files(myapp myapp_settings.kcfgc)
install(FILES myapp.kcfg DESTINATION ${KDE_INSTALL_KCFGDIR})
```
Keywords seen in real apps: `MUTATORS`, `GENERATE_PROPERTIES`, `GENERATE_MOC`,
`DEFAULT_VALUE_GETTERS`, `SINGLETON`, `PARENT_IN_CONSTRUCTOR`, `QML_REGISTRATION`.

## 3. Use

```cpp
auto config = MyConfig::self();  if (config->width() != 720) config->setWidth(720); config->save();
```
```qml
// QML_REGISTRATION or qmlRegisterSingletonInstance(...,"Config", config)
width: Config.width
onWidthChanged: Config.width = applicationWindow().width   // plus Config.save()
```
Widgets: `KConfigDialog` binds `kcfg_<Entry>` widgets (`components/kconfigdialog.md`).
KCMs: use a non-singleton instance with `PARENT_IN_CONSTRUCTOR` (`components/kcm-module.md`).
React to external changes with `KConfigWatcher` (Dolphin `dolphinmainwindow.cpp:272`).

## 4. Migrating keys

Ship a `kconf_update` `.upd` (+ script) installed to `${KDE_INSTALL_DATADIR}/kconf_update`
(KCalc `kcalcrc.upd`; Dolphin `*.upd`). Details of the update-file format:
`features/configuration/updating_kconfig_files.md` (not summarized here).

## 5. Window state

Prefer the framework: `KXmlGuiWindow::setAutoSaveSettings`, `KWindowConfig::saveWindowSize` /
`restoreWindowSize` (Kate `katemainwindow.cpp:162`). In QML apps store width/height/
last view as entries and bind them. HIG: remember size always; remember open files only
for project/document apps, show recent files (`KRecentDocument`) in viewers.

## Anti-patterns

`QSettings` with ad-hoc keys, JSON settings (Kate keeps some in `jsonsettings.cpp`
for plugin-specific data: acceptable only where structure demands it), settings that
need a restart, "Enable feature X" switches as the main settings content (HIG).
