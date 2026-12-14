---
name: kde-preferences-ui
description: Build the settings UI for a KDE app - Kirigami ConfigurationView/FormCard, FormLayout, KConfigDialog, KPageDialog, or a QML KCM for System Settings. Use when asked for a Preferences window or Settings page and you must choose the right mechanism.
---

# Preferences UI: choose the mechanism

| App kind | Use | Open with |
|----------|-----|-----------|
| Kirigami app, several sections, desktop+mobile | `KirigamiSettings.ConfigurationView` + `FormCard` pages (`components/configuration-view.md`, `formcard.md`) | `StandardKey.Preferences` action -> `settings.open()` (Tokodon/NeoChat) |
| Kirigami app, one short page | `FormCard.FormCardPage` pushed on the page stack (KClock `SettingsPage.qml`) | Action in drawer/menu |
| Kirigami app, simple form | `Kirigami.FormLayout` | same |
| Widgets app | `KConfigDialog` (`components/kconfigdialog.md`) | `KStandardAction::preferences` |
| Big Widgets app with many pages/plugins | `KPageDialog` + embedded `KCModule`s (Dolphin, Kate) | same |
| Desktop-wide behavior (belongs to the system) | A KCM in System Settings (`components/kcm-module.md`) | `kcmshell6 <id>` |

## Rules (HIG powerful-when-needed, getting-input)

- Settings support *different valid workflows*, not feature toggles; delete settings
  that exist to avoid a decision or work around a bug.
- Do not override platform settings or theming, unless the platform lacks the setting.
- Apply immediately; no restart. If the page has Apply/OK it is a dialog/KCM, with
  `KConfigDialog::settingsChanged` driving updates (KCalc `updateSettings`).
- No "Advanced" page; use progressive disclosure (details on sub-page or collapsed
  section); name pages after content ("Appearance", "Notifications", not "General 2").
- Pages get distinct `preferences-*` icons (Tokodon: `preferences-desktop-theme-global`,
  `preferences-desktop-notification`, `preferences-security`, `preferences-system-users`).
- Switch for instant-apply booleans, CheckBox otherwise; radio <= 3, combo <= 10.
- Include spell-checking and shortcuts modules where relevant:
  `KirigamiSettings.SpellcheckingConfigurationModule`, `ShortcutsConfigurationModule`.
- Keyboard: `StandardKey.Preferences` / `KStandardAction::preferences`; action text
  "Configure <App>…" is the KDE standard (KStandardAction supplies it).
