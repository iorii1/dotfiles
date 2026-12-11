import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"
import "../../services"
import "../common"

ShellPanel {
    id: captureWindow

    IpcHandler {
        target: "capture"
        function region(): void { Capture.region() }
        function output(): void { Capture.output() }
        function screen(): void { Capture.screen() }
        function window(): void { Capture.window() }
        function record(): void { Capture.toggleRecording() }

        function copy(): void { Capture.copyShot() }
        function save(): void { Capture.saveShot() }
        function annotate(): void { Capture.annotateShot() }
        function close(): void { Capture.discard() }
    }

    open: Capture.pending !== ""
    onDismissed: Capture.discard()

    PopupCard {
        id: card
        anchors.centerIn: parent
        readonly property int previewMax: 600
        width: Math.min(card.previewMax, Math.max(320, preview.implicitWidth))
            + Appearance.spacingLarge * 2
        height: contentColumn.implicitHeight + Appearance.spacingLarge * 2
        elevation: 2

        shown: captureWindow.open

        ColumnLayout {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Appearance.spacingLarge
            spacing: Appearance.spacingNormal

            Image {
                id: preview
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: card.previewMax
                Layout.maximumHeight: 340
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                cache: false
                source: Capture.pending ? "file://" + Capture.pending : ""

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.width: 1
                    border.color: Colors.alpha(Colors.outline, 0.4)
                    radius: Appearance.radiusSmall
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.spacingSmall

                CaptureButton {
                    label: "Copy"
                    icon: ""
                    accent: true
                    onActivated: Capture.copyShot()
                }

                CaptureButton {
                    label: "Save"
                    icon: ""
                    onActivated: Capture.saveShot()
                }

                CaptureButton {
                    label: "Annotate"
                    icon: ""
                    onActivated: Capture.annotateShot()
                }

                Item { Layout.fillWidth: true }

                CaptureButton {
                    label: "Discard"
                    icon: ""
                    danger: true
                    onActivated: Capture.discard()
                }
            }
        }
    }
}
