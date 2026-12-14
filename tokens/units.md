---
name: tokens-units
description: Kirigami.Units spacing, sizing, icon-size and animation-duration tokens and which one to use where. Read when choosing margins, spacing, fixed sizes, or animation timing in a QML app.
---

# Units (Kirigami.Units)

Import: `import org.kde.kirigami as Kirigami`. Never hard-code pixel values.
Source for the "use X for Y" table: HIG `layout-and-navigation`
(`reference/hig/layout-and-navigation.md`). Property list verified against
`kirigami/src/platform/units.h` (kirigami @ 7edc68a, 2026-12-11).

## Which unit where

| Situation | Token |
|-----------|-------|
| Title to subtitle | `0` |
| Title/subtitle group to content below; related controls in one group | `Kirigami.Units.smallSpacing` |
| Items in a toolbar | `Kirigami.Units.mediumSpacing` |
| Between groups of controls or text | `Kirigami.Units.largeSpacing` |
| Window/page edge to content, normal UI | `Kirigami.Units.largeSpacing` |
| Window/page edge to a frameless view (list, grid, map) | `0` |
| Corner radius of rounded elements | `Kirigami.Units.cornerRadius` |
| Fixed sizes, default/minimum window size | `Kirigami.Units.gridUnit * n` |

## Values

`Units.gridUnit`, `smallSpacing`, `mediumSpacing`, `largeSpacing` are `int`
properties initialised to **18 / 4 / 6 / 8 px** (`kirigami/src/platform/units.cpp:36-39`),
`cornerRadius` 5 (`:46`). **They do not scale with the font.** The only font-derived
value is `iconSizes.sizeForLabels` = `roundedIconSize(QFontMetricsF(app font).height())`,
recomputed on `ApplicationFontChange` (`units.cpp:272-276,322-326`); `roundedIconSize`
snaps to 16 / 22 / 32 / 48 (`:297-320`). Nothing in qqc2-desktop-style (`992207b`) or
plasma-integration (grep for `setGridUnit`/`setSmallSpacing`) calls the setters; they exist
only for platform plugins (`units.h:338-346`). Consequences: spacing stays fixed when the user
raises the font size, so size text containers with `implicitHeight`/layouts (which follow the
font), never `gridUnit * n` heights for text; `gridUnit * n` is right for window/sheet
widths. Always use the token, never the number.
Durations: veryShort 50, short 100, long 200, veryLong 400, humanMoment 2000,
toolTipDelay 700 ms (`units.cpp:40-45`).

Other verified properties (units.h): `iconSizes` (group, below),
`veryShortDuration`, `shortDuration`, `longDuration`, `veryLongDuration`,
`humanMoment`, `toolTipDelay`, `cornerRadius`.

## Icon sizes: `Kirigami.Units.iconSizes.*`

Members: `sizeForLabels` (font-derived, above), `small` 16, `smallMedium` 22,
`medium` 32, `large` 48, `huge` 64, `enormous` 128 (`units.cpp:328-357`).
For the pixel sizes of native controls see `tokens/breeze-metrics.md`.

| Use | Token |
|-----|-------|
| Icon in menu item or raised (non-flat) button | `iconSizes.small` |
| Icon in flat/toolbar button; list item without subtitle | `iconSizes.smallMedium` |
| Icon in list item with subtitle | `iconSizes.medium` |
| Icon next to body text | `iconSizes.sizeForLabels` |

## Durations

Use `Kirigami.Units.shortDuration` for most transitions, `longDuration` for
page-level motion. When the user disables animations system-wide the values
become 0, so never branch on them. HIG: test with animations off.

```qml
Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
```

## Window sizes seen in real apps (examples, not rules)

| App | Default / minimum | Source |
|-----|-------------------|--------|
| KClock | 550x500 desktop, 360x720 mobile; wide layout at width >= 500 | `kclock/src/kclock/qml/Main.qml:21,50` |
| Itinerary | 800x650 desktop, 480x720 mobile | `itinerary/src/app/Main.qml:23-24` |
| NeoChat | minimumWidth `gridUnit * 20`; wideScreen at `gridUnit * 65` | `neochat/src/app/qml/Main.qml:122,126` |
| Elisa | minimumWidth `gridUnit * 34` desktop, `* 17` mobile | `elisa/src/qml/ElisaMainWindow.qml:209` |

Widgets apps: use layouts and `QStyle` metrics; do not hand-place pixels.
