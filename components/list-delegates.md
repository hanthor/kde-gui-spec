---
name: component-list-delegates
description: ListView/GridView with QQC2 and Kirigami delegates (SubtitleDelegate, IconTitleSubtitle, SwipeListItem alternatives, InlineViewHeader). Read when rendering collections.
---

# Lists and grids

HIG: ListView for text-heavy/scan-able data, GridView for visual data; choose
by width if both are useful. Delegates are `QQC2.ItemDelegate` subclasses so they
inherit Breeze styling; use Kirigami's pre-made ones for richer content.

Module `org.kde.kirigami.delegates` (verified files in `kirigami/src/delegates`):
`CheckSubtitleDelegate`, `RadioSubtitleDelegate`, `SwitchSubtitleDelegate`,
`SubtitleDelegate`, `IconTitleSubtitle`, `IconTitleSubtitleWithActions`,
`TitleSubtitle`, `TitleSubtitleWithActions`. kirigami-addons adds
`org.kde.kirigamiaddons.delegates` (`RoundedItemDelegate`, `RoundedTreeDelegate`,
`CheckDelegate`, `RadioDelegate`).

```qml
ListView {
    model: sourceModel
    header: Kirigami.InlineViewHeader { text: i18n("Playlists"); actions: [ Kirigami.Action { icon.name: "list-add"; text: i18n("Add") } ] }
    delegate: QQC2.ItemDelegate {
        width: ListView.view.width
        text: model.title
        icon.name: "folder-music"
    }
}
```

Rules: bold the selected/active item; remove controls inline and visible;
at most 2 trailing icon buttons (prefer 0-1); leading icons must differ per
item; `Theme.useAlternateBackgroundColor` for rows with trailing columns;
3+ comparable columns -> `TableView` (kirigami-addons has `tableview` module);
tree views only for inherently hierarchical technical data; use a list with
collapsible sections instead. Do not drag-and-drop without a preview.
