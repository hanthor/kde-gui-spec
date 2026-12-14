---
name: component-global-drawer
description: Kirigami.GlobalDrawer - app-level navigation sidebar that collapses to a modal drawer, or acts as a menu (isMenu). Read when you have more than 5 top-level destinations or a sidebar that must converge to mobile.
---

# Kirigami.GlobalDrawer

Looks like a sidebar; on desktop keep it always visible with `modal: false`;
on narrow screens it is pulled out on demand (HIG layout page).

```qml
globalDrawer: Kirigami.GlobalDrawer {
    title: i18n("My App")
    titleIcon: "org.example.myapp"
    isMenu: !Kirigami.Settings.isMobile     // hamburger-style menu on desktop
    actions: [
        Kirigami.Action { text: i18n("Library"); icon.name: "folder-music"; onTriggered: root.go("library") },
        Kirigami.Action { text: i18n("Settings"); icon.name: "settings-configure"; shortcut: StandardKey.Preferences; onTriggered: root.openSettings() }
    ]
}
```

Verified properties (GlobalDrawer.qml): `title`, `titleIcon`, `actions`, `header`,
`footer`, `topContent`, default `content`, `showContentWhenCollapsed`,
`showHeaderWhenCollapsed`, `showTopContentWhenCollapsed`, `resetMenuOnTriggered`,
`isMenu`, `collapseButtonVisible`, `resetMenu()`.
`modal`/`collapsible` come from `OverlayDrawer` (`controls/OverlayDrawer.qml`).

## Real examples

- Itinerary: `isMenu: !isMobile`, width `min(gridUnit*15, root.width - gridUnit*3)`
  (`itinerary/src/app/Main.qml:58-64`).
- NeoChat: `modal: (!root.wideScreen || !enabled)` (`neochat/src/app/qml/Main.qml:262`).
- KClock: sidebar on wide, null + bottom bar on narrow (`kclock Main.qml:108-125`).

## Rules

- Include the launch view as the first item so users can return to it (HIG).
- Do not put Quit/Minimize into a hamburger-like menu.
- Hamburger menu <= ~15 items; otherwise use a menubar (Widgets lane `khamburgermenu.md`).
