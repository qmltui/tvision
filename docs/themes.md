# Custom Themes (`TvTheme` & `TvPalette`)

`QmlTui.TVision` ships four built-in themes and supports custom palettes declaratively in QML, dynamically from JS/JSON maps, or scoped to individual windows and dialogs.

Every color token on [`TvPalette`](reference.md#tvpalette) accepts `#rrggbb` hex strings, CSS color names, terminal-native ANSI indices (`"ansi:brightyellow"`), `"default"`, or `"transparent"`.

## Built-In Themes

| QML Preset Type | `schemeId` | Description |
| :--- | :--- | :--- |
| `BorlandBlueTheme` | `"borland_blue"` | Classic Borland Turbo Vision blue/gray desktop palette. |
| `TurboCyanTheme` | `"turbo_cyan"` | High-contrast cyan-accented IDE theme. |
| `DarkDosTheme` | `"dark_dos"` | Dark terminal background with bright borders and accents. |
| `MonochromeTheme` | `"monochrome"` | High-contrast monochrome palette (`isMonochrome: true`) suited for limited-color terminals. |

Switch themes globally at runtime with `TvTheme.setScheme("dark_dos")`, `TvTheme.setSchemeByIndex(i)`, or `TvTheme.cycleScheme()`, and cycle desktop stipple fills with `TvTheme.cyclePattern()`.

## 1. Declarative QML Theme

Subclass any built-in theme (`DarkDosTheme`, `BorlandBlueTheme`, `TurboCyanTheme`, `MonochromeTheme`) to override only the tokens you want, or instantiate `TvPalette` directly. Register it with `TvTheme.registerScheme(...)` so `TvTheme.cycleScheme()`, `TvTheme.setScheme(...)`, and `TvTheme.schemeDescriptions` include it automatically.

Set `TvTheme.includeBuiltInSchemes = false` to expose only your custom themes, or assign `TvTheme.customPalette = myTheme` for a single fixed theme override:

```qml
DarkDosTheme {
    id: draculaTheme

    schemeId: "dracula"
    schemeTitle: "Dracula"
    description: "Dracula (Purple Dark)"
    desktopBg: "#1e1f29"
    desktopFg: "#44475a"
    winBg: "#282a36"
    winFg: "#f8f8f2"
    winActiveBorder: "#bd93f9"
    buttonBg: "#50fa7b"
    buttonFocusedBg: "#69ff94"
    buttonFg: "#282a36"
}

Component.onCompleted: {
    TvTheme.registerScheme(draculaTheme);
    TvTheme.setScheme("dracula");
}
```

## 2. Dynamic JS / JSON Theme Map

Load partial token maps (for example from a user JSON configuration file) layered on top of any `"baseScheme"` (`"borland_blue"`, `"turbo_cyan"`, `"dark_dos"`, `"monochrome"`, or an already-registered custom scheme):

```qml
Component.onCompleted: {
    // Register into the theme cycle (or call TvTheme.applyCustomTheme({...}) for a one-off override)
    TvTheme.registerThemeObject({
        baseScheme: "dark_dos",
        schemeId: "amber_crt",
        schemeTitle: "Amber CRT",
        description: "Amber CRT (Phosphor P3)",
        winBg: "#1a0d00",
        winFg: "#ffb000",
        winActiveBorder: "#ffd866"
    });
    TvTheme.setScheme("amber_crt");
}
```

`TvPalette` also exposes `copyFrom(source)`, `applyMap(tokens)`, `toMap()`, and `reset()` to both C++ and QML for saving and restoring user palettes.

## 3. Scoped Per-Window / Per-Dialog Palette

Every visual control (`TvDesktop`, `TvWindow`, `TvDialog`, `TvButton`, `TvMenuBar`, `TvMenu`, `TvStatusLine`) exposes an optional `palette` property that overrides `TvTheme.activePalette` for just that component (for example, a crimson Borland error alert dialog):

```qml
BorlandBlueTheme {
    id: errorAlertPalette
    dialogBg: "#660000"
    dialogFg: "#ffffff"
    dialogActiveBorder: "#ffff55"
    buttonBg: "#aa0000"
    buttonFocusedBg: "#ff3333"
    buttonFg: "#ffffff"
}

TvDialog {
    title: "Checksum Error"
    palette: errorAlertPalette
}
```

## Palette Token Groups

`TvPalette` organizes its color tokens by surface:

- **Metadata**: `schemeId`, `schemeTitle`, `description`, `isMonochrome`, `valid` (read-only).
- **Desktop**: `desktopBg`, `desktopFg`.
- **Menu bar & status line**: `barBg`, `barFg`, `barHotkeyFg`, `barSelectedBg`, `barSelectedFg`, `barSelectedHotkeyFg`, `barDisabledFg`, `barBorderFg`.
- **Windows**: `winBg`, `winFg`, `winMutedFg`, `winActiveBorder`, `winInactiveBorder`, `winMoveBorder`, `winControlFg`, `winScrollBg`, `winScrollFg`.
- **Dialogs**: `dialogBg`, `dialogFg`, `dialogMutedFg`, `dialogActiveBorder`, `dialogInactiveBorder`, `dialogControlFg`.
- **Inputs & lists**: `inputBg`, `inputFg`, `listBg`, `listFg`, `listSelectedBg`, `listSelectedFg`.
- **Buttons**: `buttonBg`, `buttonFocusedBg`, `buttonFg`, `buttonDefaultFg`, `buttonHotkeyFg`, `buttonShadowFg`.
