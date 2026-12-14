---
name: kde-hig-audit
description: Audit a Kirigami/QML or Widgets/KXmlGui KDE app against the KDE HIG across 12 categories and fix violations category by category. Use when asked to audit, review, polish, or make an app "KDE HIG compliant", or before submitting to KDE Review/Flathub.
---

# HIG audit and fix loop

Quick automated pass first: `scripts/lint-app.sh <app-dir>`. Then categories below.
Read only the Reference column file per category. One commit per category:
`fix(hig): <category> - <summary>`.

## Step 0: inventory

```bash
find . -name '*.qml' -o -name '*.ui' -o -name '*ui.rc' | grep -v build
find . -name '*.kcfg' -o -name '*.desktop' -o -name '*metainfo.xml' -o -name '*appdata.xml'
grep -rln 'Kirigami.ApplicationWindow\|KXmlGuiWindow' .
```
Lane: QML (Kirigami) / Widgets (KXmlGui) / both (Okular, Kate have both or plugins).

## Categories

| # | Category | Find with | Reference |
|---|----------|-----------|-----------|
| 1 | Text and capitalization | labels in `.qml`/`i18n("...")`; title vs sentence case | `tokens/typography.md` |
| 2 | i18n | strings not in `i18n*`; missing `@context`; `...` | `skills/i18n` |
| 3 | Units | `grep -nE '(width\|height\|margin\|spacing\|radius): *[0-9]'` | `tokens/units.md` |
| 4 | Colors | `grep -nE '#[0-9a-fA-F]{3,8}\|Qt\.rgba\|"(red\|green\|white\|black)"'` | `tokens/colors.md` |
| 5 | Icons | `scripts/check-icons.sh .`; duplicate icons; icon-only without text | `tokens/icons.md` |
| 6 | Controls | checkable Buttons; Switch vs CheckBox; `Text {` | `components/text-fields.md` |
| 7 | Navigation and layout | drawer/tab bar choice; menus > 15 in hamburger | `skills/navigation-patterns` |
| 8 | Dialogs and feedback | modal overuse; success toasts; error actionability | `skills/feedback-and-errors` |
| 9 | Convergence | fixed widths; no narrow layout; `isMobile` handling | `skills/convergence` |
| 10 | Settings | `Advanced` page; restart required; storage not KConfig | `skills/settings-kconfig` |
| 11 | Accessibility | icon-only buttons without text/tooltip; `Accessible.name`; focus | `skills/accessibility` |
| 12 | Native-ness and packaging | style, `initTheme`, desktop file, metainfo | `skills/native-ness`, `skills/packaging-cmake` |

## Violation rubric (distilled from the HIG)

- Title case where sentence case belongs (labels before controls, tooltips,
  placeholders, subtitles, sentences) or the reverse (buttons, menu items, headings).
- `...` instead of U+2026; missing ellipsis on actions that always need more input;
  ellipsis on placeholder text.
- Raw `Text`, `Material` style, or hard-coded colors/pixels.
- Same icon used twice in a visible toolbar/menu; red icon on a non-destructive action;
  `trash` action with a red icon; `open-menu` (not in Breeze, see `tokens/icons.md`).
- Confirmation dialog where undo + passive notification fits; multiple dialogs.
- Success message "Task completed"; OSD from an app; tray icon on by default.
- Tabs closable but not reorderable; tab bar visible with one tab; tabs > 5.
- Settings: "Advanced" page, settings that merely enable/disable a feature as the
  main content, relaunch needed, overriding platform styling.
- Error text without a next step; "You ..." phrasing; blaming the app for external failures.
- Window title with version/vendor; "Main Window".
- Missing size memory; keeps running in tray after close.

Severity: **critical** broken (missing icon, inaccessible control, crash), **major**
clear HIG violation, **minor** polish.

## Report format

```markdown
## 5. Icons - 2 violations
| Severity | Location | Issue | Fix |
|----------|----------|-------|-----|
| critical | src/qml/Main.qml:42 | `trash-symbolic` not in Breeze | `edit-delete` |
```

Fix order: 12 -> 5 -> 8 -> 11 -> 7 -> 2 -> 1 -> rest (breakage before polish).
Pattern harvesting (not compliance): use `audits/TEMPLATE.md`.
