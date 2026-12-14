# Audit: Tokodon

> **App ID**: org.kde.tokodon - **Lane**: Kirigami/QML + C++ (Mastodon client)
> **Source**: https://invent.kde.org/network/tokodon @ `7692aea` - **Audited**: 2026-12-14
> **Files**: 127 `.qml` / 0 `.ui` / 0 rc / 2 `.kcfg` / 1 metainfo

## Key patterns

### ConfigurationView settings window
- `src/qml/Settings/TokodonConfigurationView.qml:12-80` `KirigamiSettings.ConfigurationView { modules: [ConfigurationModule {moduleId,text,icon.name,page: () => Qt.createComponent("org.kde.tokodon","AppearancePage"), visible: AccountManager.hasAccounts}, SpellcheckingConfigurationModule {}, ShortcutsConfigurationModule {...}] }`. Icons: `preferences-desktop-theme-global`, `-notification`, `-security`, `-system-users`.
- Opened by `settingsWindow.open()` from the login flow (`LoginFlow/WelcomePage.qml:33,120`): settings reachable before sign-in.
- **Copy it when**: you want the standard convergent Preferences window.

### KConfigXT generated QML properties
- `src/CMakeLists.txt:373` `kconfig_target_kcfg_file(tokodon_static FILE config.kcfg CLASS_NAME Config MUTATORS GENERATE_PROPERTIES GENERATE_MOC DEFAULT_VALUE_GETTERS PARENT_IN_CONSTRUCTOR ...)`.

### i18n in QML modules
- Uses `import org.kde.ki18n as KI18n` and `KI18n.i18n(...)` (`PostDelegate/LinkPreview.qml:28`, `PostMenu.qml:68`); domain `main.cpp:81`.

### Welcome/login flow as empty state
- `LoginFlow/WelcomePage.qml`, `ServersPage.qml:61` (mobile branch): service explanation + sign-in, matching HIG "front-end for an online service" guidance. Credentials: KWallet (HIG recommendation; implementation not re-read: unverified).

### Notifications with actions
- `account/notificationhandler.cpp:32,50-51,69,79,285` `KNotification` + `KNotificationAction` (view post/profile).

### Accessibility
- `PostDelegate/LinkPreview.qml:28` composed `Accessible.name`; `FilterNotice.qml:29` `Accessible.role: Accessible.Button`; `AttachmentGrid.qml:92` `Accessible.description` from alt text.

### Convergent menus and messaging
- `PostDelegate/AttachmentMenu.qml:20` `ConvergentContextMenu`; `PostMenu.qml:68` `showPassiveNotification("Post link copied")`; `AccountHeader.qml:65` InlineMessage; `CollectionPage.qml:147` PlaceholderMessage; `MediaContainer.qml:126` PromptDialog; `Settings/AccountPage.qml:92` NavigationTabBar as page header.

## Findings

Desktop-only extras gated by `!Kirigami.Settings.isMobile` (`Settings/AppearancePage.qml:44`, `LanguageSelector.qml:116`). Reference implementation for FormCard-heavy settings.
