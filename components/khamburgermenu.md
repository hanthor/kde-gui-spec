---
name: component-khamburgermenu
description: KHamburgerMenu in Widgets apps - curated menu shown only when the menu bar is hidden. Read when a medium-to-large Widgets app needs both a menubar and a compact menu.
---

# KHamburgerMenu

From KConfigWidgets. Gives a medium/large app a menubar *and* a curated
hamburger menu that appears (with the `application-menu` icon) when the menubar is hidden.

```cpp
auto *hamburger = static_cast<KHamburgerMenu *>(
    actionCollection()->action(KStandardAction::name(KStandardAction::HamburgerMenu)));
hamburger->setMenuBar(menuBar());
hamburger->setShowMenuBarAction(showMenuBarAction);
connect(hamburger, &KHamburgerMenu::aboutToShowMenu, this, &DolphinMainWindow::updateHamburgerMenu);
hamburger->hideActionsOf(toolBar());
```
(Dolphin: `dolphin/src/dolphinmainwindow.cpp:248-252`; the action is placed in the
toolbar by `dolphinui.rc:119 <Action name="hamburger_menu"/>`.
Gwenview: `gwenview/app/mainwindow.cpp:553-556` via
`KStandardAction::hamburgerMenu(nullptr, nullptr, actionCollection)`;
Kate: `kate/apps/lib/katemainwindow.cpp:391`.)

HIG (layout page): hamburger menu only if <= ~15 items; otherwise a real
menubar. Contents static; disable irrelevant items, do not hide them. Never put
Quit/Minimize there. Small focused apps may need neither.
Dolphin also exposes the menu inside its context menu
(`dolphincontextmenu.cpp:71`) when no menubar is reachable.
