import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../../config"
import "../../services"
import "../common"

RowLayout {
    id: root
    spacing: Appearance.spacingSmall

    property bool shown: true

    property string screenName: ""

    readonly property var windows: {
        const all = Hyprland.toplevels.values
        if (!root.screenName) return all
        const out = []
        for (let i = 0; i < all.length; i++) {
            const mon = all[i].monitor
            if (!mon || mon.name === root.screenName) out.push(all[i])
        }
        return out
    }

    readonly property var pinKeys: {
        const out = []
        const pins = DockPins.entries
        for (let i = 0; i < pins.length; i++) {
            const e = pins[i]
            const keys = []
            if (e.startupClass) keys.push(String(e.startupClass).toLowerCase())
            if (e.id) keys.push(String(e.id).toLowerCase())
            if (e.name) keys.push(String(e.name).toLowerCase().replace(/ /g, ""))
            out.push({ entry: e, keys: keys })
        }
        return out
    }

    function _matchesPin(appId, keys) {
        if (!appId) return false
        const want = String(appId).toLowerCase()
        const squashed = want.replace(/ /g, "")
        for (let i = 0; i < keys.length; i++) {
            if (keys[i] === want || keys[i] === squashed) return true
        }
        return false
    }

    readonly property var items: {
        const out = []
        const claimed = {}

        for (let i = 0; i < root.pinKeys.length; i++) {
            const pin = root.pinKeys[i]
            const mine = []
            for (let w = 0; w < root.windows.length; w++) {
                const win = root.windows[w]
                const appId = win.wayland ? win.wayland.appId : ""
                if (root._matchesPin(appId, pin.keys)) {
                    mine.push(win)
                    claimed[win.address] = true
                }
            }
            out.push({ pinned: true, entry: pin.entry, entryId: pin.entry.id, windows: mine })
        }

        for (let w = 0; w < root.windows.length; w++) {
            const win = root.windows[w]
            if (claimed[win.address]) continue
            const appId = win.wayland ? win.wayland.appId : ""
            const match = Apps.entryForAppId(appId)
            out.push({
                pinned: false, entry: match,
                entryId: match ? match.id : "",
                windows: [win]
            })
        }
        return out
    }

    Repeater {
        model: root.items

        Rectangle {
            id: pill
            required property var modelData
            required property int index

            readonly property var windows: pill.modelData.windows
            readonly property bool running: pill.windows.length > 0
            readonly property bool active: {
                for (let i = 0; i < pill.windows.length; i++) {
                    if (pill.windows[i].activated) return true
                }
                return false
            }
            readonly property bool hovered: fx.containsMouse

            readonly property string appId: pill.running && pill.windows[0].wayland
                ? pill.windows[0].wayland.appId : ""
            readonly property string iconSource: pill.modelData.entry
                ? pill.modelData.entry.icon
                : pill.appId
            readonly property string label: pill.modelData.entry
                ? pill.modelData.entry.name
                : (pill.running ? (pill.windows[0].title || "") : "")

            implicitWidth: 44
            implicitHeight: 44
            radius: Appearance.radiusNormal
            color: active ? Colors.surfaceContainerHigh : (hovered ? Colors.surfaceContainer : "transparent")
            Behavior on color { ColorAnimation { duration: Appearance.animFast } }

            opacity: root.shown ? (pill.running ? 1 : 0.55) : 0
            Behavior on opacity { Anim {} }

            scale: fx.gestureScale
            Behavior on scale { Anim { duration: Appearance.animFast } }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: "#ffffff"
                opacity: fx.flashOpacity
            }

            Text {
                anchors.centerIn: parent
                visible: icon.status !== Image.Ready
                text: pill.label ? pill.label.charAt(0).toUpperCase() : "?"
                color: Colors.textSecondary
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.fontSizeLarge
            }

            Image {
                id: icon
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2
                width: 28
                height: 28
                source: pill.iconSource ? "image://icon/" + pill.iconSource : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                spacing: 2

                Repeater {
                    model: Math.min(pill.windows.length, 3)

                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        color: pill.active ? Colors.primary : Colors.textSecondary
                        Behavior on color { ColorAnimation { duration: Appearance.animFast } }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.MiddleButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.MiddleButton) {
                        if (pill.running) Compositor.closeWindow(pill.windows[0].address)
                        return
                    }
                    if (pill.modelData.entryId !== "") DockPins.toggle(pill.modelData.entryId)
                }
            }

            PressFx {
                id: fx
                anchors.fill: parent

                onActivated: {
                    if (!pill.running) {
                        Apps.launch(pill.modelData.entry)
                        return
                    }
                    let next = 0
                    for (let i = 0; i < pill.windows.length; i++) {
                        if (pill.windows[i].activated) { next = (i + 1) % pill.windows.length; break }
                    }
                    Compositor.focusWindow(pill.windows[next].address)
                }
            }
        }
    }
}
