---
name: component-card
description: Kirigami.Card, AbstractCard, CardsLayout/CardsListView for tile content with banner image, actions and flexible content. Read when showing a collection of rich items as cards.
---

# Cards

Files: `controls/Card.qml`, `AbstractCard.qml`, `CardsLayout.qml`, `CardsListView.qml`.

```qml
Kirigami.CardsLayout {
    Kirigami.Card {
        banner { source: "cover.jpg"; title: i18n("Album"); titleIcon: "media-album-cover" }
        contentItem: QQC2.Label { text: i18n("12 tracks"); wrapMode: Text.Wrap }
        actions: [ Kirigami.Action { text: i18n("Play"); icon.name: "media-playback-start" } ]
    }
}
```

Verified in Card.qml: `actions: list<Action>` (clickable actions), grouped
`banner` (`source`, `title`, `titleIcon`, `titleAlignment`, `titleLevel`,
`titleWrapMode`).

Guidance: HIG says maximize content area and avoid unnecessary frames; prefer a
ListView/GridView with standard delegates for homogeneous data
(`components/list-delegates.md`). Use cards when each item is a self-contained
tile (heterogeneous dashboards, Itinerary `DocumentsCard.qml`).
