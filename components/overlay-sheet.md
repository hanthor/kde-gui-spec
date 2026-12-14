---
name: component-overlay-sheet
description: Kirigami.OverlaySheet for read-only, scrollable auxiliary content. Read when deciding between OverlaySheet, Dialog, and a pushed Page.
---

# OverlaySheet

Verified props (templates/OverlaySheet.qml): `title`, `showCloseButton`
(default `!Settings.isMobile`), `header`, `footer`, default content, `open()`/`close()`.

```qml
Kirigami.OverlaySheet {
    id: sheet
    title: i18n("Details")
    ColumnLayout { /* tall, scrollable, read-only content */ }
}
```

HIG: only for read-only, narrow, scrollable content. Not for input; not if the
content is never tall enough to scroll. Input -> `dialogs.md`. Full-window content
-> push a Page. Add a contrasting outline on overlays (dark scheme).
