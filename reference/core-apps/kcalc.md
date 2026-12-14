# Core app: KCalc

> App ID: `org.kde.kcalc` (kcalc/org.kde.kcalc.desktop). Lane: Widgets / KXmlGui (`KXmlGuiWindow`, kcalc/kcalc.cpp:55-70).
> Source: https://invent.kde.org/utilities/kcalc @ `cab4c71` (clone `kcalc/`). Date: 2026-12-14.
> Paths are relative to the clone root and prefixed `kcalc/`.

## 1. Window
- No fixed default size. The window is as small as its layout allows: the root layout uses `sizeConstraint=SetMinimumSize` (kcalc/kcalc.ui:22-23). The 1346px width in kcalc.ui:9 is only a designer value.
- After every mode switch the code calls `resize(minimumSize())` (kcalc/kcalc.cpp:1879,1937,1995,2051,2215,2248,2272). `resizeEvent` also shrinks the window to the minimum size if the content is larger (kcalc/kcalc.cpp:2911-2922).
- Geometry is saved under the KConfig group `KCalcMainWindow` by `setAutoSaveSettings` (kcalc/kcalc.cpp:70).
- The toolbar is hidden by default (`toolBar()->hide()`, kcalc/kcalc.cpp:84). The app has a classic menubar and no hamburger menu.
- The window title can show the current result: `captionResult` binds `changedText` to `setWindowTitle` (kcalc/kcalc.cpp:112, setting in kcalc/kcalc.kcfg:130).
- Window icon is `accessories-calculator` (kcalc/kcalc.cpp:3013).

## 2. Layout
- Central widget is a `QHBoxLayout` with stretch 2:1 (calculator : history). Spacing is 0. Margins are left 0, top 1, right 0, bottom 0 (kcalc/kcalc.ui:22-40).
- The history panel on the right is a `KCalcHistory` with `minimumSize` 256x0 (kcalc/kcalc.ui:1718-1727). It is shown or hidden by `show_history`, whose default is false (kcalc/kcalc.kcfg:175).
- Left column, top to bottom: display frame, optional bit editor (`mBitset`), the angle/base row, then the button grid. The display frame has margins 10/0/10/0 (kcalc/kcalc.ui:55-71).
- Display widget: `minimumSize` 0x60 (kcalc/kcalc.ui:332-336), no frame (kcalc/kcalc_display.cpp:53), content margins `setContentsMargins(6,0,6,6)` (kcalc/kcalc_display.cpp:54), `QPalette::Base` background (kcalc/kcalc_display.cpp:51). The input line above it has `setFrame(false)` (kcalc/kcalc_input_display.cpp:18).
- The display also draws four status labels (Shift, base, angle, memory) with minimum widths of 40 / 35 / 35 px (kcalc/kcalc.ui:105-107,156-158,204-206).
- Button pads are three `QGridLayout`s (leftPad, numericPad, rightPad). All use spacing 4 and margins of 2 on each side (kcalc/kcalc.ui:469-481,1143-1155,1493-1505). The row holding the pads has spacing 6 and margins 6/6/0/6/6 (kcalc/kcalc.ui:444-457).
- The angle/base row uses 6px margins (kcalc/kcalc.ui:391-400) and a `QComboBox` Hex/Dec/Oct/Bin (kcalc/kcalc.cpp:85).
- Button minimum sizes are computed from the font, not fixed. Let `em` = width of "M" in the button font and `margin = max(min(PM_ButtonMargin/2,3),3)`, which is always 3 (kcalc/kcalc.cpp:719-720).
  - Left pad: width `4*em + 2*margin`.
  - Right pad and numeric pad: width `3*em + 2*margin`.
  - All pads: height `1.25*emHeight + 2*margin` (kcalc/kcalc.cpp:722-745).
  - Button size policy is Minimum x Preferred (kcalc/kcalc_button.cpp:29,46).
- Status bar is a custom `KCalcStatusBar`. It shows only permanent right-aligned indicators: NORM/SHIFT, DEC/BIN/OCT/HEX, DEG/RAD/GRA, M. Each is a fixed-size centred `QLabel` of width widest-text + fontHeight (kcalc/kcalc_statusbar.cpp:15-42). The size grip is off (kcalc/kcalc_statusbar.cpp:24).
- Modes: Simple / Science / Statistics / Numeral. `kcalc.kcfg:147-165` defines the enum.

