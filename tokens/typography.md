---
name: tokens-typography
description: KDE text rules - Kirigami.Heading levels, Label vs Text, capitalization (sentence vs title case), imperative labels, ellipsis, window titles. Read when writing any user-visible string or heading.
---

# Typography and text

Full wording: `reference/hig/text-and-labels.md`. Distilled:

## Components

- Body text: `QtQuick.Controls.Label`. Headings: `Kirigami.Heading { level: 1..5 }`.
- Never raw `QtQuick.Text`: it ignores the system font settings (HIG).
- Fonts: `Kirigami.Theme.defaultFont`, `Kirigami.Theme.smallFont`
  (platformtheme.h:395,407). Tabular numbers example:
  `font.features: Object.assign({}, Kirigami.Theme.defaultFont.features, {"tnum": 1})`
  (`elisa/src/qml/DurationSlider.qml:79`).
- Selectable static text: `Kirigami.SelectableLabel`
  (`kirigami/src/controls/SelectableLabel.qml`).

## Capitalization (this differs from GNOME)

Sentence case when text: ends with period/colon; is a sentence; is a subtitle,
tooltip, status message, or placeholder; labels a radio button, checkbox,
combobox item, or sits before a control (`Kirigami.FormData.label`).
**Otherwise title case** (buttons, menu items, headings, window titles).

## Wording

- Imperative verbs on buttons/menus/checkboxes/switches: "Apply", "Show Info".
- Positive phrasing: "Allow the system to go to sleep", not "When disabled, prevent...".
- Avoid "you"; avoid acronyms (PC -> system, URL -> link); "Delete" for removing files.
- Ellipsis `...` -> `…` (U+2026) only on actions that always need more input
  ("Save As…"). Not on placeholder text. Buttons opening a popup menu show a down
  arrow instead.
- Interactive label longer than "Configure Keyboard Shortcuts" is too long.
  When shortened by context, set `Accessible.name` to the full text.
- Window title: short, distinctive, no app vendor/version/path. Dialog titles echo
  the verb of the button that opened them ("Save…" -> "Save File").
- Placeholder in text field: short imperative ("Search", "Enter file name") or an example
  when a label precedes it. For search use `Kirigami.SearchField`.
- Serial comma; spaces around em-dashes.

## Translation wrapper

Every user-visible string goes through `i18n`/`i18nc` (QML) or
`i18n`/`i18nc` from KLocalizedString (C++). See `skills/i18n/SKILL.md`.
