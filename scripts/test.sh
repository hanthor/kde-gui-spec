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
run "script behaviour (failure paths)" bash tests/test-scripts.sh

if command -v shellcheck >/dev/null 2>&1; then run "shellcheck" shellcheck scripts/*.sh; else echo "SKIP shellcheck (not installed)"; fi

# fixtures: good one must lint clean, bad one must be flagged with known categories
run "lint good fixture clean" bash scripts/lint-app.sh tests/fixtures/good-kirigami
run "lint qt-translation (no-KF6) fixture clean" bash scripts/lint-app.sh tests/fixtures/qt-lane
qt_out="$(bash scripts/lint-app.sh tests/fixtures/qt-lane 2>&1)"
for needle in 'i18n=qt' 'no KDE Frameworks linked: KLocalizedString/KAboutData'; do
  if printf '%s' "$qt_out" | grep -qF -- "$needle"; then echo "PASS qt-lane notes: $needle"; else echo "FAIL qt-lane missing note: $needle"; fail=1; fi
done
bad_out="$(bash scripts/lint-app.sh --net tests/fixtures/bad-kirigami 2>&1)"; bad_rc=$?
if [ "$bad_rc" = 1 ]; then echo "PASS lint bad fixture exits 1"; else echo "FAIL lint bad fixture exit=$bad_rc (want 1)"; fail=1; fi
for needle in 'raw Text' 'non-KDE Controls styles' 'versioned imports' 'Hard-coded colors' 'Hard-coded pixel' \
              'untranslated strings' 'qsTr in a KI18n app' 'implicit and layout sizes' 'Fonts: monospace' 'hand-sized heading Labels' 'Dimming with opacity' 'Desktop entry: Qt;KDE;' 'Capitalization' 'AppStream URLs' 'HTTP 000' 'hit(s)' 'hits per rule' 'checkable' 'Meta is reserved' 'QSettings' 'missing KLocalizedString::setApplicationDomain' 'not well-formed' \
              'unregistered value' 'unknown icon "trash-symbolic"' 'mail-attachment-symbollic' 'unknown context marker' 'KF5 leftovers' 'context must start with' 'port to KF6 names'; do
  if printf '%s' "$bad_out" | grep -q -- "$needle"; then echo "PASS bad fixture flags: $needle"; else echo "FAIL bad fixture missing finding: $needle"; fail=1; fi
done
if grep -qxF edit-delete reference/icons-breeze.txt && grep -qxF list-add reference/icons-breeze.txt; then echo "PASS icon catalog has HIG names"; else echo "FAIL icon catalog"; fail=1; fi
# lint-ignore must suppress exactly the annotated color lines, and only those
if printf '%s' "$bad_out" | grep -q '#112233'; then echo "FAIL lint-ignore: color did not suppress"; fail=1; else echo "PASS lint-ignore: color suppresses"; fi
if printf '%s' "$bad_out" | grep -q '#3daee9'; then echo "PASS lint-ignore leaves other colors flagged"; else echo "FAIL lint-ignore swallowed an unmarked color"; fail=1; fi
# cap must not hide counts: with 12 synthetic hits the count is exact and examples are capped
cap_dir="$(mktemp -d)"; for i in $(seq 1 12); do echo "Item { implicitWidth: $((i + 10)) }" >>"$cap_dir/A.qml"; done
cap_out="$(bash scripts/lint-app.sh "$cap_dir" 2>&1)"; rm -rf "$cap_dir"
if printf '%s' "$cap_out" | grep -q '12 hit(s)' && printf '%s' "$cap_out" | grep -q '2 more'; then echo "PASS per-rule count exact, examples capped"; else echo "FAIL cap/count output"; fail=1; fi
# every skills/<name> path mentioned in docs must exist (the audit skill is skills/kde-hig-audit)
bad_refs="$(grep -rh 'skills/' README.md SKILL.md ONBOARD.md QUICKSTART.md INDEX.md scripts/*.sh skills 2>/dev/null | grep -v '\.claude/skills' | grep -oE 'skills/[a-z0-9-]+' | sort -u | while read -r p; do [ -d "$p" ] || echo "$p"; done)"
if [ -z "$bad_refs" ]; then echo "PASS skill path references resolve"; else echo "FAIL dangling skill paths: $bad_refs"; fail=1; fi
exit "$fail"
