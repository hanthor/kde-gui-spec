# Agent onboarding

> You are an agent and a human pointed you here. Follow this top to bottom (about two minutes;
> needs git and a shell). It installs the kde-gui-spec skill library and tells you how to use it.

## 1. Install (first match)

- **Claude Code** (`~/.claude` exists): `git clone <repo-url> ~/.claude/skills/kde-gui`
  (the skill activates via its frontmatter on Kirigami/KDE/Qt tasks).
- **pi** (the `pi` CLI exists): `pi install <repo-url>`.
- **Anything else**: `git clone <repo-url> ~/kde-gui-spec`, then remember (memory file, AGENTS.md,
  or equivalent): "For KDE/Qt/Kirigami tasks, start at ~/kde-gui-spec/SKILL.md and follow its routing."

`<repo-url>` is wherever the owner publishes this repository; no remote is configured yet.

## 2. Verify

```bash
cd <install-dir> && bash scripts/test.sh     # all lines should say PASS
bash scripts/counts.sh                        # what you just installed
```

## 3. Operating contract

1. Open `SKILL.md`; follow the table to one skill or component. Do not read `INDEX.md` unless routing fails.
2. Decide the lane (Kirigami/QML vs Widgets/KXmlGui) before writing code.
3. Prefer the repo's verified snippets; when unsure of an API name, grep the source named in
   `reference/VERIFIED.md` instead of guessing, and say "unverified" in your output.
4. Before declaring done: `scripts/lint-app.sh <app>` and the checklist in `reference/anti-patterns.md`.
5. Working on this repo itself: read `AGENTS.md`.
