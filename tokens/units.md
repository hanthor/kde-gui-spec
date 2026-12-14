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

`Units.gridUnit`, `smallSpacing`, `mediumSpacing`, `largeSpacing` exist as
`int` properties. The base theme in `units.cpp:36-39` initialises them to
18 / 4 / 6 / 8 px; the HIG states `gridUnit` is 18px. The desktop style
(qqc2-desktop-style, not cloned for this spec) may scale them with the font:
**unverified**. Always use the token, never the number.

Other verified properties (units.h): `iconSizes` (group, below),
`veryShortDuration`, `shortDuration`, `longDuration`, `veryLongDuration`,
`humanMoment`, `toolTipDelay`, `cornerRadius`.

## Icon sizes: `Kirigami.Units.iconSizes.*`

Members verified in units.h:34-40: `sizeForLabels`, `small`, `smallMedium`,
`medium`, `large`, `huge`, `enormous`. HIG nominal sizes: small 16, smallMedium
22, medium 32.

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
