# Core app: Okular

> App ID: org.kde.okular (`okular/shell/org.kde.okular.desktop`). Lane: Widgets / KXmlGui (shell = KParts host, UI lives in `part/`).
> Source: https://invent.kde.org/graphics/okular.git @ 518e5cc. Date: 2026-12-14.

## 1. Window
- Default size: 60% of primary screen available size, floored at 1000x700 (`okular/shell/shell.cpp:827-833`, via `sizeHint()`). Minimum 10x10 on the shell (`shell.cpp:122`).
- Setup: `setupGUI(Keys | ToolBar | Save)` (`shell.cpp:266`); toolbar/window state autosaved. Tabs are document-mode and closable (`shell.cpp:229,232`).
- Main toolbar order (`okular/part/part.rc:104-119`): show_leftpanel | zoom_in, zoom_out, zoom_to (combo), render_mode | Spacer | page_number (minibar) | Spacer | mouse_drag, mouse_selecttools, annotation_favorites | hamburger_menu. Zoom in/out and sidebar toggle have priority 0 (`part.rc:121-123`) so they stay visible when narrow.
- Extra toolbars, hidden by default: annotationToolBar (icononly, own row, `part.rc:125`) and quickAnnotationToolBar (right edge, iconSize 32, `part.rc:149`).
- Hamburger menu exists only in NativeShellMode via `KStandardAction::hamburgerMenu` bound to the menubar (`part/part.cpp:934-937`); menubar remains togglable (`shell.cpp:790-823`). Hamburger content is a curated copy of menus ("View" submenu icon `page-2sides`, "Speak" `text-speak`, `part.cpp:3425,3442`).

## 2. Layout
- Structure: left dock `m_sidebar` (`shell.cpp:~255`, default width 200 via `resizeDocks({m_sidebar},{200},Horizontal)`, `shell.cpp:269`) wrapping the Part. Inside Part: icon-only tab strip + panel on the left, "right container" with message widgets, PageView, FindBar, bottom bar (`part.cpp:424-512`).
- Sidebar panel min width 90, max 600 (`okular/part/sidebar.cpp:66-67`); margins 0 (`sidebar.cpp:53-54,69`). Tabs are icon-only, icon size 22 (= smallMedium) with tooltip = name (`sidebar.cpp:92-97`).
- Right container margins 0 / spacing 0 (`part.cpp:426-427`); bottom bar margins 0 / spacing 0 with expanding spacer pushing the MiniBar right (`part.cpp:507-509`). Thumbnail box spacing 6 (`part.cpp:399`). FindBar margins 2,2,2,2 (`part/findbar.cpp:30`). MiniBar buttons are `KIconLoader::SizeSmallMedium` (22) square (`part/minibar.cpp:172`).
- Status bar: none in the shell (no `statusBar` use in `shell.cpp`); page size label + page minibar sit in the bottom bar instead (`part.cpp:505-512`).

## 3. Typography
- Welcome screen title "Welcome to Okular": 12pt bold, fixed in the .ui (`okular/shell/welcomescreen.ui:145-153`). No other font overrides found in shell; document UI uses the system font. Grid margins/spacings in welcome screen are .ui literals (`welcomescreen.ui:20-30`, rows stretch 3,5,0,3 / cols 1,4,1).

## 4. Icons (all verified in reference/icons-breeze.txt unless flagged)
- Sidebar tabs: view-preview (Thumbnails), format-justify-left (Contents; RTL: format-justify-right), draw-freehand (Annotations), bookmarks, format-list-unordered (Layers), application-pkcs7-signature (Signatures) (`part.cpp:406,412,416,2323,2343,2352`).
- Sidebar toggle: `sidebar-expand-left` falling back to `view-sidetree` (`part.cpp:865-866`).
- Other: view-presentation, document-open-folder, document-export, document-share, document-import, mail-attachment, document-properties, view-refresh, edit-rename, bookmark-new, go-up-search/go-down-search (bookmark nav), zoom-fit-best, dialog-warning (`part.cpp:747,777,891-944,3227,3230`).
- NOT in catalog (fallback-only): `emblem-synchronizing` (falls back to view-refresh, `part.cpp:3221`). `bookmark-remove`/`edit-delete-bookmark` use a fallback chain (`part.cpp:2301`) - `bookmark-remove` is not checked here.
- Welcome screen: document-open, edit-clear-history, window-close, document-open-folder, edit-copy (`welcomescreen.ui:235,395,466`; `welcomescreen.cpp:65,78,90`).

