import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../config"
import "../../services"
import "../common"

ShellPanel {
    id: clipWindow

    name: "clipboard"

    property string query: ""

    onQueryChanged: list.currentIndex = 0

    ipcTarget: "clipboard"

    onVisibleChanged: if (visible) Clipboard.refresh()

    function _step(delta) {
        const n = list.count
        if (n === 0) return
        list.currentIndex = ((list.currentIndex + delta) % n + n) % n
    }

    function _activateCurrent() {
        if (list.currentItem) list.currentItem.activate()
    }

    onOpenChanged: {
        if (!open) return
        clipWindow.query = ""
        list.currentIndex = 0
        search.forceActiveFocus()
    }

    PopupCard {
        id: card
        width: 460
        height: Math.min(420, 76 + list.contentHeight)
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.22

        shown: UiState.isOpen("clipboard")

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.spacingNormal
            spacing: Appearance.spacingSmall

            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.spacingSmall

                Text {
                    Layout.fillWidth: true
                    text: "Clipboard History"
                    color: Colors.textPrimary
                    font.family: Appearance.fontFamily
                    font.bold: true
                    font.pixelSize: Appearance.fontSizeNormal
                }

                Text {
                    text: "Clear"
                    visible: Clipboard.entries.length > 0
                    color: clearFx.containsMouse ? Colors.error : Colors.textSecondary
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSizeSmall
                    Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                    scale: clearFx.gestureScale
                    Behavior on scale { Anim { duration: Appearance.animFast } }

                    PressFx {
                        id: clearFx
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverScale: 1.0
                        pressScale: Appearance.pressScaleSubtle
                        onActivated: Clipboard.clearAll()
                    }
                }
            }

            TextField {
                id: search
                Layout.fillWidth: true
                placeholder: "Search clipboard…"
                icon: "\uf002"
                onTextChanged: clipWindow.query = text

                Keys.onDownPressed: clipWindow._step(1)
                Keys.onUpPressed: clipWindow._step(-1)
                Keys.onReturnPressed: clipWindow._activateCurrent()
                Keys.onEnterPressed: clipWindow._activateCurrent()
                Keys.onEscapePressed: UiState.hide("clipboard")
                Keys.onPressed: (event) => {
                    if (event.key !== Qt.Key_Delete) return
                    if (list.currentItem) {
                        Clipboard.remove(list.currentItem.modelData.id)
                        event.accepted = true
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.outline; opacity: 0.4 }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: Clipboard.filtered(clipWindow.query)
                spacing: 2
                highlightMoveDuration: Appearance.animFast

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: list.width
                    height: row.modelData.isImage ? 52 : 40
                    radius: Appearance.radiusSmall
                    color: (itemFx.containsMouse || row.ListView.isCurrentItem)
                        ? Colors.surfaceContainer : "transparent"
                    clip: true
                    Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                    scale: Appearance.popFromScale
                    opacity: 0
                    transformOrigin: Item.Left

                    Component.onCompleted: entranceAnim.start()
                    PopIn { id: entranceAnim; target: row; delay: Appearance.staggerDelay(row.index) }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Appearance.spacingNormal
                        anchors.rightMargin: Appearance.spacingNormal
                        spacing: Appearance.spacingSmall

                        Image {
                            visible: row.modelData.isImage
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            source: row.modelData.isImage ? "file://" + Clipboard.thumbDir + "/" + row.modelData.id : ""

                            Rectangle {
                                anchors.fill: parent
                                color: "transparent"
                                border.width: 1
                                border.color: Colors.outline
                                opacity: 0.35
                            }
                        }

                        Text {
                            visible: !row.modelData.isImage
                            text: "\uf0ea"
                            color: Colors.textSecondary
                            font.family: Appearance.fontFamilyIcons
                            font.pixelSize: Appearance.fontSizeNormal
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.isImage ? "Image" : row.modelData.preview
                            color: Colors.textPrimary
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.fontSizeSmall
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: itemFx.containsMouse || row.ListView.isCurrentItem
                                || Clipboard.isPinned(row.modelData.id)
                            text: ""
                            color: Clipboard.isPinned(row.modelData.id)
                                ? Colors.primary
                                : (pinFx.containsMouse ? Colors.textPrimary : Colors.textSecondary)
                            font.family: Appearance.fontFamilyIcons
                            font.pixelSize: Appearance.fontSizeSmall
                            Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                            scale: pinFx.gestureScale
                            Behavior on scale { Anim { duration: Appearance.animFast } }

                            PressFx {
                                id: pinFx
                                anchors.fill: parent
                                anchors.margins: -6
                                onActivated: Clipboard.togglePin(row.modelData)
                            }
                        }

                        Text {
                            visible: itemFx.containsMouse || row.ListView.isCurrentItem
                            text: ""
                            color: delFx.containsMouse ? Colors.error : Colors.textSecondary
                            font.family: Appearance.fontFamilyIcons
                            font.pixelSize: Appearance.fontSizeSmall
                            Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                            scale: delFx.gestureScale
                            Behavior on scale { Anim { duration: Appearance.animFast } }

                            PressFx {
                                id: delFx
                                anchors.fill: parent
                                anchors.margins: -6
                                popOvershoot: 2.4
                                onActivated: Clipboard.remove(row.modelData.id)
                            }
                        }
                    }

                    Rectangle {
                        id: copyFlash
                        anchors.fill: parent
                        radius: row.radius
                        color: "#ffffff"
                        opacity: 0
                    }

                    Timer {
                        id: closeTimer
                        interval: 180
                        onTriggered: UiState.hide("clipboard")
                    }

                    NumberAnimation {
                        id: flashFade
                        target: copyFlash
                        property: "opacity"
                        to: 0
                        duration: Appearance.animNormal
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Appearance.easeAccelerate
                    }

                    function activate() {
                        Clipboard.select(row.modelData.id)
                        copyFlash.opacity = 0.5
                        flashFade.restart()
                        closeTimer.restart()
                    }

                    MouseArea {
                        id: itemFx
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            list.currentIndex = row.index
                            row.activate()
                        }
                    }
                }
            }
        }
    }
}
