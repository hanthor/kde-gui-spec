---
name: tokens-icons
description: Breeze icon naming and selection rules - universal vs specific, symbolic vs full-color by size, destructive icons, icon-only buttons, emblem- overlays, icon.name vs source. Read when picking or validating an icon name.
---

# Icons (Breeze / freedesktop naming)

Rules: `reference/hig/icons.md`. Valid names: `reference/icons-breeze.txt`
(7130+ names from breeze-icons @ 6ff6747); validate with `scripts/check-icons.sh`.

## Usage

```qml
Kirigami.Action { text: i18n("Add"); icon.name: "list-add" }
QQC2.Button { icon.name: "edit-delete"; text: i18n("Delete") }
Kirigami.Icon { source: "folder"; implicitWidth: Kirigami.Units.iconSizes.medium }
```
```cpp
QIcon::fromTheme(u"document-open"_s)   // C++; always the theme, never bundled pixmaps
```

## Rules (HIG)

| Rule | Detail |
|------|--------|
| Theme only | No bundled action icons or pixmaps. Call `KIconTheme::initTheme()` before creating the `QApplication` (`dolphin/src/main.cpp:113`, `neochat/src/app/main.cpp:106`). |
| Size picks style | 16 = symbolic, 22 = almost always symbolic, 32+ = full-color. Append `-symbolic` to express preference; the theme decides. |
| Universal vs specific | Universal (`list-add`) when text label present or context obvious; specific (`folder-add`) when siblings would clash. |
| Destructive | `edit-delete` (red trash) deletes user content; `edit-delete-remove` (red X) removes restorable items; Move to Trash uses black `trash-empty` and wording "Move to Trash". Never red icons for non-destructive actions. |
| Icon-only buttons | Only for recognizable icons, compact space, or proximity groups. Still set `text`, `display: IconOnly`, and a ToolTip. Examples: `list-add`, `configure`, `go-previous`, `print`, `go-home`, `search`, `media-playback-start`, `documentinfo`. |
| Distinct icons | No two visible buttons/menu items share an icon; leading list icons must vary. |
| Overlays | Only `emblem-*` icons overlay other icons. |
| App icon | Named like the app ID (`org.kde.kcalc`); needs SVG in hicolor, see `skills/packaging-cmake`. |
| RTL | Directional icons have `-rtl` variants; do not mirror images. |

## Hamburger icon (resolved)

HIG lists `open-menu`, but Breeze has only `open-menu-symbolic` and `application-menu`
(+ `-symbolic`) (`reference/icons-breeze.txt`). Practice @ 2026-12: the standard hamburger
action `KStandardAction::HamburgerMenu` uses `application-menu`
(`kconfigwidgets/src/kstandardaction_p.h:138`, which Dolphin, Kate and Okular use via
`KHamburgerMenu`); System Settings uses `application-menu`
(`systemsettings/app/qml/HamburgerMenuButton.qml:16`); Kirigami's drawer handle uses
`application-menu-symbolic` (`kirigami/src/controls/GlobalDrawer.qml:344`); only Elisa uses
`open-menu-symbolic` (`elisa/src/qml/NavigationActionBar.qml:266`). Use `application-menu`
(Widgets: the standard action; QML: `icon.name: "application-menu"`).

## Platform quirks

- Android/Windows: icon theme is not present; bundle Breeze via KDE Craft
  (`breeze-icons`) or `QIcon::setFallbackThemeName("breeze")`
  (`itinerary/src/app/main.cpp:204`). Details in `skills/packaging-cmake`.
