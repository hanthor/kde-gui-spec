# Audit: Kate

> **App ID**: org.kde.kate - **Lane**: Widgets/KXmlGui + KTextEditor plugins
> **Source**: https://invent.kde.org/utilities/kate @ `dc33764` - **Audited**: 2026-12-14
> **Files**: 1 `.qml` / 25 `.ui` / 29 rc / 0 `.kcfg` / 2 metainfo (Kate, KWrite)

## Architecture

```
apps/kate/main.cpp, apps/kwrite/    thin executables
apps/lib/katemainwindow.cpp         KateMainWindow (KXmlGuiWindow) with tool views (katemdi.cpp)
addons/<name>/                      ~30 plugins (search, project, lspclient, konsole, git-blame ...)
```

## Key patterns

### Plugins as the product
- `addons/CMakeLists.txt:2-4` `function(kate_add_plugin name) kcoreaddons_add_plugin(${name} INSTALL_NAMESPACE "kf6/ktexteditor")`; `addons/search/SearchPlugin.cpp:163` `K_PLUGIN_FACTORY_WITH_JSON(KatePluginSearchFactory, "katesearch.json", ...)`, `:179` `createView(KTextEditor::MainWindow*)`; metadata `addons/search/katesearch.json` (KPlugin.Description...).
- **Copy it when**: building an extensible Widgets host. See `skills/extensibility-plugins`.

### Plugin-contributed menus via XMLGUI
- `addons/search/ui.rc` `<gui name="katesearch" library="libkatesearchplugin" translationDomain="katesearch">` merges `Edit > Find in Files Variants`; 29 rc files in total.

### Standard actions and hamburger
- `apps/lib/katemainwindow.cpp:305,309` `showStatusbar/showMenubar`, `:345,:353` `KStandardAction::Back/Forward` for tab navigation, `:391` `KHamburgerMenu` + `updateHamburgerMenu` (`:396`), `:420` output tool view via `createToolView`.

### Window state
- `katemainwindow.cpp:114,160-162` `KSharedConfig` + `KWindowConfig::restoreWindowSize`; session manager; `KDBusService(Multiple)` (`apps/kate/main.cpp:509,621`).

### Preferences
- `apps/lib/kateconfigdialog.cpp:61-72` `KPageDialog` with `FlatList`/`List` face type; plugin pages through `kateconfigplugindialogpage.cpp`; some settings in JSON (`apps/lib/jsonsettings.cpp`).

### Bootstrap
- `apps/kate/main.cpp:114` domain "kate", `:137` `aboutData.setDesktopFileName("org.kde.kate")`.

## Findings

Packaging helpers in-repo: `build_flatpak.sh`, `snapcraft.yaml`. Only one QML file: Widgets
stay the right lane for dense IDE-like UI. Not read: git-blame/LSP plugin internals.
