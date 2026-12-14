---
name: component-kxmlgui-window
description: KXmlGuiWindow with an XMLGUI .rc file (menus, toolbars, actions) for QtWidgets KDE apps. Read when building or restructuring a Widgets main window, menus, or toolbars.
---

# KXmlGuiWindow + ui.rc

Widgets apps declare menus/toolbars in XML and fill an action collection from C++;
users can then edit toolbars and shortcuts.

```cpp
// mainwindow.cpp  (official tutorial: docs/getting-started/kxmlgui/using_actions)
MainWindow::MainWindow(QWidget *parent) : KXmlGuiWindow(parent)
{
    textArea = new KTextEdit();
    setCentralWidget(textArea);

    auto *clear = new QAction(this);
    clear->setText(i18n("&Clear"));
    clear->setIcon(QIcon::fromTheme(u"edit-clear"_s));
    actionCollection()->addAction(u"clear"_s, clear);
    actionCollection()->setDefaultShortcut(clear, Qt::CTRL | Qt::Key_L);
    connect(clear, &QAction::triggered, textArea, &KTextEdit::clear);

    KStandardAction::quit(qApp, &QCoreApplication::quit, actionCollection());
    setupGUI(Default, u"texteditorui.rc"_s);
}
```

```xml
<!-- texteditorui.rc -->
<gui name="texteditor" version="1"
     xmlns="https://www.kde.org/standards/kxmlgui/1.0">
  <MenuBar><Menu name="file"><Action name="clear"/></Menu></MenuBar>
  <ToolBar name="mainToolBar"><text>Main Toolbar</text><Action name="clear"/></ToolBar>
</gui>
```
```cmake
find_package(KF6 REQUIRED COMPONENTS XmlGui CoreAddons I18n WidgetsAddons)
install(FILES texteditorui.rc DESTINATION ${KDE_INSTALL_KXMLGUIDIR}/texteditor)
```

Verified from the official tutorial sources (`using_actions/`) and real apps:
the `.rc` install line (`using_actions/CMakeLists.txt:47`), `setupGUI(...)`
flag combos: Dolphin `Save | Create | ToolBar` (`dolphin/src/dolphinmainwindow.cpp:220`),
Okular `Keys | ToolBar | Save` (`okular/shell/shell.cpp:266`), phone-specific rc
`dolphinuiforphones.rc` chosen by `KRuntimePlatform` (`:219`).
Bump the `version="N"` attribute of an `.rc` when you change defaults (KCalc rc is
`version="22"`, `kcalc/kcalcui.rc:2`), otherwise users' saved toolbar layouts
override your change.

## Rules

- The action `name` in `.rc` must match the key in `actionCollection()`.
- Standard actions only via `KStandardAction` (`kstandardaction.md`).
- Plugins and KParts bring their own `.rc` merged into the host
  (`kate/addons/search/ui.rc`, `okular/part/part.rc`).
- Remember window size: `setAutoSaveSettings()`/`KWindowConfig` - Kate restores via
  `KWindowConfig::restoreWindowSize` (`kate/apps/lib/katemainwindow.cpp:162`).
- Show tooltips with `KToolTipHelper` (default in `KXmlGuiWindow`, per HIG).
