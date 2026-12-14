---
name: component-formcard
description: kirigami-addons FormCard (FormCardPage, FormCard, form delegates, FormHeader, AboutPage) for modern settings and detail pages. Read when building settings, about, or form pages in a Kirigami app.
---

# FormCard (kirigami-addons)

Module URI: `org.kde.kirigamiaddons.formcard` (verified in kirigami-addons
CMake, v1.16.2). Add `KF6KirigamiAddons` to CMake and QML runtime deps.

```qml
import org.kde.kirigamiaddons.formcard as FormCard

FormCard.FormCardPage {                      // KClock settings/SettingsPage.qml:15
    title: i18n("Settings")
    FormCard.FormHeader { title: i18n("General") }
    FormCard.FormCard {
        FormCard.FormSwitchDelegate { text: i18n("Use 24-hour time"); checked: Config.use24h; onToggled: Config.use24h = checked }
        FormCard.FormDelegateSeparator {}
        FormCard.FormComboBoxDelegate { text: i18n("Notification"); model: [...] }
    }
    FormCard.FormCard {
        FormCard.FormButtonDelegate { text: i18n("About KDE"); onClicked: applicationWindow().pageStack.push(kdePage) }
        Component { id: kdePage; FormCard.AboutKDEPage {} }
    }
}
```

## Delegate catalog (files in `src/formcard/`)

Button, Check, ColorDelegate, ComboBox, DateTime, File, Folder, Icon, Link,
PasswordField, Radio, RadioSelector, Slider, SpinBox, Switch, TextArea,
TextField, Text, Section text, PlaceholderMessage, Collapsible, Separator,
Header, `FormCardDialog`, `FormGridContainer`.

About pages: `FormCard.AboutPage { aboutData: KCA.AboutData }` and
`FormCard.AboutKDEPage` (KClock `qml/components/AboutPage.qml`, `settings/SettingsPage.qml:113-118`); `KCA` = `org.kde.coreaddons`.

## When

Prefer FormCard over `FormLayout` for apps that also run on mobile (full-width
rows, touch-sized targets). Use `ConfigurationView` (`configuration-view.md`)
for a multi-section settings window.
