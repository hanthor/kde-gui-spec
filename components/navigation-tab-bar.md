---
name: component-navigation-tab-bar
description: Kirigami.NavigationTabBar for <= 5 top-level destinations or immutable tabs, and the QQC2 TabBar for mutable document tabs. Read when choosing tabs vs drawer.
---

# NavigationTabBar (immutable tabs)

```qml
footer: Kirigami.NavigationTabBar {          // KClock BottomToolbar.qml:13
    actions: [
        Kirigami.Action { icon.name: "clock"; text: i18n("Time"); checked: ...; onTriggered: ... }
    ]
}
```

Verified: `actions: list<Action>`, `visibleActions` (templates/NavigationTabBar.qml:190-194).

| Need | Control |
|------|---------|
| <= 5 destinations | NavigationTabBar; below content on mobile, above on desktop |
| > 5 destinations | `GlobalDrawer` |
| User-created/closable/reorderable tabs | `QtQuick.Controls.TabBar`: above content, reorderable, full width, visible close buttons |
| Grouping settings pages | NavigationTabBar (Tokodon `Settings/AccountPage.qml:92`; Itinerary `HealthCertificatePage.qml:140`) |

Rules (HIG): hide the bar with one tab; each page has unique content; >4-5 tabs
scale badly on desktop, >2 on mobile: prefer a sidebar. Make the launch view the
first tab. In Widgets, `QTabBar` with immutable content: see HIG mirror.
