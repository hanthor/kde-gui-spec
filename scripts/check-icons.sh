#!/bin/bash
# check-icons.sh - validate icon names used in a KDE app against the Breeze catalog.
#
# Usage: scripts/check-icons.sh [app-dir]     (default: .)
# Reads names from: QML (icon.name, iconName, Kirigami.Icon source), C++ (QIcon::fromTheme,
# KStandardGuiItem-free), Designer .ui (iconset theme=), .desktop (Icon=).
# Skips reverse-DNS app icon ids (org.*, io.*, com.*) and paths/urls.
# Exit: 0 all known, 1 unknown names found.
set -uo pipefail

TARGET="${1:-.}"
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CATALOG="$SPEC_DIR/reference/icons-breeze.txt"
[ -r "$CATALOG" ] || { echo "catalog missing: $CATALOG" >&2; exit 2; }

known="$(mktemp)"; found="$(mktemp)"; trap 'rm -f "$known" "$found"' EXIT
grep -v '^#' "$CATALOG" | sort -u > "$known"

cd "$TARGET" || exit 2
EXCL=(--exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=po --exclude-dir=poqm --exclude-dir=node_modules --exclude-dir=autotests --exclude-dir=tests)


{
  # QML: icon.name: "x"  | iconName: "x" | icon: "x" (Kirigami.Action shorthand is not valid; skip)
  grep -rnE "${EXCL[@]}" --include='*.qml' '(icon\.name|iconName|titleIcon|icon\.source)[[:space:]]*:[[:space:]]*"[^"]+"' . 2>/dev/null |
    sed -E 's/^([^:]+):([0-9]+):.*(icon\.name|iconName|titleIcon|icon\.source)[[:space:]]*:[[:space:]]*"([^"]+)".*/\1\t\2\t\4/'
  # QML: Kirigami.Icon { source: "x" } - only when line is exactly source: "name"
  grep -rnE "${EXCL[@]}" --include='*.qml' '^[[:space:]]*source:[[:space:]]*"[a-z0-9][a-z0-9._-]*"[[:space:]]*$' . 2>/dev/null |
    sed -E 's/^([^:]+):([0-9]+):[[:space:]]*source:[[:space:]]*"([^"]+)".*/\1\t\2\t\3/'
  # C++: QIcon::fromTheme(u"x"_s) / (QStringLiteral("x")) / ("x"_L1) / ("x")
  grep -rnE "${EXCL[@]}" --include='*.cpp' --include='*.h' 'QIcon::fromTheme\(' . 2>/dev/null |
    grep -E 'fromTheme\((u|QStringLiteral\(|QLatin1String\()?"[^"]+"' |
    sed -E 's/^([^:]+):([0-9]+):.*fromTheme\((u|QStringLiteral\(|QLatin1String\()?"([^"]+)".*/\1\t\2\t\4/'
  # Designer .ui
  grep -rnE "${EXCL[@]}" --include='*.ui' 'theme="[^"]+"' . 2>/dev/null |
    sed -E 's/^([^:]+):([0-9]+):.*theme="([^"]+)".*/\1\t\2\t\3/'
  # Desktop files
  grep -rnE "${EXCL[@]}" --include='*.desktop' '^Icon=' . 2>/dev/null |
    sed -E 's/^([^:]+):([0-9]+):Icon=(.+)$/\1\t\2\t\3/'
} | awk -F'\t' 'NF==3 && $3!=""' > "$found"

bad=0; n=0
while IFS=$'\t' read -r file line name; do
  case "$name" in
    org.*|io.*|com.*|net.*|/*|*/*|*'%'*|*'+'*|*.svg|*.png|*.svgz|*'$'*|*'{'*) continue ;;
  esac
  n=$((n+1))
  if grep -qxF -- "$name" "$known"; then continue; fi
  base="${name%-symbolic}"
  if [ "$base" != "$name" ] && grep -qxF -- "$base" "$known"; then continue; fi
  # icons shipped by the app itself (hicolor/sc-apps-<name>.svg etc.) are fine
  if find . -type f \( -name "$name.svg" -o -name "$name.svgz" -o -name "$name.png" -o -name "*-$name.svg" -o -name "*-$name.svgz" -o -name "*-$name.png" \) -not -path '*/build/*' 2>/dev/null | grep -q .; then continue; fi
  printf '  x %s:%s  unknown icon "%s"\n' "${file#./}" "$line" "$name"
  bad=$((bad+1))
done < <(sort -u "$found")

if [ "$bad" = 0 ]; then echo "  ok ($n icon name(s) checked against $(grep -vc '^#' "$CATALOG") catalog entries)"; exit 0; fi
echo "      -> names must exist in Breeze; see tokens/icons.md. Catalog: reference/icons-breeze.txt"
exit 1
