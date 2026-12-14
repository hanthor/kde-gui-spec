# Core app: Spectacle

> App ID: org.kde.spectacle (desktop Icon=spectacle, `spectacle/desktop/org.kde.spectacle.desktop.cmake:215`). Lane: Qt Quick (QQuickView windows) + Kirigami/QQC2, with QMenu/KConfigDialog (Widgets) for menus and settings.
> Source: https://invent.kde.org/graphics/spectacle @ e9b0673 (clone `spectacle`). Extracted 2026-12-14.

## 1. Window
- Three QML "pages" hosted in a `QQuickView` (`setResizeMode(SizeRootObjectToView)`, `spectacle/src/Gui/ViewerWindow.cpp:63`): `DialogPage.qml` (mode Dialog, pre-capture), `ViewerPage.qml` (mode Viewer, after capture), plus fullscreen `CaptureOverlay.qml` for region selection (`ViewerWindow.cpp:95-135`).
- Dialog mode: window is FIXED size = root implicitSize (min == max, tracks implicit size changes) (`ViewerWindow.cpp:107-120`); background role QPalette::Window (`:98`).
- Viewer mode: min size = page `minimumWidth/Height` (`ViewerWindow.cpp:130-132`), where minimumWidth = max(header implicit, annotations bar + separator + footer, 480) and minimumHeight = header + max(annotations bar, footer) (`spectacle/src/Gui/ViewerPage.qml:23-28`). Background role QPalette::Base (`ViewerWindow.cpp:122`). Window size saved/restored with `KWindowConfig` (`ViewerWindow.cpp:70,217`).
- No menubar, no hamburger: menus are drop-down buttons in the toolbar (see section 5). No status bar; footer is a ToolBar (zoom) (`ViewerPage.qml:151-190` region).
- Dialog window can be dragged from anywhere (DragHandler -> `startSystemMove`) (`spectacle/src/Gui/DialogPage.qml:30-42`).

## 2. Layout
- Viewer: `QQC.ToolBar` header with `ButtonGrid` (spacing `Kirigami.Units.mediumSpacing` = 6, `spectacle/src/Gui/ButtonGrid.qml:20`); content = image view (ScreenshotView) or RecordingView; left `Pane` annotations toolbar (vertical, `flow: Grid.TopToBottom`, icon-only, hidden until Edit; paddings copied from header, `ViewerPage.qml:80-96`) separated by `Kirigami.Separator`; bottom footer ToolBar with `RowLayout` spacing mediumSpacing (6) and a "Zoom:" spinbox (`ViewerPage.qml:~150-215`); InlineMessageList overlays top of content (`ViewerPage.qml:70-77`).
- Footer toolbar height = `QmlUtils.iconTextButtonHeight` (height of an icon+text button, `spectacle/src/Gui/QmlUtils.qml:25`; `ViewerPage.qml:~160`).
- Dialog page: padding `mediumSpacing * 4` = 24 (`DialogPage.qml:26`). Two-column GridLayout (rows 2, flow TopToBottom): rowSpacing mediumSpacing (6), columnSpacing mediumSpacing*4 (24) (`DialogPage.qml:70-72,112-113`). A `Kirigami.NavigationTabBar` switches "Screenshot" / "Recording" tabs (`DialogPage.qml:~160-171`). "Configure Spectacle..." (Button, icon configure) and a Help menu ToolButton sit in a Row, spacing 6 (`DialogPage.qml:48-66`).
- Capture overlay: floating toolbar radius `mediumSpacing/2` = 3, padding and spacing mediumSpacing (6) (`spectacle/src/Gui/FloatingToolBar.qml:12,24-25`, `FloatingBackground.qml:9`); magnifier/popups offset by `Kirigami.Units.gridUnit` (18) from cursor (`CaptureOverlay.qml:382,443`); animation `veryLongDuration` (`:66`), `longDuration` elsewhere.
- Dialog layout cites fixed content: no sidebars/splitters (checked; none in Gui/).

## 3. Typography
- Section headings use `Kirigami.Heading` level 3 with negative top/bottom padding by font descent so text aligns tightly (`spectacle/src/Gui/CaptureOptions.qml:8-40`, headings "Take a new screenshot", "Screenshot Settings"). DialogPage uses group titles "Take a Screenshot:" and "Make a Recording:" with sub-title "Options" (`DialogPage.qml:80,95,121,136`) -- trailing colons on group titles.
- Everything else default QQC2 font; no dimmed/bold overrides found in the files read (not exhaustively checked).

## 4. Icons (checked against icons-breeze.txt; all present)
- Header actions: document-save (Save, `SaveAction.qml:12`), document-save-as (`SaveAsAction.qml:8`), edit-copy (`CopyImageAction.qml:12`), document-scan (Extract Text, `OcrAction.qml:14`), edit-copy-path (Copy Location, video, `CopyLocationAction.qml:8`), document-share (Export, `ExportMenuButton.qml:12`), edit-image (Edit..., `EditAction.qml:10`), camera-photo (New Screenshot, `ScreenshotModeMenuButton.qml:10`), camera-video (New Recording, `RecordingModeMenuButton.qml:12`), configure (Options, `OptionsMenuButton.qml:9`).
- Overlay: dialog-ok Accept, dialog-cancel Cancel, media-record Record (`AcceptAction.qml:8`, `CancelAction.qml:8`, `RecordAction.qml:10`); New button toggles list-add / dialog-cancel (`NewScreenshotToolButton.qml:24`).
- Undo/redo edit-undo, edit-redo (`UndoRedoGroup.qml:32,43`).
- Annotation tools in order: transform-browse (None), transform-crop, edit-select, draw-freehand, draw-highlight, draw-line, draw-arrow, draw-rectangle, draw-ellipse, pixelate, blur, draw-text, draw-number (`AnnotationsToolBarContents.qml:109-211`).
- Menus: document-share, document-open-folder, help-contents (`ExportMenu.cpp:45-46`, `HelpMenu.cpp:41`). Settings pages: spectacle, image-x-generic, video-x-generic, preferences-desktop-keyboard (`spectacle/src/Gui/SettingsDialog/SettingsDialog.cpp:37-40`).

