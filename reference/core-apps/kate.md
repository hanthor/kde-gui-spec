# Core app: Kate

> App ID: org.kde.kate (shares `apps/lib` with KWrite). Lane: Widgets / KXmlGui (KXmlGuiWindow subclass with own MDI + KTextEditor).
> Source: https://invent.kde.org/utilities/kate @ cb2f341 (clone dir `kate/`). Date: 2026-12-14.

## 1. Window
- Default size: `sizeHint()` = max(800x600, minimumSizeHint, 60% of screen available size), bounded to the screen: `kate/apps/lib/katemainwindow.cpp:296-300`. No explicit minimum set (minimum comes from layouts; sidebar toolviews report 160x160: `kate/apps/lib/katemdi.cpp:307-310`).
- Chrome toggles stored under config group "General": Show Status Bar, Show Tab Bar, Show Url Nav Bar, Show Menu Bar: `kate/apps/lib/katemainwindow.cpp:975-981`.
- Menu bar can be hidden (`KATE_ALLOW_MENU_BAR_HIDE`); hamburger via KHamburgerMenu in its OWN toolbar `hamburgerBar` (spacer + `hamburger_menu`), so the menu button never overflows (min width forced): `kate/apps/lib/data/kateui.rc:152-155`, `kate/apps/lib/katemainwindow.cpp:391-399,1010-1033`. Hiding menubar when toolbar is hidden shows an info dialog "This will hide the menu bar completely. You can show it again by typing %1.": `:992-1001`.
- Main toolbar: file_new, file_open | file ops | print | edit ops | find ops | zoom ops (groups merged from KTextEditor/plugins): `kate/apps/lib/data/kateui.rc:141-152`.
- Config dialog sized 1.3x its sizeHint, bounded to 90% of screen: `kate/apps/lib/katemainwindow.cpp:1253-1255`.

## 2. Layout
- Custom MDI (not QDockWidget): top-level VBox(0 margin, 0 spacing) -> HBox: left sidebar | VBox(central + bottom sidebar) | right sidebar; 1 px separator (`setFixedHeight(1)`): `kate/apps/lib/katemdi.cpp:1592-1632`.
- Sidebars are KMultiTabBar button strips; left/right default icon size 32 (`"Icon size for left and right sidebar buttons", 32`), text beside icon off by default: `kate/apps/lib/katemdi.cpp:661-668`, option UI `kate/apps/lib/kateconfigdialog.cpp:223-228`. Toolview minimum 160x160: `katemdi.cpp:307-310`, `:954`.
- Tool views: Filesystem (`document-open-folder`, plugin filebrowser), Terminal (`dialog-scripts`), Output (`output_win`, bottom): `kate/addons/filebrowser/katefilebrowserplugin.cpp:62-66`, `kate/addons/konsole/kateconsole.cpp:119-123`, `kate/apps/lib/katemainwindow.cpp:420-424`.
- Editor area = KateViewManager of KateViewSpaces (nested splitters, 0 margin/0 spacing): `kate/apps/lib/kateviewspace.cpp:66-67`; each viewspace has a KateTabBar (document mode, movable, closable by default, not expanding by default): `kate/apps/lib/katetabbar.cpp:39,48,123-124`, a URL bar (kateurlbar) and back/forward history buttons (`arrow-left`/`arrow-right`), split button (`view-split-left-right`), scroll-sync (`link`): `kateviewspace.cpp:74-146`.
- Per-viewspace status bar items (right-click menu "Status Bar Items"): cursor pos, char count, insert mode, select mode, encoding, doc name: `kate/apps/lib/data/kateui.rc:178-187`.

## 3. Typography
- Editor chrome uses system font. Welcome page: title = base+6pt Bold; section headings ("Recent Documents and Projects", "Saved Sessions", "Help") = base+2pt (normal weight); placeholder text = base x1.3 at 50% opacity, centered, margin 20: `kate/apps/lib/welcomeview/welcomeview.cpp:332-350,34-44`.

## 4. Icons (verified against icons-breeze.txt; all ok)
- Actions: `quickopen` (Quick Open), `document-save-all`, `document-save`, `document-save-as`, `edit-copy-path`, `edit-copy`, `document-open-folder`, `edit-rename`, `edit-delete`, `dialog-object-properties`, `document-close`, `window-new`, `document-new`, `document-swap`, `document-multiple`, `view-choose`, `pin`/`window-unpin`: `kate/apps/lib/katemainwindow.cpp:383,450,651,657,462,471,481,490,499,508,529,562,625,631,636,642,665`, `kate/apps/lib/kateviewspace.cpp:1294-1296`.
- Split/view: `view-split-left-right`, `view-split-top-bottom`, `view-close`, `view-fullscreen`, `go-next-view`, `go-previous-view`, `tab-detach`: `kate/apps/lib/kateviewmanager.cpp:151-223,323`.
- Config pages: `preferences-system-windows-behavior`, `application-menu`, `view-history`, `preferences-plugin`, `preferences-desktop-locale`; dialog window icon `configure`: `kate/apps/lib/kateconfigdialog.cpp:66,124,445,550,631,651`.
- Welcome view: `edit-clear-all` on "Clear Recent Files": `kate/apps/lib/welcomeview/welcomeview.ui:245`.

