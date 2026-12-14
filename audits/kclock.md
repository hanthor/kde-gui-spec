# Audit: KClock

> **App ID**: org.kde.kclock - **Lane**: Kirigami/QML (+ daemon + Plasma applet)
> **Source**: https://invent.kde.org/utilities/kclock @ `b5ce3d2` - **Audited**: 2026-12-14
> **Files**: 43 `.qml` / 0 `.ui` / 0 rc / 1 `.kcfg` / 1 metainfo

## Architecture

```
kclock (GUI)  src/kclock/main.cpp        Kirigami.ApplicationWindow (qml/Main.qml:13)
 +- globalDrawer (wide) | footer NavigationTabBar (narrow)
 +- contextDrawer: Kirigami.ContextDrawer {}   (Main.qml:37)
 +- pageStack + PagePool -> Time/Timers/Stopwatch/Alarms/Settings/About pages
kclockd (daemon) src/kclockd/main.cpp    alarms/timers, own KAboutData + domain
plasmoid  src/plasmoid/KClock/package    desktop widget
```

## Key patterns

### Width-driven navigation swap
- **Components**: GlobalDrawer, NavigationTabBar, `footer`
- **Where**: `src/kclock/qml/Main.qml:50` (`isWidescreen: root.width >= 500`), `:108-130` (`changeNav`), `qml/components/BottomToolbar.qml:13`
- **Copy it when**: a top-level destination set of <= 5 must work on phone and desktop.

### PagePool for top-level pages
- `Main.qml:100-106` `pagePool.loadPage(Qt.resolvedUrl("time/TimePage.qml"))`; one object per destination, preserved state.

### Single-column page stack
- `Main.qml:39-47`: `globalToolBar.style: ToolBar`, `columnView.columnResizeMode: SingleColumn`, `popHiddenPages: true`.

### FormCard settings and About
- `qml/settings/SettingsPage.qml:15` `FormCard.FormCardPage`; delegates at `:38,:56,:80,:100`; `FormDelegateSeparator` between; `AboutKDEPage` at `:117`; `qml/components/AboutPage.qml` = `FormCard.AboutPage { aboutData: KCA.AboutData }`.

### Settings action with standard key
- `Main.qml:53-66` `Kirigami.Action { icon.name: "settings-configure"; shortcut: StandardKey.Preferences }`.

### Process model
- `src/kclock/main.cpp:89-90` `KDBusService` Unique vs Multiple (`--new-window`); CLI options for lockscreen alarm popups (`:55-70`).

### Mobile-specific UI
- `Kirigami.Settings.isMobile` for window size (`Main.qml:21-22`) and form fields (`alarm/AlarmFormPage.qml:45`).

## Vitals

| Property | Value |
|----------|-------|
| Default size | 550x500 desktop, 360x720 mobile (`Main.qml:21-22`) |
| Navigation | sidebar >= 500px, bottom tab bar below |
| Settings | KConfigXT `kclockdsettings.kcfgc` shared with daemon (`CMakeLists.txt:47`, daemon `:40`) |
| Translation | `KLocalizedString::setApplicationDomain("kclock")` (`main.cpp:41`), daemon `"kclockd"` |
| Icons | `settings-configure`, `kde-symbolic` |

## Findings

Good reference for convergence; uses `QT_QUICK_CONTROLS`-agnostic QML and leaves style
selection to `main.cpp` (not re-read). Settings UI is a single page, not ConfigurationView.
