#!/bin/bash
# counts.sh - single source of truth for numbers quoted anywhere in this repo.
# Usage: scripts/counts.sh            human-readable
#        scripts/counts.sh --json     machine-readable (used by CI to catch stale docs)
set -uo pipefail
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SPEC_DIR" || exit 2
cnt() { find "$@" 2>/dev/null | wc -l; }
skills=$(cnt skills -mindepth 1 -maxdepth 1 -type d)
components=$(cnt components -maxdepth 1 -name '*.md')
tokens=$(cnt tokens -maxdepth 1 -name '*.md')
hig=$(cnt reference/hig -maxdepth 1 -name '*.md')
audits=$(cnt audits -maxdepth 1 -name '*.md' ! -name TEMPLATE.md)
scripts=$(cnt scripts -maxdepth 1 -name '*.sh')
icons=$(grep -vc '^#' reference/icons-breeze.txt)
if [ "${1:-}" = "--json" ]; then
  printf '{"skills":%s,"components":%s,"tokens":%s,"hig_pages":%s,"audits":%s,"scripts":%s,"breeze_icons":%s}\n' \
    "$skills" "$components" "$tokens" "$hig" "$audits" "$scripts" "$icons"
else
  printf 'skills: %s\ncomponents: %s\ntokens: %s\nhig pages mirrored: %s\napp audits: %s\nscripts: %s\nbreeze icon names: %s\n' \
    "$skills" "$components" "$tokens" "$hig" "$audits" "$scripts" "$icons"
fi
