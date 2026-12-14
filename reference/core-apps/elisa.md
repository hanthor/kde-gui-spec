# Core app: Elisa

> App ID: `org.kde.elisa` (elisa/org.kde.elisa.appdata.xml). Lane: Kirigami/QML (`Kirigami.ApplicationWindow`, elisa/src/qml/ElisaMainWindow.qml:23), with a C++ backend.
> Source: https://invent.kde.org/multimedia/elisa @ `f4f0b28` (clone `elisa/`). Date: 2026-12-14.
> Paths are relative to the clone root and prefixed `elisa/`.

## 1. Window
- Default size is 50 x 36 gridUnit, i.e. 900 x 648 px at gridUnit 18 (elisa/src/qml/ElisaMainWindow.qml:246-247).
- Minimum width is 34 gridUnit on desktop and 17 on mobile (elisa/src/qml/ElisaMainWindow.qml:209). Minimum height is 17 gridUnit (ElisaMainWindow.qml:210). Persisted settings handle the rest.
- Wide-screen threshold is 44 gridUnit (elisa/src/qml/Theme.qml:41, used at ElisaMainWindow.qml:257). Below it the layout adapts: the playlist moves to a drawer and the app menu toggles it.
- No menubar. The header bar is a custom media player strip on top of a background image (`HeaderBar`, ElisaMainWindow.qml:503-527). Its minimum height equals the player control toolbar; its maximum is `0.2*window height + toolbar` unless the party mode (maximized header) is active (ElisaMainWindow.qml:507-508).
- Hamburger: a button with `open-menu-symbolic` at the end of the player control opens `ApplicationMenu` (elisa/src/qml/MediaPlayerControl.qml:307, elisa/src/qml/ApplicationMenu.qml).
- Native global menu and tray menu exist as options (elisa/src/qml/NativeGlobalMenu.qml, NativeTrayMenu.qml).

## 2. Layout
- Main window is a vertical stack, spacing 0: header bar (player), then content view, then footer (ElisaMainWindow.qml:499-613).
- `ContentView` is a `SplitView` (elisa/src/qml/ContentView.qml:15): view selector sidebar | browsing views | playlist.
  - Sidebar `ViewSelector`: preferred width 12 gridUnit (`wideWidth`, elisa/src/qml/ViewSelector.qml:22). It collapses to an icons-only minimum of `iconsOnlyWidth = iconSizes.smallMedium + 2*largeSpacing` (22 + 16 = 38 px) plus the scrollbar when visible (ViewSelector.qml:23-24,36). Section header labels fade out when the width is at most the icons-only maximum (ViewSelector.qml:93).
  - Main content: `SplitView.minimumWidth = Theme.contentViewMinimumSize = 2*gridDelegateSize + scrollBar.width` (ContentView.qml:184, Theme.qml:36).
  - Playlist pane: minimum width 10 gridUnit when shown (ContentView.qml:284). It is shown or hidden by animating the preferred width (ContentView.qml:261-301). Toggled with F9.
- Theme tokens: `coverImageSize` 10 gridUnit, `gridDelegateSize` 9 gridUnit, `volumeSliderWidth` 5 gridUnit, `coverArtSize` 2 gridUnit, `listDelegateButtonHeight` iconSizes.medium (elisa/src/qml/Theme.qml:24-47). Metadata dialog 33 x 27 gridUnit (Theme.qml:26-27).
- Spacing: toolbars use `Kirigami.Units.smallSpacing` (elisa/src/qml/NavigationActionBar.qml:252,259,374,435). The header and player control use 0 and rely on button padding (HeaderBar.qml:214,300; MediaPlayerControl.qml:81,138). Grid delegate inner spacing is 0-2 (GridBrowserDelegate.qml:116,145).
- Footer is a `ToolBar` (position Footer) that only grows to show the track import progress. Its height is 0 when idle and the animation uses `longDuration` (elisa/src/qml/FooterBar.qml:15-54).
- Header bar uses `mediaPlayerControlOpacity = 0.6` over the background image, and a fixed light foreground `#eff0f1` because the image is always dark (Theme.qml:29,52).
- Content margins in the playing view: left margin `contentZone.width*0.15` normally, `4*largeSpacing` otherwise (HeaderBar.qml:321).