## 5. Menus & dialogs
- Menubar order: File, Edit, Selection (appended before View), Go, View, (plugins merge), Tools, Sessions, Settings, Help: `kate/apps/lib/data/kateui.rc:4-139`. KTextEditor adds Bookmarks etc. via merge.
- File: New, New Window(view_new_view), | Open, Open Recent, Open With | Save (group) , Save All | Revert/Reload All | Close, Close Other, Close All, Close Orphaned, Close Window | File Actions submenu (Rename, Delete, Compare, Copy Path/Name, Open Containing Folder, Properties) | Quit: `:5-43`.
- Go: Quick Open | tab switchers | goto | Next/Prev tab | History back/forward: `:58-73`. View: Split View submenu (nav, split V/H, move doc, close, hide others, sync scroll, move) then tool views and windows: `:74-108`.
- Settings menu: Style, Color Scheme, Show Tab Bar, Show Full Path, Show URL Nav Bar (+standard Configure items merged): `:132-139`. Help menu holds only "Welcome page" before standard items: `:140-143`.
- Tab context menu: pin/unpin etc.: `kate/apps/lib/kateviewspace.cpp:1286-1300`. Context menus of editor are user-editable (Settings -> Context Menus): `kateconfigdialog.cpp:442-460`.
- Config dialog: KPageDialog, FaceType FlatList for Kate (small icons, many pages) / List for KWrite, buttons Ok|Apply|Cancel|Help: `kate/apps/lib/kateconfigdialog.cpp:64-72`. Pages use `addScrollablePage` with a separate header string ("Behavior" -> "Behavior Options"): `:121-124`.
- Modified-on-disk uses a modal list dialog (optional): `kateconfigdialog.cpp:194-197`.

## 6. Empty states / feedback
- Welcome view (QScrollArea; shown for empty window, toggle "Show welcome page for new window"): title "Welcome to %1"; buttons New File, Open File..., Open Folder... (all equal width = widest sizeHint), New Session, Manage Sessions... (Kate only); lists "Recent Documents and Projects", "Saved Sessions", "Help" links (Visit homepage, Get involved, Read handbook): `kate/apps/lib/welcomeview/welcomeview.cpp:57-64,306-330`, `welcomeview.ui:177-306`.
- Placeholders: "No recent documents or projects", "No saved sessions": `welcomeview.cpp:64,118`. Header hides when height too small, help column hides when width too small (responsive): `:360-385`.
- Status/messages: output toolview with configurable "switch to output view upon message type" (Never/Error/Warning/Info/Log): `kateconfigdialog.cpp:170-175`.

## 7. Shortcuts (non-standard)
- Ctrl+Alt+O Quick Open (`katemainwindow.cpp:385`); Ctrl+L Save All (`:452`); Ctrl+Shift+W close window (`:551`); Ctrl+Shift+N new window (`:564`); F11 fullscreen (`:573`); Alt+1..9/0 switch tab (`:374-376`); Ctrl+1 / Ctrl+Shift+1 history back/forward (`:683,692`); F8 / Shift+F8 next/prev view (`kateviewmanager.cpp:216,224`); Ctrl+Shift+L / T split vertical/horizontal (`:153,161`); Ctrl+Shift+R close view (`:187`); Ctrl+Shift+. (`:288`).

## 8. Settings layout
- Page order (Kate): Behavior, (editor pages from KTextEditor), Context Menus, Session, Plugins, User Feedback, then plugin config pages: `kate/apps/lib/kateconfigdialog.cpp:121,442,547,628,648,671,682`. Behavior page groups (QGroupBox): PATH, Behavior, Sidebars, Tabs, Mouse: `:130-347`.
- Many checkboxes with tooltips rather than descriptions below controls: `:157-311`.

## 9. Distinctive conventions
- Everything is a tool view in sidebars (plugins register via `createToolView(plugin,id,pos,icon,text)`); sidebar tabs are user-draggable between 4 positions: `kate/apps/lib/katemainwindow.cpp:1733-1737`, `katemdi.cpp:1397`.
- Heavy use of KXmlGui merge groups so plugins insert into menus/toolbar (`DefineGroup` throughout `kateui.rc`).

## HIG vs practice
- Settings uses QGroupBox sections and checkbox tooltips with 5+ nested groups; HIG prefers flatter forms: `kate/apps/lib/kateconfigdialog.cpp:130-347`.
- Own MDI sidebars with 32 px icons by default rather than standard docks/tool areas: `kate/apps/lib/katemdi.cpp:668`.
- Welcome page hand-builds placeholder (QLabel 1.3x, opacity 0.5) rather than a shared placeholder component: `kate/apps/lib/welcomeview/welcomeview.cpp:34-44`.
- Menu bar visible by default with optional hamburger (opposite of Dolphin's hidden-by-default): `kate/apps/lib/katemainwindow.cpp:391-399` (default value unverified).
