---
name: reference-app-architecture
description: Which technology and window structure to choose for a KDE app (Kirigami QML vs QtWidgets/KXmlGui vs hybrid), with real app examples. Use at project start or when planning a port.
---

# Architecture choice

HIG (`reference/hig/kde-app-design.md`): KDE recommends QtQuick + Kirigami for new apps; QtWidgets
remains right for dense desktop tools.

| If the app is... | Choose | Real examples (audits/) |
|------------------|--------|-------------------------|
| Mobile-capable, content/list based, modern | Kirigami QML + C++/Python/Rust backend | NeoChat, Tokodon, Itinerary, KClock |
| Media/player with rich custom visuals | Kirigami QML, separate mobile layout | Elisa |
| Dense document/IDE/file manager | Widgets + KXmlGui (+ KParts, plugins) | Dolphin, Kate, Okular, Gwenview, KCalc |
| Both audiences | shared C++ core; Widgets desktop shell + Kirigami mobile shell | Okular (`okular/mobile/app/ui`) |
| Settings for Plasma | QML KCM | System Settings modules (`audits/systemsettings.md`) |

## Window anatomy (Kirigami)

```
Kirigami.ApplicationWindow
  globalDrawer (sidebar / hamburger menu)   contextDrawer (page actions on narrow)
  pageStack (PageRow): Page / ScrollablePage ... (columns on wide, single on narrow)
  footer: NavigationTabBar (narrow)
```
## Window anatomy (Widgets)

```
KXmlGuiWindow
  menubar (rc)  toolbar(s) (rc)  central widget / tabs  dock widgets (tool views)  statusbar
  hamburger (KHamburgerMenu) when menubar hidden
```
## Backend split

C++ (QObject singletons / models registered with QML_ELEMENT or `ecm_add_qml_module`)
-> QML. Python: PySide6 objects. Rust: cxx-qt bridge. Keep UI logic in QML, state and I/O in
the backend; settings in KConfigXT; async via Qt's event loop (no blocking calls).
