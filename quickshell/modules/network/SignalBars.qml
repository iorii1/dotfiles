import QtQuick
import "../../config"

Item {
    id: root

    property real strength: 0     // 0..1
    property bool active: false

    implicitWidth: 14
    implicitHeight: 12

    Row {
        anchors.centerIn: parent
        spacing: 1.5

        Repeater {
            model: 4

            Rectangle {
                required property int index
                width: 2
                height: 3 + index * 2.5
                anchors.bottom: parent.bottom
                radius: 1
                color: root.active ? Colors.primary : Colors.textSecondary
                opacity: root.strength >= (index + 1) / 4 ? 1 : 0.22
                Behavior on opacity { NumberAnimation { duration: Appearance.animFast } }
            }
        }
    }
}
