---
name: component-context-drawer
description: Kirigami.ContextDrawer - shows the current page's actions on narrow screens. Read when Page.actions must be reachable on mobile or you need a trailing contextual tool view.
---

# Kirigami.ContextDrawer

Collects `Page.actions` of the current page on narrow/mobile layouts; on wide
layouts they appear in the toolbar.

```qml
Kirigami.ApplicationWindow {
    contextDrawer: Kirigami.ContextDrawer {}     // KClock: Main.qml:36
}
```

Verified: `title` (default "Actions"), `actions`, `header`, `footer`,
`visibleActions()` (ContextDrawer.qml:65-93). Custom subclass for a real tool
view: NeoChat `RoomDrawer` set as `contextDrawer` (`neochat Main.qml:242`).

HIG: use `Page.actions` + ContextDrawer so only contextually relevant actions show;
contextual tool views trail the content on desktop and open on demand on mobile.
