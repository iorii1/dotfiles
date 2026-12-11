pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property var handle: null

    property real anchorX: 0
    property real anchorY: 0

    readonly property bool open: root.handle !== null

    function show(menuHandle, x, y) {
        if (!menuHandle) return
        root.anchorX = x
        root.anchorY = y
        root.handle = menuHandle
    }

    function hide() {
        root.handle = null
    }
}
