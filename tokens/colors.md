---
name: tokens-colors
description: Kirigami.Theme color sets and semantic color roles (text, background, highlight, positive/neutral/negative) and when to use each; KColorScheme for Widgets. Read when coloring anything in a KDE app or removing hard-coded colors.
---

# Colors (Kirigami.Theme)

Never hard-code colors; the user's color scheme (System Settings > Colors) and
dark mode must apply. Verified in `kirigami/src/platform/platformtheme.h`.

## Color sets (`Kirigami.Theme.colorSet`)

Enum at platformtheme.h:473: `View`, `Window`, `Button`, `Selection`,
`Tooltip`, `Complementary`, `Header`.

```qml
Rectangle {
    Kirigami.Theme.colorSet: Kirigami.Theme.View   // content area
    Kirigami.Theme.inherit: false                  // do not inherit parent's set
    color: Kirigami.Theme.backgroundColor
}
```

Real use: `elisa/src/qml/MediaPlayListView.qml:33-34`,
`systemsettings/app/qml/Main.qml:31-32` (Header set).
Set `inherit: false` whenever you set `colorSet` on a child inside another set.

## Roles

`textColor`, `disabledTextColor`, `backgroundColor`, `alternateBackgroundColor`,
`highlightColor`, `highlightedTextColor`, `linkColor`, `visitedLinkColor`,
`activeTextColor`, `focusColor`, `hoverColor`, and the semantic triples
`positive|neutral|negative` x `TextColor|BackgroundColor`.

## Semantic usage (HIG `status-changes`)

| Meaning | Role | Default hue |
|---------|------|-------------|
| Highlighted/checked/benign | `highlightColor`, `highlightedTextColor` | blue |
| Warning, non-default setting | `neutralTextColor`, `neutralBackgroundColor` | orange |
| Error, dangerous action | `negativeTextColor`, `negativeBackgroundColor` | red |
| Success | `positiveTextColor`, `positiveBackgroundColor` | green |

Do not rely on color alone; add an icon, shape, or text.
Alternating list rows: `Kirigami.Theme.useAlternateBackgroundColor: true` (HIG).
Overlays (popups, dialogs) need a contrasting outline, otherwise they vanish in
dark schemes (HIG `displaying-content`).

## Legitimate exceptions

Content that must contrast with user data may be hard-coded, and should say
why. Example: `itinerary/src/app/JourneyPathPage.qml:118` (black over map tiles,
commented in source).

## Widgets lane

Use `KColorScheme` (e.g. `KColorScheme(QPalette::Active, KColorScheme::View)`,
see `kcalc/kcalc.kcfg` default code) and the app palette; call
`KColorSchemeManager` if the app offers an in-app scheme chooser (Itinerary uses
`KColorSchemeManager::instance()` on Android, `itinerary/src/app/main.cpp:202`).
