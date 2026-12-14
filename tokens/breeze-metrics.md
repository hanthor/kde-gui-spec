---
name: tokens-breeze-metrics
description: Ground-truth Breeze style metrics (pixels) for QtWidgets and for the Kirigami desktop style - layout margins, button/toolbar/menu/tab/scrollbar/item-view sizes. Read when you must know the real size of a native control, or when a custom-drawn widget has to line up with Breeze.
---

# Breeze metrics (ground truth for sizes)

Source: `plasma/breeze` @ `cbe75f9` (2026-12-11), `kstyle/breezemetrics.h` (struct `Metrics`).
These are logical pixels at 100% scale, applied by the Breeze `QStyle`. Widgets apps get
them for free; QML apps get them through `org.kde.desktop` (qqc2-desktop-style draws with
the same QStyle). **Do not copy the numbers into app code**: use layouts, `QStyle`
pixel metrics or `Kirigami.Units`. Use this table to sanity-check a design.

| Group | Constant (breezemetrics.h line) | px |
|-------|---------------------------------|----|
| Layout | `Layout_TopLevelMarginWidth` (45) | 10 |
| Layout | `Layout_ChildMarginWidth` (46) | 6 |
| Layout | `Layout_DefaultSpacing` (47) | 6 |
| Frames | `Frame_FrameRadius` (42) | 5 |
| Line edit / combo / spin | `LineEdit_FrameWidth` (50), `ComboBox_FrameWidth`, `SpinBox_FrameWidth` | 6 |
| Spin arrows | `SpinBox_ArrowButtonWidth` (68) | 20 |
| Push button | `Button_MinWidth` (74) / `Button_MarginWidth` (75) / `Button_ItemSpacing` | 80 / 6 / 4 |
| Tool button | `ToolButton_MarginWidth` (79) / `ToolButton_ItemSpacing` | 6 / 4 |
| Toolbar | `ToolBar_ItemMargin` (110) / `ToolBar_ItemSpacing` (111) / `ToolBar_SeparatorWidth` | 6 / 0 / 8 |
| Check/radio | `CheckBox_Size` (87) / `CheckBox_ItemSpacing` | 20 / 4 |
| Menu item | `MenuItem_MarginWidth` (54) / `MenuItem_MarginHeight` (57) / `MenuItem_ItemSpacing` | 4 / 4 / 2 |
| Menu bar item | `MenuBarItem_MarginWidth` (93) / `MenuBarItem_MarginHeight` (94) | 10 / 6 |
| Tab bar | `TabBar_TabMinWidth` (131) / `TabBar_TabMinHeight` (132) / `TabBar_TabMarginWidth` / `TabBar_TabMarginHeight` | 80 / 30 / 8 / 4 |
| Scroll bar | `ScrollBar_Extend` (97) / `ScrollBar_SliderWidth` (98) | 21 / 8 |
| Slider | `Slider_GrooveThickness` (125) / `Slider_ControlThickness` (126) | 6 / 20 |
| Progress bar | `ProgressBar_Thickness` (116) | 6 |
| Tooltip | `ToolTip_FrameWidth` (148) | 3 |
| List header | `Header_MarginWidth` (151) | 6 |
| Item view | `ItemView_ItemMarginLeft/Right` (157-158), `ItemMarginTop/Bottom` (162-163), `ItemPaddingWidth/Height` (164-165) | 2 / 2, 1 / 1, 2 / 2 |
| Splitter | `Splitter_SplitterWidth` (169) | 1 |

How the style exposes the layout values (`kstyle/breezestyle.cpp:742-764`):
`PM_Layout{Left,Top,Right,Bottom}Margin` return `Layout_TopLevelMarginWidth` (10) when the
widget is a window, 0 inside a `KPageView`, otherwise `Layout_ChildMarginWidth` (6);
`PM_LayoutHorizontalSpacing`/`VerticalSpacing` return `Layout_DefaultSpacing` (6).

## Reading the numbers

- Widgets: a window's layout margin is 10, a nested layout's 6, spacing 6, when you use
  `QLayout` defaults: do not set `setContentsMargins` by hand.
- Kirigami: `Units.largeSpacing` (8) is the usual page margin, not Breeze's 10; the two
  families differ by design (see `reference/core-app-conventions.md`).
- Focus/hover: `Blend_Value = 0.3`, `Focus_LightenColorValue = 110` (`breezemetrics.h:176,178`) are
  the blend constants for hover/focus tinting.
