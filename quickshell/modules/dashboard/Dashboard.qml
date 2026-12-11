import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"
import "../../services"
import "../common"

ShellPanel {
    id: dashWindow

    name: "dashboard"

    ipcTarget: "dashboard"

    PopupCard {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: Appearance.spacingLarge
        readonly property int restY: BarConfig.barHeight + BarConfig.barMargin + Appearance.spacingSmall
        width: 300
        height: contentColumn.implicitHeight + Appearance.spacingNormal * 2

        shown: UiState.isOpen("dashboard")
        y: UiState.isOpen("dashboard") ? restY : restY - 12
        transformOrigin: Item.TopRight
        Behavior on y { Anim {} }
        Behavior on height { Anim {} }

        ColumnLayout {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Appearance.spacingNormal
            spacing: Appearance.spacingNormal

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: "System"
                    color: Colors.textPrimary
                    font.family: Appearance.fontFamily
                    font.bold: true
                    font.pixelSize: Appearance.fontSizeNormal
                }

                Text {
                    text: Resources.cpuCores > 0 ? Resources.cpuCores + " cores" : ""
                    color: Colors.textSecondary
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSizeSmall
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.outline; opacity: 0.4 }

            StatRow {
                Layout.fillWidth: true
                icon: ""
                label: "Processor"
                value: Math.round(Resources.cpuUsage * 100) + "%"
                fraction: Resources.cpuUsage
                warnAbove: 0.9
            }

            StatRow {
                Layout.fillWidth: true
                icon: ""
                label: "Memory"
                value: Resources.formatBytes(Resources.memoryUsed) + " / " + Resources.formatBytes(Resources.memoryTotal)
                fraction: Resources.memoryUsage
                warnAbove: 0.9
            }

            StatRow {
                Layout.fillWidth: true
                visible: Resources.temperature > 0
                icon: ""
                label: "Temperature"
                value: Math.round(Resources.temperature) + "°C"
                fraction: Math.max(0, (Resources.temperature - 30) / 70)
                warnAbove: (85 - 30) / 70
            }

            StatRow {
                Layout.fillWidth: true
                icon: ""
                label: "Disk"
                value: Resources.formatBytes(Resources.diskUsed) + " / " + Resources.formatBytes(Resources.diskTotal)
                fraction: Resources.diskUsage
                warnAbove: 0.9
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.outline; opacity: 0.4 }

            StatRow {
                Layout.fillWidth: true
                icon: ""
                label: "Download"
                value: Resources.formatRate(Resources.netRxRate)
                fraction: -1
            }

            StatRow {
                Layout.fillWidth: true
                icon: ""
                label: "Upload"
                value: Resources.formatRate(Resources.netTxRate)
                fraction: -1
            }
        }
    }
}
