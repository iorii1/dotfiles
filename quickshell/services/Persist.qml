import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property string fileName
    property var defaults: ({})

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/quickshell"
    readonly property string filePath: root.stateDir + "/" + root.fileName

    property var values: ({})

    readonly property bool ready: root._loaded
    property bool _loaded: false

    signal loaded()

    function value(key) {
        if (root.values && key in root.values) return root.values[key]
        return root.defaults[key]
    }

    function set(key, v) {
        const next = Object.assign({}, root.values)
        next[key] = v
        root.values = next
        root.save()
    }

    function patch(obj) {
        root.values = Object.assign({}, root.values, obj)
        root.save()
    }

    function save() {
        if (!root._loaded) return
        saveTimer.restart()
    }

    function flush() {
        if (!root._loaded) return
        saveTimer.stop()
        storeFile.setText(JSON.stringify(root.values, null, 2) + "\n")
    }

    function _adopt(parsed) {
        if (root._loaded) return
        root.values = Object.assign({}, root.defaults, parsed)
        root._loaded = true
        root.loaded()
    }

    Timer {
        id: saveTimer
        interval: 300
        onTriggered: storeFile.setText(JSON.stringify(root.values, null, 2) + "\n")
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
        running: true
        onExited: storeFile.reload()
    }

    FileView {
        id: storeFile
        path: root.filePath
        printErrors: false

        onLoaded: {
            try {
                root._adopt(JSON.parse(text()))
            } catch (e) {
                console.warn("Persist: failed to parse", root.fileName + ":", e)
                root._adopt({})
            }
        }

        onLoadFailed: root._adopt({})
    }
}
