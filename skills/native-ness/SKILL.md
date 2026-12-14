---
name: kde-native-ness
description: What makes an app feel native on Plasma versus a GTK/Qt port - style, color schemes, icons, file dialogs and portals, config storage, notifications, tray, single instance, packaging, keyboard model, window quirks. Use when an app runs on KDE but looks or behaves foreign, or when porting a non-KDE Qt/GTK app.
---

# Native-ness on Plasma

Each row: what native looks like, how to get it, how it goes wrong.

| Area | Native | Foreign / how to detect |
|------|--------|-------------------------|
| Qt Quick style | `org.kde.desktop` (qqc2-desktop-style) outside Plasma; set in `main` if `QT_QUICK_CONTROLS_STYLE` unset (all three tutorial lanes). Android/mobile: `org.kde.breeze` (Itinerary `main.cpp:201`). | Default Fusion/Basic/Material look; grep `QQuickStyle::setStyle` |
| Widgets style | `QApplication::setStyle("breeze")` only on platforms without Plasma (NeoChat `main.cpp:122,130`, Itinerary) | Fusion on Windows/macOS |
| Icon theme | `KIconTheme::initTheme()` before `QApplication`; `icon.name`/`QIcon::fromTheme`; never bundle action icons. On Windows/Android ship Breeze via Craft or `QIcon::setFallbackThemeName("breeze")` (Itinerary `main.cpp:204`) | Missing icons, blank buttons |
| Colors | `Kirigami.Theme.*`, `KColorScheme`; follow the system scheme; optional in-app chooser with `KColorSchemeManager` | Hard-coded colors; dark mode broken |
| Fonts | `Label`/`Heading`, never `Text` | Ignores System Settings fonts |
| Units | `Kirigami.Units` (HiDPI and font-scaling aware) | Pixel values |
| Dialogs | `QtQuick.Dialogs.FileDialog` / QFileDialog, which route through the desktop portal/KDE platform theme when available | Custom file pickers |
| Settings storage | KConfig (`~/.config/<app>rc`), KConfigXT; global defaults from `kdeglobals` | JSON/ini blobs in custom places, `QSettings` with a different org name |
| Window state | Remember size (position on X11); KDE session restore via `KXmlGuiWindow`/`saveProperties` (Dolphin `dolphinmainwindow.cpp:824,829`) | Window reopens at default every launch |
| Actions | Standard actions/shortcuts from `KStandardAction`/`StandardKey`; user-editable shortcuts | Hand-typed `Ctrl+...` |
| Menus | Hamburger <= ~15 items, else menubar; Widgets apps get global menu via platform | Custom title-bar menus |
| Notifications | `KNotification` with an `.notifyrc` (NeoChat `notificationsmanager.cpp`, Tokodon `notificationhandler.cpp`); in-app: `showPassiveNotification`/`InlineMessage` | Custom toasts; QSystemTrayIcon popups |
| Tray | Last resort, opt-in, only for abnormal status (HIG); `KStatusNotifierItem` | Always-on tray icon; hides to tray on close |
| Badges/progress | Task Manager badge via `QGuiApplication::setBadgeNumber` | Tray counters |
| Single instance | `KDBusService(Unique)`; activate existing window; NeoChat registers its own D-Bus name and notes KDBusService unreliability (`neochat main.cpp:213`) | Second window per launch |
| Crash/bug report | `KCrash::initialize()`; `KAboutData` bug address | Silent crash |
| Global shortcuts | `KGlobalAccel` / action collection; Meta key reserved | Meta-based app shortcuts |
| Wayland | `setDesktopFileName` equals the installed `<id>.desktop`; icons only appear if desktop file is in a standard applications dir | Generic window icon in task manager |
| Portals | Sandboxed apps rely on xdg-desktop-portal-kde for file chooser, notifications, tray (`StatusNotifierWatcher` talk-name in Flatpaks, `skills/flatpak-flathub`) | Hard failure in Flatpak |
| Packaging | KDE ID `org.kde.*`, reuse metadata, `X-KDE-*` keys, translations via `ki18n_install(po)` | Missing metainfo/screenshots |

## Porting a GTK or generic Qt app

1. Swap controls to QQC2 + Kirigami (or Widgets + KDE Frameworks): no custom styling.
2. Replace config with KConfigXT; replace dialogs with Kirigami Dialog types or Qt FileDialog.
3. Replace hand-made action systems with `Kirigami.Action`/`KActionCollection`.
4. Adopt `i18n*`; check `LANGUAGE=ar_AR`; check scheme switch; check `QT_QUICK_CONTROLS_MOBILE=1`.
5. Do not mimic GNOME patterns (no CSD-only header bars with window controls required, no
   libadwaita dialogs); KDE uses server-side decorations, toolbars, optional menubars.

## Do not

- Do not "improve" platform behavior with app-level overrides (HIG: only expose app-specific
  settings when running on a platform lacking the global setting).
- Do not skip Breeze testing: "looks fine under Fusion" proves nothing.
