---
name: kde-actions-and-shortcuts
description: Define commands once and expose them as menu items, toolbar buttons and user-editable shortcuts - KActionCollection/KStandardAction (Widgets), Kirigami.Action and kirigami-addons action collections (QML). Use when adding commands, shortcuts, or a command palette.
---

# Actions and shortcuts

One action object, many containers. Standards come from the framework (`tokens/shortcuts.md`).

## Widgets

```cpp
auto *ac = actionCollection();
auto *a = new QAction(QIcon::fromTheme(u"view-refresh"_s), i18n("&Reload"), this);
ac->addAction(u"reload"_s, a);                       // name referenced from the .rc
ac->setDefaultShortcut(a, Qt::Key_F5);                // user can change it (Configure Shortcuts)
KStandardAction::quit(qApp, &QCoreApplication::quit, ac);
```
Reference it in `ui.rc` (`components/kxmlgui-window.md`). Dolphin and Kate attach
dozens; Kate plugins add theirs through their own rc.

## Kirigami

`Kirigami.Action` with `shortcut: StandardKey.X` or `"Ctrl+L"`, `icon.name`, `text`,
`displayHint`, `children` for submenus (`components/actions.md`). Place in
`Page.actions`, `GlobalDrawer.actions`, `ActionToolBar`, `NavigationTabBar`.
Bridge from C++: `Kirigami.Action { fromQAction: myQAction }`.
User-editable shortcuts in QML: kirigami-addons `org.kde.kirigamiaddons.actions` +
`statefulapp` modules (`AbstractKirigamiApplication`, `KirigamiActionCollection`;
files verified, usage unverified here) with `ShortcutsConfigurationModule`
(`components/configuration-view.md`).

## Rules

- Every action has a shortcut or is assignable; standard ones never retyped.
- Modifier + alphanumeric; never bare F-keys only; never Meta.
- Context menu items mirror menubar/toolbar actions; neither is the only path.
- Disable, do not hide, irrelevant menu items; hide only in toolbars/tabs when the
  whole concept does not apply.
- Check conflicts: `grep -rn 'Shortcut\|shortcut:' --include=*.qml --include=*.cpp .`.
- Command palette: kirigami-addons ships a command-bar filter model
  (`kirigami-addons/src/actions/commandbarfiltermodel.cpp`); wiring unverified.