## 5. Menus & dialogs
- Header order: [Undo/Redo when annotating] Save, Save As..., Copy, Extract Text (if OCR), [Copy Location in video mode], Export (menu), Edit..., ToolSeparator, New Screenshot (mode menu), New Recording (mode menu), Options (menu) (`ViewerPage.qml:36-76`). Save/Copy/Edit icon-only; Save As shows text beside icon only in video mode (`ViewerPage.qml:~52`).
- Options menu: section "Screenshot Settings" (Include mouse pointer, Include window titlebar and borders, Include window shadow, Quit after manual Save or Copy, Capture On Click, Delay spinbox "No Delay" special value), section "Recording Settings" (mouse pointer, Record system audio, Record microphone), then KStandardActions::preferences and Help submenu (`spectacle/src/Gui/OptionsMenu.cpp:38-152`). Options are checkable actions with tooltips (`:41-68`); sections via `addSection`.
- Export menu: Open Default Screenshots Folder, Print (KStandardActions), "Open With" service entries, "Other Application...", Share (Purpose submenu), Extract Text by Language submenu (`ExportMenu.cpp:44-166,258`).
- Capture mode menus: "Screenshot Modes", "Recording Modes" list models; labels Rectangular Region, All Screens (Scaled to same size), Current Screen, Active Window, Select Window / Window Under Cursor, All Screens, Full Screen (`spectacle/src/CaptureModeModel.cpp:162-176`; `ScreenshotModeMenu.cpp:17`).
- Help menu reuses KHelpMenu actions (`HelpMenu.cpp:40-42`). No modal confirm dialogs found in Gui/; Print uses a print dialog (`ExportMenu.cpp:49`).

## 6. Empty states / feedback
- Feedback is `Kirigami.InlineMessage` delegates fed by `InlineMessageModel` (`spectacle/src/Gui/InlineMessageList.qml:73`), with action buttons "Open Containing Folder", "Copy to Clipboard", and "Close" (`:147,157,167`); errors from ExportManager (e.g. "Cannot save screenshot. Error while opening file.", `spectacle/src/ExportManager.cpp:535`). Transitions use `longDuration` OutCubic (`InlineMessageList.qml:20-70`).
- Crop tool hint text: "Click and drag to make a selection. Double click ... Right click to clear..." (`ScreenshotView.qml:196`). Recording shows "Recording:\n%1" elapsed time (`RecordingView.qml:90`).
- Unsupported features: disabled button with tooltip "This feature is not supported on the current platform" (`RecordingModeMenuButton.qml:19`, `DialogPage.qml:171`). OCR missing: menu items "OCR engine is not available." / "Please install Tesseract OCR." (`ExportMenu.cpp:294-313`).
- No Kirigami.PlaceholderMessage used (grep of Gui/: not present).

## 7. Shortcuts
- Local: StandardKey.ZoomIn/ZoomOut/Preferences (`ViewerPage.qml:222-233`), Undo/Redo in annotation editor (`AnnotationEditor.qml:44,49`).
- Global (KGlobalAccel via desktop file `X-KDE-Shortcuts`): Print / Meta+Shift+S launch; Shift+Print current monitor?; Meta+Print active window?; Meta+Shift+Print rectangular?; Meta+Ctrl+Print window under cursor? (`org.kde.spectacle.desktop.cmake:222,282,402,462,521`; mapping to action names unverified). Recording: Meta+Shift+R/Meta+R, Meta+Alt+R, Meta+Ctrl+R (`:570,619,668`). Action names "Capture Entire Desktop", "Capture Active Window", "Start/Stop Screen Recording" etc. (`spectacle/src/ShortcutActions.cpp:38-94`).

## 8. Settings layout
- `KConfigDialog`, `setFaceType(KPageDialog::List)`; pages in order: General, Image Saving, Video Saving, Shortcuts (`SettingsDialog.cpp:36-40`). Forms are .ui files (`GeneralOptions.ui`, `ImageSaveOptions.ui`, `VideoSaveOptions.ui`) - Widgets, not FormCard.

## 9. Distinctive conventions
- Icon-only primary buttons with tooltips, text only where ambiguous; menu-button pattern (`ToolButton` with menu) instead of menubar/hamburger.
- All spacing uses `Kirigami.Units.mediumSpacing` multiples (6, 24); no literal pixel margins in the files read.
- Dialog window sized exactly to content (min == max); viewer has computed minimum from toolbar widths with 480 floor.
- Floating overlay toolbars with 3px radius and 6px padding.

## HIG vs practice
- Menubar/hamburger absent, replaced by three toolbar menu buttons (`ViewerPage.qml:68-76`); HIG hamburger guidance not followed (see reference/hig/layout-and-navigation.md; not re-verified).
- Mixed toolkit: QML pages with QMenu popups and a Widgets KConfigDialog for preferences (`OptionsMenu.cpp`, `SettingsDialog.cpp:36`) rather than a Kirigami settings page.
- Fixed-size dialog window (`ViewerWindow.cpp:107-109`) - non-resizable, unlike HIG default for resizable windows.
- Negative paddings (descent compensation) on headings (`CaptureOptions.qml:14-36`) to hand-tune alignment.
- Group titles end in colons ("Take a Screenshot:") (`DialogPage.qml:80,121`) while other headings (`Screenshot Settings`) do not.
