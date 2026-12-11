import QtQuick
import "../../config"

NumberAnimation {
    duration: Appearance.animNormal
    easing.type: Easing.OutBack
    easing.overshoot: Appearance.overshootCard
}
