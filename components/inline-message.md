---
name: component-inline-message
description: Kirigami.InlineMessage for non-modal, in-context information, warnings and errors with optional actions, plus showPassiveNotification for transient feedback. Read when reporting status or validation errors.
---

# InlineMessage

```qml
Kirigami.InlineMessage {
    Layout.fillWidth: true
    type: Kirigami.MessageType.Error           // Information (default), Positive, Warning, Error
    text: i18n("Could not reach the server. Check your connection, then try again.")
    visible: model.failed
    showCloseButton: true
    actions: [ Kirigami.Action { text: i18n("Retry"); icon.name: "view-refresh"; onTriggered: model.retry() } ]
}
```

Verified: `type` (MessageType enum in controls/enums.h), `text`, `icon`,
`showCloseButton` (default false), `actions`, `position` (`Inline`/header/footer
variants), signals `linkActivated`/`linkHovered` (templates/InlineMessage.qml:137-209).

## Choosing feedback (HIG status-changes)

| Situation | Use |
|-----------|-----|
| Transient, ignorable, undo not catastrophic to lose | `applicationWindow().showPassiveNotification(text, timeout, actionText, cb)` |
| Needs attention, must not interrupt | `InlineMessage` (page-wide: position header/footer) |
| Invalid text input | `InlineMessage` + disable confirm |
| App in background, actionable event | `KNotification` with urgency |
| Never | OSD from an app window; notifications advertising the app |

Errors must be actionable: what happened + how to proceed; blame third parties
accurately. Real: NeoChat `RoomPage.qml:235`, `ManageKeyStorageDialog.qml:23`;
Tokodon `AccountHeader.qml:65`.
