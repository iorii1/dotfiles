import QtQuick
import "../../config"
import "../../services"
import "../common"

BarButton {
    id: root
    readonly property int count: Notifications.active.count
    readonly property bool badgeVisible: count > 0 && !Notifications.dnd

    icon: Notifications.dnd ? "" : ""
    iconColor: Notifications.dnd ? Colors.textSecondary
        : (count > 0 ? Colors.primary : Colors.textPrimary)
    implicitW: 26
    onActivated: UiState.toggle("notificationCenter")

    Rectangle {
        width: 14
        height: 14
        radius: 7
        color: Colors.error
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: -2
        anchors.rightMargin: -4
        scale: root.badgeVisible ? 1.0 : 0.0
        Behavior on scale { PopAnim { easing.overshoot: Appearance.overshootPop } }

        Text {
            anchors.centerIn: parent
            text: root.count > 9 ? "9+" : root.count
            color: Colors.errorText
            font.pixelSize: 9
            font.bold: true
        }
    }
}
