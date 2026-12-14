---
name: kde-language-quickstart
description: Exact project files for a Kirigami hello-world in C++/QML, Python (PySide6) and Rust (cxx-qt), taken from the official develop.kde.org tutorials. Use when you need build files for a given language lane.
---

# Language lanes (source: develop-kde-org @ 6f91a71, getting-started/kirigami/setup-*)

All three: window class = `Kirigami.ApplicationWindow`, style forced to
`org.kde.desktop` unless `QT_QUICK_CONTROLS_STYLE` is set, desktop file name set so
Wayland shows the icon. Desktop file `Icon=kde` and `Categories=Utility` in tutorials:
replace with your own. **None of these were built on the authoring machine** (no
KF6 dev packages installed); sources are copied from the official tutorials.

## C++ (CMake + ECM)

`CMakeLists.txt`: ECM >= 6.0 with `KDEInstallDirs`, `KDECMakeSettings`,
`KDECompilerSettings NO_POLICY_SCOPE`, `ECMFindQmlModule`, `ECMQmlModule`;
`find_package(Qt6 REQUIRED COMPONENTS Core Quick Test Gui QuickControls2 Widgets)`;
`find_package(KF6 REQUIRED COMPONENTS Kirigami I18n CoreAddons QQC2DesktopStyle IconThemes)`;
`ecm_find_qmlmodule(org.kde.kirigami REQUIRED)`; `add_subdirectory(src)`;
`install(PROGRAMS org.kde.tutorial.desktop DESTINATION ${KDE_INSTALL_APPDIR})`.

`src/CMakeLists.txt`:
```cmake
add_executable(kirigami-hello)
ecm_add_qml_module(kirigami-hello URI org.kde.tutorial)
target_sources(kirigami-hello PRIVATE main.cpp)
ecm_target_qml_sources(kirigami-hello SOURCES Main.qml)
target_link_libraries(kirigami-hello PRIVATE Qt6::Quick Qt6::Qml Qt6::Gui Qt6::QuickControls2
    Qt6::Widgets KF6::I18n KF6::I18nQml KF6::CoreAddons KF6::IconThemes)
install(TARGETS kirigami-hello ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
```
`main.cpp` core: `KIconTheme::initTheme(); QApplication app(...);
KLocalizedString::setApplicationDomain("tutorial"); QApplication::setDesktopFileName("org.kde.tutorial");
QApplication::setStyle("breeze"); if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
QQuickStyle::setStyle("org.kde.desktop"); QQmlApplicationEngine engine;
KLocalization::setupLocalizedContext(&engine); engine.loadFromModule("org.kde.tutorial", "Main");`
Build: `cmake -B build/ --install-prefix ~/.local && cmake --build build/ && cmake --install build/`.
Deps (Debian/Ubuntu names from the tutorial): `build-essential cmake
extra-cmake-modules libkirigami-dev libkf6i18n-dev libkf6coreaddons-dev
libkf6iconthemes-dev qt6-base-dev qt6-declarative-dev libkf6qqc2desktopstyle-dev`.

## Python (PySide6 + setuptools)

Layout: `pyproject.toml`, `MANIFEST.in` (`include src/qml/*.qml`),
`org.kde.kirigami_python.desktop`, `src/{__init__.py,__main__.py,app.py,qml/Main.qml}`.
`pyproject.toml`: `[project.scripts] kirigami_hello = "kirigami_python.app:main"`,
`[tool.setuptools] packages=["kirigami_python"], package-dir={kirigami_python="src"},
include-package-data=true`, `[tool.setuptools.data-files] "share/applications" = [...]`.
`app.py`: `QGuiApplication` + `QQmlApplicationEngine`, set
`QT_QUICK_CONTROLS_STYLE=org.kde.desktop` if unset, load `files('kirigami_python').joinpath('qml','Main.qml')`.
Run: `pipx run --system-site-packages --spec . kirigami_hello` (system site packages
needed so PySide6 and Kirigami share one Qt build).
KDE bindings exist for KCoreAddons (KAboutData), KGuiAddons, KWidgetsAddons,
KNotifications, KXmlGui, KStatusNotifierItem (`python-bindings.md`). **No KI18n
binding is listed**: `i18n()` in QML is unavailable in the tutorial (strings are
plain); an i18n story for Python is unverified.

## Rust (cxx-qt + CMake driving Cargo)

Layout: `CMakeLists.txt`, `Cargo.toml`, `build.rs`, desktop file, `src/{main.rs,qml/Main.qml}`.
`Cargo.toml` deps: `cxx`, `cxx-qt = "0.8.1"`, `cxx-qt-lib` (feature `qt_full`),
`cxx-qt-lib-extras`; build-dep `cxx-qt-build` (feature `link_qt_object_files`); edition 2024.
`build.rs`: `CxxQtBuilder::new_qml_module(QmlModule::new("org.kde.tutorial").qml_files(&["src/qml/Main.qml"])).build();`
`main.rs`: `QApplication::new()`, `QGuiApplication::set_desktop_file_name`,
`QQuickStyle::set_style("org.kde.desktop")` if env unset, load
`qrc:/qt/qml/org/kde/tutorial/src/qml/Main.qml`.
CMake: ECM, `ecm_find_qmlmodule(org.kde.kirigami REQUIRED)`, `find_package(KF6 ... QQC2DesktopStyle)`,
custom target running `cargo build --target-dir ${CMAKE_CURRENT_BINARY_DIR}`, `install(PROGRAMS ...)`.
Build: `cmake -B build --install-prefix ~/.local && cmake --build build/ && cmake --install build/`.
KDE Frameworks bindings for Rust: `cxx-kde-frameworks` (git dependency from
invent.kde.org) gives `KAboutData`, `KCrash`, `KLocalizedString`/`i18nc`
and `ki18n::setup_localized_context` (`rust-bindings/main.rs`); crate not on crates.io
as far as the docs state (unverified).
The tutorial page text mentions a `#[cxx_qt::bridge]` that the shipped `main.rs` does not
contain: trust the file.
