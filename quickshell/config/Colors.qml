pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property color background: "#1e1e2e"
    property color surfaceContainer: "#292c3c"
    property color surfaceContainerHigh: "#363a4f"
    property color textPrimary: "#cad3f5"
    property color textSecondary: "#a5adcb"
    property color outline: "#8087a2"
    property color primary: "#8aadf4"
    property color primaryText: "#181926"
    property color error: "#ed8796"
    property color errorText: "#181926"

    function alpha(c, a) {
        return Qt.alpha(c, a)
    }

    readonly property var keyMap: ({
        background: "background",
        surface_container: "surfaceContainer",
        surface_container_high: "surfaceContainerHigh",
        on_surface: "textPrimary",
        on_surface_variant: "textSecondary",
        outline: "outline",
        primary: "primary",
        on_primary: "primaryText",
        error: "error",
        on_error: "errorText"
    })

    function apply(json) {
        try {
            const c = JSON.parse(json)
            for (const k in root.keyMap) {
                if (c[k]) root[root.keyMap[k]] = c[k]
            }
        } catch (e) {
            console.warn("Colors: failed to parse colors.json:", e)
        }
    }

    IpcHandler {
        target: "theme"

        function reloadColors(): void {
            colorsFile.reload()
        }
    }

    FileView {
        id: colorsFile
        path: Quickshell.env("HOME") + "/.config/quickshell/generated/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
