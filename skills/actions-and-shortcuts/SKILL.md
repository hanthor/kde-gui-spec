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
User-editable shortcuts in QML: kirigami-addons modules `org.kde.kirigamiaddons.statefulapp`
(C++: `AbstractKirigamiApplication`, `KirigamiActionCollection`, `ActionData`;
`src/actions/CMakeLists.txt:88-89`) and `org.kde.kirigamiaddons.actions` (QML:
`StatefulWindow`, `ActionCollection`, `ActionData`, `Application`), shown by the app template
(`templates/kirigamiaddons6/src/qml/Main.qml:17-60` @ `0d999cd`): root is
`KirigamiActions.StatefulWindow { windowName: "MyApp"; application: KirigamiActions.Application { configurationView: ... } }`;
declare a plain `Kirigami.Action`, register it in `KirigamiActions.ActionCollection { application: root.application; name: "main"
KirigamiActions.ActionData { name: "increment_counter"; icon.name: "list-add-symbolic"; defaultShortcut: "Ctrl+I"; action: ... } }`;
drawer entries use `Kirigami.Action { fromQAction: root.application.action("options_configure") }`
(also `options_configure_keybinding`, `open_about_page`, `open_about_kde_page`, `file_quit`).
`StatefulWindow` provides window-size restore, About pages, a command bar and a shortcut editor
(`StatefulWindow.qml` doc comment). Link C++ side with `KirigamiAddonsActions`.

## Rules

- Every action has a shortcut or is assignable; standard ones never retyped.
- Modifier + alphanumeric; never bare F-keys only; never Meta.
- Context menu items mirror menubar/toolbar actions; neither is the only path.
- Disable, do not hide, irrelevant menu items; hide only in toolbars/tabs when the
  whole concept does not apply.
- Check conflicts: `grep -rn 'Shortcut\|shortcut:' --include=*.qml --include=*.cpp .`.
- Command palette: `StatefulWindow` already wires it (`StatefulWindow.qml:93-140`,
  `onOpenKCommandBarAction`); no extra code beyond registering actions in an `ActionCollection`.
