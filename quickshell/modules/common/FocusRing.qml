import QtQuick
import "../../config"

Rectangle {
    id: root
    property bool active: false
    property color ringColor: Colors.primary

    radius: Appearance.radiusNormal
    color: "transparent"
    border.width: 2
    border.color: root.ringColor
    opacity: root.active ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { Anim { duration: Appearance.animFast } }
}
