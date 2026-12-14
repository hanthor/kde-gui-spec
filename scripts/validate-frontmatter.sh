#!/bin/bash
# validate-frontmatter.sh - every skills/*/SKILL.md, root SKILL.md, components/*.md, tokens/*.md,
# reference/*.md and reference/hig/*.md needs YAML frontmatter with name and a description of
# >= 40 characters; skill names must be unique; descriptions must contain a trigger ("Use when"/"Use ").
set -uo pipefail
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SPEC_DIR" || exit 2
fail=0
declare -A seen
check() {
  local f="$1" fm name desc
  if [ "$(head -1 "$f")" != "---" ]; then echo "x $f: no frontmatter"; fail=1; return; fi
  fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -1)
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -1)
  [ -z "$name" ] && { echo "x $f: missing name"; fail=1; }
  [ "${#desc}" -lt 40 ] && { echo "x $f: description missing or < 40 chars"; fail=1; }
  case "$f" in
    skills/*|SKILL.md|components/*) printf '%s' "$desc" | grep -qiE 'use (when|this|for)|read when|when ' || { echo "x $f: description has no trigger condition (\"Use when ...\")"; fail=1; } ;;
  esac
  if [ -n "$name" ]; then
    if [ -n "${seen[$name]:-}" ]; then echo "x $f: duplicate name '$name' (also ${seen[$name]})"; fail=1; fi
    seen[$name]="$f"
  fi
}
files=$(ls SKILL.md skills/*/SKILL.md components/*.md tokens/*.md reference/*.md reference/hig/*.md 2>/dev/null)
n=0
while IFS= read -r f; do check "$f"; n=$((n+1)); done <<< "$files"
# every skills/* directory must contain SKILL.md
for d in skills/*/; do [ -f "$d/SKILL.md" ] || { echo "x $d: no SKILL.md"; fail=1; }; done
[ "$fail" = 0 ] && echo "frontmatter ok ($n files)"
exit "$fail"
