import QtQuick
import QtQuick.Layouts
import "../../config"

Item {
    id: root

    property string label: ""
    property string icon: ""
    property var model: []

    property var textFor: (item) => String(item)
    property var isCurrent: (item) => false

    property bool expanded: false

    signal picked(var item)
    signal expandRequested()

    readonly property int count: root.model ? root.model.length : 0

    readonly property bool expandable: root.count > 1
    readonly property bool listOpen: root.expanded && root.expandable

    readonly property string currentText: {
        const m = root.model
        if (!m || m.length === 0) return "None"
        for (let i = 0; i < m.length; i++) {
            if (root.isCurrent(m[i])) return root.textFor(m[i])
        }
        return root.textFor(m[0])
    }

    readonly property int headerHeight: 30

    implicitHeight: root.headerHeight
        + (root.listOpen ? column.spacing + list.implicitHeight : 0)
    Behavior on implicitHeight { Anim {} }

    Column {
        id: column
        width: parent.width
        spacing: 2

        Item {
            width: parent.width
            height: root.headerHeight

            Rectangle {
                anchors.fill: parent
                radius: Appearance.radiusSmall
                color: (headerFx.containsMouse && root.expandable)
                    ? Colors.alpha(Colors.surfaceContainerHigh, Appearance.layerOpacity)
                    : "transparent"
                Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "#ffffff"
                    opacity: headerFx.flashOpacity
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Appearance.spacingSmall
                anchors.rightMargin: Appearance.spacingSmall
                spacing: Appearance.spacingSmall

                Text {
                    visible: root.icon !== ""
                    text: root.icon
                    color: Colors.textSecondary
                    font.family: Appearance.fontFamilyIcons
                    font.pixelSize: Appearance.fontSizeSmall
                }

                Text {
                    text: root.label
                    color: Colors.textSecondary
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSizeSmall
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: root.currentText
                    color: Colors.textPrimary
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSizeSmall
                    elide: Text.ElideLeft
                }

                Text {
                    visible: root.expandable
                    text: ""
                    color: Colors.textSecondary
                    font.family: Appearance.fontFamilyIcons
                    font.pixelSize: Appearance.fontSizeSmall
                    rotation: root.expanded ? 180 : 0
                    Behavior on rotation { Anim { duration: Appearance.animFast } }
                }
            }

            PressFx {
                id: headerFx
                anchors.fill: parent
                enabled: root.expandable
                hoverScale: 1.0
                pressScale: Appearance.pressScaleSubtle
                focusRadius: Appearance.radiusSmall
                onActivated: root.expandRequested()
            }
        }

        Item {
            width: parent.width
            clip: true
            height: root.listOpen ? list.implicitHeight : 0
            opacity: root.listOpen ? 1 : 0
            Behavior on height { Anim {} }
            Behavior on opacity { Anim { duration: Appearance.animFast } }

            Column {
                id: list
                width: parent.width
                spacing: 1

                Repeater {
                    model: root.model

                    Item {
                        id: entry
                        required property var modelData
                        width: parent ? parent.width : 0
                        height: 28

                        readonly property bool current: root.isCurrent(entry.modelData)

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: Appearance.spacingNormal
                            radius: Appearance.radiusSmall
                            color: entry.current
                                ? Colors.alpha(Colors.primary, 0.18)
                                : (entryFx.containsMouse
                                    ? Colors.alpha(Colors.surfaceContainerHigh, Appearance.layerOpacity)
                                    : "transparent")
                            Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: "#ffffff"
                                opacity: entryFx.flashOpacity
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Appearance.spacingSmall
                                anchors.rightMargin: Appearance.spacingSmall
                                spacing: Appearance.spacingSmall

                                Text {
                                    Layout.fillWidth: true
                                    text: root.textFor(entry.modelData)
                                    color: entry.current ? Colors.textPrimary : Colors.textSecondary
                                    font.family: Appearance.fontFamily
                                    font.pixelSize: Appearance.fontSizeSmall
                                    font.bold: entry.current
                                    elide: Text.ElideRight
                                }

                                Text {
                                    visible: entry.current
                                    text: ""
                                    color: Colors.primary
                                    font.family: Appearance.fontFamilyIcons
                                    font.pixelSize: Appearance.fontSizeSmall
                                }
                            }
                        }

                        PressFx {
                            id: entryFx
                            anchors.fill: parent
                            anchors.leftMargin: Appearance.spacingNormal
                            hoverScale: 1.0
                            pressScale: Appearance.pressScaleSubtle
                            focusRadius: Appearance.radiusSmall
                            onActivated: root.picked(entry.modelData)
                        }
                    }
                }
            }
        }
    }
}
