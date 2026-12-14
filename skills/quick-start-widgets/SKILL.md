---
name: kde-quick-start-widgets
description: Scaffold a QtWidgets + KXmlGui KDE app (KXmlGuiWindow, rc file, standard actions, KConfigXT settings, KAboutData). Use when starting or extending a traditional desktop-style KDE app (large menus, dock panels, document windows).
---

# Quick start: Widgets / KXmlGui

Choose Widgets over Kirigami when the UI is dense and desktop-only (docks, many
menus, plugin hosts: Kate, Okular, Dolphin, KCalc, Gwenview). New apps with
phone/tablet ambitions: use `skills/quick-start-kirigami`.

## Files

```
myapp/ CMakeLists.txt  src/{CMakeLists.txt,main.cpp,mainwindow.{h,cpp},myappui.rc,
       myapp.kcfg,myapp_settings.kcfgc,org.kde.myapp.desktop,org.kde.myapp.metainfo.xml}
```

## Steps

1. `main.cpp` preamble (`components/kaboutdata.md`): `KIconTheme::initTheme()` ->
   `QApplication` -> `KLocalizedString::setApplicationDomain` -> `KAboutData` ->
   command-line parser -> `MainWindow`.
2. `MainWindow : KXmlGuiWindow`; actions into `actionCollection()`; standard ones via
   `KStandardAction` (`components/kstandardaction.md`); call `setupGUI(Default, "myappui.rc")`
   (`components/kxmlgui-window.md`). Install the rc to `${KDE_INSTALL_KXMLGUIDIR}/myapp`.
3. Settings: `.kcfg` + `.kcfgc`, `KConfigDialog` (`components/kconfigdialog.md`,
   `skills/settings-kconfig`).
4. Menus: small app = toolbar only; medium = `KHamburgerMenu`; large = menubar +
   hamburger (`components/khamburgermenu.md`).
5. Remember window size (HIG): `setAutoSaveSettings()` in the window; `setupGUI(... | Save)`
   as Dolphin does.
6. Package: CMake + desktop + metainfo (`skills/packaging-cmake`).

## CMake core (verified in official `kxmlgui` tutorial, using_actions/CMakeLists.txt)

```cmake
find_package(ECM 6.0.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
find_package(Qt6 CONFIG REQUIRED COMPONENTS Core Widgets)
find_package(KF6 REQUIRED COMPONENTS CoreAddons I18n XmlGui ConfigWidgets TextWidgets)
```
(Component list beyond the tutorial's: `ConfigWidgets`, `TextWidgets`: confirm
against your includes.)

## Verify

`desktop-file-validate`, `appstreamcli validate`, run, edit toolbars via
Settings > Configure Toolbars (provided by `setupGUI(Default)`), `scripts/lint-app.sh`.
