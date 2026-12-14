---
name: kde-packaging-cmake
description: CMake + Extra CMake Modules project structure, install dirs, desktop file, metainfo, icons, translations, tests, and KDE Craft/kde-builder for building KDE apps on Linux, Windows, Android and macOS. Use when writing CMakeLists.txt, installing app resources, or building for non-Linux targets.
---

# CMake, ECM, Craft

## Canonical top-level CMakeLists (KCalc `kcalc/CMakeLists.txt`, Dolphin, tutorials)

```cmake
cmake_minimum_required(VERSION 3.20)
project(myapp VERSION 1.0)
find_package(ECM 6.0.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)                          # KDE_INSTALL_* variables
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(FeatureSummary)
find_package(Qt6 REQUIRED COMPONENTS Core Quick QuickControls2 Widgets)
find_package(KF6 REQUIRED COMPONENTS Kirigami I18n CoreAddons Config IconThemes)
find_package(KF6KirigamiAddons REQUIRED)         # if used; runtime QML dependency too
include(ECMFindQmlModule)
ecm_find_qmlmodule(org.kde.kirigami REQUIRED)    # fail early at configure time
add_subdirectory(src)
install(PROGRAMS org.kde.myapp.desktop DESTINATION ${KDE_INSTALL_APPDIR})
install(FILES org.kde.myapp.metainfo.xml DESTINATION ${KDE_INSTALL_METAINFODIR})
ecm_install_icons(ICONS icons/sc-apps-org.kde.myapp.svg DESTINATION ${KDE_INSTALL_ICONDIR})
ki18n_install(po)
feature_summary(WHAT ALL INCLUDE_QUIET_PACKAGES FATAL_ON_MISSING_REQUIRED_PACKAGES)
```
`KF6KirigamiAddons` as a find_package name: matches kirigami-addons' project name; the
exact package name is **unverified** (check `KF6KirigamiAddonsConfig.cmake`).
The qml module helpers: `ecm_add_qml_module(target URI org.example.myapp)` +
`ecm_target_qml_sources(target SOURCES Main.qml ...)`; load with
`engine.loadFromModule("org.example.myapp", "Main")`. Do not use `qrc:` URLs.

## Install variables used by real apps

`KDE_INSTALL_APPDIR` (desktop), `KDE_INSTALL_METAINFODIR`, `KDE_INSTALL_ICONDIR`,
`KDE_INSTALL_KCFGDIR` (kcfg), `KDE_INSTALL_KXMLGUIDIR` (rc), `KDE_INSTALL_DATADIR/kconf_update`,
`KDE_INSTALL_TARGETS_DEFAULT_ARGS`, `KDE_INSTALL_BINDIR`. KDE apps use reverse-DNS IDs and
install `org.kde.<app>.desktop`.

## Quality gates in KDE projects

`KDEClangFormat`, `KDEGitCommitHooks`, `ECMAddTests` + Qt Test, `ECMDeprecationSettings`
(KCalc includes all four), REUSE-compliant SPDX headers (`REUSE.toml` in Dolphin).
KDE CI templates and Gitlab job config are in the `ci-utilities` repo; not summarized
here (unverified).

## Building

| Goal | Tool |
|------|------|
| Develop against git master of KDE | `kde-builder` (docs `getting-started/building/kde-builder`) |
| Distro packages are recent enough | distro `-dev` packages + `cmake -B build --install-prefix ~/.local` |
| Old distro | distrobox (docs `building/containers/distrobox`) |
| Windows/macOS/Android/AppImage | **KDE Craft** (`craft kirigami kcoreaddons ki18n breeze kiconthemes qqc2-desktop-style`; Windows setup via `install_craft.ps1`; docs `building/craft`, `packaging/android`, `packaging/windows`) |
| Linux sandbox package | Flatpak (`skills/flatpak-flathub`) |

Craft on Linux is intended for AppImages/packaging only (docs). On Windows and Android the
app must set Breeze style and icon theme itself (docs `advanced-maincpp`; Itinerary
`main.cpp:199-210`).

## Verify

```bash
desktop-file-validate org.kde.myapp.desktop
appstreamcli validate --pedantic org.kde.myapp.metainfo.xml
cmake -B build && cmake --build build && ctest --test-dir build
QT_QUICK_CONTROLS_MOBILE=1 ./build/bin/myapp
```
