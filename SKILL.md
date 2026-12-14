---
name: kde-gui
description: Authoritative resource for building, auditing, and fixing KDE Plasma apps in Qt6 - Kirigami/QML and QtWidgets/KXmlGui lanes. Tokens, component references, pattern skills, mirrored KDE HIG, real-app audits, lint scripts. Use when building a KDE app, adding KDE GUI features, auditing HIG compliance, packaging for Flatpak/Flathub/Craft, or when the user mentions Kirigami, KDE Frameworks, KXmlGui, KConfig, Breeze, or Plasma.
---

# KDE GUI - Router

Read ONLY the one or two files your task needs. Counts live in `scripts/counts.sh`.
Pick the lane first: **Kirigami/QML** (new apps, mobile-capable) or **Widgets/KXmlGui**
(dense desktop tools); see `reference/app-architecture.md` if unsure.

## Route by task

| Your task | Read this |
|-----------|-----------|
| New app end-to-end (scaffold -> Flatpak) | `QUICKSTART.md` (C++/QML, Python, Rust lanes) |
| Scaffold UI, Kirigami | `skills/quick-start-kirigami/SKILL.md` |
| Scaffold UI, Widgets | `skills/quick-start-widgets/SKILL.md` |
| Build files per language | `skills/language-quickstart/SKILL.md` |
| Audit / review / polish an app | `skills/kde-hig-audit/SKILL.md` (quick pass: `scripts/lint-app.sh <dir>`) |
| App looks/behaves foreign on Plasma | `skills/native-ness/SKILL.md` |
| Make an app match Dolphin/Kate/System Settings in style | `skills/kde-look-and-feel/SKILL.md` |
| Persist settings, window state | `skills/settings-kconfig/SKILL.md` |
| Preferences window / KCM | `skills/preferences-ui/SKILL.md` |
| About page, desktop file, metainfo | `skills/about-and-metadata/SKILL.md` |
| Translatable strings | `skills/i18n/SKILL.md` |
| Icons, dark mode, color scheme | `skills/icons-and-theming/SKILL.md` |
| Phone/tablet/narrow windows | `skills/convergence/SKILL.md` |
| Keyboard, screen reader, a11y | `skills/accessibility/SKILL.md` |
| Drawer vs tabs vs page stack | `skills/navigation-patterns/SKILL.md` |
| Errors, undo, notifications | `skills/feedback-and-errors/SKILL.md` |
| Commands and shortcuts | `skills/actions-and-shortcuts/SKILL.md` |
| CMake/ECM/Craft/kde-builder | `skills/packaging-cmake/SKILL.md` |
| Flatpak / Flathub | `skills/flatpak-flathub/SKILL.md` |
| Plugins, KParts, KCM, KRunner | `skills/extensibility-plugins/SKILL.md` |

## Route by lookup

| You need | Read this |
|----------|-----------|
| A Kirigami/KDE component's API and usage | `components/<name>.md` (list in `INDEX.md`) |
| Spacing, sizes, durations | `tokens/units.md` |
| Real pixel sizes of native controls | `tokens/breeze-metrics.md` |
| Colors / Theme roles | `tokens/colors.md` |
| Text rules, capitalization | `tokens/typography.md` |
| Valid icon name + icon rules | `tokens/icons.md`; grep `reference/icons-breeze.txt`; `scripts/check-icons.sh` |
| Standard shortcuts | `tokens/shortcuts.md` |
| Official HIG wording | `reference/hig/<topic>.md` |
| What NOT to do, release checklist | `reference/anti-patterns.md` |
| "How does app X do Y?" | `audits/<app>.md` (cited `file:line`) |
| Measured core-app facts, house style, HIG-vs-practice | `reference/core-app-conventions.md`, `reference/core-apps/<app>.md` |
| Resolved/unresolved earlier questions | `reference/open-questions.md` |
| Was this verified? | `reference/VERIFIED.md` |

## Non-negotiable defaults (memorize, do not re-read)

- Root: `Kirigami.ApplicationWindow` (QML) or `KXmlGuiWindow` (Widgets). New apps: Kirigami.
- Never hard-code colors or pixels: `Kirigami.Theme.*`, `Kirigami.Units.*` / `KColorScheme`.
- `QQC2.Label`/`Kirigami.Heading`, never raw `Text`. Import `org.kde.kirigami as Kirigami` (unversioned).
- Every string through `i18n()`/`i18nc("@context", ...)`; ellipsis is the single character U+2026,
  only on actions that always need more input.
- Capitalization: sentence case for labels before controls, tooltips, placeholders, sentences;
  title case for buttons, menu items, headings.
- Icons from the Breeze theme by name (`icon.name`), symbolic <= 22px, full color >= 32px; never
  bundle action icons; validate with `scripts/check-icons.sh`.
- Settings in KConfigXT (`.kcfg`), applied immediately; no "Advanced" page.
- Standard actions/shortcuts from `KStandardAction`/`StandardKey`; no Meta, no bare function keys.
- Feedback: change the UI, not "Done" toasts; `InlineMessage`/passive notification; undo over confirm.
- Style `org.kde.desktop` outside Plasma; `KIconTheme::initTheme()` first; `setDesktopFileName`.
- Test narrow (`QT_QUICK_CONTROLS_MOBILE=1`, 360px), dark scheme, font 14, RTL (`LANGUAGE=ar_AR`).
