# Core app: Gwenview

> App ID: org.kde.gwenview (`gwenview/app/org.kde.gwenview.appdata.xml`). Lane: Widgets / KXmlGui.
> Source: https://invent.kde.org/graphics/gwenview.git @ ec8b5fd. Date: 2026-12-14.

## 1. Window
- Default size: `KXmlGuiWindow::sizeHint()` expanded to at least 1020x700 (`gwenview/app/mainwindow.cpp:2020-2023`). `setAutoSaveSettings()` persists geometry/toolbars (`mainwindow.cpp:1110`).
- Three stacked pages in one QStackedWidget: Browse, View, Start (`mainwindow.cpp:268-274`).
- Main toolbar order (`gwenview/app/gwenviewui.rc:92-107`): go_start_page | browse, view, align_with_sidebar | go_previous, go_next, toggle_operations_sidebar, share | Spacer | fullscreen, hamburger_menu. `fullscreen` has priority 0 (`gwenviewui.rc:109`).
- Menubar present, hamburger also present in toolbar; Settings menu in rc contains only the colour scheme chooser (`gwenviewui.rc:87-89`).

## 2. Layout
- Central `Splitter` (horizontal): SideBar | content widget; stretch 0/1, children not collapsible (`mainwindow.cpp:247,282-284`). Sizes persisted in `GwenviewConfig::sideBarSplitterSizes` (`mainwindow.cpp:909-920`). ASCII diagram at `mainwindow.cpp:154-170`.
- Content widget: VBox of KMessageWidget (shared), SaveBar, page stack; margins 0 / spacing 0 (`mainwindow.cpp:256-269`).
- Sidebar: tabs with icon + text beside icon (`TabButtonTextBesideIcon`), icon size `SizeSmallMedium` 22 (`gwenview/app/sidebar.cpp:193,200`); group title font = system font +1pt (`sidebar.cpp:94-96`); group button icon `Small` (16) (`sidebar.cpp:133,140`); layout margins 0 (`sidebar.cpp:102,125-126`); right margin reduced by PM_SplitterWidth so content aligns with splitter (`sidebar.cpp:161-163`).
- Sidebar pages: Folders (`folder`), Information (`documentinfo`), Operations (`document-edit`) (`mainwindow.cpp:643,649,688`).
- Browse page: margins 0 (`gwenview/app/browsemainpage.cpp:90`); status container margin = PM_ToolBarItemMargin + PM_ToolBarFrameWidth, spacing PM_ToolBarItemSpacing (`:92-94`); URL navigator uses PM_Layout{Left,Top,Right,Bottom}Margin (`:109-112`); document-count label side margins 15 (`:131-134`); thumbnail size slider in the status area (`:127`).
- Status bar: shown per mode (browse / view / fullscreen / spotlight) with per-mode config bools (`mainwindow.cpp:876-890`); F3 toggles (`:503`). Start page thumbnails 128 wide (`gwenview/app/startmainpage.cpp:111`). Fullscreen toolbars use `SizeMedium` (32) icons (`browsemainpage.cpp:228,233`).

## 3. Typography
- Only override: sidebar group titles +1pt (`sidebar.cpp:94-96`). Everything else system font; Start page section headings ("Recent Folders", "Recent Files", "Places", "Tags") are plain labels in the .ui (`gwenview/app/startmainpage.ui:66,92,143,154`).

## 4. Icons (verified in reference/icons-breeze.txt; all present)
- Browse `view-list-icons`, View `view-preview` (`mainwindow.cpp:405,412`); sidebar toggle `view-sidetree` (`:480`); operations `edit-image` falling back to `document-edit` (`:488`); share `document-share` (`:522`).
- Nav: `go-previous`/`go-next` (RTL: `go-next-symbolic-rtl`), `go-first-view`, `go-last-view`, `go-home` (start page) (`:439-473`). Spotlight `image-navigator-symbolic` (`:435`); leave fullscreen `view-restore` (`:429`); slideshow `media-playback-start`/`-pause` (`:1855-1858`); rating menu `rating-unrated` (`:1104`); undo/redo `edit-undo`/`edit-redo` (`:607-615`); warning `dialog-warning` (`savebar.cpp:53`).

## 5. Menus & dialogs
- Top-level order: File, View, Edit, Go, Settings (`gwenviewui.rc:6,20,47,77,87`) plus implicit Help.
- View: browse, view | spotlight mode | fullscreen | slideshow | actual size, zoom to fit, zoom in/out, birdeye | 4 background colour modes (auto/light/neutral/dark) | sort_by, thumbnail_details, show hidden | toggle_sidebar (`gwenviewui.rc:20-46`).
- Edit: undo/redo | cut/copy/paste | tags, Rating submenu (0-5) | rotate left/right, mirror, flip | resize, crop, brightness_contrast_gamma, red_eye_reduction, annotate (`:47-76`).
- Dialogs: unsaved changes uses `warningTwoActionsCancel` with "Save All Changes" (`document-save-all`) / "Discard Changes" (`delete`) (`mainwindow.cpp:1870-1874`).

## 6. Empty states / feedback
- Start page text: "History has been disabled." when recents off (`startmainpage.ui:49`); tag page message (`:172`). Not a Kirigami PlaceholderMessage.
- KMessageWidget shared message: Error / Positive types (`mainwindow.cpp:532,539`); SaveBar warning "You have modified many images..." (`savebar.cpp:52-56`). Disabled prev/next shortcuts show "first/last document reached" via monitor (`mainwindow.cpp:443,451`).

## 7. Shortcuts (non-standard)
- Esc return to browse (`mainwindow.cpp:406`); F11 fullscreen (`:423`); Home/End first/last image (`:458,465`); F4 sidebar (`:481`); F3 status bar (`:503`); Ctrl+L edit location (`:398`). Rest KStandardAction/KStandardShortcut.

## 8. Settings layout
- `KPageDialog` with `KPageDialog::List` face; pages General, Image View, Advanced (`gwenview/app/configdialog.cpp:47,69,122,133`). No icons passed to addPage here (unverified for page headers).

## 9. Conventions
- One window, three modes sharing one toolbar; sidebar text+icon tabs; per-mode status bar visibility; fullscreen swaps in dedicated overlay toolbars.

## HIG vs practice
- Menu bar plus hamburger both present with a toolbar mixing mode switches (browse/view) as buttons (`gwenviewui.rc:96-97`) - not a standard HIG pattern.
- Settings uses classic list-face KPageDialog instead of a sidebar KCM (`configdialog.cpp:47`).
- Sidebar group title is a hard-coded +1pt font (`sidebar.cpp:94-96`) rather than a heading style.
- Empty-state text is inline label, no placeholder pattern (`startmainpage.ui:49`).
