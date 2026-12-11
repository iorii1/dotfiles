pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // Panel name -> open. Replaced wholesale on every change so bindings on
    // isOpen() re-evaluate. "dock" is deliberately not exclusive.
    property var panels: ({})

    readonly property var exclusive: [
        "powerMenu", "network", "bluetooth", "battery", "audio", "quickSettings",
        "dashboard", "calendar", "clipboard", "mediaPopup", "notificationCenter",
        "overview", "launcher", "settings"
    ]

    function isOpen(name) {
        return root.panels[name] === true
    }

    function show(name) {
        const next = Object.assign({}, root.panels)
        if (root.exclusive.indexOf(name) !== -1) {
            for (let i = 0; i < root.exclusive.length; i++) next[root.exclusive[i]] = false
        }
        next[name] = true
        root.panels = next
    }

    function hide(name) {
        if (!root.isOpen(name)) return
        const next = Object.assign({}, root.panels)
        next[name] = false
        root.panels = next
    }

    function toggle(name) {
        if (root.isOpen(name)) root.hide(name)
        else root.show(name)
    }

    function hideAll() {
        root.panels = ({})
    }
}
