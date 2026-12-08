# `QmlTui.TVision`

Borland Turbo Vision-inspired **Multi-Document Interface (MDI)** desktop windowing, pull-down menus, tilde-mnemonics, beveled buttons, modal dialogs, built-in & custom themes, and custom `TextGridBuffer` primitives (`TvDesktopSurface`, `TvDropShadow`, `TvDragHandle`) built natively on [QmlTui](https://github.com/qmltui/qmltui)'s retained-mode QML scene graph.

![QmlTui.TVision Minimal Example](docs/assets/casts/hello_tvision.gif)

For a full-scale application built on `QmlTui.TVision`, see [`turbo_hex`](https://github.com/qmltui/apps/tree/main/apps/turbo_hex) in [`qmltui/apps`](https://github.com/qmltui/apps).

## Documentation

- **[Overview & Quickstart](docs/index.md)** ([Online Portal](https://qmltui.github.io/addons/tvision/))
- **[Custom Themes](docs/themes.md)**: Built-in presets (`BorlandBlueTheme`, `TurboCyanTheme`, `DarkDosTheme`, `MonochromeTheme`), declarative `TvPalette` subclasses, dynamic JS/JSON theme maps, and per-window `palette` overrides.
- **[API Reference](docs/reference.md)**: Complete properties, signals, and methods for `TvDesktop`, `TvWindow`, `TvMenuBar`, `TvMenu`, `TvStatusLine`, `TvDialog`, `TvButton`, `TvTheme`, `TvPalette`, `TvMnemonic`, `TvDesktopSurface`, `TvDropShadow`, and `TvDragHandle`.

## Consuming via CMake `FetchContent`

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

Or with an installed package:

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

To build against an installed `QmlTui` prefix and optionally install `QmlTui.TVision` (`QmlTuiTVisionConfig.cmake`):

```sh
cmake -S . -B build -DQMLTUI_USE_INSTALLED=ON -DCMAKE_PREFIX_PATH=/path/to/qmltui-prefix
cmake --build build
ctest --test-dir build -LE Demo --output-on-failure
cmake --install build --prefix /path/to/qmltui-prefix
```

## License

Source and build files are **BSD-3-Clause**; documentation is **CC-BY-4.0**. See [`LICENSE.md`](LICENSE.md).
