---
name: component-actions
description: Kirigami.Action, ActionToolBar and displayHint - one action object reused in toolbar, drawer, menu, shortcut. Read when defining commands in a QML app or adding overflow behavior.
---

# Kirigami.Action and ActionToolBar

An action carries text, icon, shortcut, checked state, children and display
preference once, and every container renders it.

```qml
Kirigami.Action {
    id: saveAction
    text: i18nc("@action:button", "Save")
    icon.name: "document-save"
    shortcut: StandardKey.Save
    displayHint: Kirigami.DisplayHint.KeepVisible   // or IconOnly / AlwaysHide
    onTriggered: doc.save()
}
```

Verified (controls/Action.qml, layouts/displayhint.h): `visible`, `tooltip`,
`separator`, `autoExclusive`, `expandible`, `parent`, `displayHint`
(`NoPreference=0, IconOnly=1, KeepVisible=2, AlwaysHide=4`; implementations may
ignore), `displayComponent`, default `children` (sub-menu), `fromQAction`
(bridge a QAction), `visibleChildren`, `alternateShortcut`.

`Kirigami.ActionToolBar { actions: [...] }` shows what fits and puts the rest in an
overflow menu (HIG icons page recommends it for many buttons). Example: Itinerary
`DocumentsCard.qml:62`.

## Rules

- Same icon never twice on visible buttons/menu items (`tokens/icons.md`).
- Icon-only buttons: set `text` anyway and use tooltip.
- Standard action text/icon: reuse `KStandardActions` via C++ `fromQAction`
  rather than retyping wording (HIG).
- List "add" controls: Actions on `Kirigami.InlineViewHeader`; per-item remove
  buttons inline and visible, never hover-only (HIG `displaying-content`).