## 3. Typography
- Now playing track title: `Kirigami.Heading level 1`, bold. Artist and album: `level 3` (elisa/src/qml/HeaderBar.qml:435-436,476,516).
- Navigation bar title: `level 4` when an author label is shown, else `level 1` (elisa/src/qml/NavigationActionBar.qml:304).
- Grid delegate title: `level 4` on desktop, `level 6` on mobile (elisa/src/qml/GridBrowserDelegate.qml:151).
- Secondary text (artist or subtitle) uses `opacity 0.75` (`Theme.subtitleOpacity`, Theme.qml:54; used at GridBrowserDelegate.qml:176, ListBrowserDelegate.qml:98, NavigationActionBar.qml:312).
- Playlist entries use `Heading.Type.Secondary` for secondary text (PlayListEntry.qml:253).
- Track number and duration use bold with tabular numbers (`tnum`) so widths stay stable (Theme.qml:66,72).

## 4. Icons
All names below were checked against icons-breeze.txt and exist unless flagged.
- Sidebar views: `view-media-album-cover`, `view-media-artist`, `view-media-genre` (elisa/src/models/viewsmodel.cpp:21-23); tracks use `view-media-track` (Theme.qml:22).
- Transport: `media-skip-backward`, `media-playback-start` / `media-playback-pause`, `media-skip-forward` (elisa/src/qml/MediaPlayerControl.qml:101,111,119).
- Volume: `audio-volume-muted` / `audio-volume-high` (MediaPlayerControl.qml:149). Expand/collapse the player: `draw-arrow-up` / `draw-arrow-down` (MediaPlayerControl.qml:93).
- Shuffle: `media-playlist-no-shuffle-symbolic`, `media-playlist-shuffle`, `media-random-albums-amarok` (MediaPlayerControl.qml:182-188). Repeat: `media-repeat-none` / `-single` / `-all` (MediaPlayerControl.qml:244-250).
- Toolbar: `view-sort`, `list-add`, `media-playlist-append-next`, `media-playback-start`, `view-media-artist`, `view-media-playlist`, `search`, `starred` (NavigationActionBar.qml:91-179,357,479). Back is `go-previous` / `go-next` for RTL (NavigationActionBar.qml:274).
- Player toggles: `view-media-playlist`, `view-media-lyrics`, `view-restore` (HeaderBar.qml:223,240,264).
- Hamburger menu items: `view-fullscreen` / `view-restore`, `view-media-playlist`, `view-refresh`, `edit-clear-all` (ApplicationMenu.qml:23,34,43,52).
- Default cover: `media-default-album`; folders `document-open-folder` (Theme.qml:18-22).
- The hamburger uses `open-menu-symbolic` (MediaPlayerControl.qml:307), not the HIG name `application-menu`. See HIG vs practice.

## 5. Menus & dialogs
- Hamburger menu "Application Menu" order (elisa/src/qml/ApplicationMenu.qml:15-80):
  1. Enter / Exit Full Screen
  2. Show / Hide Playlist
  3. separator
  4. Scan for New Music
  5. Reset Database and Re-Scan Everything
  6. separator
  7. Color Scheme submenu (checkable, exclusive, with preview images)
  8. Remaining items (KStandardActions: Configure shortcuts, Configure, Report Bug, About, Quit) were not read past line 80; unverified.
