#!/bin/bash
# check-citations.sh - verify that `path:line` citations in the docs point at real
# files/lines in local clones of the audited repos.
#
# Usage: scripts/check-citations.sh <src-root> [-v]
#   <src-root>  directory containing clones (dolphin/, kate/, kirigami/, ...)
#   -v          print the cited line's text for spot-checking
# Matching is by path suffix across all clones; a citation passes if any matching file
# has at least that many lines. Exit 1 if any citation cannot be resolved.
# Not run in CI (needs the clones); see reference/VERIFIED.md for commits.
set -uo pipefail
ROOT="${1:?usage: check-citations.sh <src-root> [-v]}"
VERBOSE="${2:-}"
SPEC="$(cd "$(dirname "$0")/.." && pwd)"
IDX="$(mktemp)"; trap 'rm -f "$IDX"' EXIT
(cd "$ROOT" && find . -type f \( -name '*.cpp' -o -name '*.h' -o -name '*.qml' -o -name '*.rc' -o -name '*.kcfg' -o -name '*.kcfgc' -o -name 'CMakeLists.txt' -o -name '*.json' -o -name '*.xml' -o -name '*.desktop' -o -name '*.upd' \) -not -path '*/po/*' | sed 's#^\./##') > "$IDX"

bad=0; total=0
while IFS= read -r f; do
  # audits are scoped to the repo named in their Source line
  repo=""
  case "$f" in */audits/*) repo=$(grep -m1 'Source\*\*' "$f" | grep -oE 'https://[^ ]+' | head -1 | sed 's#.*/##') ;; esac
  # extract path:NN[,NN][-NN] tokens
  grep -noE '[A-Za-z0-9_./+-]+\.(cpp|h|qml|rc|kcfg|kcfgc|json|xml|desktop|upd|txt):[0-9]+([,-][0-9]+)*' "$f" |
  while IFS=: read -r ln path rest; do
    [ "${path##*/}" = "CMakeLists.txt" ] || true
    nums=$(echo "$rest" | tr ',-' '  ')
    max=0; for n in $nums; do [ "$n" -gt "$max" ] && max=$n; done
    first=${nums%% *}
    matches=$(grep -E "(^|/)$(printf '%s' "$path" | sed 's/[.[\*^$+]/\\&/g')\$" "$IDX")
    [ -n "$repo" ] && matches=$(printf '%s\n' "$matches" | grep "^$repo/" || true)
    echo "T"  # marker for counting
    if [ -z "$matches" ]; then echo "MISSING-FILE $f:$ln $path" >&2; echo "B"; continue; fi
    ok=0
    while IFS= read -r m; do
      lines=$(wc -l < "$ROOT/$m")
      if [ "$lines" -ge "$max" ]; then ok=1; [ -n "$VERBOSE" ] && printf '%s:%s -> %s:%s: %s\n' "${f#"$SPEC"/}" "$ln" "$m" "$first" "$(sed -n "${first}p" "$ROOT/$m" | cut -c1-110)" >&2; break; fi
    done <<< "$matches"
    if [ "$ok" = 0 ]; then echo "LINE-OUT-OF-RANGE $f:$ln $path:$rest" >&2; echo "B"; fi
  done
done < <(find "$SPEC/audits" "$SPEC/components" "$SPEC/skills" "$SPEC/tokens" "$SPEC/reference" -maxdepth 2 -name '*.md' -not -path '*/hig/*' | sort) |
{ while read -r t; do [ "$t" = T ] && total=$((total+1)); [ "$t" = B ] && bad=$((bad+1)); done; echo "citations checked: $total, unresolved: $bad"; [ "$bad" = 0 ]; }