## 3. Typography
- Button font defaults to the system General font (kcalc/kcalc.kcfg:87-90).
- Display font is the General font, Bold, at 1.4x point size (kcalc/kcalc.kcfg:91-97).
- The display font auto-scales: `max(basePt, min(contentsHeight/4.5, contentsWidth/24.6))` (kcalc/kcalc_display.cpp:385).
- Error text drops 6pt and uses `ExtraLight` weight (kcalc/kcalc_display.cpp:26,128-131).
- Status texts inside the display are half the display font but at least 7pt (kcalc/kcalc_display.cpp:494-497).
- There are no headings in the main window.

## 4. Icons
- App icon: `accessories-calculator` (present in icons-breeze.txt:14).
- Calculator buttons have no icons; they are text-only (`KCalcButton`, kcalc/kcalc_button.cpp). The toolbar is hidden and the menu actions carry no custom icons.
- Settings pages: General uses `accessories-calculator`, Fonts uses `preferences-desktop-font`, Colors uses `preferences-desktop-color` (kcalc/kcalc.cpp:1713,1717,1721; all present in the icon list).
- The Constants page uses `preferences-kcalc-constants` (kcalc/kcalc.cpp:1753). NOT in icons-breeze.txt; it is an app-shipped icon.

## 5. Menus & dialogs
- Menu order: File (Quit), Edit (Undo, Redo, Cut, Copy, Paste), Constants (inserted at index 2, kcalc/kcalc.cpp:103-104), Settings, Help. Only Settings is defined in kcalc/kcalcui.rc; the rest are KXmlGui standard menus (unverified beyond the code that inserts `Constants` at index 2).
- Settings menu order (kcalc/kcalcui.rc:4-17):
  - Simple Mode, Science Mode, Statistic Mode, Numeral System Mode (a checkable exclusive group, kcalc/kcalc.cpp:179-202)
  - separator
  - Show History, Constants Buttons, Show Bit Edit, Force scientific notation (toggles, kcalc/kcalc.cpp:203-221)
  - separator
  - Configure Shortcuts, Configure KCalc (KStandardAction::keyBindings and preferences, kcalc/kcalc.cpp:224-226)
- Standard actions: Quit, Undo, Redo, Cut, Copy, Paste (kcalc/kcalc.cpp:170-177).
- There is no About-menu customisation beyond the standard KXmlGui Help menu.
- The "Constants" menu is built dynamically from `scienceconstants.xml` (kcalc/kcalc.cpp:233-238).

## 6. Empty states / feedback
- No placeholder messages and no InlineMessage (checked by grep in kcalc/*.cpp). The state is shown through the display and the status bar indicators.
- Errors appear in the display as text in a smaller, lighter font (kcalc/kcalc_display.cpp:128-131).
- The bit editor has the hint "Click on a Bit to toggle it." (kcalc/kcalc.ui:382).

## 7. Shortcuts
- Standard ones use KStandardAction.
- Non-standard: Ctrl+H toggles history (kcalc/kcalc.cpp:206).
- Keys bound directly on buttons:
  - Backspace = Backspace button, Esc = Clear, Delete = All Clear (kcalc/kcalc.cpp:301-311)
  - ( ) % \ / * - + and the locale decimal point (kcalc/kcalc.cpp:318-384)
  - Enter = Equals (kcalc/kcalc.cpp:396)
  - Numeral mode: & | < > ~ (kcalc/kcalc.cpp:416-435)
  - : = Mod, ! = Factorial, [ = Square, ^ = Power (kcalc/kcalc.cpp:597-625)

## 8. Settings layout
- `KConfigDialog` named `settings`, with `KCalcSettings` as the kcfg (kcalc/kcalc.cpp:1703-1708).
- Page order: General ("General Settings"), Fonts, Colors ("Button & Display Colors"), Constants ("Define Constants") (kcalc/kcalc.cpp:1713-1753).
- General page group boxes: Precision, Grouping, Misc (kcalc/general.ui:20,89,152). Widgets use legacy `QGroupBox` layouts, not Kirigami FormCard.

## 9. Distinctive conventions
- The window always shrinks to fit its content; there is no free resize. The layout drives the size, and modes change the layout.
- All metrics derive from the font (em width and height), so the UI scales with the font size.
- The calculator ignores wide-window conventions: no toolbar, no sidebar, history as a right-hand column.
- Colours are user-configurable per button group (kcalc/colors.ui).

## HIG vs practice
- The HIG says apps should use a toolbar with the key actions. KCalc hides its toolbar by default (kcalc/kcalc.cpp:84).
- Its settings use `QGroupBox` page layouts (kcalc/general.ui:19-21) where the HIG prefers form layouts with headings.
- The mode and view toggles live in the Settings menu (kcalc/kcalcui.rc:4-17). The HIG puts view options in View.
