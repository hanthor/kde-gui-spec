#!/bin/bash
# lint-app.sh - automated KDE HIG / native-ness checks for Kirigami (QML) and
# Widgets (KXmlGui) apps. Static only: it never builds or runs the app.
#
# Heuristic grep-based checks: expect some false positives (color previews, shadows, translated desktop stubs).
# Usage: scripts/lint-app.sh [app-dir]      (default: .)
# Exit:  0 = clean, 1 = findings. The 12-category manual audit is skills/kde-hig-audit.
set -uo pipefail

TARGET="${1:-.}"
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
section() { printf '\n== %s ==\n' "$1"; }

cd "$TARGET" || { echo "no such dir: $TARGET" >&2; exit 2; }

EXCL=(--exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=po --exclude-dir=poqm \
      --exclude-dir=node_modules --exclude-dir=autotests --exclude-dir=tests --exclude-dir=memorytests \
      --exclude-dir=target --exclude-dir=3rdparty --exclude-dir=examples)

# hits <advice> <max> <<< lines   (reads findings on stdin)
report() {
  local advice="$1" max="${2:-10}" lines
  lines="$(cat)"
  if [ -n "$lines" ]; then
    fail=1
    echo "$lines" | head -"$max" | cut -c1-170 | sed 's/^/  x /'
    local total; total=$(echo "$lines" | wc -l)
    [ "$total" -gt "$max" ] && echo "      ... $((total - max)) more"
    echo "      -> $advice"
  else
    echo "  ok"
  fi
}
g() { grep -rnE "${EXCL[@]}" "$@" 2>/dev/null || true; }

qml_count=$(find . -name '*.qml' -not -path '*/build/*' -not -path '*/tests/*' -not -path '*/autotests/*' | wc -l)
cpp_count=$(find . \( -name '*.cpp' -o -name '*.h' \) -not -path '*/build/*' -not -path '*/tests/*' -not -path '*/autotests/*' | wc -l)
echo "lint-app: $TARGET  ($qml_count qml, $cpp_count c++ files)"

section "QML: raw Text instead of Label/Heading"
g --include='*.qml' '^[[:space:]]*(QtQuick\.)?Text[[:space:]]*\{' . | report "use QtQuick.Controls.Label or Kirigami.Heading (tokens/typography.md)"

section "QML: non-KDE Controls styles"
g --include='*.qml' --include='*.cpp' --include='*.py' --include='*.rs' -e 'QtQuick\.Controls\.(Material|Universal|Imagine|Fusion)' -e 'QQuickStyle::setStyle\([^)]*(Material|Universal|Imagine|Fusion)' . |
  report "use the org.kde.desktop style (skills/native-ness)"

section "QML: versioned imports and removed KF5 API"
{ g --include='*.qml' 'import org\.kde\.kirigami[[:space:]]+[0-9]' .
  g --include='*.qml' '^[[:space:]]*(mainAction|leftAction|rightAction)[[:space:]]*:' .; } |
  report "import org.kde.kirigami as Kirigami; use Page.actions (components/page.md)"

section "Hard-coded colors"
g --include='*.qml' --include='*.ui' --include='*.css' -e '#[0-9a-fA-F]{6}\b' -e '#[0-9a-fA-F]{3}\b[^0-9a-fA-F]' -e 'Qt\.rgba\(' -e 'color:[[:space:]]*"(red|green|blue|white|black|gray|grey|yellow|orange)"' . |
  grep -vE 'Kirigami\.Theme|^\S+:[0-9]+:\s*(//|\*)' | report "use Kirigami.Theme roles / KColorScheme (tokens/colors.md)" 12

section "Hard-coded pixel metrics (QML)"
g --include='*.qml' -e '(^|[[:space:].{;])(spacing|margins|leftMargin|rightMargin|topMargin|bottomMargin|padding|radius)[[:space:]]*:[[:space:]]*[2-9][0-9]*[[:space:]]*(//.*)?$' . |
  grep -v 'Units' | report "use Kirigami.Units.* tokens (tokens/units.md)" 12

