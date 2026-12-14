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

## Research pass 2026-12 (branch research-2026-12)

Second-pass sources (all `--depth 1`, 2026-12-14): breeze `cbe75f9`, qqc2-desktop-style `992207b`,
ki18n `0fce21c`, krunner `2f8fbfe`, knewstuff `ecb3451`, ci-utilities `ad76258`, plasma-integration (HEAD),
kconfigwidgets/kxmlgui (HEAD), develop-kde-org (HEAD) and, for `reference/core-apps/`: dolphin `99a0f9c`,
kate `cb2f341`, okular `518e5cc`, gwenview `ec8b5fd`, systemsettings `94379d5`, discover `058463a`,
konsole `d3cc8ff`, spectacle `e9b0673`, kcalc `cab4c71`, elisa `f4f0b28`. Resolution of every earlier gap:
`reference/open-questions.md`. Core-app files were drafted by delegated sub-agents from source and spot-checked
(citation resolver + a sample read); treat single numbers as "cited, not independently re-measured".

## Still not verified

- No KF6/Qt6 Quick dev packages on the authoring machine: no sample was compiled; Python and Rust lanes not built.
- KI18n from Python is unavailable as far as checked; the gettext fallback is an inference.
- Plasma Shell's own `Units` (plasma-framework) was not read; Freedesktop base of runtime 6.11; KNewStuff provider setup.
- Core-app behaviour is read from source, not observed in a running session: defaults that depend on KConfig
  files or distro patches (e.g. Kate/Okular menubar visibility) are marked unverified in their files.

## Script runs (2026-12-14)

- `scripts/test.sh`: all PASS (frontmatter, links, generated index, shellcheck, good/bad fixtures).
- `scripts/check-citations.sh <clones> -v`: all `path:line` citations in audits, components, skills, tokens resolve to existing
  lines; the cited text was spot-checked by eye; bare filenames such as `main.cpp:113` are resolved by the app named next to them.
- `scripts/lint-app.sh` on real clones (static, heuristic; expect false positives such as color previews or shadows):
  KCalc clean; KClock 4 checkable buttons, QSettings use, missing `setDesktopFileName`; NeoChat hard-coded preview colors
  and a real icon typo (`mail-attachment-symbollic`); Dolphin missing `setDesktopFileName` in `main.cpp`, icon `kdf`
  (shipped by another app).
