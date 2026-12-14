---
name: kde-look-and-feel
description: Make a new KDE app indistinguishable in style from Dolphin, Kate, Okular, System Settings, Discover and the other core apps - window size, chrome, spacing, sidebars, typography, icons, empty states, settings layout - with a pass/fail checklist. Use when building or restyling an app and "looks like KDE's own apps" is the goal, or when a design review says the app feels off.
---

# KDE look and feel (match the core apps)

Numbers and sources: `reference/core-app-conventions.md` (tables with confidence), per-app facts in
`reference/core-apps/<app>.md`, native control sizes in `tokens/breeze-metrics.md`, QML tokens in
`tokens/units.md`. Pick the nearest core app as your model, then run the checklist.

| Your app is like | Model on | Lane |
|------------------|----------|------|
| File/list/detail browser | Dolphin, Gwenview | Widgets |
| Document or editor, many tool panels | Kate, Okular | Widgets |
| Store/catalog with cards and a sidebar | Discover | Kirigami |
| Media library + player | Elisa | Kirigami |
| Settings module | System Settings KCM (`SimpleKCM`) | Kirigami |
| Small utility, fixed layout | KCalc, Spectacle | Widgets / Kirigami |

## Recipe

1. Window: restore saved geometry (`setupGUI(Save...)` / `StatefulWindow`); first-run size about
   900-1000 x 650-700 (Widgets: a `sizeHint()` floor, optionally 60% of the screen; QML: `gridUnit * 50` x `* 36`
   as Elisa does). Minimum from layouts or `gridUnit * 17-20` wide so narrow mode still works.
2. Chrome: one toolbar, few actions, hamburger (`application-menu`) last. Simple app: hide the menubar by default
   (Dolphin, Konsole); dense tool: keep the menubar and add the hamburger. Quit never in the hamburger.
3. Spacing: never hand-place margins in Widgets (Breeze gives 10 window / 6 child / 6 spacing); content
   containers (views, splitters) have margins 0 and spacing 0, controls supply their own padding. QML: `Units.*` only
   (6 `mediumSpacing` gaps, 8 `largeSpacing` padding; fixed, not font-scaled).
4. Sidebar: persistent on desktop, modal when narrow (`Kirigami.GlobalDrawer`), about 12-15 gridUnit wide, resizable
   and persisted when it holds content; icon size 22 for tab strips.
5. Type: system font, no custom chrome fonts; `Kirigami.Heading` level 2-3 for sections (never raw sizes).
6. Icons: names from `reference/icons-breeze.txt`, standard actions from `KStandardAction`; add a fallback for any
   non-catalog icon. Run `scripts/check-icons.sh`.
7. Empty/error states: QML `PlaceholderMessage` (icon + short text + optional action); Widgets: centered dim label and
   `KMessageWidget` at Header position for recoverable errors.
8. Settings: KCM / `KPageDialog` list face for Widgets apps, `FormCard`/`FormLayout` pages for Kirigami, `Apply` only in a
   KCM host; no "Advanced" page.
9. Shortcuts: standard ones from `KStandardAction`/`StandardKey`; F9/F7 style panel toggles, F11 fullscreen.

## Checklist (all must be yes)

- [ ] `scripts/lint-app.sh <dir>` is clean (includes `unknown context marker` and `KF5 leftovers`).
- [ ] No pixel literal in QML layout; no `setContentsMargins` literals in Widgets apart from documented zeros.
- [ ] No hard-coded colours (a media image behind chrome is the only precedent).
- [ ] Window restores size/state; narrow window (360 px) and font 14 pt still usable; dark scheme checked.
- [ ] Hamburger uses `application-menu`; toolbar has <= ~8 visible actions (rest `priority="0"` or overflow).
- [ ] Sidebar width, tab strips and icon sizes match the model app's row in `core-app-conventions.md`.
- [ ] Empty state, error state and loading state each exist and are translated.
- [ ] Settings applied immediately (or via the KCM button bar), page names are nouns (Interface, View, ...).
- [ ] Strings use `@action|@title|@option|@label|@item|@info` markers; ellipsis only for actions needing input.
- [ ] Compared side by side with the model app in the same color scheme and font size.

## Do not copy (core apps disagree with the HIG here)

Raw `opacity 0.75` for secondary text, hard-coded stylesheets/pixel sizes, nested QGroupBox settings, app-private
icons without a fallback, `Ctrl+Shift` shortcuts (terminal only). Details: "HIG vs practice" table in
`reference/core-app-conventions.md`.
