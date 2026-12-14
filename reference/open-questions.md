---
name: reference-open-questions
description: Every open question from the first pass, with its resolution (or why it is still unknown), the evidence and the commit it was checked at. Read before trusting or re-checking a claim that earlier versions of this spec marked unverified.
---

# Open questions - resolution log (2026-12-14, branch research-2026-12)

Sources, all `git clone --depth 1`: kirigami `7edc68a`, qqc2-desktop-style `992207b`, breeze `cbe75f9`,
ki18n `0fce21c`, kirigami-addons `0d999cd`, krunner `2f8fbfe`, knewstuff `ecb3451`,
kconfigwidgets (current master), develop-kde-org (current master), ci-utilities `ad76258`; app clones in each
`reference/core-apps/*.md`.

| # | Question | Status | Answer and evidence | Where updated |
|---|----------|--------|---------------------|---------------|
| 1 | HIG says `open-menu`; Breeze only has `open-menu-symbolic` | resolved | Core apps use `application-menu`: `KStandardAction::HamburgerMenu` (`kconfigwidgets/src/kstandardaction_p.h:138`), System Settings (`systemsettings/app/qml/HamburgerMenuButton.qml:16`); Elisa alone uses `open-menu-symbolic`. HIG text is stale vs the icon theme. | `tokens/icons.md` |
| 2 | Docs flatpak sample runtime 6.8 vs Flathub 6.11; what is current | resolved | Flathub lists `org.kde.Platform` 6.10 and 6.11 (`flatpak remote-ls flathub --runtime`, 2026-12-14); appstream bundle is 6.11; kcalc manifest uses 6.11. Docs samples are 6.7/6.8/6.9 depending on page. Policy: latest two Qt minors supported. Freedesktop base of 6.11: unverified. | `skills/flatpak-flathub` |
| 3 | Do `Kirigami.Units` values scale with font size? | resolved: no | `gridUnit` 18, spacing 4/6/8 are constants (`kirigami/src/platform/units.cpp:36-39`); no caller of the setters in qqc2-desktop-style or plasma-integration; only `iconSizes.sizeForLabels` follows font height. Plasma Shell's own Units (plasma-framework) is a different class and was not read. | `tokens/units.md` |
| 4 | Exact meaning of `i18nc` context markers | resolved | KI18n programmer's guide table, `ki18n/docs/programmers-guide.md:755-895`. Practice differs: `@title:dialog`, `@info:label`, `@label:checkbox` are used by apps but are not in the table. | `skills/i18n` |
| 5 | CMake package name `KF6KirigamiAddons`; `statefulapp`; FormCard usage | resolved | Package exact name confirmed (`kirigami-addons/CMakeLists.txt:51-86`); QML modules `org.kde.kirigamiaddons.statefulapp` / `.actions` / `.formcard` (`src/actions/CMakeLists.txt:88-114`, `src/formcard/CMakeLists.txt:9`); template usage in `templates/kirigamiaddons6`. Note `KirigamiApp` class is deprecated in favour of `KirigamiAppDefaults::apply` (`src/app/kirigamiapp.qdoc:9-10`). Template imports `org.kde.ki18n` and calls `KI18n.i18nc(...)`, not the global `i18nc`. | `skills/packaging-cmake`, `skills/actions-and-shortcuts` |
| 6 | Python (PySide6) i18n story | partly resolved | No KI18n in the documented binding list; KI18n MR !137 "Add Python bindings" is ticked in the goals tracker but ki18n master contains no bindings code. So: no KI18n from Python. Gettext fallback is an inference, not run. | `skills/i18n` |
| 7 | Python Flatpak story | resolved (docs) | `io.qt.PySide.BaseApp` + `flatpak-pip-generator`; docs sample uses runtime 6.7. Not built. | `skills/flatpak-flathub` |
| 8 | Rust (cxx-qt) i18n + Flatpak | resolved (docs) | `cxx-kde-frameworks` git dependency provides `ki18n::{i18nc, setup_localized_context}`, `KLocalizedString::set_application_domain`; Flatpak via rust-stable sdk-extension + Corrosion + `flatpak-cargo-generator`. Not built; crate absent from crates.io per docs (not independently checked). | `skills/i18n`, `skills/flatpak-flathub` |
| 9 | KDE CI templates | resolved | `sysadmin/ci-utilities` `gitlab-templates/*.yml` + `.kde-ci.yml`; real usage in KCalc. | `skills/packaging-cmake` |
| 10 | KNewStuff | resolved | `.knsrc` + `KNSWidgets::Button` / `NewStuff.Dialog`. Server-side provider requirements: unverified. | `skills/extensibility-plugins` |
| 11 | KRunner API | resolved | KF6 API read from source; the develop.kde.org tutorial is still KF5 (`Plasma::AbstractRunner`, `kf5/krunner`). | `skills/extensibility-plugins` |
| 12 | Breeze metrics as ground truth | resolved | `kstyle/breezemetrics.h` mirrored as a table. | `tokens/breeze-metrics.md` |
| 13 | Docs `kconfig_xt` shows KF5 `KQuickAddons::ManagedConfigModule` | already resolved in pass 1 (`KQuickManagedConfigModule`, `porting_kf6.md:25`) | - | - |

## Still unknown

- Freedesktop SDK base of the 6.11 runtime; EOL date of 6.10.
- Whether an installed Plasma Shell scales its own `Units` with font (plasma-framework not read).
- Whether any sample (C++, Python, Rust) compiles on a current distro: still nothing built here.
- Server-side requirements to host a KNewStuff provider (OCS, store.kde.org).
