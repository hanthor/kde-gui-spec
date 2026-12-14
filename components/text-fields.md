---
name: component-text-fields
description: Kirigami.SearchField, ActionTextField, PasswordField, and which input control to use (Switch, CheckBox, RadioButton, ComboBox, Slider, SpinBox). Read when choosing or validating input controls.
---

# Input controls

Kirigami fields (verified files in `controls/`): `SearchField`, `ActionTextField`
(inline trailing actions such as clear), `PasswordField`. Also `Chip`, `Avatar`,
`Badge`, `LinkButton`, `UrlButton`.

| Intent | Control |
|--------|---------|
| One-shot action | `Button`; `ToolButton` on toolbars; `RoundButton` only floating, icon only |
| 2 obvious states, instant apply | `Switch` |
| 2 states, applied later / list item | `CheckBox` |
| <= 3 short options, space available | `RadioButton` |
| <= 10 options | `ComboBox`; > 10 -> list view |
| Fast coarse value | `Slider`; precise -> `SpinBox`; both -> Slider + SpinBox |
| Search | `Kirigami.SearchField` (built-in placeholder) |
| Password | `Kirigami.PasswordField` |
| Link to a URL | underlined link / `Kirigami.UrlButton`; not for in-app navigation |

Rules: do not make Buttons `checkable`; validate free text yourself and show
a `InlineMessage` while disabling confirm; do not change the label when the state
changes; accelerators (`&`) only on buttons/radio/checkbox/switch. Source:
`reference/hig/getting-input.md`.
