import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../../config"
import "../../services"
import "../common"

Scope {
    IpcHandler {
        target: "dock"
        function toggle(): void { UiState.toggle("dock") }
        function open(): void { UiState.show("dock") }
        function close(): void { UiState.hide("dock") }
    }

    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen
            required property var modelData

            readonly property int dockHeight: 60
            readonly property int bottomMargin: Appearance.spacingSmall
            readonly property int zoneWidth: 400
            readonly property int stripHeight: 4
            readonly property bool hasWindows: {
                const all = Hyprland.toplevels.values
                const name = perScreen.modelData ? perScreen.modelData.name : ""
                for (let i = 0; i < all.length; i++) {
                    const mon = all[i].monitor
                    if (!mon || !name || mon.name === name) return true
                }
                return false
            }
            readonly property bool enabled: BarConfig.showDock

            property bool hovered: false
            readonly property bool hasContent: perScreen.hasWindows || DockPins.pinned.length > 0
            readonly property bool revealed: hasContent && (hovered || UiState.isOpen("dock"))

            function reveal() {
                hovered = true
                hideTimer.stop()
            }

            Timer {
                id: hideTimer
                interval: 400
                onTriggered: cursorCheck.running = true
            }

            Process {
                id: cursorCheck
                command: ["hyprctl", "cursorpos"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const mon = perScreen.modelData
                        const parts = text.trim().split(",")
                        const cx = parseInt(parts[0])
                        const cy = parseInt(parts[1])

                        if (!mon || parts.length < 2 || isNaN(cx) || isNaN(cy)) {
                            perScreen.hovered = false
                            return
                        }

                        const bandTop = mon.y + mon.height
                            - perScreen.dockHeight - perScreen.bottomMargin
                        const centre = mon.x + mon.width / 2
                        const half = Math.max(dockWindow.width, perScreen.zoneWidth) / 2

                        const inside = cy >= bandTop
                            && cx >= centre - half && cx <= centre + half

                        if (inside) hideTimer.restart()
                        else perScreen.hovered = false
                    }
                }
            }

            onEnabledChanged: if (!enabled) perScreen.hovered = false
            onHasWindowsChanged: if (!hasWindows) perScreen.hovered = false

            PanelWindow {
                screen: perScreen.modelData
                visible: perScreen.enabled
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "quickshell-dock"
                exclusionMode: ExclusionMode.Ignore
                focusable: false
                color: "transparent"

                anchors { bottom: true }
                implicitWidth: perScreen.zoneWidth
                implicitHeight: perScreen.stripHeight

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: perScreen.reveal()
                    onExited: hideTimer.restart()
                }
            }

            PanelWindow {
                id: dockWindow
                screen: perScreen.modelData
                visible: perScreen.enabled && perScreen.revealed
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "quickshell-dock"
                exclusionMode: ExclusionMode.Ignore
                focusable: false
                color: "transparent"

                anchors { bottom: true }
                margins.bottom: perScreen.stripHeight
                implicitWidth: Math.max(items.implicitWidth + Appearance.spacingNormal * 2,
                                        perScreen.zoneWidth)
                implicitHeight: perScreen.dockHeight + perScreen.bottomMargin
                    - perScreen.stripHeight

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: hideTimer.stop()
                    onExited: hideTimer.restart()
                }

                PopupCard {
                    id: card
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    width: items.implicitWidth + Appearance.spacingNormal * 2
                    height: perScreen.dockHeight

                    Behavior on width { Anim {} }

                    DockItems {
                        id: items
                        anchors.centerIn: parent
                        shown: perScreen.revealed
                        screenName: perScreen.modelData ? perScreen.modelData.name : ""
                    }
                }
            }
        }
    }
}
