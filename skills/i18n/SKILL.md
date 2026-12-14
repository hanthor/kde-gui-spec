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
Python: no KI18n binding is documented (unverified workaround). Rust: `cxx-kde-frameworks`
exposes `ki18n::setup_localized_context`, `i18nc` (`skills/language-quickstart`).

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
`@option:radio`, `@label:checkbox`. Formal definition lives in the KDE Programmer's
Guide to Internationalization (techbase; not mirrored here, so the exact semantics of
each marker are **unverified** in this repo).

## Rules

- Everything user-visible, including tooltips, placeholder text, `Accessible.name`, window
  titles, notification text, About text, desktop file `Name`/`Comment` (extracted by the
  KDE tooling).
- Do not translate identifiers, config keys, icon names, D-Bus names, log messages.
- Ellipsis `…` inside the string. Keep sentences whole (no concatenated fragments).
- Test RTL (`LANGUAGE=ar_AR ./app`): layouts mirror when using anchors/Layouts; fix custom
  progress controls; do not mirror images; use `-rtl` icon variants.
- Test long translations: buttons and labels must not elide at default window size.
