#!/bin/bash
# lint-app.sh - automated KDE HIG / native-ness checks for Kirigami (QML) and
# Widgets (KXmlGui) apps. Static only: it never builds or runs the app.
#
# Heuristic grep-based checks: expect some false positives (color previews, shadows, translated desktop stubs).
# Exit:  0 = clean, 1 = findings. The 12-category manual audit is skills/kde-hig-audit.
set -uo pipefail
shopt -s lastpipe   # so report() in a pipeline can set $fail

# Usage: scripts/lint-app.sh [--all] [--net] [app-dir]
#   --all  print every hit of every rule (default: cap examples per rule; the per-rule count is always exact)
#   --net  also HEAD-check metainfo screenshot / project URLs (needs network; off by default)
# Suppress a deliberate finding with `// lint-ignore: <rule>` (or `# lint-ignore: <rule>`, `<!-- lint-ignore: <rule> -->`)
# on the same line or the line before. Rules: color pixel implicit font heading opacity i18n text.
CAP=10; NET=0; TARGET=.
while [ $# -gt 0 ]; do
  case "$1" in
    --all) CAP=100000 ;;
    --net) NET=1 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) TARGET="$1" ;;
  esac
  shift
done
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
SUMMARY=""; NOTES=""; CUR=""
section() { CUR="$1"; printf '\n== %s ==\n' "$1"; }
note() { echo "  note: $1"; NOTES="$NOTES
  - $CUR: $1"; }

cd "$TARGET" || { echo "no such dir: $TARGET" >&2; exit 2; }

EXCL=(--exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=po --exclude-dir=poqm \
      --exclude-dir=node_modules --exclude-dir=autotests --exclude-dir=tests --exclude-dir=memorytests \
      --exclude-dir=target --exclude-dir=3rdparty --exclude-dir=examples)

# report <advice> [max] [severity]   (reads "file:line:text" findings on stdin)
# Always prints the exact hit count; examples are capped at max (or --all). severity "low" = note, never fails.
report() {
  local advice="$1" max="${2:-$CAP}" sev="${3:-high}" lines total
  [ "$CAP" -gt "$max" ] && max="$CAP"
  lines="$(cat)"
  if [ -n "$lines" ]; then
    total=$(printf '%s\n' "$lines" | wc -l)
    if [ "$sev" = low ]; then echo "  note: $total hit(s), low severity (does not fail the lint)"
    else fail=1; echo "  $total hit(s)"; fi
    SUMMARY="$SUMMARY
  $(printf '%5d' "$total")  $CUR$([ "$sev" = low ] && echo ' (low)')"
    printf '%s\n' "$lines" | head -"$max" | cut -c1-170 | sed 's/^/  x /'
    [ "$total" -gt "$max" ] && echo "      ... $((total - max)) more (rerun with --all to list every hit)"
    echo "      -> $advice"
  else
    echo "  ok"
  fi
}

# sup <rule>: drop findings whose line, or the line before, carries `lint-ignore: <rule>` (or `lint-ignore: all`)
sup() {
  local rule="$1" l f n rest prev
  while IFS= read -r l; do
    f="${l%%:*}"; rest="${l#*:}"; n="${rest%%:*}"
    if [[ "$n" =~ ^[0-9]+$ ]] && [ -f "$f" ]; then
      if [[ "$l" == *"lint-ignore: $rule"* || "$l" == *"lint-ignore: all"* ]]; then continue; fi
      prev=""; [ "$n" -gt 1 ] && prev="$(sed -n "$((n - 1))p" "$f")"
      if [[ "$prev" == *"lint-ignore: $rule"* || "$prev" == *"lint-ignore: all"* ]]; then continue; fi
    fi
    printf '%s\n' "$l"
  done
}
g() { grep -rnE "${EXCL[@]}" "$@" 2>/dev/null || true; }

qml_count=$(find . -name '*.qml' -not -path '*/build/*' -not -path '*/tests/*' -not -path '*/autotests/*' | wc -l)
cpp_count=$(find . \( -name '*.cpp' -o -name '*.h' \) -not -path '*/build/*' -not -path '*/tests/*' -not -path '*/autotests/*' | wc -l)
echo "lint-app: $TARGET  ($qml_count qml, $cpp_count c++ files)"

# --- project profile: which i18n system, and does it link KDE Frameworks at all? ---
has_ki18n=0; has_qt18n=0; has_kf=0
# evidence ignores whole-line comments (a comment explaining "qsTr(), not i18nc()" is not usage)
evidence() { grep -rnE "${EXCL[@]}" "$@" . 2>/dev/null | grep -qvE '^[^:]*:[0-9]+:[[:space:]]*(//|\*|#)'; }
evidence --include='*.qml' --include='*.cpp' --include='*.h' --include='*.py' '(^|[^A-Za-z_.])i18n[a-z]*c?[a-z]*\(' && has_ki18n=1
evidence --include='CMakeLists.txt' --include='*.cmake' -e 'KF[56]::I18n' -e 'KF6.*I18n' -e 'ki18n_' && has_ki18n=1
evidence --include='*.qml' --include='*.cpp' --include='*.h' -e '(^|[^A-Za-z_.])qsTr(Id)?\(' -e 'QT_TR(ANSLATE)?_NOOP' -e 'QCoreApplication::translate' -e '(^|[^A-Za-z_:.>])tr\("' && has_qt18n=1
grep -rqE "${EXCL[@]}" --include='CMakeLists.txt' --include='*.cmake' -e 'LinguistTools' -e 'qt_add_translations' -e 'qt_add_lupdate' . 2>/dev/null && has_qt18n=1
grep -rqE "${EXCL[@]}" --include='CMakeLists.txt' --include='*.cmake' --include='*.cpp' --include='*.h' \
  -e 'KF[56]::' -e 'find_package\([[:space:]]*(KF[56]|ECM)' -e '#include[[:space:]]*<K[A-Z]' . 2>/dev/null && has_kf=1
if [ "$has_ki18n" = 1 ]; then lane=ki18n; elif [ "$has_qt18n" = 1 ]; then lane=qt; else lane=ki18n; fi
echo "profile: i18n=$lane$([ "$has_ki18n$has_qt18n" = 11 ] && echo ' (mixed: ki18n and Qt translation both present)')  kde-frameworks=$([ "$has_kf" = 1 ] && echo linked || echo 'not linked')"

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
  grep -vE 'Kirigami\.Theme|^\S+:[0-9]+:\s*(//|\*)' | sup color |
  report "use Kirigami.Theme roles / KColorScheme (tokens/colors.md); a deliberate fixed color (QR plate, color picker preview): // lint-ignore: color <reason>"

section "Hard-coded pixel metrics (QML)"
g --include='*.qml' -e '(^|[[:space:].{;])(spacing|margins|leftMargin|rightMargin|topMargin|bottomMargin|padding|radius)[[:space:]]*:[[:space:]]*([2-9]|[1-9][0-9]+)(\.[0-9]+)?[[:space:]]*;?[[:space:]]*(//.*)?$' . |
  grep -v 'Units' | sup pixel | report "use Kirigami.Units.* tokens (tokens/units.md); deliberate: // lint-ignore: pixel <reason>"

section "Hard-coded implicit and layout sizes (QML)"
g --include='*.qml' -e '(^|[[:space:].{;])(implicit(Width|Height)|Layout\.(preferred|minimum|maximum)(Width|Height))[[:space:]]*:[[:space:]]*([1-9][0-9]*)(\.[0-9]+)?[[:space:]]*;?[[:space:]]*\}*[[:space:]]*(//.*)?$' . |
  grep -v 'Units' | sup implicit | report "derive sizes from Kirigami.Units.* (gridUnit multiples) or content; deliberate: // lint-ignore: implicit <reason>"

section "Fonts: monospace (QML)"
g --include='*.qml' -e 'font\.family[[:space:]]*:[[:space:]]*"[^"]*(mono|courier|consolas|menlo)[^"]*"' . | sup font |
  report "use Kirigami.Theme.fixedWidthFont (tokens/typography.md); deliberate: // lint-ignore: font <reason>"
section "Fonts: hand-sized heading Labels (QML)"
# font.pixelSize / pointSize / bold set directly on a Label: that is a Kirigami.Heading (or a Label with Kirigami.Theme.smallFont)
while IFS= read -r f; do
  awk -v F="$f" '
    { line=$0; sub(/\/\/.*/, "", line)
      if (line ~ /(^|[^A-Za-z0-9_])Label[[:space:]]*\{[^}]*font\.(pixelSize|pointSize|bold)[[:space:]]*:/ \
          && $0 !~ /lint-ignore: (heading|all)/ && prev !~ /lint-ignore: (heading|all)/) { printf "%s:%d:%s\n", F, NR, $0; prev=$0; next } }
    {
      n=length(line); buf=""
      for (i=1;i<=n;i++) {
        c=substr(line,i,1)
        if (c=="{") { t=buf; sub(/[[:space:]]*$/,"",t); match(t,/[A-Za-z_.][A-Za-z0-9_.]*$/); nm=substr(t,RSTART,RLENGTH); top++; st[top]=nm; buf="" }
        else if (c=="}") { if (top>0) top--; buf="" }
        else buf=buf c
      }
    }
    /font\.(pixelSize|pointSize|bold)[[:space:]]*:/ || (/(pixelSize|pointSize|bold)[[:space:]]*:/ && st[top]=="font") {
      owner=(st[top]=="font")?st[top-1]:st[top]
      if (owner ~ /(^|\.)Label$/ && $0 !~ /lint-ignore: (heading|all)/ && prev !~ /lint-ignore: (heading|all)/) printf "%s:%d:%s\n", F, NR, $0
    }
    { prev=$0 }' "$f"
done < <(find . -name '*.qml' -not -path '*/build/*' -not -path '*/_build/*' -not -path '*/tests/*' -not -path '*/autotests/*' -not -path '*/node_modules/*' -not -path '*/3rdparty/*' -not -path '*/examples/*') |
  report "a hand-sized Label is a heading: use Kirigami.Heading { level: N } (tokens/typography.md); deliberate: // lint-ignore: heading <reason>"

section "Dimming with opacity (QML)"
g --include='*.qml' -e '(^|[[:space:];{])opacity[[:space:]]*:[^/]*[^0-9.]0?\.[0-9]+' . | sup opacity |
  report "dim text with Kirigami.Theme.disabledTextColor, not opacity (tokens/colors.md); a real fade: // lint-ignore: opacity <reason>"

section "i18n: untranslated strings (QML)"
if [ "$lane" = qt ]; then
  note "project uses Qt translation (qsTr/QT_TR_NOOP/tr + .ts catalogs): qsTr() is accepted as the wrapper; checking for strings with no wrapper"
  g --include='*.qml' -e '(^|[[:space:]{;])(text|title|placeholderText|ToolTip\.text|label|subtitle)[[:space:]]*:[[:space:]]*"[^"]*[A-Za-z]{3,}[^"]*"' . |
    grep -vE 'qsTr|QT_TR|i18n|"[a-z0-9_.-]+"[[:space:]]*(//.*)?$|"%[0-9]"|Qt\.' | sup i18n |
    report 'wrap in qsTr("...") (and add a //: comment for translators); deliberate: // lint-ignore: i18n <reason>'
else
  { g --include='*.qml' -e '(^|[[:space:]{;])(text|title|placeholderText|ToolTip\.text|label|subtitle)[[:space:]]*:[[:space:]]*"[^"]*[A-Za-z]{3,}[^"]*"' . |
      grep -vE 'i18n|qsTr|"[a-z0-9_.-]+"[[:space:]]*(//.*)?$|"%[0-9]"|Qt\.'
    g --include='*.qml' '(^|[^A-Za-z_.])qsTr(Id)?\(' . | sed 's/$/   [qsTr in a KI18n app: use i18n()]/'; } | sup i18n |
    report 'wrap in i18n()/i18nc("@context", "...") (skills/i18n); a no-KF6 app using Qt translation is detected automatically'
fi

section "Qt tr() in C++ (KDE apps use i18n)"
if [ "$has_kf" = 0 ]; then
  note "no KDE Frameworks linked: Qt tr() is the right API here, check skipped"
else
  g --include='*.cpp' '(^|[^A-Za-z_:.>])tr\("' . | grep -v '^\S*test' | sup i18n | report "use i18n()/i18nc() from KLocalizedString (skills/i18n)"
fi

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
if [ "$has_kf" = 0 ]; then
  note "no KDE Frameworks linked: KLocalizedString/KAboutData/KIconTheme setup is not applicable, check skipped"
  mains=""
else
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

section "Desktop entry: Qt;KDE; categories, StartupNotify, GenericName"
d_out=""
while IFS= read -r d; do
  grep -qE '^Type=Application' "$d" || continue
  grep -qiE '^NoDisplay=true' "$d" && continue
  miss=""
  grep -E '^Categories=' "$d" | grep -q 'Qt;' || miss="$miss Categories-without-Qt"
  grep -E '^Categories=' "$d" | grep -q 'KDE;' || miss="$miss Categories-without-KDE"
  grep -qE '^StartupNotify=true' "$d" || miss="$miss StartupNotify=true"
  grep -qE '^GenericName(\[[^]]*\])?=' "$d" || miss="$miss GenericName"
  [ -n "$miss" ] && d_out="$d_out
$d:1:missing$miss"
done < <(find . \( -name '*.desktop' -o -name '*.desktop.in' \) -not -path '*/build/*' -not -path '*/po/*' -not -path '*/.git/*')
printf '%s' "$d_out" | sed '/^$/d' | report "KDE apps list Categories=Qt;KDE;<main>; set StartupNotify=true and a GenericName (skills/about-and-metadata)"

section "Capitalization (low severity)"
# Action/title labels use Title Case, descriptive text uses sentence case (tokens/typography.md). Heuristic; note only.
g --include='*.qml' --include='*.cpp' -o -e 'i18nc?\("@(action|title)[^"]*",[[:space:]]*"[A-Za-z][^"]*"' . |
  awk -F'"' '{ t=$4; n=split(t, w, " "); if (n<3) next; bad=0
    for (i=2;i<=n;i++) if (w[i] ~ /^[a-z]/ && w[i] !~ /^(a|an|and|as|at|by|for|from|in|of|on|or|the|to|with|into)$/) bad=1
    if (bad) print }' | sup text |
  report "buttons, menu items and window titles: Title Case; labels and descriptions: sentence case (tokens/typography.md)" 5 low