## 5. Menus & dialogs
- Top-level menu order: File, Edit, View, Go, Bookmarks, Tools, Settings, Help (`part.rc:5-102`; shell adds Merge between Settings and Help, `shell.rc:14-19`).
- File: get_new_stuff, import_ps | save, save_as, reload | print, print_preview, open_containing_folder, properties, embedded_files, export_as, share (`part.rc:6-17`).
- View: presentation | zoom_out, zoom_in, actual_size, fit_to_width, fit_to_page, auto_fit | render_mode | Orientation submenu | trim_mode | toggle_forms (`part.rc:35-53`).
- Tools: mouse_drag, zoom, select, textselect, tableselect, magnifier | toggle_annotate | add_digital_signature | speak_* (`part.rc:76-91`).
- Settings: colorscheme_menu, show_leftpanel, show_bottombar, configure_generators, configure (`part.rc:94-98`).
- Dialogs: KMessageBox error/warning for open failures, `warningTwoActionsCancel` Save / Discard on close (`part.cpp:1140,1901`); reload/close warns with "Continue Reloading"/"Continue Closing" (`part.cpp:1876-1893`).

## 6. Empty states / feedback
- Welcome screen (no document) with recent-items list and "Hide welcome screen" button (`welcomescreen.ui:153,460`); not a Kirigami PlaceholderMessage. Sidebar hidden when welcome screen shown (`shell.cpp:~252`).
- KMessageWidget, Position::Header, Information type for embedded files / forms; Warning + `dialog-warning` for XFA (`part.cpp:441-445,1595-1600`). Bookmarks empty menu entry text "No Bookmarks" (`part.cpp:3930`).

## 7. Shortcuts (non-standard)
- F7 sidebar (`part.cpp:868`); Ctrl+Shift+P presentation (`:925`); Alt+Return properties (`:748`); Ctrl+Shift+C copy without line breaks (`:842`); B black screen (`:949`); Ctrl+Shift+T undo close tab (`shell.cpp:616`); viewer-mode: Ctrl+Alt+G goto page, Ctrl+Alt+B add bookmark (`part.cpp:803-809`). Rest KStandardAction.

## 8. Settings layout
- `KConfigDialog` with list pages, order: General (icon `okular`), Accessibility (`preferences-desktop-accessibility`), Performance (`preferences-system-performance`), Presentation (`view-presentation`), Annotations (`draw-freehand`), Editor (`accessories-text-editor`), Debug (`system-run`, untranslated) (`okular/part/preferencesdialog.cpp:41-63`). Each page has a subtitle header string ("General Options", etc.).

## 9. Conventions
- Icon-only sidebar tab strip + tooltips; one hamburger replacing menubar; priority-0 actions to survive toolbar overflow; page number as a toolbar widget between Spacers (centered).

## HIG vs practice
- Settings pages use title-case subtitles and a list face, not a sidebar-with-categories KCM (`preferencesdialog.cpp:41-43`).
- Sidebar uses tab-strip with icon-only buttons rather than text labels (`sidebar.cpp:92-97`).
- Welcome screen is a custom widget with bold 12pt hard-coded font rather than a placeholder message (`welcomescreen.ui:145-153`).
- Debug page strings are untranslated hard-coded literals (`preferencesdialog.cpp:63`).