section "Untranslated or Qt-translated strings (QML)"
{ g --include='*.qml' -e '(^|[[:space:]{;])(text|title|placeholderText|ToolTip\.text|label|subtitle)[[:space:]]*:[[:space:]]*"[^"]*[A-Za-z]{3,}[^"]*"' . |
    grep -vE 'i18n|qsTr|"[a-z0-9_.-]+"[[:space:]]*(//.*)?$|"%[0-9]"|Qt\.' 
  g --include='*.qml' '(^|[^A-Za-z_.])qsTr(Id)?\(' .; } |
  report 'wrap in i18n()/i18nc("@context", "...") (skills/i18n)' 12

section "Qt tr() in C++ (KDE apps use i18n)"
g --include='*.cpp' '(^|[^A-Za-z_:.>])tr\("' . | grep -v '^\S*test' | report "use i18n()/i18nc() from KLocalizedString (skills/i18n)" 8

section "Ellipsis: three dots in user-visible strings"
g --include='*.qml' --include='*.cpp' --include='*.ui' -e 'i18nc?\([^)]*"[^"]*[A-Za-z]\.\.\.[^"]*"' -e '<string>[^<]*\.\.\.</string>' . |
  report "use the real ellipsis character (U+2026), only on actions needing more input (tokens/typography.md)" 8

section "Controls: checkable buttons, Meta shortcuts, bare function keys"
{ g --include='*.qml' 'checkable:[[:space:]]*true' . | sed 's|$|   [checkable button: use CheckBox or Switch]|'
  g --include='*.qml' --include='*.cpp' --include='*.rc' -e '(shortcut|sequence):[[:space:]]*"[^"]*Meta\+' -e 'Qt::META' -e 'Key_Meta' . | sed 's|$|   [Meta is reserved]|'; } |
  report "see components/text-fields.md and tokens/shortcuts.md" 8

section "i18n: unknown context marker"
# Major markers are the six in ki18n/docs/programmers-guide.md:775-870: action title option label item info.
# (18 of ~2,650 marker-style i18nc calls in the 10 core apps use an unknown major, e.g. "@tooltip": rare but real.)
g --include='*.qml' --include='*.cpp' --include='*.h' -e 'i18n[a-z]*c[a-z]*\([[:space:]]*"@[A-Za-z]+' . |
  grep -vE '"@(action|title|option|label|item|info)([^A-Za-z]|$)' |
  report 'context must start with @action|@title|@option|@label|@item|@info (+ :minor); see skills/i18n' 8

section "KF5 leftovers in a KF6 app"
g --include='CMakeLists.txt' --include='*.cmake' --include='*.cpp' --include='*.h' --include='*.qml' \
  -e 'KF5::' -e 'find_package\(KF5' -e 'Plasma::AbstractRunner' -e 'KQuickAddons::' -e 'INSTALL_NAMESPACE[[:space:]]+"?kf5/' . |
  report "port to KF6 names: KF6::X, KRunner::AbstractRunner, KQuickManagedConfigModule, kf6/ plugin namespace (reference/open-questions.md)" 8

section "Settings storage"
g --include='*.cpp' --include='*.h' --include='*.qml' -e '\bQSettings\b' -e 'Qt\.labs\.settings' -e 'import QtCore' . |
  grep -v 'QtCore"' | grep -E 'QSettings|labs\.settings' | report "persist settings with KConfigXT (skills/settings-kconfig)" 8

section "main(): KDE bootstrap (C++)"
mains=$(grep -rlE "${EXCL[@]}" --include='main.cpp' 'Q(Gui|Core)?Application[[:space:]]+[a-z]*\(' . 2>/dev/null || true)
if [ -z "$mains" ]; then echo "  (no C++ main.cpp with a QApplication found)"; else
  while IFS= read -r m; do
    [ -z "$m" ] && continue
    miss=""
    grep -q 'KIconTheme::initTheme' "$m" || echo "  info $m: no KIconTheme::initTheme (needed when running outside Plasma/with Breeze fallback)"
    grep -q 'setApplicationDomain' "$m" || miss="$miss KLocalizedString::setApplicationDomain"
    grep -qE 'setDesktopFileName' "$m" || miss="$miss setDesktopFileName"
    grep -q 'KAboutData' "$m" || miss="$miss KAboutData"
    if [ -n "$miss" ]; then fail=1; echo "  x $m: missing$miss"; else echo "  ok $m"; fi
  done <<< "$mains"
  echo "      (see components/kaboutdata.md)"
