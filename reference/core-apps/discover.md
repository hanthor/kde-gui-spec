# Core app: Discover

> App ID: org.kde.discover (desktop icon `plasmadiscover`, `discover/discover/org.kde.discover.desktop.cmake:113`). Lane: Kirigami/QML (KXmlGui rc only deletes the toolbars). Source: https://invent.kde.org/plasma/discover @ 058463a (qml under `discover/discover/qml/`). Date 2026-12-14.

## 1. Window
- Root `Kirigami.ApplicationWindow`: default 52x39 gridUnits (936x702), minimum 17x17 gridUnits (306x306) (`discover/discover/qml/DiscoverWindow.qml:29-35`). State saved by `KConfig.WindowStateSaver{configGroupName:"MainWindow"}` (`:46-49`).
- Title = left page title (`DiscoverWindow.qml:26`). Global toolbar style `ToolBar`; back button only when not on first page (`:37-38`); single-column page stack (`:39`).
- No menubar, no KXmlGui toolbar: `mainToolBar` and `discoverToolBar` are deleted (`discover/discover/plasmadiscoverui.rc:8-9`). Hamburger: none; navigation lives in the global drawer, page actions in the toolbar/ContextDrawer (`DiscoverWindow.qml:516`).

## 2. Layout
- Left `DiscoverDrawer` (Kirigami GlobalDrawer) as a persistent sidebar when `wideScreen`, modal drawer otherwise (`qml/DiscoverDrawer.qml:65`; wideScreen formula `kirigami/src/controls/ApplicationWindow.qml:112`).
- Sidebar width is user-resizable (`interactiveResizeEnabled: true`), default `gridUnit*14` (252px), persisted as `sidebarWidth` in state config group MainWindow (`DiscoverDrawer.qml:44-54`; `DiscoverObject.cpp:795-808`). Zero padding (`DiscoverDrawer.qml:56-62`).
- Drawer header: search field (wide mode only); then actions Home, Installed(, Search when narrow), Updates, Settings, About, plus category actions with sub-menus (`DiscoverDrawer.qml:43,76-134,172-176`; `DiscoverWindow.qml:74-125`). Transaction progress block appears at bottom when >1 transaction, `padding largeSpacing` (`DiscoverDrawer.qml:193-194`).
- Home page: `Kirigami.CardsLayout`, `maximumColumns 4`, `maximumColumnWidth gridUnit*6`, row/column spacing = `page.padding` (`qml/BrowsingPage.qml:77-83`).
- Card padding `largeSpacing` (`qml/BasicAbstractCard.qml:27`); delegate row spacing `largeSpacing`, app icon `iconSizes.large` (48), backend badge `smallMedium` (22) (`qml/ApplicationDelegate.qml:30-32,54`).
- App page screenshot strip: min height `round(16.11*gridUnit)`, max `30*gridUnit` (`qml/ApplicationPage.qml:306-307`); overlay sheets use preferredWidth `gridUnit*20/16/25` (`:227,702,739`).
- Status bar: none.

## 3. Typography
- Section headings on Home: `Kirigami.Heading` (default level 1) with `@title:group` strings "Most Popular", "Editor's Choice", "Newly Published & Recently Updated" (`BrowsingPage.qml:85-91,135-142,159-166`).
- App name in cards: `Heading level 2, Type.Primary` (`ApplicationDelegate.qml:121-124`); in app page headings `level 2 Primary` (`ApplicationPage.qml:435-438`).
- Hand-rolled title (not Heading) = `defaultFont.pointSize*1.35`, DemiBold ("match level 1") (`ApplicationPage.qml:398-413`).
- Secondary text: `opacity 0.75` (`ApplicationDelegate.qml:83,143,179`); small bold labels use `Theme.smallFont` + bold (`:150-152`). Sticky header title DemiBold (`ApplicationPageStickyComponent.qml:35`). Sources page group heading `level 3` (`SourcesPage.qml:100-102`).

