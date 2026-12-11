import QtQuick
import "../../config"

MouseArea {
    id: root

    hoverEnabled: true
    cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

    property real hoverScale: Appearance.hoverScale
    property real pressScale: Appearance.pressScale

    property real popScale: 1.0
    readonly property real gestureScale: root.popScale

    property real flashOpacity: 0.0
    property int flashDuration: Appearance.animSlow
    property real popOvershoot: Appearance.overshootPop

    signal activated()

    activeFocusOnTab: root.enabled

    property real focusRadius: Appearance.radiusNormal
    property color focusColor: Colors.primary

    FocusRing {
        anchors.fill: parent
        radius: root.focusRadius
        ringColor: root.focusColor
        active: root.activeFocus
    }

    Keys.onPressed: (event) => {
        if (event.isAutoRepeat) return
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root._activate()
            event.accepted = true
        }
    }

    function _activate() {
        popAnim.restart()
        root.flashOpacity = 0.35
        flashAnim.restart()
        root.activated()
    }

    SequentialAnimation {
        id: popAnim
        NumberAnimation {
            target: root
            property: "popScale"
            to: Appearance.pressDip
            duration: Appearance.animInstant
            easing.type: Easing.Bezier
            easing.bezierCurve: Appearance.easeAccelerate
        }
        NumberAnimation {
            target: root
            property: "popScale"
            to: 1.0
            duration: Appearance.animSlow
            easing.type: Easing.OutBack
            easing.overshoot: root.popOvershoot
        }
    }

    PropertyAnimation {
        id: flashAnim
        target: root
        property: "flashOpacity"
        to: 0.0
        duration: root.flashDuration
        easing.type: Easing.Bezier
        easing.bezierCurve: Appearance.easeAccelerate
    }

    onClicked: root._activate()
}