fi

section "XML: kcfg, rc, ui well-formed; rc has version"
if command -v xmllint >/dev/null 2>&1; then
  xml_out=""
  while IFS= read -r x; do
    xmllint --noout "$x" >/dev/null 2>&1 || xml_out="$xml_out
$x: not well-formed"
  done < <(find . \( -name '*.kcfg' -o -name '*ui.rc' -o -name '*.ui' -o -name '*.metainfo.xml' -o -name '*.appdata.xml' \) -not -path '*/build/*' -not -path '*/po/*')
  while IFS= read -r x; do
    grep -q '<gui[^>]*version=' "$x" || xml_out="$xml_out
$x: <gui> without version= (users' toolbar edits will not pick up your changes)"
  done < <(find . -name '*ui.rc' -not -path '*/build/*' -not -path '*/po/*')
  printf '%s' "$xml_out" | sed '/^$/d' | report "fix the XML; bump rc version when changing defaults" 10
else
  echo "  (xmllint not installed - skipped)"
fi

section "kcfg: entries without default or label hints"
kc=$(find . -name '*.kcfg' -not -path '*/build/*' -not -path '*/po/*')
if [ -n "$kc" ]; then
  n_entries=0; n_nolabel=0
  while IFS= read -r k; do
    e=$(grep -cE '<entry[[:space:]]' "$k" || true); l=$(grep -cE '<label' "$k" || true)
    n_entries=$((n_entries + e)); n_nolabel=$((n_nolabel + (e > l ? e - l : 0)))
  done <<< "$kc"
  echo "  info: $n_entries entries, $n_nolabel without <label> (labels are recommended; required for admin tools with SetUserTexts)"
else
  echo "  (no .kcfg - apps that persist state should have one)"
fi

section "Desktop entry and AppStream"
if command -v desktop-file-validate >/dev/null 2>&1; then
  d_out=""
  while IFS= read -r d; do
    r=$(desktop-file-validate "$d" 2>&1) || d_out="$d_out
$d: $(echo "$r" | head -2 | tr '\n' ' ')"
  done < <(find . -name '*.desktop' -not -path '*/build/*' -not -path '*/po/*' -not -name '*.in')
  printf '%s' "$d_out" | sed '/^$/d' | report "fix desktop file (skills/about-and-metadata)" 6
else
  echo "  (desktop-file-validate not installed - skipped)"
fi
if command -v appstreamcli >/dev/null 2>&1; then
  a_out=""
  while IFS= read -r a; do
    r=$(appstreamcli validate --no-net "$a" 2>&1 | grep -E '^(E|W):' | head -3 | tr '\n' ' ') || true
    [ -n "$r" ] && a_out="$a_out
$a: $r"
  done < <(find . \( -name '*.metainfo.xml' -o -name '*.appdata.xml' \) -not -path '*/build/*' -not -path '*/po/*' -not -name '*.in')
  printf '%s' "$a_out" | sed '/^$/d' | report "fix metainfo (appstreamcli validate --pedantic)" 6
else
  echo "  (appstreamcli not installed - skipped)"
fi

section "Icon names"
if bash "$SPEC_DIR/scripts/check-icons.sh" . ; then :; else fail=1; fi

echo
if [ "$fail" = 0 ]; then
  echo "lint-app: clean. Next: skills/kde-hig-audit/SKILL.md for the manual categories."
else
  echo "lint-app: findings above. Next: skills/kde-hig-audit/SKILL.md."
fi
exit "$fail"
