#!/bin/bash
# check-links.sh - verify that relative markdown links and backticked repo paths resolve.
# Checks [text](relative/path) in all *.md, and `path/to/file.md|.sh` mentions that start with a
# repo directory (skills/, components/, tokens/, reference/, audits/, scripts/).
set -uo pipefail
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SPEC_DIR" || exit 2
fail=0; n=0
while IFS= read -r f; do
  dir=$(dirname "$f")
  # markdown links
  while IFS= read -r link; do
    [ -z "$link" ] && continue
    case "$link" in http*|mailto:*|\#*) continue ;; esac
    path="${link%%#*}"; [ -z "$path" ] && continue
    n=$((n+1))
    [ -e "$dir/$path" ] || { echo "x $f: broken link ($link)"; fail=1; }
  done < <(grep -oE '\]\([^)]+\)' "$f" | sed 's/^](//; s/)$//')
  # backticked repo paths
  while IFS= read -r p; do
    p="${p//\`/}"
    case "$p" in *'<'*|*'*'*|*'{'*|*'...'*) continue ;; esac
    p="${p%%:*}"
    case "$p" in */qml/*|components/[A-Z]*|src/*) continue ;; esac   # paths inside audited apps
    n=$((n+1))
    [ -e "$p" ] || [ -e "$dir/$p" ] || { echo "x $f: missing path \`$p\`"; fail=1; }
  done < <(grep -oE "\`(skills|components|tokens|reference|audits|scripts|tests)/[A-Za-z0-9_./-]+\`" "$f")
done < <(find . -name '*.md' -not -path './.git/*' -not -path './reference/hig/*' -not -path './tests/*')
[ "$fail" = 0 ] && echo "links ok ($n checked)"
exit "$fail"
