---
name: component-dialogs
description: Kirigami.Dialog, PromptDialog, MenuDialog, SearchDialog and Qt's FileDialog; when a dialog is justified. Read when you need confirmation, text input, or a choice list.
---

# Dialogs

Files: `kirigami/src/dialogs/{Dialog,PromptDialog,MenuDialog,SearchDialog}.qml`.

```qml
Kirigami.PromptDialog {
    id: deleteDialog
    title: i18nc("@title:window", "Delete File")        // echoes the opening verb
    subtitle: i18n("Permanently delete “%1”?", name)    // impersonal phrasing
    dialogType: Kirigami.PromptDialog.Warning           // None, Warning, Error, Information
    standardButtons: Kirigami.Dialog.Cancel | Kirigami.Dialog.Ok
    onAccepted: model.remove(index)
}
```

Verified: `Dialog` has `showCloseButton`, `flatFooterButtons`, `customFooterActions`,
`footerLeadingComponent`, max/preferred width/height; `PromptDialog` adds
`subtitle`, `dialogType`, `iconName`, content paddings; `MenuDialog` takes
`actions` and `contentHeader`.

## When (HIG getting-input)

- A dialog only for an immediate decision or for progress that blocks the app.
- Yes/no -> `PromptDialog`; text input -> `PromptDialog` with a `TextField`;
  choose an action -> `MenuDialog`; open/save file -> `QtQuick.Dialogs.FileDialog`
  with the right `fileMode`; many choices -> `SearchDialog`.
- One dialog at a time; never a dialog that opens dialogs.
- Prefer undo + passive notification over confirmation for reversible removals;
  always use the trash for files (HIG "Maximize safety").
- Destructive button labelled with the verb ("Delete"), `edit-delete` icon.
- Responsive: kirigami-addons `ConvergentContextMenu` (NeoChat `UserMenu.qml:15`)
  renders as popup on desktop and bottom drawer on mobile
  (`Itinerary MapStopoverInfoSheetDrawer.qml:25`).
