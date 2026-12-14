---
name: kde-accessibility
description: Accessibility checks and fixes for KDE apps - keyboard, pointer, touch, color, text size, Orca screen reader, animations, Accessible.* properties, inclusive wording. Use when auditing or building controls that must be usable without sight, mouse, or color.
---

# Accessibility

Source: `reference/hig/accessibility.md`, `reference/hig/text-and-labels.md`, Qt docs
(doc.qt.io/qt-6/accessible.html, not mirrored).

## Test matrix (HIG)

| Mode | How | Pass when |
|------|-----|-----------|
| Keyboard only | unplug mouse | every control reachable; default focus sensible; focus visibly different from selection in inactive views; no essential text only in tooltips |
| Pointer only | virtual keyboard | all drag-and-drop shows preview and succeeds or shows "can't drop" |
| Touch | touchscreen | everything works; tooltips on press-and-hold |
| Color | change scheme | everything adapts; meaning never by color alone |
| Text size | system font 14 | nothing cut off; relationships kept |
| Audio | mute | nothing audio-only |
| Screen reader | Orca, screen off | each element announces label + type ("Create New Folder, Button") |
| Animations | disable globally | transitions instant; spinners static |

## Fixes

- Icon-only button: `text` set, `display: QQC2.AbstractButton.IconOnly`, plus ToolTip;
  `Kirigami.Action` icon-only still needs `text` (`tokens/icons.md`).
- Shortened label: set `Accessible.name` to the full phrase including verb and subject
  (HIG); custom controls: `Accessible.role`, `Accessible.name`, `Accessible.description`
  (Tokodon `FilterNotice.qml:29` `Accessible.role: Accessible.Button`; `LinkPreview.qml:28`
  name; `AttachmentGrid.qml:92` description for images).
- Alt text for user images where available (Tokodon attachments).
- Name items distinctive-part first ("Germany (Europe)").
- `Kirigami.PlaceholderMessage` announces itself (`_announce()`), prefer it for empty states.
- Do not blink; respect `Kirigami.Units` durations (0 when animations off).
- Do not require Meta-key shortcuts; every action reachable via menu/toolbar.
- Inclusive language: "system" not "computer/device"; "home" not "house"; avoid
  kill/abort/execute/slave (HIG list); no assumptions about ability, age, gender.
- Icons carry cultural meaning; localize per HIG icon-localization rules.

## Audit greps

```bash
grep -rn 'ToolButton\|Button' --include=*.qml . | grep -v 'text:'      # icon-only candidates
grep -rn 'Accessible\.' --include=*.qml . | wc -l
grep -rn 'hoverEnabled\|HoverHandler' --include=*.qml .                 # hover-only affordances
```
