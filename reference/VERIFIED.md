---
name: reference-verified
description: Provenance log - exactly which sources and commits this spec was checked against on 2026-12-14, and which claims could not be verified. Read when you doubt a statement or need to re-verify after upstream changes.
---

# Verification log (2026-12-14)

## Sources (all cloned `--depth 1` into a scratch directory)

| Source | Commit |
|--------|--------|
| invent.kde.org/documentation/develop-kde-org (docs + HIG markdown) | 6f91a71 (2026-12-08) |
| frameworks/kirigami | 7edc68a (2026-12-11), KF 6.34.0 per its CMake |
| libraries/kirigami-addons | 0d999cd (2026-12-14), v1.16.2 |
| frameworks/breeze-icons | 6ff6747 (2026-12-11) |
| Apps audited | see each `audits/*.md` header |
| github.com/flathub/org.kde.kcalc, org.kde.neochat manifests | master, fetched 2026-12-14 (runtime 6.11) |

## What is verified

- HIG text: mirrored from the markdown sources above.
- Kirigami components/properties named in `components/`: grepped in the Kirigami and
  kirigami-addons sources.
- Tutorial build files (`skills/language-quickstart`): copied from tutorial sources.
- Icon names: checked against the Breeze catalog by `scripts/check-icons.sh`.
- `file:line` citations: valid at the commits listed in each audit.

## Not verified / known gaps

- No KF6/Qt6 Quick dev packages were installed on the authoring machine (Qt 6.4.2 only), so
  **no sample here was compiled**; `scripts/lint-app.sh` is a static checker only.
- Python (PySide6) and Rust (cxx-qt 0.8.1, cxx-kde-frameworks) lanes were not built.
- qqc2-desktop-style source not read: whether `Units` values scale with font is unverified.
- Exact semantics of `i18nc` context markers (techbase page not mirrored).
- `KF6KirigamiAddons` CMake package name; Kirigami Addons `statefulapp` usage details.
- KDE CI templates / ci-utilities, KNewStuff, KRunner API specifics.
- The HIG recommends the `open-menu` icon; the Breeze catalog only has `open-menu-symbolic`.
- Docs flatpak sample runtime (6.8) is stale versus Flathub (6.11).
- Docs page `kconfig_xt` shows the KF5 class `KQuickAddons::ManagedConfigModule`; KF6 name is
  `KQuickManagedConfigModule` (`porting_kf6.md:25`).

## Script runs (2026-12-14)

- `scripts/test.sh`: all PASS (frontmatter, links, generated index, shellcheck, good/bad fixtures).
- `scripts/check-citations.sh <clones> -v`: all `path:line` citations in audits, components, skills, tokens resolve to existing
  lines; the cited text was spot-checked by eye; bare filenames such as `main.cpp:113` are resolved by the app named next to them.
- `scripts/lint-app.sh` on real clones (static, heuristic; expect false positives such as color previews or shadows):
  KCalc clean; KClock 4 checkable buttons, QSettings use, missing `setDesktopFileName`; NeoChat hard-coded preview colors
  and a real icon typo (`mail-attachment-symbollic`); Dolphin missing `setDesktopFileName` in `main.cpp`, icon `kdf`
  (shipped by another app).
