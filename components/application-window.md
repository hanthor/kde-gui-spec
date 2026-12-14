---
name: component-application-window
description: Kirigami.ApplicationWindow - the root of a QML KDE app, with pageStack, globalDrawer, contextDrawer, footer and passive notifications. Read when creating or restructuring the main window of a Kirigami app.
---

# Kirigami.ApplicationWindow

Root element of a Kirigami app. Provides `pageStack` (a `PageRow`), optional
`globalDrawer`, `contextDrawer`, and `showPassiveNotification()`.

```qml
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    title: i18nc("@title:window", "Hello")          // short, distinctive
    width: Kirigami.Settings.isMobile ? 360 : 800    // see tokens/units.md
    minimumWidth: Kirigami.Units.gridUnit * 20
    pageStack.initialPage: Kirigami.Page { /* ... */ }
}
```

Import the QQC2 module with `as QQC2`/`as Controls` and Kirigami `as Kirigami`
(official tutorial: avoids name clashes).

## Key members (verified in kirigami/src/controls)

| Member | Use |
|--------|-----|
| `pageStack.initialPage` | First page (Page, component, or url) |
| `pageStack.globalToolBar.style` | `Kirigami.ApplicationHeaderStyle.ToolBar/Auto/Breadcrumb/...` |
| `pageStack.columnView.columnResizeMode` | `Kirigami.ColumnView.SingleColumn` (narrow) / `DynamicColumns` (wide) |
| `globalDrawer`, `contextDrawer` | see `global-drawer.md`, `context-drawer.md` |
| `footer` | bottom bar, e.g. `Kirigami.NavigationTabBar` on narrow layouts |
| `showPassiveNotification(message, timeout, actionText, callBack)` | transient, non-modal message (`AbstractApplicationWindow.qml:201`) |
| `wideScreen` | bool you may bind (`neochat Main.qml:126`) |

## Real examples

- KClock swaps `globalDrawer` (wide) for a `footer` bottom bar (narrow) by
  `width >= 500`: `kclock/src/kclock/qml/Main.qml:50,108-130`.
- NeoChat: `columnResizeMode: pageStack.wideMode ? DynamicColumns : SingleColumn`
  (`neochat/src/app/qml/Main.qml:163`).
- Itinerary: `Main.qml:19` window, `:58` GlobalDrawer, `:112` ContextDrawer.

## Rules

- Always give the window a distinctive title; do not append app name/version.
- Remember size (and position on X11) across launches (HIG "Remember history"):
  Widgets use `KConfigGroup`/`KWindowConfig`; QML apps persist width/height in a
  KConfigXT entry (see `skills/settings-kconfig`) or use kirigami-addons `StatefulWindow`
  (`kirigami-addons/src/actions/StatefulWindow.qml`, API details unverified).
- Windows need the Breeze style outside Plasma: `skills/native-ness`.
