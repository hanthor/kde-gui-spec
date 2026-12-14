---
name: component-configuration-view
description: kirigami-addons settings module (ConfigurationView, ConfigurationModule) for a categorized, searchable, convergent settings window in QML apps. Read when you need a Preferences window that matches NeoChat/Tokodon.
---

# ConfigurationView (org.kde.kirigamiaddons.settings)

```qml
import org.kde.kirigamiaddons.settings as KirigamiSettings

KirigamiSettings.ConfigurationView {
    id: settings
    modules: [
        KirigamiSettings.ConfigurationModule {
            moduleId: "appearance"
            text: i18n("Appearance")
            icon.name: "preferences-desktop-theme-global"
            page: () => Qt.createComponent("org.example.app", "AppearancePage")
        },
        KirigamiSettings.SpellcheckingConfigurationModule {},
        KirigamiSettings.ShortcutsConfigurationModule { /* needs an action collection */ }
    ]
}
// open with: settings.open()   (ConfigurationView.qml:111; Tokodon WelcomePage.qml:120)
```

Verified `ConfigurationModule`: required `moduleId`, `text`, `page` (function
returning a component), `visible`, `searchable`, `keywords`,
`initialProperties`, `category`, `icon`.
`ConfigurationView`: `title`, `modules`, `open(defaultModule)`.
Real file: `tokodon/src/qml/Settings/TokodonConfigurationView.qml`.
Pages inside are typically `FormCard.FormCardPage` (`formcard.md`) bound to the
KConfigXT singleton (`skills/settings-kconfig`).
Shortcuts module: kirigami-addons also ships `KirigamiActionCollection` in
`org.kde.kirigamiaddons.actions` (verified files; wiring details unverified).

Apply immediately; no Apply/OK buttons unless the module is a KCM.
