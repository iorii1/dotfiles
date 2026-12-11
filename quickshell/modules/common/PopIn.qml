import QtQuick
import "../../config"

SequentialAnimation {
    id: root

    required property Item target

    property int delay: 0

    property real fromScale: Appearance.popFromScale
    property int scaleDuration: Appearance.animNormal
    property int opacityDuration: Appearance.animFast
    property real overshoot: Appearance.overshootPop

    PauseAnimation { duration: Math.max(0, root.delay) }
    ParallelAnimation {
        NumberAnimation {
            target: root.target
            property: "scale"
            from: root.fromScale
            to: 1.0
            duration: root.scaleDuration
            easing.type: Easing.OutBack
            easing.overshoot: root.overshoot
        }
        NumberAnimation {
            target: root.target
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: root.opacityDuration
            easing.type: Easing.Bezier
            easing.bezierCurve: Appearance.easeDecelerate
        }
    }
}
