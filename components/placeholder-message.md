---
name: component-placeholder-message
description: Kirigami.PlaceholderMessage and LoadingPlaceholder for empty, error and loading states. Read when a list, page or search result can be empty.
---

# PlaceholderMessage

```qml
Kirigami.PlaceholderMessage {
    anchors.centerIn: parent
    width: parent.width - Kirigami.Units.gridUnit * 4
    visible: view.count === 0
    icon.name: "mail-folder-inbox"
    text: i18n("No messages")
    explanation: i18n("New messages appear here.")
    helpfulAction: Kirigami.Action { icon.name: "list-add"; text: i18n("Compose Message"); onTriggered: compose() }
}
```

Verified props (PlaceholderMessage.qml:152-239): `type`, `text`, `explanation`,
`icon` (IconPropertiesGroup), `helpfulAction`, `hoveredLink`, signals
`linkHovered`/`linkActivated`. Use `Kirigami.LoadingPlaceholder` for
progress (determinate or not); a plain `BusyIndicator` for brief indeterminate waits.

HIG: first run shows something actionable; content apps show "open a file" or
recent items; account-based apps explain the service + sign-in. Wizards only for
mandatory setup or skippable teaching. Real: NeoChat `NotificationsView.qml:32`,
Tokodon `CollectionPage.qml:147`, Itinerary `BarcodeScannerPage.qml:79`.
For FormCard pages: `FormCard.FormPlaceholderMessageDelegate`.
