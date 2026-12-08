# `QmlTui.TVision` API Reference

- **QML Import**: `import QmlTui.TVision`
- **CMake Target**: `QmlTui::TVision` (`find_package(QmlTuiTVision)`)
- **Dependencies**: `QmlTui::Core`, `QmlTui::Controls`

## MDI Workspace & Chrome

### `TvDesktop`

MDI workspace (`Item`) managing overlapping `TvWindow` children, focus activation, `1..9` window numbering, tiling, and cascading.

- **Key Properties**: `activeWindow`, `palette` (`TvPalette`), `effectivePalette` (read-only).
- **Signals**: `windowClosed(var window)`, `closeIntercepted(var window)`.
- **Methods**:
  - `visibleWindows()`, `allWindows()`, `refreshWindowNumbers()`
  - `activateWindow(target)`, `activateTopmostVisible()`, `activateByNumber(num)`
  - `closeWindow(target)`, `forceCloseWindow(target)`, `closeActive()`, `closeAll()`
  - `cycleNext()`, `cyclePrevious()`, `toggleZoomActive()`, `enterMoveResizeActive()`
  - `cascade()`, `tile()`, `clampAllWindows()`

### `TvWindow`

Draggable, resizable, zoomable, closable MDI window (`FocusScope`) with `[■]` close box, `[↕]` zoom toggle, `Ctrl+F5` keyboard move/resize mode, and translucent `TvDropShadow`.

- **Key Properties**: `windowId`, `title`, `footerText`, `paletteRole`, `windowNumber`, `active`, `closable`, `interceptClose`, `zoomable`, `resizable`, `zoomed`, `moveResizeMode`, `minWidth`, `minHeight`, `preferredFocusItem`, `palette` (`TvPalette`).
- **Signals**: `activated()`, `closeRequested()`.
- **Methods**: `focusWindow()`, `requestActivate()`, `toggleZoom()`, `setRestoredGeometry(nx, ny, nw, nh)`, `clampToDesktop(availW, availH)`.

### `TvMenuBar`

1-row top menu bar (`Rectangle`) with `Alt+<Mnemonic>` hotkeys, `F10` bar-focus mode, and pull-down `TvMenu` popups.

- **Key Properties**: `menus` (array of `{ title, items }`), `activeMenuIndex`, `barFocused`, `rightStatusText`, `palette`, `menuOpen` (read-only), `barActive` (read-only).
- **Signals**: `actionTriggered(string actionId)`.
- **Methods**: `findMenuByMnemonic(ch)`, `tryTriggerMnemonic(ch)`, `enterBarFocus(index)`, `openMenu(index)`, `closeMenu()`, `toggleMenuBar()`.

### `TvMenu`

Pull-down menu (`Popup`) with `~mnemonic~` hotkeys, right-aligned shortcut chords, `├─┤` separators, and translucent drop shadow.

- **Key Properties**: `items`, `currentIndex`, `palette`.
- **Signals**: `actionTriggered(string actionId)`, `requestAdjacentMenu(int delta)`, `unmatchedMnemonicPressed(string ch)`.
- **Methods**: `isSelectable(idx)`, `selectFirstSelectable()`, `stepSelection(delta)`, `triggerIndex(idx)`.

### `TvStatusLine`

1-row bottom command bar (`Rectangle`) displaying clickable hotkey hints and right-aligned status telemetry.

- **Key Properties**: `hints` (array of hint descriptors), `statusText`, `palette`.
- **Signals**: `actionTriggered(string actionId)`.

### `TvDialog`

Centered modal dialog box (`Popup`) with double-line chrome, `[■]` close button, button mnemonic routing, and `TvDropShadow`.

- **Key Properties**: `title`, `closable`, `palette`.
- **Methods**: `triggerButtonMnemonic(node, targetChar)`.

### `TvButton`

Classic 2-row 3D beveled button (`Item`) with pressed shift feedback and `~mnemonic~` highlighting.

- **Key Properties**: `text`, `isDefault`, `palette`, `surfaceColor`, `plainText` (read-only), `mnemonic` (read-only), `down` (read-only).
- **Signals**: `clicked()`.
- **Methods**: `trigger()`.

