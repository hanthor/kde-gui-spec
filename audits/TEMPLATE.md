# Audit: <App Name>

> **App ID**: org.kde.example - **Lane**: Kirigami/QML | Widgets/KXmlGui | mixed
> **Source**: <repo url> @ `<commit>` - **Audited**: YYYY-MM-DD
> **Files**: N `.qml` / N `.ui` / N `*ui.rc` / N `.kcfg` / N metainfo

Pattern-harvest audit: what the app does and which KDE patterns it demonstrates, so
agents can copy them. (Compliance audits of third-party apps use
`skills/kde-hig-audit/SKILL.md`.) Every citation is `path:line` at the commit above.
Say "unverified" for anything you did not read.

## Architecture

Top 3-4 levels of the window/object tree.

## Key patterns (3-8)

### <Pattern name>
- **Components**: ...
- **Where**: `path:line`
- **Snippet** (<= 15 lines)
- **Copy it when**: one sentence

## Vitals

| Property | Value |
|----------|-------|
| Default / minimum size | |
| Navigation | |
| Settings mechanism | |
| Style/icon bootstrap | |
| Translation domain | |
| Packaging | |

## Deviations and novel findings

Anything that departs from `reference/hig/` or from this repo's skills (deliberate or not).

## Integration checklist

- [ ] Patterns referenced from the relevant `components/` or `skills/` file
- [ ] Added to the audits list (`scripts/gen-index.sh` regenerates INDEX.md)
