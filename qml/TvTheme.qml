pragma Singleton
pragma ComponentBehavior: Bound

import QtQml
import QmlTui
import "themes"

QtObject {
    id: theme

    property int schemeIndex: 0
    property int patternIndex: 0
    property TvPalette customPalette: null
    property alias customScheme: theme.customPalette
    property var customSchemes: []
    property bool includeBuiltInSchemes: true

    readonly property var patterns: ["░", "▒", "·", " "]
    readonly property string desktopPattern: theme.patterns[theme.patternIndex % theme.patterns.length]

    readonly property TvPalette activePalette: (d.activeScheme && (d.isBuiltInScheme(d.activeScheme) || d.activeScheme.valid)) ? d.activeScheme : defaultScheme
    readonly property int schemeCount: d.effectiveSchemes.length
    readonly property bool hasCustomPalette: theme.customPalette !== null
    readonly property var schemeIds: {
        let ids = [];
        const list = d.effectiveSchemes;
        for (let i = 0; i < list.length; ++i) {
            const pal = list[i] as TvPalette;
            if (pal)
                ids.push(pal.schemeId);
        }
        return ids;
    }
    readonly property var schemeTitles: {
        let titles = [];
        const list = d.effectiveSchemes;
        for (let i = 0; i < list.length; ++i) {
            const pal = list[i] as TvPalette;
            if (pal)
                titles.push(pal.schemeTitle);
        }
        return titles;
    }
    readonly property var schemeDescriptions: {
        let labels = [];
        const list = d.effectiveSchemes;
        for (let i = 0; i < list.length; ++i) {
            const pal = list[i] as TvPalette;
            if (pal)
                labels.push(pal.description);
        }
        return labels;
    }

    // Active scheme metadata
    readonly property string schemeId: d.activeScheme ? d.activeScheme.schemeId : defaultScheme.schemeId
    readonly property string schemeTitle: d.activeScheme ? d.activeScheme.schemeTitle : defaultScheme.schemeTitle
    readonly property string schemeDescription: d.activeScheme ? d.activeScheme.description : defaultScheme.description
    readonly property bool isMonochrome: d.activeScheme ? d.activeScheme.isMonochrome : defaultScheme.isMonochrome

    // Desktop stipple surface
    readonly property color desktopBg: d.activeScheme ? d.activeScheme.desktopBg : defaultScheme.desktopBg
    readonly property color desktopFg: d.activeScheme ? d.activeScheme.desktopFg : defaultScheme.desktopFg

    // MenuBar, pull-down Menu, & StatusLine
    readonly property color barBg: d.activeScheme ? d.activeScheme.barBg : defaultScheme.barBg
    readonly property color barFg: d.activeScheme ? d.activeScheme.barFg : defaultScheme.barFg
    readonly property color barHotkeyFg: d.activeScheme ? d.activeScheme.barHotkeyFg : defaultScheme.barHotkeyFg
    readonly property color barSelectedBg: d.activeScheme ? d.activeScheme.barSelectedBg : defaultScheme.barSelectedBg
    readonly property color barSelectedFg: d.activeScheme ? d.activeScheme.barSelectedFg : defaultScheme.barSelectedFg
    readonly property color barSelectedHotkeyFg: d.activeScheme ? d.activeScheme.barSelectedHotkeyFg : defaultScheme.barSelectedHotkeyFg
    readonly property color barDisabledFg: d.activeScheme ? d.activeScheme.barDisabledFg : defaultScheme.barDisabledFg
    readonly property color barBorderFg: d.activeScheme ? d.activeScheme.barBorderFg : defaultScheme.barBorderFg

    // Editor / Document MDI Windows ("window" role)
    readonly property color winBg: d.activeScheme ? d.activeScheme.winBg : defaultScheme.winBg
    readonly property color winFg: d.activeScheme ? d.activeScheme.winFg : defaultScheme.winFg
    readonly property color winMutedFg: d.activeScheme ? d.activeScheme.winMutedFg : defaultScheme.winMutedFg
    readonly property color winActiveBorder: d.activeScheme ? d.activeScheme.winActiveBorder : defaultScheme.winActiveBorder
    readonly property color winInactiveBorder: d.activeScheme ? d.activeScheme.winInactiveBorder : defaultScheme.winInactiveBorder
    readonly property color winMoveBorder: d.activeScheme ? d.activeScheme.winMoveBorder : defaultScheme.winMoveBorder
    readonly property color winControlFg: d.activeScheme ? d.activeScheme.winControlFg : defaultScheme.winControlFg
    readonly property color winScrollBg: d.activeScheme ? d.activeScheme.winScrollBg : defaultScheme.winScrollBg
    readonly property color winScrollFg: d.activeScheme ? d.activeScheme.winScrollFg : defaultScheme.winScrollFg

    // Tool & Dialog Windows ("dialog" role)
    readonly property color dialogBg: d.activeScheme ? d.activeScheme.dialogBg : defaultScheme.dialogBg
    readonly property color dialogFg: d.activeScheme ? d.activeScheme.dialogFg : defaultScheme.dialogFg
    readonly property color dialogMutedFg: d.activeScheme ? d.activeScheme.dialogMutedFg : defaultScheme.dialogMutedFg
    readonly property color dialogActiveBorder: d.activeScheme ? d.activeScheme.dialogActiveBorder : defaultScheme.dialogActiveBorder
    readonly property color dialogInactiveBorder: d.activeScheme ? d.activeScheme.dialogInactiveBorder : defaultScheme.dialogInactiveBorder
    readonly property color dialogControlFg: d.activeScheme ? d.activeScheme.dialogControlFg : defaultScheme.dialogControlFg

    // Text inputs, lists, & selections inside dialogs/tools
    readonly property color inputBg: d.activeScheme ? d.activeScheme.inputBg : defaultScheme.inputBg
    readonly property color inputFg: d.activeScheme ? d.activeScheme.inputFg : defaultScheme.inputFg
    readonly property color listBg: d.activeScheme ? d.activeScheme.listBg : defaultScheme.listBg
    readonly property color listFg: d.activeScheme ? d.activeScheme.listFg : defaultScheme.listFg
    readonly property color listSelectedBg: d.activeScheme ? d.activeScheme.listSelectedBg : defaultScheme.listSelectedBg
    readonly property color listSelectedFg: d.activeScheme ? d.activeScheme.listSelectedFg : defaultScheme.listSelectedFg

    // 3D Beveled TvButton tokens
    readonly property color buttonBg: d.activeScheme ? d.activeScheme.buttonBg : defaultScheme.buttonBg
    readonly property color buttonFocusedBg: d.activeScheme ? d.activeScheme.buttonFocusedBg : defaultScheme.buttonFocusedBg
    readonly property color buttonFg: d.activeScheme ? d.activeScheme.buttonFg : defaultScheme.buttonFg
    readonly property color buttonDefaultFg: d.activeScheme ? d.activeScheme.buttonDefaultFg : defaultScheme.buttonDefaultFg
    readonly property color buttonHotkeyFg: d.activeScheme ? d.activeScheme.buttonHotkeyFg : defaultScheme.buttonHotkeyFg
    readonly property color buttonShadowFg: d.activeScheme ? d.activeScheme.buttonShadowFg : defaultScheme.buttonShadowFg

    function useCustomPalette(palette: var) {
        theme.customPalette = palette as TvPalette;
    }

    function clearCustomPalette() {
        theme.customPalette = null;
    }

    function builtInScheme(name: string): TvPalette {
        for (let i = 0; i < d.builtInSchemes.length; ++i) {
            if (d.builtInSchemes[i].schemeId === name)
                return d.builtInSchemes[i];
        }
        return d.builtInSchemes[0];
    }

    function findScheme(name: string): TvPalette {
        const list = d.effectiveSchemes;
        for (let i = 0; i < list.length; ++i) {
            const pal = list[i] as TvPalette;
            if (pal && pal.schemeId === name)
                return pal;
        }
        for (let i = 0; i < d.builtInSchemes.length; ++i) {
            if (d.builtInSchemes[i].schemeId === name)
                return d.builtInSchemes[i];
        }
        return null;
    }

    function schemeAt(index: int): TvPalette {
        const list = d.effectiveSchemes;
        if (index < 0 || index >= list.length)
            return null;
        return list[index] as TvPalette;
    }

    function createPalette(tokens: var): TvPalette {
        const created = d.paletteFactory.createObject(d) as TvPalette;
        if (!created)
            return null;
        const baseName = (tokens && tokens.baseScheme) ? String(tokens.baseScheme) : "borland_blue";
        const base = theme.findScheme(baseName);
        created.copyFrom(base ? base : theme.builtInScheme(baseName));
        if (tokens)
            created.applyMap(tokens);
        return created;
    }

    function applyCustomTheme(tokens: var): TvPalette {
        const created = theme.createPalette(tokens);
        if (!created)
            return null;
        theme.customPalette = created;
        d.ownedOverridePalette = created;
        return created;
    }

    function registerScheme(palette: TvPalette): int {
        if (!palette)
            return -1;
        let next = [];
        const cur = theme.customSchemes || [];
        let replaced = false;
        for (let i = 0; i < cur.length; ++i) {
            const existing = cur[i] as TvPalette;
            if (!existing)
                continue;
            if (existing === palette || (palette.schemeId !== "" && existing.schemeId === palette.schemeId)) {
                if (existing !== palette)
                    d.releaseOwnedScheme(existing);
                if (!replaced) {
                    next.push(palette);
                    replaced = true;
                }
            } else {
                next.push(existing);
            }
        }
        if (!replaced)
            next.push(palette);
        theme.customSchemes = next;
        const all = d.effectiveSchemes;
        for (let i = 0; i < all.length; ++i) {
            if ((all[i] as TvPalette) === palette)
                return i;
        }
        return -1;
    }

    function registerThemeObject(tokens: var): TvPalette {
        const created = theme.createPalette(tokens);
        if (!created)
            return null;
        d.ownedSchemes.push(created);
        theme.registerScheme(created);
        return created;
    }

    function unregisterScheme(schemeOrId: var): bool {
        const cur = theme.customSchemes || [];
        let next = [];
        let removed = false;
        const targetPal = schemeOrId as TvPalette;
        const targetId = targetPal ? "" : String(schemeOrId || "");
        for (let i = 0; i < cur.length; ++i) {
            const existing = cur[i] as TvPalette;
            if (!existing)
                continue;
            const match = targetPal ? (existing === targetPal) : (targetId !== "" && existing.schemeId === targetId);
            if (match) {
                removed = true;
                d.releaseOwnedScheme(existing);
            } else {
                next.push(existing);
            }
        }
        if (removed) {
            theme.customSchemes = next;
            if (theme.schemeCount > 0)
                theme.schemeIndex = theme.schemeIndex % theme.schemeCount;
        }
        return removed;
    }

    function clearCustomSchemes() {
        const cur = theme.customSchemes || [];
        theme.customSchemes = [];
        for (let i = 0; i < cur.length; ++i) {
            const existing = cur[i] as TvPalette;
            if (existing)
                d.releaseOwnedScheme(existing);
        }
        if (theme.schemeCount > 0)
            theme.schemeIndex = theme.schemeIndex % theme.schemeCount;
    }

    function setSchemeByIndex(index: int) {
        if (theme.schemeCount <= 0)
            return;
        theme.customPalette = null;
        theme.schemeIndex = ((index % theme.schemeCount) + theme.schemeCount) % theme.schemeCount;
    }

    function setScheme(name: string) {
        theme.customPalette = null;
        const list = d.effectiveSchemes;
        for (let i = 0; i < list.length; ++i) {
            const pal = list[i] as TvPalette;
            if (pal && pal.schemeId === name) {
                theme.schemeIndex = i;
                return;
            }
        }
        theme.schemeIndex = 0;
    }

    function cycleScheme() {
        theme.setSchemeByIndex(theme.schemeIndex + 1);
    }

    function cyclePattern() {
        theme.patternIndex = (theme.patternIndex + 1) % theme.patterns.length;
    }

    onCustomPaletteChanged: {
        d.syncTrackedPalettes();
        if (d.ownedOverridePalette && d.ownedOverridePalette !== theme.customPalette) {
            const stale = d.ownedOverridePalette;
            d.ownedOverridePalette = null;
            stale.destroy();
        }
    }

    onCustomSchemesChanged: d.syncTrackedPalettes()

    Component.onDestruction: {
        d.destroying = true;
        d.clearTrackedPalettes();
    }

    readonly property QtObject priv: QtObject {
        id: d

        property bool destroying: false
        property TvPalette retiringPalette: null
        property TvPalette ownedOverridePalette: null
        property var ownedSchemes: []
        property var trackedPalettes: []

        readonly property Component paletteFactory: Component {
            TvPalette {}
        }

        readonly property list<TvPalette> builtInSchemes: [
            BorlandBlueTheme {
                id: defaultScheme
            },
            TurboCyanTheme {},
            DarkDosTheme {},
            MonochromeTheme {}
        ]

        readonly property var effectiveSchemes: {
            let list = [];
            if (theme.includeBuiltInSchemes) {
                for (let i = 0; i < d.builtInSchemes.length; ++i)
                    list.push(d.builtInSchemes[i]);
            }
            const extras = theme.customSchemes || [];
            for (let i = 0; i < extras.length; ++i) {
                const pal = extras[i] as TvPalette;
                if (pal && pal !== d.retiringPalette)
                    list.push(pal);
            }
            if (list.length === 0)
                list.push(defaultScheme);
            return list;
        }

        readonly property TvPalette activeScheme: {
            if (theme.customPalette && theme.customPalette !== d.retiringPalette && (d.isBuiltInScheme(theme.customPalette) || theme.customPalette.valid))
                return theme.customPalette;
            const list = d.effectiveSchemes;
            const count = list.length;
            if (count <= 0)
                return defaultScheme;
            const idx = ((theme.schemeIndex % count) + count) % count;
            const chosen = list[idx] as TvPalette;
            return (chosen && (d.isBuiltInScheme(chosen) || chosen.valid)) ? chosen : defaultScheme;
        }

        function isBuiltInScheme(pal: TvPalette): bool {
            if (!pal)
                return false;
            for (let i = 0; i < d.builtInSchemes.length; ++i) {
                if (d.builtInSchemes[i] === pal)
                    return true;
            }
            return false;
        }

        function syncTrackedPalettes() {
            if (d.destroying)
                return;
            let desired = [];
            const overridePal = theme.customPalette;
            if (overridePal && overridePal !== d.retiringPalette && !d.isBuiltInScheme(overridePal))
                desired.push(overridePal);

            const extras = theme.customSchemes || [];
            for (let i = 0; i < extras.length; ++i) {
                const pal = extras[i] as TvPalette;
                if (!pal || pal === d.retiringPalette || d.isBuiltInScheme(pal))
                    continue;
                if (desired.indexOf(pal) < 0)
                    desired.push(pal);
            }

            for (let i = 0; i < d.trackedPalettes.length; ++i) {
                const prev = d.trackedPalettes[i] as TvPalette;
                if (prev && desired.indexOf(prev) < 0)
                    prev.aboutToBeDestroyed.disconnect(d.handleTrackedPaletteDestroyed);
            }

            for (let i = 0; i < desired.length; ++i) {
                const next = desired[i] as TvPalette;
                if (next && d.trackedPalettes.indexOf(next) < 0)
                    next.aboutToBeDestroyed.connect(d.handleTrackedPaletteDestroyed);
            }

            d.trackedPalettes = desired;
        }

        function clearTrackedPalettes() {
            const tracked = d.trackedPalettes;
            d.trackedPalettes = [];
            for (let i = 0; i < tracked.length; ++i) {
                const pal = tracked[i] as TvPalette;
                if (pal)
                    pal.aboutToBeDestroyed.disconnect(d.handleTrackedPaletteDestroyed);
            }
        }

        function handleTrackedPaletteDestroyed(pal: TvPalette) {
            if (!pal)
                return;
            const trackedIdx = d.trackedPalettes.indexOf(pal);
            if (trackedIdx >= 0) {
                d.trackedPalettes.splice(trackedIdx, 1);
                pal.aboutToBeDestroyed.disconnect(d.handleTrackedPaletteDestroyed);
            }
            if (d.destroying)
                return;

            const ownedIdx = d.ownedSchemes.indexOf(pal);
            if (ownedIdx >= 0)
                d.ownedSchemes.splice(ownedIdx, 1);
            if (d.ownedOverridePalette === pal)
                d.ownedOverridePalette = null;

            const previousActive = d.activeScheme;
            const prevRetiring = d.retiringPalette;
            d.retiringPalette = pal;

            const cur = theme.customSchemes || [];
            let next = [];
            let removedFromList = false;
            for (let i = 0; i < cur.length; ++i) {
                const existing = cur[i] as TvPalette;
                if (!existing || existing === pal) {
                    if (existing === pal)
                        removedFromList = true;
                    continue;
                }
                next.push(existing);
            }
            if (removedFromList) {
                theme.customSchemes = next;
                if (previousActive && previousActive !== pal) {
                    const updated = d.effectiveSchemes;
                    let preservedIdx = -1;
                    for (let i = 0; i < updated.length; ++i) {
                        if ((updated[i] as TvPalette) === previousActive) {
                            preservedIdx = i;
                            break;
                        }
                    }
                    if (preservedIdx >= 0)
                        theme.schemeIndex = preservedIdx;
                    else if (theme.schemeCount > 0)
                        theme.schemeIndex = ((theme.schemeIndex % theme.schemeCount) + theme.schemeCount) % theme.schemeCount;
                } else if (theme.schemeCount > 0) {
                    theme.schemeIndex = ((theme.schemeIndex % theme.schemeCount) + theme.schemeCount) % theme.schemeCount;
                }
            }

            if (theme.customPalette === pal)
                theme.customPalette = null;

            d.retiringPalette = prevRetiring;
        }

        function releaseOwnedScheme(pal: TvPalette) {
            const idx = d.ownedSchemes.indexOf(pal);
            if (idx < 0)
                return;
            d.ownedSchemes.splice(idx, 1);
            if (theme.customPalette !== pal)
                pal.destroy();
        }
    }
}
