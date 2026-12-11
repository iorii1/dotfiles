pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: false

    property int dayTemp: 6500
    property int nightTemp: 4000

    readonly property real latitude: Weather.latitude
    readonly property real longitude: Weather.longitude
    readonly property bool hasLocation: Weather.hasLocation

    Persist {
        id: store
        fileName: "nightlight.json"
        defaults: ({ enabled: false, dayTemp: 6500, nightTemp: 4000 })
        onLoaded: {
            root.dayTemp = store.value("dayTemp") || 6500
            root.nightTemp = store.value("nightTemp") || 4000
            if (store.value("enabled") === true) root.start()
            else root.refresh()
        }
    }

    function _persist() {
        store.patch({ enabled: root.enabled, dayTemp: root.dayTemp, nightTemp: root.nightTemp })
    }

    function toggle() {
        if (root.enabled) root.stop()
        else root.start()
    }

    function start() {
        const args = ["wlsunset", "-t", String(root.nightTemp), "-T", String(root.dayTemp)]
        if (root.hasLocation) {
            args.push("-l", String(root.latitude), "-L", String(root.longitude))
        } else {
            args.push("-S", "07:00", "-s", "19:00")
        }
        startProc.command = ["bash", "-c",
            "pkill -x wlsunset 2>/dev/null; sleep 0.2; setsid -f " + args.join(" ") + " >/dev/null 2>&1"]
        startProc.running = true
        root.enabled = true
        root._persist()
    }

    function stop() {
        stopProc.running = true
        root.enabled = false
        root._persist()
    }

    function refresh() {
        if (!checkProc.running) checkProc.running = true
    }

    function setTemps(night, day) {
        root.nightTemp = night
        root.dayTemp = day
        root._persist()
        if (root.enabled) root.start()
    }

    Process { id: startProc }
    Process { id: stopProc; command: ["bash", "-c", "pkill -x wlsunset 2>/dev/null || true"] }

    Process {
        id: checkProc
        command: ["bash", "-c", "pgrep -x wlsunset >/dev/null && echo on || echo off"]
        stdout: StdioCollector {
            onStreamFinished: root.enabled = (text.trim() === "on")
        }
    }
}