section "AppStream URLs (--net)"
if [ "$NET" = 0 ]; then
  echo "  (skipped: pass --net to HEAD-check metainfo screenshot and project URLs)"
elif ! command -v curl >/dev/null 2>&1; then
  echo "  (curl not installed - skipped)"
else
  while IFS= read -r a; do
    # <image>URL</image> inside <screenshot>, and <url type="...">URL</url>
    grep -noE '<(image|url)[^>]*>[[:space:]]*https?://[^<[:space:]]+' "$a" | while IFS= read -r m; do
      n="${m%%:*}"; u="$(printf '%s' "${m#*:}" | sed -E 's/.*>[[:space:]]*//')"
      code="$(curl -sIL --max-time 15 -o /dev/null -w '%{http_code}' -A 'kde-gui-spec-lint' "$u" 2>/dev/null)"
      case "$code" in 2*|3*) ;; *) printf '%s:%s:%s -> HTTP %s\n' "$a" "$n" "$u" "${code:-000}" ;; esac
    done
  done < <(find . \( -name '*.metainfo.xml' -o -name '*.appdata.xml' \) -not -path '*/build/*' -not -path '*/po/*' -not -name '*.in') |
    report "screenshots and project URLs must resolve (appstream shows nothing otherwise); publish them before the release"
fi

section "Icon names"
if bash "$SPEC_DIR/scripts/check-icons.sh" . ; then :; else fail=1; fi

echo
echo "== Summary =="
if [ -n "$SUMMARY" ]; then echo "  hits per rule:$SUMMARY"; else echo "  no hits"; fi
[ -n "$NOTES" ] && echo "  notes:$NOTES"
if [ "$fail" = 0 ]; then
  echo "lint-app: clean. Next: skills/kde-hig-audit/SKILL.md for the manual categories."
else
  echo "lint-app: findings above. Next: skills/kde-hig-audit/SKILL.md."
fi
exit "$fail"
