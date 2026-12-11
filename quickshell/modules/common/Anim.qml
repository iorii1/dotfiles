import QtQuick
import "../../config"

NumberAnimation {
    duration: Appearance.animNormal
    easing.type: Easing.Bezier
    easing.bezierCurve: Appearance.easeStandard
}
