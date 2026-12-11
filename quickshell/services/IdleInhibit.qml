pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string helper: Quickshell.env("HOME") + "/.local/bin/qs-keep-awake"

    readonly property bool keepAwake: helperProc.running

    property string lastError: ""

    function toggle() {
        if (root.keepAwake) root.release()
        else root.inhibit()
    }

    function inhibit() {
        if (helperProc.running) return
        root.lastError = ""
        helperProc.running = true
    }

    function release() {
        helperProc.running = false
    }

    Process {
        id: helperProc
        command: [root.helper]

        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") root.lastError = text.trim()
        }

        onExited: (code) => {
            if (code !== 0 && root.lastError === "") {
                root.lastError = "keep-awake helper exited with " + code
            }
        }
    }
}
