---
name: component-kstandardaction
description: KStandardAction and KStandardShortcut factory helpers that give standard text, icon and shortcut for Quit, Open, Save, Preferences, Undo and more. Read when adding any standard command to a Widgets app.
---

# KStandardAction

```cpp
KStandardAction::quit(this, &KCalculator::close, actionCollection());      // kcalc.cpp:170
KStandardAction::undo(display, &Display::undo, actionCollection());        // kcalc.cpp:173
KStandardAction::preferences(this, &KCalculator::showSettings, actionCollection()); // kcalc.cpp:224
m_recent = KStandardAction::openRecent(this, SLOT(openUrl(QUrl)), actionCollection()); // okular shell.cpp:564
```

Also verified in real code: `showMenubar`, `showStatusbar` (`kate katemainwindow.cpp:305,309`),
`print`, `close`, `open`, `HamburgerMenu` (`khamburgermenu.md`),
`ac->addAction(KStandardAction::Back, "name")` (`kate katemainwindow.cpp:345`).

Why: text, icon, shortcut and translations are standardized (HIG text page:
"For standard actions, use KStandardActions"). The app's "Configure <App>…" action is
`KStandardAction::preferences`; the QML equivalent is
`shortcut: StandardKey.Preferences` plus `icon.name: "settings-configure"`.

Do not use `Ctrl+,` handcrafted; let KStandardShortcut decide.
