---
name: tokens-shortcuts
description: Standard KDE keyboard shortcuts and how to obtain them (KStandardShortcut, KStandardActions, StandardKey). Read when assigning accelerators or auditing shortcut conflicts.
---

# Shortcuts

Do not hand-write standard shortcuts. Get them from the framework so users'
custom bindings and locale variants apply.

| Layer | Use |
|-------|-----|
| C++ widgets | `KStandardAction::quit/open/save/undo/preferences/...(…, actionCollection())` (`kcalc/kcalc.cpp:170,173,224`; `okular/shell/shell.cpp:563-579`). `KStandardShortcut` for raw sequences. |
| QML + Kirigami | `shortcut: StandardKey.Preferences` on a `Kirigami.Action` (`kclock/src/kclock/qml/Main.qml:57`); `StandardKey.*` for others. |
| Addons | `org.kde.kirigamiaddons.statefulapp` + `actions` modules provide a `KirigamiActionCollection` with user-editable shortcuts (`kirigami-addons/src/actions`); see `components/configuration-view.md`. |

## HIG rules

- Every action gets a shortcut, or shortcuts are user-assignable.
- Never `Meta` for app shortcuts (reserved for global); never a bare function key.
- Shortcuts are accelerators only; primary workflows stay visible.
- Two-finger gestures only on touchpad/touchscreen.
- Mnemonics (`&Text` / `&` in `i18n` strings) only on buttons, radio buttons,
  checkboxes, switches; menus auto-generate.
- Tab switching uses KStandardShortcut sequences; hide tab bar with one tab.
