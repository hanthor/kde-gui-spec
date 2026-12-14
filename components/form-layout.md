---
name: component-form-layout
description: Kirigami.FormLayout with Kirigami.FormData labels/sections for settings and input forms. Read when laying out labeled controls in a page or dialog.
---

# Kirigami.FormLayout

HIG: "Use Kirigami.FormLayout to build your configuration pages"; apply settings
immediately; do not require relaunch.

```qml
Kirigami.FormLayout {
    QQC2.TextField { Kirigami.FormData.label: i18n("Name:"); placeholderText: i18n("e.g. Konqi") }
    QQC2.Switch { Kirigami.FormData.label: i18n("Notifications:"); text: i18n("Enable") }
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sync") }
}
```

Verified: `FormLayout.wideMode` (width-based), `twinFormLayouts: list<Item>` to
align label columns across layouts (FormLayout.qml:75,84); attached
`FormData.label`, `labelAlignment`, `isSection`, `buddyFor`
(formlayoutattached.h:51-143).

Rules: label text is sentence case ending with colon; avoid an "Advanced"
page (HIG powerful-when-needed). For list-like settings pages on both
desktop and mobile prefer `formcard.md` (rounded cards, delegates).
Switch for instant-apply; CheckBox otherwise (HIG getting-input).
