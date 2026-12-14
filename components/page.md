---
name: component-page
description: Kirigami.Page, ScrollablePage, PageRow/pageStack navigation, PagePool, and Page.actions. Read when building screens, push/pop navigation, or pull-to-refresh lists.
---

# Page, ScrollablePage, pageStack

```qml
Kirigami.ScrollablePage {
    title: i18nc("@title", "Inbox")
    actions: [
        Kirigami.Action { icon.name: "list-add"; text: i18nc("@action:button", "New Message"); onTriggered: pageStack.push(composer) }
    ]
    ListView { model: mailModel; delegate: /* ... */ }
}
```

## Verified API

- `Page.actions: list<Action>` (Page.qml:74): contextual actions, shown in the
  global toolbar on desktop and the ContextDrawer on narrow/mobile.
  **`mainAction`/`leftAction`/`rightAction` are gone from `Page` in KF6**
  (not present in `controls/Page.qml`); migrate to `actions` with
  `displayHint`.
- `Page.title`, `Page.icon`, `Page.progress`, `Page.isCurrentPage`,
  `Page.backRequested(event)`, `Page.globalToolBarStyle`.
- `ScrollablePage.refreshing` (bool; the app must reset it) enables pull-to-refresh
  (ScrollablePage.qml:88). Put a single Flickable child (ListView/GridView) or any
  content; the page makes it scrollable.
- `pageStack.push(page)`, `pop()`, `layers.push()` for modal full-window layers,
  `pageStack.pushDialogLayer(component, props)` (used by NeoChat
  `RoomPage.qml:142`).
- `Kirigami.PagePool` + `PagePoolAction` caches pages for sidebar navigation
  (KClock `Main.qml`: `pagePool.loadPage(Qt.resolvedUrl("time/TimePage.qml"))`).

## When

- Linear flows: pageStack with breadcrumbs/back (HIG layout page).
- Top-level destinations: NavigationTabBar (<= 5) or GlobalDrawer (more).
- Do not nest a ScrollView inside ScrollablePage.

Page vs Dialog vs OverlaySheet: a Page when content fills the window;
`OverlaySheet` for read-only scrollable auxiliary content; `Kirigami.Dialog`
for input (HIG `displaying-content`).
