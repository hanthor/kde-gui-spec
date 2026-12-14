---
name: kde-about-and-metadata
description: App identity and metadata in KDE apps - KAboutData, About page (FormCard.AboutPage / AboutKDEPage, KAboutApplicationDialog), desktop entry, AppStream metainfo, app icon. Use when adding or auditing About, desktop file, or store metadata.
---

# About page and metadata

One identity, four places that must agree:

| Place | Key | Example |
|-------|-----|---------|
| `KAboutData` componentName | `myapp` (translation domain usually the same) | `kate main.cpp:114` domain |
| Desktop file name | `org.kde.myapp.desktop`, `QGuiApplication::setDesktopFileName("org.kde.myapp")` | KCalc `org.kde.kcalc.desktop` |
| AppStream `<id>` | `org.kde.myapp` (KCalc's older file still uses `org.kde.kcalc.desktop` as id and a `.appdata.xml` name) | `kcalc/org.kde.kcalc.appdata.xml:3` |
| Icon name | SVG `org.kde.myapp` in hicolor | NeoChat `QIcon::fromTheme("org.kde.neochat")` |

## About page

- Kirigami: `FormCard.AboutPage { aboutData: KCA.AboutData }` (`import org.kde.coreaddons as KCA`),
  plus `FormCard.AboutKDEPage {}` for KDE credit (KClock `settings/SettingsPage.qml:113-118`).
  Reachable from the settings or app menu as "About <App>".
- Widgets: `KHelpMenu`/standard "About" action built into `setupGUI(Default)`; `KAboutData`
  feeds the dialog and the `--version`/`--author` CLI via `about.setupCommandLine(&parser)`.
- Fill `KAboutData`: summary, license, copyright, home page, bug address, authors with
  tasks, credits, `setDesktopFileName`.

## Desktop entry (freedesktop spec; real example `kcalc/org.kde.kcalc.desktop`)

`Exec`, `Icon`, `Categories` (include `Qt;KDE;` + freedesktop main category),
`StartupNotify=true`, `X-DocPath`, translated `Name`/`GenericName`/`Keywords`.
`desktop-file-validate` must pass. Install: `install(PROGRAMS ... DESTINATION ${KDE_INSTALL_APPDIR})`.

## AppStream metainfo

Install to `${KDE_INSTALL_METAINFODIR}` (`kcalc/CMakeLists.txt:159`).
`<component type="desktop-application">`, `<id>`, `metadata_license` (`CC0-1.0`),
`project_license` (SPDX), `<name>`, `<summary>`, `<description>`, `<launchable type="desktop-id">`,
`<screenshots>`, `<releases>`, `<content_rating>`, `<url type="homepage|bugtracker">`.
Validate: `appstreamcli validate --pedantic <file>`. KDE uses `.metainfo.xml`
(Systemsettings `org.kde.systemsettings.metainfo.xml`); `.appdata.xml` is legacy.

## Rules

- Window title never carries version/vendor (HIG); version lives in About.
- The About text and URLs go through `i18n` where user-visible.
- App icon: full-color SVG, designed per `develop.kde.org/hig/icons` colorful guidelines
  (mirror: `reference/hig/icons.md` links); request new Breeze icons via bugs.kde.org
  (product Breeze, component Icons).
