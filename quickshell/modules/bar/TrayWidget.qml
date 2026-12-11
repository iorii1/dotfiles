import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../config"
import "../../services"
import "../common"

Item {
    id: root

    implicitWidth: SystemTray.items.values.length > 0 ? row.implicitWidth : 0
    implicitHeight: 20
    clip: true

    Behavior on implicitWidth { Anim {} }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: Appearance.spacingSmall

        Repeater {
            model: SystemTray.items

            Item {
                id: trayItem
                required property var modelData

                width: 18
                height: 18

                opacity: 0
                Component.onCompleted: fadeIn.start()
                NumberAnimation {
                    id: fadeIn
                    target: trayItem
                    property: "opacity"
                    to: 1.0
                    duration: Appearance.animNormal
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Appearance.easeDecelerate
                }

                scale: fx.gestureScale
                Behavior on scale { Anim { duration: Appearance.animFast } }

                IconImage {
                    anchors.fill: parent
                    source: trayItem.modelData.icon
                    asynchronous: true
                }

                function openMenu() {
                    if (!trayItem.modelData.hasMenu) return
                    const p = trayItem.mapToItem(null, 0, trayItem.height)
                    Menu.show(trayItem.modelData.menu, p.x - 8, p.y + BarConfig.barMargin + 4)
                }

                PressFx {
                    id: fx
                    anchors.fill: parent
                    anchors.margins: -4

                    onActivated: {
                        if (trayItem.modelData.onlyMenu) trayItem.openMenu()
                        else trayItem.modelData.activate()
                    }

                    onWheel: (wheel) => {
                        const dx = wheel.angleDelta.x
                        const dy = wheel.angleDelta.y
                        if (dy !== 0) trayItem.modelData.scroll(dy, false)
                        if (dx !== 0) trayItem.modelData.scroll(dx, true)
                        wheel.accepted = true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton | Qt.MiddleButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.MiddleButton) {
                            trayItem.modelData.secondaryActivate()
                            return
                        }
                        if (trayItem.modelData.hasMenu) trayItem.openMenu()
                        else trayItem.modelData.secondaryActivate()
                    }
                }
            }
        }
    }
}
