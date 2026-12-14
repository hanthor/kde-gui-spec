---
name: reference-anti-patterns
description: Checklist of KDE app anti-patterns and the release checklist, each with the fix and the file to read. Use before a release or when reviewing a diff against KDE conventions.
---

# Anti-patterns and release checklist

| Anti-pattern | Fix | Read |
|--------------|-----|------|
| `QtQuick.Text` or `Text {}` | `QQC2.Label` / `Kirigami.Heading` | `tokens/typography.md` |
| Hard-coded colors, pixel margins | `Kirigami.Theme.*`, `Kirigami.Units.*` | `tokens/colors.md`, `tokens/units.md` |
| Material/Basic/Fusion style on Plasma | `org.kde.desktop` style | `skills/native-ness` |
| Bundled action icons / pixmaps | theme names | `tokens/icons.md` |
| Missing `KIconTheme::initTheme()` before `QApplication` | add | `components/kaboutdata.md` |
| Missing `setDesktopFileName` | add (Wayland icon) | `skills/about-and-metadata` |
| `Page.mainAction/leftAction/rightAction` (KF5) | `Page.actions` | `components/page.md` |
| `import org.kde.kirigami 2.x` versioned imports | `import org.kde.kirigami as Kirigami` (Okular mobile still has versioned imports: `okular/mobile/app/ui/Main.qml:12`) | `components/application-window.md` |
| "Advanced" settings page, enable/disable-only settings | progressive disclosure | `skills/preferences-ui` |
| `QSettings`/JSON for app settings | KConfigXT | `skills/settings-kconfig` |
| Hamburger menu with > 15 items; Quit in hamburger | menubar | `components/khamburgermenu.md` |
| Checkable `Button` | CheckBox/Switch | `components/text-fields.md` |
| Same icon on several visible buttons | distinct/specific icons | `tokens/icons.md` |
| Icon-only button without text/tooltip | set text + display | `skills/accessibility` |
| Success message after every action | change the UI instead | `skills/feedback-and-errors` |
| Tray icon always on, minimize-to-tray on close | opt-in, abnormal-state only | `reference/hig/status-changes.md` |
| Dialog that opens dialogs | one at a time | `components/dialogs.md` |
| Concatenated translatable fragments | whole sentences with `%1` | `skills/i18n` |
| Meta-key or bare F-key shortcuts | modifier + key via StandardKey | `tokens/shortcuts.md` |
| Fixed-width layouts | gridUnit multiples, responsive | `skills/convergence` |
| Hover-only controls | visible controls | `components/list-delegates.md` |
| Window title with version/vendor | short distinctive title | `tokens/typography.md` |

## Release checklist

- [ ] `scripts/lint-app.sh .` clean; `scripts/check-icons.sh .` clean
- [ ] `desktop-file-validate`; `appstreamcli validate --pedantic`
- [ ] runs with `QT_QUICK_CONTROLS_MOBILE=1`, at 360px, with dark scheme, font 14, `LANGUAGE=ar_AR`
- [ ] keyboard-only and Orca pass (`skills/accessibility`)
- [ ] translations installed (`ki18n_install(po)`); no untranslated strings
- [ ] Flatpak builds and runs; permissions minimal (`skills/flatpak-flathub`)
- [ ] metainfo has screenshots, releases, content rating
