# Audit: KDE Itinerary

> **App ID**: org.kde.itinerary - **Lane**: Kirigami/QML + C++ (KItinerary)
> **Source**: https://invent.kde.org/pim/itinerary @ `ecb2e80` - **Audited**: 2026-12-14
> **Files**: 158 `.qml` / 0 `.ui` / 0 rc / 0 `.kcfg` / 1 metainfo

## Architecture

```
Kirigami.ApplicationWindow (src/app/Main.qml:19)  480x720 mobile / 800x650 desktop (:23-24)
 +- globalDrawer: GlobalDrawer { isMenu: !isMobile; width min(gridUnit*15, root.width-gridUnit*3) } (:58-64)
 +- contextDrawer (:112)
 +- NavigationBar.qml:11  Kirigami.NavigationTabBar
```

## Key patterns

### Platform-split bootstrap
- `src/app/main.cpp:199-210`: Android uses `QGuiApplication`, `QQuickStyle::setStyle("org.kde.breeze")`, `KColorSchemeManager::instance()` (automatic dark mode); other platforms `QIcon::setFallbackThemeName("breeze")`, `QApplication` (native file dialogs), `org.kde.desktop` style unless `QT_QUICK_CONTROLS_STYLE` set. `:198` `setDesktopFileName`; `:371` `KWindowSystem::updateStartupId`.
- **Copy it when**: one codebase ships to Android and desktop.

### Sheet vs drawer by form factor
- `SheetDrawer.qml:29`, `MapStopoverInfoSheetDrawer.qml:25` `displayMode: isMobile ? ConvergentContextMenu.BottomDrawer : ...`.

### Deliberate color exception
- `JourneyPathPage.qml:118` hard-coded Breeze black with comment (contrast with OSM tiles); otherwise `Kirigami.Theme.colorSet: Window` (`JourneyQueryPage.qml:32`).

### Dialog patterns
- `TripGroupPage.qml:298` `Kirigami.PromptDialog`; `ReservationDeletionDialog.qml:29` actions in a destructive dialog; `ExportMenuDialog.qml:56` actions as delegates (MenuDialog-like).

### Action toolbars and placeholders
- `DocumentsCard.qml:62` `ActionToolBar`; `TripGroupPage.qml:648,725` actions with `leadingAction`; `BarcodeScannerPage.qml:79` PlaceholderMessage; `HealthCertificatePage.qml:140` footer `NavigationTabBar`.

### Forms
- `JourneyFilterPage.qml:13` `FormCard.FormCardPage`; `TicketEditor.qml:26` shared `saveAction` property typed `T.Action`.

## Vitals

| Property | Value |
|----------|-------|
| Translation | `ki18n_install(po)` (`CMakeLists.txt:146`); `i18n()` used in QML (`Main.qml:59`) |
| Settings | no `.kcfg`; settings via a C++ `Settings` class (not read: unverified) |

## Findings

Largest QML code base here; strong example of `Kirigami.Settings.isMobile` branching in a
data-heavy app. Several `Kirigami.Action` instances double as dialog delegates.