- Standard actions are built in C++ (elisa/src/elisaapplication.cpp:137-226): quit, reportBug, aboutApp, aboutKDE, preferences, keyBindings, back, find.
- Settings dialog is a `Window` with `flags: Qt.Dialog`, `ApplicationModal`, minimum size 36 x 32 gridUnit, and Esc closes it (elisa/src/qml/ConfigurationDialog.qml:22-38).
- Unsaved-changes dialog is titled "Warning" with an apply or discard choice (SettingsForm.qml:47-48).
- The About pages are pushed as dialog layers of 30 x 30 gridUnit (ElisaMainWindow.qml:50-64).
- Playlist header buttons: Show Current, Clear All, Save…, Open… (elisa/src/qml/MediaPlayListView.qml:146-177).

## 6. Empty states / feedback
- Empty playlist: `Kirigami.PlaceholderMessage` with icon `view-media-playlist`, text "Playlist is empty", and the explanation "Add some songs to get started. You can browse your music using the views on the left." (MediaPlayListView.qml:307-310). A second variant reads "Your playlist is empty." (MediaPlayListView.qml:391).
- Empty view: `PlaceholderMessage`, icon `edit-none`, text "No matches" when filtering, else "Nothing to display" (elisa/src/qml/AbstractDataView.qml:206-209). Width is the parent width minus `4*largeSpacing` (AbstractDataView.qml:200).
- Playlist load failure uses an `InlineMessage` with an "Edit Playlist File" action (MediaPlayListView.qml:203-209).
- Passive notifications (7000 ms) with action buttons: "Loading failed" (Retry), "Playlist cleared" (Undo), "Saving failed" (Retry) (ElisaMainWindow.qml:31,35,342). Others are plain status messages (ElisaMainWindow.qml:42,190).
- Settings feedback: `showPassiveNotification` "Started scanning for music" and "Database has been reset" (SettingsForm.qml:224-235).

## 7. Shortcuts
- F9 toggles the playlist (elisa/src/elisaapplication.cpp:179).
- Space is play/pause. Ctrl+Right and Ctrl+Left are next and previous track. Shift+Right and Shift+Left seek and scrub by 10 s. F11 is party mode (elisaapplication.cpp:193-234).
- Everything else is KStandardActions.

## 8. Settings layout
- A single scrolling page, not a page list: `Kirigami.FormLayout` inside `Kirigami.ScrollablePage` (elisa/src/qml/SettingsForm.qml:66, ConfigurationDialog.qml:36-40).
- Group labels use `FormData.label`, in this order: "General:" (checkboxes: background on Now Playing, task manager progress, keep running in tray, start playing on startup, scan on startup), "Song rating style:" (radio 0-5 stars or favorite), playlist path options, "Music folders:" (list with Add New Location and per-row remove) (SettingsForm.qml:70-465).
- Scan and Reset Database buttons sit at the bottom of the form (SettingsForm.qml:220-230).
- No FormCard and no sidebar page list; it uses the older FormLayout pattern.

## 9. Distinctive conventions
- The player strip is both the header and the main chrome: the toolbar is part of the content, not a separate window toolbar.
- The sidebar collapses to icons only rather than hiding, using SplitView minimum widths.
- Background image plus 0.6 opacity player chrome with a hard-coded light foreground colour (Theme.qml:52).
- Tabular figures and bold for time and track-number columns.
- Mobile and desktop share the same app; the split is by `Kirigami.Settings.isMobile` and the wide-screen threshold.

## HIG vs practice
- The HIG says the hamburger icon is `application-menu` (reference/hig/layout-and-navigation.md:91). Elisa uses `open-menu-symbolic` (MediaPlayerControl.qml:307).
- The HIG says not to put window-management actions like Quit in a hamburger menu (layout-and-navigation.md:93). Elisa's menu starts with full-screen and the KStandardActions follow; whether Quit is included was not read past line 80 (unverified).
- Colours are hard-coded for the header (`#eff0f1`) instead of using the theme (Theme.qml:52), which contradicts the HIG's colour-scheme guidance.
- The settings dialog is a plain `Window` with a FormLayout, not the HIG's preferred settings pages.
