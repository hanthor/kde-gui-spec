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
`find_package(KF6KirigamiAddons REQUIRED)` is the exact package name: kirigami-addons
installs `KF6KirigamiAddonsConfig.cmake` + `KirigamiAddonsTargets.cmake` + `KirigamiAddonsMacros.cmake`
(`kirigami-addons/CMakeLists.txt:51-86` @ `0d999cd`, v1.16.2); its own app template does
`find_package(KF6KirigamiAddons ${KIRIGAMI_ADDONS_MIN_VERSION} REQUIRED)` then
`ecm_find_qmlmodule(org.kde.kirigamiaddons.formcard)` and `...actions`
(`templates/kirigamiaddons6/CMakeLists.txt:47-54`). C++ targets: `KirigamiAddonsActions`
(StatefulApp helpers, `src/actions/CMakeLists.txt:137`), `KirigamiAddonsStatefulApp`.
FormCard has no C++ target: it is QML-only, found with `ecm_find_qmlmodule`.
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
CI: `.gitlab-ci.yml` includes templates from `sysadmin/ci-utilities`
(`include: - project: sysadmin/ci-utilities  file: [/gitlab-templates/linux-qt6.yml, linux-qt6-next.yml,
freebsd-qt6.yml, windows-qt6.yml, flatpak.yml, snap-snapcraft-lxd.yml, craft-windows-x86-64-qt6.yml,
clang-format.yml, xml-lint.yml, yaml-lint.yml]`, KCalc `.gitlab-ci.yml:1-15` @ `cab4c71`; the
template directory also has `reuse-lint.yml`, `qml-lint.yml`, `cppcheck.yml`, `po-lint.yml`,
`android-qt6.yml`, `craft-android-qt6-apks.yml`, `craft-macos-*-qt6.yml`, `craft-appimage-qt6.yml`
at `ci-utilities@ad76258`). `.kde-ci.yml` declares dependencies by repo path with
`'@latest-kf6'`: `Dependencies: - 'on': ['@all']  'require': {'frameworks/extra-cmake-modules': '@latest-kf6', ...}`,
`RuntimeDependencies`, and `Options: require-passing-tests-on: ['Linux','FreeBSD','Windows']`
(`kcalc/.kde-ci.yml`). Defaults for `.kde-ci.yml`: `ci-utilities/config/global.yml`.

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
