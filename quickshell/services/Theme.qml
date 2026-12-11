pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")

    property string mode: "dark"
    readonly property bool isDark: root.mode !== "light"

    readonly property string hook: root.home + "/.local/share/qs-wallpaper-picker/scripts/dotfiless_matugen.sh"

    property bool applying: false

    Persist {
        id: store
        fileName: "theme.json"
        defaults: ({ mode: "dark" })
        onLoaded: root.mode = (store.value("mode") === "light") ? "light" : "dark"
    }

    function setMode(m) {
        const next = (m === "light") ? "light" : "dark"
        root.mode = next
        store.set("mode", next)
        store.flush()
        root.apply()
    }

    function toggle() {
        root.setMode(root.isDark ? "light" : "dark")
    }

    function apply() {
        root.applying = true
        applyProc.command = ["bash", "-c",
            "if [ -x " + JSON.stringify(root.hook) + " ]; then "
            + JSON.stringify(root.hook) + "; else qs ipc call theme reloadColors; fi"]
        applyProc.running = true
    }

    Process {
        id: applyProc
        onExited: root.applying = false
    }
}
