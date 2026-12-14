#!/bin/bash
# gen-icon-catalog.sh - regenerate reference/icons-breeze.txt from a breeze-icons clone.
# Usage: scripts/gen-icon-catalog.sh /path/to/breeze-icons
set -euo pipefail
SRC="${1:?usage: gen-icon-catalog.sh <breeze-icons-clone>}"
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
rev="$(git -C "$SRC" log -1 --format='%h (%cs)')"
{
  echo "# Breeze icon names (unique basenames across all contexts/sizes, incl. -symbolic aliases)."
  echo "# Source: invent.kde.org/frameworks/breeze-icons @ $rev. Generated; regenerate with scripts/gen-icon-catalog.sh"
  find "$SRC/icons" \( -name '*.svg' -o -name '*.svgz' \) | sed 's#.*/##; s/\.svgz\?$//' | sort -u
} > "$SPEC_DIR/reference/icons-breeze.txt"
echo "wrote $(grep -vc '^#' "$SPEC_DIR/reference/icons-breeze.txt") names"
