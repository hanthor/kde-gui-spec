---
name: kde-quick-start-kirigami
description: Scaffold a minimal, native-feeling Kirigami/QML KDE app (window, pages, navigation, settings, about, desktop file). Use when starting a new Qt Quick KDE app or adding the missing foundation pieces to one.
---

# Quick start: Kirigami app skeleton

KDE recommends QtQuick + Kirigami for new apps (`reference/hig/kde-app-design.md`).
Build files and language lanes: `skills/language-quickstart/SKILL.md`. This skill is
the *UI* scaffold, identical in every language.

## Checklist (do in order)

1. App ID: reverse-DNS `org.kde.<app>` (KDE projects) or your own. It names the
   `.desktop`, metainfo `<id>`, icon, `setDesktopFileName`, D-Bus name, Flatpak ID.
2. `Main.qml` root = `Kirigami.ApplicationWindow` (`components/application-window.md`).
3. First page = `Kirigami.ScrollablePage` or `Page` with `title` and `actions`
   (`components/page.md`). Empty state: `PlaceholderMessage` with a `helpfulAction`.
4. Navigation: <= 5 top-level -> `NavigationTabBar`; more -> `GlobalDrawer`
   (`skills/navigation-patterns`).
5. Settings: a `ConfigurationView` or a `FormCardPage` bound to a KConfigXT class
   (`skills/preferences-ui`, `skills/settings-kconfig`). Shortcut `StandardKey.Preferences`.
6. About: `FormCard.AboutPage { aboutData: KCA.AboutData }` + `KAboutData` in main
   (`skills/about-and-metadata`).
7. i18n: every visible string through `i18n()/i18nc()` and a translation domain
   (`skills/i18n`).
8. Desktop file + metainfo + icon (`skills/packaging-cmake`).
9. Test narrow: `QT_QUICK_CONTROLS_MOBILE=1 ./app` and a 360px-wide window
   (`skills/convergence`). Test dark scheme, font 14, RTL
   (`LANGUAGE=ar_AR ./app`) (`skills/accessibility`).

## Minimal Main.qml (official tutorial, org.kde.tutorial)

```qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    width: 400
    height: 300
    title: i18nc("@title:window", "Hello World")
    pageStack.initialPage: Kirigami.Page {
        Controls.Label { anchors.centerIn: parent; text: i18n("Hello World!") }
    }
}
```

Start from this, not from a blank Qt Quick project: the Controls style must be
`org.kde.desktop` outside Plasma (see `skills/native-ness`).

## Do not

- Do not use `QtQuick.Controls.ApplicationWindow` directly, raw `Text`, hard-coded
  colors/pixels, bundled icon pixmaps, or Material/Fusion styles.
- Do not add a first-run wizard to a simple app; show something actionable.
