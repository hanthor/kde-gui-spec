# kde-gui-spec

**Build, audit, and fix KDE Plasma apps with AI agents.**

An agent-first skill library for Qt6 apps that feel native on KDE Plasma, covering both
lanes KDE ships: **Kirigami/QML** and **QtWidgets/KXmlGui**. Everything is plain markdown plus a few
shell scripts, structured for progressive disclosure: an agent reads a ~60-line router
([SKILL.md](SKILL.md)), then loads only the one or two files its task needs.

Grounded in: the KDE Human Interface Guidelines (mirrored from `develop.kde.org/hig`), the
`develop.kde.org/docs` tutorials (Kirigami, KXmlGui, KConfig/KConfigXT, KCM, Flatpak, Python, Rust),
the Kirigami, Kirigami Addons and Breeze icon sources, and audits of real apps on
`invent.kde.org` (Dolphin, Kate, Okular, Gwenview, KCalc, Elisa, NeoChat, Tokodon, Itinerary, KClock,
System Settings). Provenance and gaps: [reference/VERIFIED.md](reference/VERIFIED.md).

Numbers (skills, components, audits, ...) are never typed into prose; run `scripts/counts.sh`.

## What's inside

| Layer | Where |
|-------|-------|
| Router | [SKILL.md](SKILL.md): task -> file dispatch and memorized defaults |
| Quickstart | [QUICKSTART.md](QUICKSTART.md): zero -> app -> Flatpak; C++/QML, Python (PySide6), Rust (cxx-qt) |
| Skills | [skills/](skills/): one pattern each (scaffolds, settings, i18n, convergence, accessibility, packaging, plugins, HIG audit, native-ness) |
| Components | [components/](components/): Kirigami, Kirigami Addons, KXmlGui, KConfig, KCM building blocks, verified against source |
| Tokens | [tokens/](tokens/): units, colors, typography, icons, shortcuts |
| Reference | [reference/](reference/): mirrored HIG, Breeze icon catalog, anti-patterns, architecture, verification log |
| Audits | [audits/](audits/): pattern audits of real apps with `file:line` citations |
| Scripts | [scripts/](scripts/): `lint-app.sh`, `check-icons.sh`, `check-citations.sh`, `counts.sh`, `gen-index.sh`, `test.sh` |

The full generated catalog is [INDEX.md](INDEX.md).

## Use it

**Claude Code**: `git clone <repo> ~/.claude/skills/kde-gui`. **pi**: `pi install <repo>`.
**Any harness**: clone and tell the agent "For KDE/Qt/Kirigami tasks start at `SKILL.md`".
See [ONBOARD.md](ONBOARD.md).

```bash
scripts/lint-app.sh path/to/app       # static HIG/native-ness checks (QML and C++)
scripts/lint-app.sh --net --all path/to/app   # also HEAD-check metainfo URLs; list every hit (default caps examples, counts stay exact)
# detects Qt-translation (qsTr) vs KI18n apps and non-KF6 apps automatically; suppress a deliberate finding with `// lint-ignore: <rule>`
scripts/check-icons.sh path/to/app    # icon names vs Breeze catalog
scripts/test.sh                       # everything this repo checks about itself
```

## Honest limits

- Samples were **not compiled** on the authoring machine (no KF6 development packages): build
  files come from the official tutorials and real app sources. `lint-app.sh` is static.
- The Python and Rust lanes are unbuilt; Rust KDE bindings (`cxx-kde-frameworks`) are a git dependency.
- GNOME-style conventions do not transfer; this spec follows KDE's rules where they differ
  (title case for buttons, server-side decorations, optional menubars, KConfig).

## License

Apache-2.0 for the repository (see [LICENSE](LICENSE)). `reference/hig/` mirrors KDE HIG content under
CC-BY-SA-4.0 (attribution in each file). Audited code snippets are short quotations from GPL/LGPL-licensed
projects cited by path and commit.
