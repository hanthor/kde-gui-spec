---
name: component-kaboutdata
description: KAboutData, KLocalizedString domain, KCrash and KDBusService - the main() preamble of a KDE app (Widgets and QML), and how the About page reads it. Read when writing or auditing main.cpp.
---

# KAboutData and main() preamble

Order that real apps use (Dolphin `dolphin/src/main.cpp:113-175`):

```cpp
KIconTheme::initTheme();                                 // before QApplication
QApplication app(argc, argv);
KLocalizedString::setApplicationDomain("myapp");         // gettext domain
KAboutData about(u"myapp"_s, i18n("My App"), u"1.0"_s,
                 i18n("One-line summary"), KAboutLicense::GPL,
                 i18n("(c) 2026 The Authors"));
about.addAuthor(i18n("Konqi"), i18n("Maintainer"), u"konqi@kde.org"_s);
about.setDesktopFileName(u"org.kde.myapp"_s);            // Kate main.cpp:137
KAboutData::setApplicationData(about);
KCrash::initialize();
QCommandLineParser parser;
about.setupCommandLine(&parser);
parser.process(app);
about.processCommandLine(&parser);
```

Official tutorial signature (hello_world/main3.cpp) uses
`KAboutData(componentName, displayName, version, shortDescription, KAboutLicense::GPL, copyright, otherText, homePageAddress, bugAddress)`;
pin a specific version with `about.addLicense(KAboutLicense::GPL_V3)` (`kcalc/kcalc.cpp:2974,2983`).

QML apps: `KLocalization::setupLocalizedContext(&engine)` (neochat `main.cpp:277`)
exposes `i18n()`; set `QApplication::setDesktopFileName` (needed for Wayland icons);
expose `KAboutData` to QML: `import org.kde.coreaddons as KCA` then
`FormCard.AboutPage { aboutData: KCA.AboutData }` (KClock `AboutPage.qml`).

Single-instance: `KDBusService(KDBusService::Unique)`; KClock chooses
`Multiple` for `--new-window` (`kclock/src/kclock/main.cpp:89-90`).

The desktop file name must equal the application ID and `.desktop` file basename,
and the AppStream `<id>`; see `skills/packaging-cmake`.
