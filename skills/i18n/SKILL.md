---
name: kde-i18n
description: Internationalization in KDE apps - i18n/i18nc/i18np in C++ and QML, semantic context markers (@action:button etc.), translation domain, ki18n_install, RTL checks. Use when adding or auditing translatable strings.
---

# i18n (KI18n)

## Setup

C++: `KLocalizedString::setApplicationDomain("myapp")` right after `QApplication`
(Dolphin `main.cpp:133`; Kate `main.cpp:114`). QML: `KLocalization::setupLocalizedContext(&engine)`
(`neochat main.cpp:277`; header `KLocalizedQmlContext`), then `i18n()`, `i18nc()`, `i18np()` are
global in QML. In singleton/other modules import `org.kde.ki18n as KI18n` and call
`KI18n.i18n(...)` (Tokodon does this). CMake: `find_package(KF6 COMPONENTS I18n)`,
link `KF6::I18n` (+ `KF6::I18nQml` for QML), and `ki18n_install(po)` at the end of the
top-level CMakeLists (`itinerary/CMakeLists.txt:146`, `kcalc/CMakeLists.txt:172`).
Python and Rust: see "Python and Rust" below.

## Functions

| Function | Use |
|----------|-----|
| `i18n("text")` | simple |
| `i18nc("@context", "text")` | disambiguate / tell translators about role |
| `i18np("1 file", "%1 files", n)` | plurals (Dolphin `dolphinmainwindow.cpp:1432`) |
| `i18ncp` | plural + context |
| `xi18n*` | markup-aware (`<filename>`, `<bcode>`) for rich messages (Dolphin `main.cpp:100`) |
| `ki18n(...)` | lazy `KLocalizedString` for static data |

Use `%1`, `%2` placeholders (never string concatenation); arguments are positional so
translators can reorder.

## Context markers (measured in Dolphin, Kate, Itinerary and NeoChat sources)

Most frequent first: `@action:button`, `@action:inmenu`, `@info`, `@label`, `@title`,
`@title:group`, `@info:whatsthis`, `@option:check`, `@info:credit`, `@title:window`,
`@item:inlistbox`, `@info:tooltip`, `@title:dialog`, `@action`, `@info:placeholder`,
`@info:label`, `@title:tab`, `@action:intoolbar`, `@info:status`, `@label:textbox`,
`@option:radio`, `@label:checkbox`. Formal definition: KI18n Programmer's Guide
(`ki18n/docs/programmers-guide.md:755-895` @ `0fce21c`, "Semantic markers").

Syntax: the context string STARTS with `@<major>:<minor>`, then optional free text for
translators, separated by one space: `i18nc("@action:inmenu File", "New")`
(`programmers-guide.md:760-766,877-891`). Marker meanings (the guide's table):

| Marker | Use for |
|--------|---------|
| `@action` `:button` `:inmenu` `:intoolbar` | clickable things that perform an action: dialog push buttons / menu entries that perform an action / toolbar buttons |
| `@title` `:window` `:menu` `:tab` `:group` `:column` `:row` | titles of a window or dockable pane / menu / tab / group of widgets / table column / table row |
| `@option` `:check` `:radio` | labels of checkboxes (also checkable menu entries) / radio buttons |
| `@label` `:slider` `:spinbox` `:listbox` `:textbox` `:chooser` | labels of other widgets (a label for a slider, spinbox, list/combo box, text field, special chooser) |
| `@item` `:inmenu` `:inlistbox` `:intable` `:inrange` `:intext` `:valuesuffix` | items from a range of choices (menu item, list entry, table cell, slider end label, word inserted into text, value suffix incl. spacing) |
| `@info` `:tooltip` `:whatsthis` `:placeholder` `:status` `:progress` `:usagetip` `:credit` `:shell` | transient information: tooltip / long what's-this help / input hint / status bar / progress text / usage tip / contributor credit / text for stdout-stderr |

A major marker may stand alone when no minor applies (`@item` for country names).
Observed in practice but NOT in the guide's table: `@title:dialog`, `@info:label`,
`@label:checkbox` (see `reference/open-questions.md`). Context vs extracted comment:
a context changes the message identity (translations reset when it changes); a
`// i18n:` comment does not (`programmers-guide.md:916-1010`).

## Python and Rust

- Rust: `cxx-kde-frameworks` (git dependency `https://invent.kde.org/libraries/cxx-kde-frameworks.git`,
  not crates.io) exposes `KLocalizedString::set_application_domain(&QByteArray::from("app"))`,
  `i18nc("@title", "...")` and `ki18n::setup_localized_context(engine.as_mut().upcast_pin())`
  (`develop-kde-org/content/docs/getting-started/rust/rust-bindings/main.rs:6,14,28,40`).
  Translations are still installed by CMake `ki18n_install(po)` because the Rust tutorial
  builds through CMake. Not built here.
- Python: the documented KDE Python bindings list has no KI18n
  (`develop-kde-org/.../python/python-bindings.md`). The KI18n binding MR
  (`frameworks/ki18n!137`, "Add Python bindings", Nov 2024) is tracked as done in the
  streamlined-development goal, but the MR page shows no merged state and `ki18n` master
  (`0fce21c`) contains no bindings code: treat KI18n-from-Python as **not available**.
  Fallback (inference, not run): `ki18n_install(po)` produces standard gettext `.mo` files
  with `msgctxt`, so Python's `gettext.translation(domain, localedir)` and `pgettext()`
  can read them; keep the same marker conventions in `pgettext` contexts. QML strings
  in a Python app have no `i18n()` global unless you provide it: expose a small QObject
  with `Slot` methods.

## Rules

- Everything user-visible, including tooltips, placeholder text, `Accessible.name`, window
  titles, notification text, About text, desktop file `Name`/`Comment` (extracted by the
  KDE tooling).
- Do not translate identifiers, config keys, icon names, D-Bus names, log messages.
- Ellipsis `…` inside the string. Keep sentences whole (no concatenated fragments).
- Test RTL (`LANGUAGE=ar_AR ./app`): layouts mirror when using anchors/Layouts; fix custom
  progress controls; do not mirror images; use `-rtl` icon variants.
- Test long translations: buttons and labels must not elide at default window size.