## Theming & Mnemonics

### `TvPalette`

C++ `QObject` theme token container (`#include "TvPalette.h"`). Also exported via QML presets: `BorlandBlueTheme`, `TurboCyanTheme`, `DarkDosTheme`, and `MonochromeTheme`.

- **Metadata Properties**: `schemeId`, `schemeTitle`, `description`, `isMonochrome`, `valid` (read-only).
- **Color Tokens**: `desktopBg`, `desktopFg`, `barBg`, `barFg`, `barHotkeyFg`, `barSelectedBg`, `barSelectedFg`, `barSelectedHotkeyFg`, `barDisabledFg`, `barBorderFg`, `winBg`, `winFg`, `winMutedFg`, `winActiveBorder`, `winInactiveBorder`, `winMoveBorder`, `winControlFg`, `winScrollBg`, `winScrollFg`, `dialogBg`, `dialogFg`, `dialogMutedFg`, `dialogActiveBorder`, `dialogInactiveBorder`, `dialogControlFg`, `inputBg`, `inputFg`, `listBg`, `listFg`, `listSelectedBg`, `listSelectedFg`, `buttonBg`, `buttonFocusedBg`, `buttonFg`, `buttonDefaultFg`, `buttonHotkeyFg`, `buttonShadowFg`.
- **Methods**: `reset()`, `copyFrom(source)`, `applyMap(tokens)`, `toMap()`.
- **Signals**: `paletteChanged()`.

### `TvTheme`

QML Singleton managing built-in schemes, registered custom schemes, live overrides, and desktop stipple patterns.

- **Key Properties**: `schemeIndex`, `patternIndex`, `customPalette` (alias `customScheme`), `customSchemes`, `includeBuiltInSchemes`, `patterns`, `desktopPattern`, `activePalette`, `schemeCount`, `hasCustomPalette`, `schemeIds`, `schemeTitles`, `schemeDescriptions`, plus convenience read-only proxies for all active `TvPalette` tokens (`schemeId`, `schemeTitle`, `winBg`, `buttonBg`, etc.).
- **Methods**: `useCustomPalette(palette)`, `clearCustomPalette()`, `builtInScheme(name)`, `findScheme(name)`, `schemeAt(index)`, `createPalette(tokens)`, `applyCustomTheme(tokens)`, `registerScheme(palette)`, `registerThemeObject(tokens)`, `unregisterScheme(schemeOrId)`, `clearCustomSchemes()`, `setSchemeByIndex(index)`, `setScheme(name)`, `cycleScheme()`, `cyclePattern()`.

### `TvMnemonic`

QML Singleton parsing Borland `~F~ile` tilde-mnemonics.

- **Methods**:
  - `strip(label)`: Removes `~` delimiters and returns plain display text.
  - `mnemonicChar(label)`: Returns the highlighted hotkey character (or `""`).
  - `buildSpans(label, normalFg, hotkeyFg, bg, boldText, underlineHotkey)`: Returns a `QmlTui.span` array suitable for `Text.spans`.

## C++ Rendering & Interaction Primitives

### `TvDesktopSurface`

Single-pass `qmltui::Item` filling stippled desktop backgrounds directly into `TextGridBuffer`.

- **Properties**: `pattern` (`string`), `foregroundColor` (`color`), `backgroundColor` (`color`).

### `TvDropShadow`

Click-through (`enabled: false`) `qmltui::Item` darkening underlying `Cell` RGB channels and setting `TextAttribute::Dim` without erasing glyphs.

- **Properties**: `factor` (`real`), `horizontalOffset` (`int`), `verticalOffset` (`int`).

### `TvDragHandle`

Screen-space pointer drag/resize primitive (`qmltui::Item`) preventing local-coordinate feedback loops when parent windows move during drags.

- **Properties**: `dragging` (`bool`, read-only).
- **Signals**: `dragStarted(int screenX, int screenY)`, `dragMoved(int deltaX, int deltaY, int screenX, int screenY)`, `dragFinished()`, `clicked(int localX, int localY)`.