## 4. Icons (all verified in icons-breeze.txt unless flagged)
- Sidebar: Home `go-home`, Search `search`, Installed `view-list-details`, Updates dynamic `update-none` / `update-low` / `update-high` (security) , Settings `configure`, About `help-feedback` (`DiscoverWindow.qml:74,84,92,100-103,113,121`). Category icons come from data as `<name>-symbolic` (`DiscoverDrawer.qml:231`, unverified per-name).
- Actions: refresh `view-refresh` (`:138`), Proceed `dialog-ok`, Cancel `dialog-cancel` (`:278,291`), Select All `edit-select-all`, None `edit-select-none` (`UpdatesPage.qml:263,271`), Copy `edit-copy`, Technical details `view-process-system`, Report `tools-report-bug`, Add source `list-add`, Make default `favorite`, move `go-up`/`go-down`, `edit-delete` (`SourcesPage.qml:126,153,252-282`), reboot notice `system-reboot-update` (`UpdatesPage.qml:194`), share `document-share`, errors `emblem-warning` (`:231`).
- Also used, all exist in the catalog: `go-top-symbolic` (`ApplicationPageStickyComponent.qml:60`), `extension-symbolic`, `text-unflow`, `go-next-rtl-symbolic`, `media-playback-start-symbolic`, `plasmadiscover` (`ApplicationPage.qml:148,488`). Category icons are data-driven, not verifiable statically.

## 5. Menus & dialogs
- Order of top-level destinations: Home, [Search narrow], Installed, Updates, (categories), Settings, About (`DiscoverDrawer.qml:120-176`).
- "Configure Updates…" is an overflow action (`displayHint AlwaysHide`) that opens `kcm_updates` in System Settings (`SourcesPage.qml:22-27`) - Discover has no own preferences dialog besides the Sources page (Add Source…, Make Default).
- Dialogs are Kirigami Dialog/Sheet: error sheet titled "Error N of M" with Show Previous / Show Next / See Technical Details / Copy to Clipboard (`DiscoverWindow.qml:373,426-459`); offline dialog "Discover is Offline" (`:352-353`); Proceed/Cancel pair via `dialog-ok`/`dialog-cancel`.
- Update button: "Update All" / "Update Selected" (`UpdatesPage.qml:165`).

## 6. Empty states / feedback
- `Kirigami.PlaceholderMessage` icon `edit-none` text "Nothing found" with optional action "Search in All Categories" (`search`) (`ApplicationsListPage.qml:243-258`). Home error: "Unable to load applications" (`BrowsingPage.qml:51-55`).
- `Kirigami.LoadingPlaceholder` for loading, determinate progress on Updates page with 0.75-opacity detail label (`UpdatesPage.qml:349-375`).
- `Kirigami.InlineMessage` at `Position.Header` driven by backend messages with actions (`qml/DiscoverInlineMessage.qml:18-28`); root-user warning "Running as root is discouraged" (`DiscoverWindow.qml:52`).
- Search field placeholder: "Search…" or "Search in “%1”…" per category (`qml/SearchField.qml:25-27`); `autoAccept` off (`:20`).

## 7. Shortcuts
- Standard keys only, via QML `StandardKey`: Find on Search (`DiscoverWindow.qml:88`), HelpContents on About (`:117`), Preferences on Settings (`:125`), Refresh (`:131`).

## 8. Settings layout
- No KPageDialog. Sources/Settings page is a list; update behaviour is in the `kcm_updates` KCM using `SimpleKCM` + `Kirigami.Form` (`discover/kcm/ui/main.qml:12-34`). See systemsettings.md for KCM conventions.

## 9. Distinctive conventions
- Mnemonics in action text ("&Home", "S&ettings") (`DiscoverWindow.qml:75,122`).
- Drawer navigation + dynamic updates icon reflecting security level.
- Persist sidebar width only after user resize (`DiscoverDrawer.qml:54`).
- Card grid on Home capped at 4 columns / 6 gridUnit wide.

## HIG vs practice
- HIG: hamburger menu on toolbar (`reference/hig/layout-and-navigation.md:61`); practice: no hamburger, drawer + overflow only (`plasmadiscoverui.rc:8-9`).
- HIG: sidebar visible on demand or first page in stack (`layout-and-navigation.md:59`); practice: resizable persistent drawer, modal when narrow (`DiscoverDrawer.qml:44,65`).
- Sidebar search lives in the drawer header and disappears in narrow mode, replaced by a toolbar Search action (`DiscoverDrawer.qml:75-76`, `DiscoverWindow.qml:83-85`) - not described in HIG.
- Secondary text uses raw `opacity 0.75` instead of a theme dimmed colour (`ApplicationDelegate.qml:83`).
