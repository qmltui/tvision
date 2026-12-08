# `QmlTui.TVision`

Borland Turbo Vision-inspired **Multi-Document Interface (MDI)** desktop windowing, pull-down menus, tilde-mnemonics (`~F~ile`), 3D beveled buttons, modal dialogs, built-in and custom palettes, and custom `TextGridBuffer` primitives (`TvDesktopSurface`, `TvDropShadow`, `TvDragHandle`) built natively on [QmlTui](https://github.com/qmltui/qmltui)'s retained-mode QML scene graph.

![QmlTui.TVision Minimal Example](assets/casts/hello_tvision.gif)

For a full-scale application built on `QmlTui.TVision`, see [`turbo_hex`](https://github.com/qmltui/apps/tree/main/apps/turbo_hex) in [`qmltui/apps`](https://github.com/qmltui/apps).

## Documentation

- **[Custom Themes](themes.md)**: Built-in Borland/DOS themes, declarative `TvPalette` subclasses, dynamic JS/JSON theme maps, and per-window `palette` overrides.
- **[API Reference](reference.md)**: Properties, signals, and methods for all MDI components, singletons, and C++ primitives.

## Provided Types (`import QmlTui.TVision`)

| Type | Kind | Summary |
| :--- | :--- | :--- |
| `TvDesktop` | QML `Item` | MDI workspace managing overlapping `TvWindow` children, `z`-order activation, `1..9` window numbering, `Tile`, `Cascade`, `F5` zoom, and `F6` cycling. |
| `TvWindow` | QML `FocusScope` | Draggable, resizable, zoomable, closable MDI window with `[■]` close box, `[↕]` zoom toggle, `Ctrl+F5` keyboard move/resize mode, `palette` override, and `TvDropShadow`. |
| `TvMenuBar` | QML `Rectangle` | 1-row top menu bar supporting `Alt+<Mnemonic>`, `F10` → `<Mnemonic>` bar-focus mode, plain-key fallback, and pull-down `TvMenu` popups. |
| `TvMenu` | QML `Popup` | Pull-down menu with `~mnemonic~` hotkeys, right-aligned shortcut chords, `├─┤` separators, and translucent drop shadow. |
| `TvStatusLine` | QML `Rectangle` | 1-row bottom command bar displaying clickable hotkey hints and right-aligned status telemetry. |
| `TvDialog` | QML `Popup` | Centered modal Turbo Vision dialog box with double-line chrome, `[■]` close button, button mnemonic routing, `palette` override, and `TvDropShadow`. |
| `TvButton` | QML `Item` | Classic 2-row 3D beveled button (`◄ OK ►▄` / `▀▀▀▀▀▀`) with pressed shift feedback and `~mnemonic~` highlighting. |
| `TvPalette` | C++ `QObject` | Declarative theme token set (`copyFrom()`, `applyMap()`, `toMap()`, `reset()`) plus exported QML presets (`BorlandBlueTheme`, `TurboCyanTheme`, `DarkDosTheme`, `MonochromeTheme`). |
| `TvTheme` | QML Singleton | Reactive theme registry managing built-in presets, registered `customSchemes`, live `customPalette` overrides, JS/JSON `registerThemeObject()`, and desktop stipple patterns. |
| `TvMnemonic` | QML Singleton | Parses Borland `~F~ile` tilde-mnemonics into stripped strings, hotkey characters, and styled `QmlTui.span` arrays. |
| `TvDesktopSurface` | C++ `Item` | Single-pass `BoundedSelfPaint` item filling stippled desktop backgrounds directly into `TextGridBuffer`. |
| `TvDropShadow` | C++ `Item` | Click-through (`enabled: false`) translucent shadow darkening underlying `Cell` RGB channels and setting `TextAttribute::Dim` without erasing glyphs. |
| `TvDragHandle` | C++ `Item` | Screen-space pointer drag/resize primitive avoiding local-coordinate feedback stalls when parent windows move during drags. |

## Quick Example

```qml
pragma ComponentBehavior: Bound

import QtQml
import QmlTui
import QmlTui.TVision

Terminal {
    id: root

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Q || event.key === Qt.Key_Escape) {
            Qt.quit();
            event.accepted = true;
        }
    }

    TvMenuBar {
        id: menuBar
        width: root.width
        rightStatusText: "QmlTui.TVision · " + TvTheme.schemeTitle
        menus: [
            {
                title: "~F~ile",
                items: [
                    { text: "E~x~it", shortcut: "Q", action: "quit" }
                ]
            },
            {
                title: "~W~indow",
                items: [
                    { text: "~T~ile", shortcut: "", action: "tile" },
                    { text: "C~a~scade", shortcut: "", action: "cascade" }
                ]
            }
        ]
        onActionTriggered: actionId => {
            if (actionId === "tile")
                desktop.tile();
            else if (actionId === "cascade")
                desktop.cascade();
            else if (actionId === "quit")
                Qt.quit();
        }
    }

    TvDesktop {
        id: desktop
        y: 1
        width: root.width
        height: Math.max(1, root.height - 1)

        TvWindow {
            title: "Welcome"
            windowId: "1"
            x: 2
            y: 1
            width: 44
            height: 10

            Text {
                anchors.centerIn: parent
                text: "Hello from QmlTui.TVision!"
            }
        }
    }
}
```

See [`examples/hello_tvision/`](../examples/hello_tvision/) for a complete runnable demo.

## Consuming in CMake

### Option 1: CMake `FetchContent`

```cmake
include(FetchContent)
FetchContent_Declare(
    qmltui_tvision
    GIT_REPOSITORY https://github.com/qmltui/tvision.git
    GIT_TAG main
    GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(qmltui_tvision)

qt_add_qml_module(my_app
    URI MyApp
    QML_FILES Main.qml
    DEPENDENCIES TARGET QmlTui::Core TARGET QmlTui::Controls TARGET QmlTuiTVision
)
target_link_libraries(my_app PRIVATE QmlTui::Core QmlTui::Controls QmlTui::TVision)
```

### Option 2: Installed Package (`find_package`)

```cmake
find_package(QmlTui 0.6 REQUIRED COMPONENTS Core Controls)
find_package(QmlTuiTVision 0.6 REQUIRED)
target_link_libraries(my_app PRIVATE QmlTui::Core QmlTui::Controls QmlTui::TVision)
```

## Standalone Build & Tests

```sh
cmake -S . -B build -G Ninja -DFETCHCONTENT_SOURCE_DIR_QMLTUI=/path/to/qmltui
cmake --build build
ctest --test-dir build --output-on-failure
./build/examples/hello_tvision/tvision_hello
```

To build against an installed `QmlTui` prefix and install `QmlTui.TVision` (`QmlTuiTVisionConfig.cmake`):

```sh
cmake -S . -B build -DQMLTUI_USE_INSTALLED=ON -DCMAKE_PREFIX_PATH=/path/to/qmltui-prefix
cmake --build build
ctest --test-dir build -LE Demo --output-on-failure
cmake --install build --prefix /path/to/qmltui-prefix
```

## License

Source and build files are **BSD-3-Clause**; documentation is **CC-BY-4.0**. See [`LICENSE.md`](../LICENSE.md).
