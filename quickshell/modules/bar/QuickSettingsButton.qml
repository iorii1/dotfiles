import QtQuick
import "../../config"
import "../../services"
import "../common"

BarButton {
    id: root
    readonly property bool anyActive: IdleInhibit.keepAwake || NightLight.enabled || Notifications.dnd

    icon: ""
    iconColor: anyActive ? Colors.primary : Colors.textPrimary
    implicitW: 26
    onActivated: UiState.toggle("quickSettings")

    Rectangle {
        width: 6
        height: 6
        radius: 3
        color: Colors.primary
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: -1
        anchors.rightMargin: -1
        scale: root.anyActive ? 1.0 : 0.0
        Behavior on scale { PopAnim { easing.overshoot: Appearance.overshootPop } }
    }
}
