---
name: kde-convergence
description: Make a Kirigami app work on desktop, tablet and phone (Plasma Mobile, Android) - responsive navigation, Kirigami.Settings flags, QT_QUICK_CONTROLS_MOBILE testing, ConvergentContextMenu, columns. Use when an app must adapt to narrow or touch layouts, or when auditing convergence.
---

# Convergence (desktop vs mobile)

HIG layout table (reference/hig/layout-and-navigation.md): toolbar above content ->
below on mobile; sidebar leading -> on-demand/first page; tool view trailing -> on demand;
menubar -> hamburger on toolbar; tab bar above -> below; status bar below -> omitted.
Phones need an optimized UI, not a scaled-down desktop one. Tablets: enlarge touch
targets, hide menubars.

## Detect

```qml
Kirigami.Settings.isMobile      // phone (`kirigami/src/platform/settings.h:49`)
Kirigami.Settings.tabletMode    // tablet mode (`kirigami/src/platform/settings.h:61`)
Kirigami.Settings.hasTransientTouchInput
width >= Kirigami.Units.gridUnit * N    // prefer width-based layout switches
```
Simulate: `QT_QUICK_CONTROLS_MOBILE=1 ./app`; tablet mode: System Settings > General Behavior.
Widgets apps can switch rc files by platform (`KRuntimePlatform::runtimePlatform()
.contains("phone")` -> `dolphinuiforphones.rc`, Dolphin `dolphinmainwindow.cpp:219-220`).

## Patterns (copy from)

| Pattern | Where |
|---------|-------|
| Sidebar <-> bottom NavigationTabBar by width | KClock `Main.qml:50,108-130`, `qml/components/BottomToolbar.qml` |
| Multi-column PageRow: `columnResizeMode: wideMode ? DynamicColumns : SingleColumn` | NeoChat `Main.qml:163` |
| GlobalDrawer `modal: !wideScreen` | NeoChat `Main.qml:262` |
| Different window defaults | Itinerary `Main.qml:23-24` |
| Menu vs drawer: `isMenu: !isMobile` | Itinerary `Main.qml:61` |
| Popup on desktop, bottom drawer on mobile | `ConvergentContextMenu` (kirigami-addons `components`): NeoChat `UserMenu.qml:15`, Itinerary `MapStopoverInfoSheetDrawer.qml:25` |
| Desktop-only extras hidden | `visible: !Kirigami.Settings.isMobile` (Tokodon `AppearancePage.qml:44`) |
| Mobile-only different file | Elisa `src/qml/mobile/`, Okular `okular/mobile/app/ui` (separate Kirigami app) |
| Safe area insets | Elisa `ElisaMainWindow.qml:260-263` (`SafeArea.margins`) |

## Rules

- Minimum width target 360 (phone); `minimumWidth` in `gridUnit` multiples; no fixed widths.
- Two-finger gestures only; no hover-only controls; targets sized by Units; virtual
  keyboard appears only for text input.
- Laptop users: pixel-by-pixel touchpad scrolling; no function-key-only shortcuts.
- Tabs: > 2 unworkable on mobile; use drawer or sidebar.
- Prefer FormCard pages for settings (full-width rows), `Kirigami.Dialog` over
  popups for input, and bottom sheets for context menus on mobile.
- Do not scale down a desktop UI for phone; ship separate shells if the app is dense
  (Okular, Elisa).

## Verify

Resize to 360 x 640 and 1280 x 800, test dark scheme, test mobile mode, test RTL.
