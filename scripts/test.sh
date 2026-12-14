#!/bin/bash
# test.sh - run every check this repo has. Used locally and by CI.
set -uo pipefail
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SPEC_DIR" || exit 2
fail=0
run() { local label="$1"; shift; if "$@" >/tmp/kde-spec-test.out 2>&1; then echo "PASS $label"; else echo "FAIL $label"; sed 's/^/     /' /tmp/kde-spec-test.out | head -30; fail=1; fi; }

run "frontmatter" bash scripts/validate-frontmatter.sh
run "links" bash scripts/check-links.sh
run "index is current" bash scripts/gen-index.sh --check
# numbers must come from counts.sh, never typed into prose
if grep -nE '[0-9]+ (skills|components|audits|pattern skills|widgets|app audits)\b' README.md SKILL.md ONBOARD.md QUICKSTART.md package.json >/tmp/kde-spec-nums.out 2>&1; then echo "FAIL hard-coded counts in prose:"; cat /tmp/kde-spec-nums.out; fail=1; else echo "PASS no hard-coded counts in prose"; fi
run "counts script" bash scripts/counts.sh --json

if command -v shellcheck >/dev/null 2>&1; then run "shellcheck" shellcheck scripts/*.sh; else echo "SKIP shellcheck (not installed)"; fi

# fixtures: good one must lint clean, bad one must be flagged with known categories
run "lint good fixture clean" bash scripts/lint-app.sh tests/fixtures/good-kirigami
bad_out="$(bash scripts/lint-app.sh tests/fixtures/bad-kirigami 2>&1)"; bad_rc=$?
if [ "$bad_rc" = 1 ]; then echo "PASS lint bad fixture exits 1"; else echo "FAIL lint bad fixture exit=$bad_rc (want 1)"; fail=1; fi
for needle in 'raw Text' 'non-KDE Controls styles' 'versioned imports' 'Hard-coded colors' 'Hard-coded pixel' \
              'Untranslated' 'checkable' 'Meta is reserved' 'QSettings' 'missing KLocalizedString::setApplicationDomain' 'not well-formed' \
              'unregistered value' 'unknown icon "trash-symbolic"' 'mail-attachment-symbollic' 'unknown context marker' 'KF5 leftovers' 'context must start with' 'port to KF6 names'; do
  if printf '%s' "$bad_out" | grep -q -- "$needle"; then echo "PASS bad fixture flags: $needle"; else echo "FAIL bad fixture missing finding: $needle"; fail=1; fi
done
if grep -qxF edit-delete reference/icons-breeze.txt && grep -qxF list-add reference/icons-breeze.txt; then echo "PASS icon catalog has HIG names"; else echo "FAIL icon catalog"; fail=1; fi
exit "$fail"
