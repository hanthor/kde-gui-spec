---
name: kde-icons-and-theming
description: Pick, validate and wire Breeze icons and the user's color scheme in KDE apps (icon.name, QIcon::fromTheme, KIconTheme, Kirigami.Theme, KColorSchemeManager). Use when adding icons, fixing missing icons, or fixing dark-mode/theme problems.
---

# Icons and theming

Rules and tables live in `tokens/icons.md` and `tokens/colors.md`. Procedure:

1. Choose the icon by meaning (`tokens/icons.md`: universal vs specific, destructive,
   symbolic by size). Check existence: `scripts/check-icons.sh <dir>` (uses
   `reference/icons-breeze.txt`, generated from breeze-icons @ 6ff6747).
2. QML: `icon.name: "list-add"` on Action/Button/ItemDelegate; `Kirigami.Icon { source: ... }`
   for free-standing; `Kirigami.Units.iconSizes.*` for size.
3. C++: `QIcon::fromTheme(u"document-open"_s)`; `KIconTheme::initTheme()` first.
4. App icon: SVG named `<app-id>`, installed to `${KDE_INSTALL_ICONDIR}` via
   `ecm_install_icons` (`kcalc/CMakeLists.txt:132-133`); window icon through desktop file
   name (`QGuiApplication::setWindowIcon(QIcon::fromTheme("org.kde.neochat"))`).
5. Non-Plasma platforms: ship Breeze (Craft `breeze-icons`/`breeze`) or
   `QIcon::setFallbackThemeName("breeze")`.
6. Colors: only `Kirigami.Theme.*` roles; set `colorSet` + `inherit: false` for
   differently-colored regions; for images that must follow text color use symbolic icons
   (they recolor), not recolored raster.
7. In-app scheme chooser: `KColorSchemeManager` (NeoChat applies `Config::colorScheme()`
   at startup, `neochat main.cpp:143-144`).
8. Test: switch to Breeze Dark and a high-contrast scheme; increase font to 14.

## Common failures

| Symptom | Cause |
|---------|-------|
| Blank button | icon name not in theme; typo; `-symbolic` suffix absent in older themes |
| Wrong style icon | forgot size rule (symbolic <= 22, color >= 32) |
| Invisible overlay in dark mode | no contrasting outline; hard-coded border color |
| Icon missing in Flatpak/AppImage | Breeze not bundled; runtime has it in `org.kde.Platform` |
| Window icon blank on Wayland | desktop file not found / name mismatch |
