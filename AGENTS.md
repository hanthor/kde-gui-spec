# For agents

This repository IS the instruction set. Start at **[SKILL.md](SKILL.md)** and
follow its routing table; read only the one or two files your task needs.

Working ON this repo (not using it): keep progressive disclosure intact.

- `SKILL.md` routes and never teaches. `skills/<name>/SKILL.md` each teach ONE
  pattern and stay short, with YAML frontmatter (`name`, `description` with
  trigger conditions). `INDEX.md` is generated (`scripts/gen-index.sh`), never
  hand-edited. Counts are generated (`scripts/counts.sh`), never typed in prose.
- Ground every claim in a source (develop.kde.org/hig, develop.kde.org/docs,
  invent.kde.org source). Do not invent API, icon, or version names. Write
  "unverified" where you could not check. `reference/VERIFIED.md` records what
  was checked, against which commit.
- New app audits follow `audits/TEMPLATE.md` and cite `file:line` at a stated
  commit.
- Before committing: `scripts/test.sh` (frontmatter, links, fixtures, shellcheck).
