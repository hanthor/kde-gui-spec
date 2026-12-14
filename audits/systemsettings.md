# Audit: System Settings (host app)

> **App ID**: org.kde.systemsettings - **Lane**: mixed (Widgets host + Kirigami QML pages + KCMs)
> **Source**: https://invent.kde.org/plasma/systemsettings @ `94379d5` - **Audited**: 2026-12-14
> **Files**: 7 `.qml` / 1 `.ui` / 0 rc / 1 `.kcfg` / 1 metainfo
> The individual KCMs live in plasma-workspace/plasma-desktop/kscreen etc. and were **not** cloned: KCM authoring is
> documented from `develop.kde.org/docs/features/kcm` sources (`components/kcm-module.md`).

## Architecture

```
app/main.cpp, SettingsBase.cpp         application shell
app/ModuleView.cpp                      loads KCMs: KCModuleLoader::loadModule(data, parent, args, engine) (:287)
app/SidebarMode.cpp                     sidebar mode; moduleView()->setFaceType(KPageView::Plain) (:235)
app/MenuModel.cpp, MenuItem.cpp         module tree from KCM metadata JSON (kcmmetadatahelpers.h:146 KPluginFactory::loadFactory)
app/qml/Main.qml, SideBarItem.qml(ApplicationItem), CategoriesPage.qml, SubCategoryPage.qml, IntroPage.qml
runner/systemsettingsrunner.cpp         KRunner integration
```

## Key patterns

### Kirigami inside a Widgets host
- `app/qml/SideBarItem.qml:12` `Kirigami.ApplicationItem` (not a window) embedding the sidebar; `implicitWidth: wideScreen ? gridUnit*30 : gridUnit*15` (`:15`).

### Color sets for regions
- `qml/Main.qml:31-32` `Theme.colorSet: Header` with `inherit:false`; `CategoriesPage.qml:19`, `SubCategoryPage.qml:21` `colorSet: View`.

### Reusable delegates
- `CategoryItem.qml:27-29` `Kirigami.Units.smallSpacing` + `Kirigami.IconTitleSubtitle`; `HamburgerMenuButton.qml:28` `ToolTip.delay: Kirigami.Units.toolTipDelay`; `IntroPage.qml:14-15` `Theme.backgroundColor` and `gridUnit * 3` margins.

### Modules loaded from plugin metadata
- Module visibility, categories, `FormFactors` from each KCM's JSON (see `components/kcm-module.md`); external-app modules wrapped by `ExternalAppModule.cpp` + `externalModule.ui`.

## Findings

Mixed Widgets/QML shell means Qt Quick and Widgets styles must match: Breeze for both. Mobile
counterpart (`plasma-settings`) loads only QML KCMs (docs). KRunner runner is a good small
extension example (`runner/systemsettingsrunner.cpp:31,42`).
