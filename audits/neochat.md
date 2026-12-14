# Audit: NeoChat

> **App ID**: org.kde.neochat - **Lane**: Kirigami/QML + C++ (libQuotient)
> **Source**: https://invent.kde.org/network/neochat @ `88a9270` - **Audited**: 2026-12-14
> **Files**: 219 `.qml` / 0 `.ui` / 0 rc / 1 `.kcfg` / 1 metainfo

## Architecture

```
Kirigami.ApplicationWindow (src/app/qml/Main.qml:15)  minimumWidth gridUnit*20 (:122)
 +- pageStack (PageRow): room list | RoomPage | ... ; columns by wideMode (:163)
 +- globalDrawer  modal: !wideScreen (:262)
 +- contextDrawer: RoomDrawer (:242)
 +- GlobalMenuStub (global menu where Kirigami.Settings.hasPlatformMenuBar) (:188)
```

## Key patterns

### Bootstrap for non-Plasma platforms
- `src/app/main.cpp:106` `KIconTheme::initTheme()`; `:115-130` QGuiApplication on Android else `QApplication` + `setStyle("breeze")`; `:133` domain; `:138` `setDesktopFileName`; `:168-169` `KAboutData::setApplicationData` + window icon; `:143-144` `KColorSchemeManager`-style scheme apply from config; `:277` `KLocalization::setupLocalizedContext`; `:293` `engine.loadFromModule("org.kde.neochat","Main")`.

### KConfigXT with QML registration
- `src/app/CMakeLists.txt:237` `kconfig_target_kcfg_file(neochat FILE neochatconfig.kcfg CLASS_NAME NeoChatConfig MUTATORS GENERATE_PROPERTIES DEFAULT_VALUE_GETTERS PARENT_IN_CONSTRUCTOR SINGLETON GENERATE_MOC QML_REGISTRATION)`; groups General/Timeline/RoomDrawer/RoomInfo in `neochatconfig.kcfg:8,65,133,153`.

### Desktop vs mobile branches
- `RoomPage.qml:131,153,170` and `Main.qml:279` (`Kirigami.Settings.isMobile`); `ConvergentContextMenu` in `UserMenu.qml:15`.

### In-context messaging
- `RoomPage.qml:235` `Kirigami.InlineMessage`; `:300` PlaceholderMessage via `sourceComponent`; `NotificationsView.qml:32,38` placeholder as list `footer`.

### FormCard dialogs/pages
- `ManageKeyStorageDialog.qml:11,23` `FormCardPage` with `InlineMessage` header; `MeetingDialog.qml:11` `PromptDialog`.

### System notifications
- `notificationsmanager.cpp:11-13` KNotification, permission and reply action; **does not use KDBusService** (comment `main.cpp:213`): registers its D-Bus name manually (`:214`).

### Accessibility hooks
- `ServerComboBox.qml:71` `Accessible.name: text`; `Main.qml:114` debug focus tracing uses `Accessible.name`.

## Findings

- Opens dialogs as page-stack layers: `pageStack.pushDialogLayer(...)` (`RoomPage.qml:142`, `UserDetailDialog.qml:207,275`).
- One `QQC2.ApplicationWindow` separate window (`FullScreenMap.qml:13`).
- Minimize-to-tray exists (`Main.qml:279` `NeoChatConfig.minimizeToSystemTrayOnStartup`): HIG says tray must be opt-in and abnormal-state only (check the default in `neochatconfig.kcfg`: unverified).
- Upstream typo found by `scripts/check-icons.sh`: `icon.name: "mail-attachment-symbollic"` at `src/roominfo/RoomDrawer.qml:179`
  and `src/roominfo/RoomDrawerPage.qml:99` (the catalog has `mail-attachment-symbolic`; `SendBar.qml:122,154` use `mail-attachment`).
