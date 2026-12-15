#!/bin/bash
# test-scripts.sh - behavioural tests for the check/generate scripts that scripts/test.sh
# otherwise only runs on the real repo (where they are always green): each failure path
# is driven against a throwaway copy of the scripts plus a minimal tree.
# Usage: bash tests/test-scripts.sh      Exit: 0 all pass, 1 any failure.
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
fail=0
ok()  { echo "PASS $1"; }
bad() { echo "FAIL $1"; fail=1; }
# expect <label> <want-rc> <needle-or-empty> <rc> <output>
expect() {
  local label="$1" want="$2" needle="$3" rc="$4" out="$5"
  if [ "$rc" != "$want" ]; then bad "$label (exit $rc, want $want)"; return; fi
  if [ -n "$needle" ] && ! printf '%s' "$out" | grep -qF -- "$needle"; then bad "$label (missing: $needle)"; return; fi
  ok "$label"
}
# sandbox <name>: a fresh tree holding copies of the scripts and the real icon catalog
sandbox() {
  local d="$WORK/$1"; mkdir -p "$d/scripts" "$d/reference" "$d/skills" "$d/components" "$d/tokens"
  cp "$REPO"/scripts/*.sh "$d/scripts/"; cp "$REPO/reference/icons-breeze.txt" "$d/reference/"; echo "$d"
}
skill() { # skill <dir> <name> <description>
  mkdir -p "$1/skills/$2"; printf -- '---\nname: %s\ndescription: %s\n---\nbody\n' "$2" "$3" > "$1/skills/$2/SKILL.md"
}
GOOD_DESC='Use when adding a thing to a KDE app and you need the rules for it.'

# ---------- check-icons.sh ----------
app="$WORK/app"; mkdir -p "$app/src" "$app/build" "$app/tests"
cat > "$app/src/Main.qml" <<'Q'
Item {
    Kirigami.Action { icon.name: "list-add" }
    Kirigami.Action { icon.name: "edit-delete-symbolic" }
    Kirigami.Action { icon.name: "org.example.App" }
    Kirigami.Action { icon.name: "/abs/path.svg" }
}
Q
echo 'x = QIcon::fromTheme(u"edit-delete"_s);' > "$app/src/a.cpp"
printf '[Desktop Entry]\nIcon=org.example.app\n' > "$app/a.desktop"
out="$(bash "$REPO/scripts/check-icons.sh" "$app" 2>&1)"; rc=$?
expect "check-icons: known, -symbolic, reverse-DNS and path names pass" 0 "ok (3 icon name(s) checked" "$rc" "$out"

echo 'Kirigami.Action { icon.name: "totally-made-up-icon" }' > "$app/src/Bad.qml"
echo 'y = QIcon::fromTheme(QStringLiteral("also-not-real"));' > "$app/src/b.cpp"
printf '<ui><iconset theme="nope-ui-icon"/></ui>\n' > "$app/src/c.ui"
out="$(bash "$REPO/scripts/check-icons.sh" "$app" 2>&1)"; rc=$?
expect "check-icons: unknown QML icon exits 1" 1 'src/Bad.qml:1  unknown icon "totally-made-up-icon"' "$rc" "$out"
expect "check-icons: unknown C++ icon flagged" 1 'unknown icon "also-not-real"' "$rc" "$out"
expect "check-icons: unknown .ui icon flagged" 1 'unknown icon "nope-ui-icon"' "$rc" "$out"
expect "check-icons: points at the catalog" 1 "reference/icons-breeze.txt" "$rc" "$out"

echo 'Kirigami.Action { icon.name: "ignored-in-build" }' > "$app/build/X.qml"
echo 'Kirigami.Action { icon.name: "ignored-in-tests" }' > "$app/tests/X.qml"
out="$(bash "$REPO/scripts/check-icons.sh" "$app" 2>&1)"
if printf '%s' "$out" | grep -q 'ignored-in-'; then bad "check-icons: build/ and tests/ are excluded"; else ok "check-icons: build/ and tests/ are excluded"; fi

mkdir -p "$app/icons"; : > "$app/icons/shipped-app-icon.svg"
echo 'Kirigami.Action { icon.name: "shipped-app-icon" }' > "$app/src/Own.qml"
out="$(bash "$REPO/scripts/check-icons.sh" "$app" 2>&1)"
if printf '%s' "$out" | grep -q 'shipped-app-icon'; then bad "check-icons: icon shipped by the app is accepted"; else ok "check-icons: icon shipped by the app is accepted"; fi

out="$(bash "$REPO/scripts/check-icons.sh" "$WORK/does-not-exist" 2>&1)"; rc=$?
expect "check-icons: missing app dir exits 2" 2 "" "$rc" "$out"

sb="$(sandbox noicons)"; rm "$sb/reference/icons-breeze.txt"
out="$(bash "$sb/scripts/check-icons.sh" "$app" 2>&1)"; rc=$?
expect "check-icons: missing catalog exits 2" 2 "catalog missing" "$rc" "$out"

# ---------- validate-frontmatter.sh ----------
sb="$(sandbox fm-good)"; skill "$sb" alpha "$GOOD_DESC"
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: valid skill passes" 0 "frontmatter ok" "$rc" "$out"

sb="$(sandbox fm-none)"; mkdir -p "$sb/skills/a"; echo "no frontmatter here" > "$sb/skills/a/SKILL.md"
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: missing frontmatter fails" 1 "no frontmatter" "$rc" "$out"

sb="$(sandbox fm-short)"; skill "$sb" a "Use when short."
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: short description fails" 1 "< 40 chars" "$rc" "$out"

sb="$(sandbox fm-trigger)"; skill "$sb" a "An overview of the thing with nothing about the situation it applies to."
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: no trigger condition fails" 1 "no trigger condition" "$rc" "$out"

sb="$(sandbox fm-noname)"; mkdir -p "$sb/skills/a"
printf -- '---\ndescription: %s\n---\n' "$GOOD_DESC" > "$sb/skills/a/SKILL.md"
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: missing name fails" 1 "missing name" "$rc" "$out"

sb="$(sandbox fm-dup)"; skill "$sb" a "$GOOD_DESC"; mkdir -p "$sb/skills/b"; cp "$sb/skills/a/SKILL.md" "$sb/skills/b/SKILL.md"
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: duplicate name fails" 1 "duplicate name 'a'" "$rc" "$out"

sb="$(sandbox fm-nodir)"; skill "$sb" a "$GOOD_DESC"; mkdir -p "$sb/skills/empty"
out="$(bash "$sb/scripts/validate-frontmatter.sh" 2>&1)"; rc=$?
expect "validate-frontmatter: skill dir without SKILL.md fails" 1 "no SKILL.md" "$rc" "$out"

# ---------- check-links.sh ----------
sb="$(sandbox links-good)"; echo x > "$sb/tokens/t.md"
printf 'See [t](tokens/t.md#anchor), [web](https://example.com), `tokens/t.md`.\n' > "$sb/README.md"
out="$(bash "$sb/scripts/check-links.sh" 2>&1)"; rc=$?
expect "check-links: resolving links pass" 0 "links ok" "$rc" "$out"

sb="$(sandbox links-bad)"
printf 'See [gone](tokens/gone.md).\n' > "$sb/README.md"
out="$(bash "$sb/scripts/check-links.sh" 2>&1)"; rc=$?
expect "check-links: broken markdown link fails" 1 "broken link (tokens/gone.md)" "$rc" "$out"

sb="$(sandbox links-path)"
printf 'Run `scripts/not-a-script.sh` first.\n' > "$sb/README.md"
out="$(bash "$sb/scripts/check-links.sh" 2>&1)"; rc=$?
expect "check-links: missing backticked path fails" 1 'missing path `scripts/not-a-script.sh`' "$rc" "$out"

sb="$(sandbox links-skip)"
printf 'Placeholders `skills/<name>/SKILL.md` and `components/*.md` and `components/Foo.qml`.\n' > "$sb/README.md"
out="$(bash "$sb/scripts/check-links.sh" 2>&1)"; rc=$?
expect "check-links: placeholders and app-internal paths are skipped" 0 "links ok" "$rc" "$out"

# ---------- counts.sh ----------
sb="$(sandbox counts)"; mkdir -p "$sb/skills/a" "$sb/skills/b" "$sb/reference/hig" "$sb/audits"
echo x > "$sb/components/c.md"; echo x > "$sb/tokens/t.md"; echo x > "$sb/reference/hig/h.md"
echo x > "$sb/audits/one.md"; echo x > "$sb/audits/TEMPLATE.md"
icons="$(grep -vc '^#' "$sb/reference/icons-breeze.txt")"; nscripts="$(ls "$sb"/scripts/*.sh | wc -l)"
out="$(bash "$sb/scripts/counts.sh" --json 2>&1)"; rc=$?
want="{\"skills\":2,\"components\":1,\"tokens\":1,\"hig_pages\":1,\"audits\":1,\"scripts\":$nscripts,\"breeze_icons\":$icons}"
if [ "$rc" = 0 ] && [ "$out" = "$want" ]; then ok "counts: --json counts files and excludes audits/TEMPLATE.md"; else bad "counts: --json (got: $out)"; fi
out="$(bash "$sb/scripts/counts.sh" 2>&1)"
if printf '%s' "$out" | grep -qx 'skills: 2' && printf '%s' "$out" | grep -qx 'app audits: 1'; then ok "counts: human output matches"; else bad "counts: human output"; fi

# ---------- gen-index.sh ----------
sb="$(sandbox index)"; skill "$sb" alpha "$GOOD_DESC"; echo "# stale" > "$sb/INDEX.md"
out="$(bash "$sb/scripts/gen-index.sh" --check 2>&1)"; rc=$?
expect "gen-index --check: stale INDEX.md exits 1" 1 "INDEX.md is stale" "$rc" "$out"
if [ "$(cat "$sb/INDEX.md")" = "# stale" ]; then ok "gen-index --check: leaves INDEX.md untouched"; else bad "gen-index --check modified INDEX.md"; fi
out="$(bash "$sb/scripts/gen-index.sh" 2>&1)"; rc=$?
expect "gen-index: regenerates INDEX.md" 0 "wrote INDEX.md" "$rc" "$out"
if grep -q 'skills/alpha/SKILL.md' "$sb/INDEX.md"; then ok "gen-index: lists the skill"; else bad "gen-index: skill missing from INDEX.md"; fi
out="$(bash "$sb/scripts/gen-index.sh" --check 2>&1)"; rc=$?
expect "gen-index --check: fresh INDEX.md exits 0" 0 "up to date" "$rc" "$out"
skill "$sb" beta "$GOOD_DESC"
out="$(bash "$sb/scripts/gen-index.sh" --check 2>&1)"; rc=$?
expect "gen-index --check: new skill makes it stale" 1 "stale" "$rc" "$out"

exit "$fail"
