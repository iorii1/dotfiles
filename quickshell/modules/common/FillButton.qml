import QtQuick
import QtQuick.Layouts
import "../../config"

Item {
    id: root
    implicitWidth: 160
    implicitHeight: 64

    property string label: "HOLD"
    property string icon: ""
    property color accentColor: Colors.primary
    property color baseColor: Colors.surfaceContainer
    property color accentTextColor: Colors.primaryText
    property int fillDuration: 900
    property int autoResetTimeout: 1400

    property bool requireConfirm: false
    property string confirmLabel: "Confirm?"
    property bool awaitingConfirm: false

    signal triggered()

    property alias focusItem: ma
    property var prevFocus: null
    property var nextFocus: null

    function takeFocus() {
        ma.forceActiveFocus()
    }

    property real fillLevel: 0.0
    property bool isTriggered: false
    readonly property bool hovered: ma.containsMouse

    property bool active: false
    property int entranceDelay: 0
    scale: 0.6
    opacity: 0.0

    onActiveChanged: {
        if (root.active) {
            entranceAnim.restart()
        } else {
            root.scale = 0.6
            root.opacity = 0.0
            root.reset()
        }
    }

    PopIn { id: entranceAnim; target: root; delay: root.entranceDelay; fromScale: 0.6 }

    function reset() {
        resetTimer.stop()
        confirmTimer.stop()
        root.isTriggered = false
        root.awaitingConfirm = false
        fillAnim.stop()
        drainAnim.restart()
    }

    Rectangle {
        id: shape
        anchors.fill: parent
        radius: Appearance.radiusNormal
        color: root.baseColor
        clip: true

        scale: (ma.pressed && !root.isTriggered) ? Appearance.pressScaleSubtle : (root.hovered ? Appearance.hoverScaleSubtle : 1.0)
        Behavior on scale { Anim { duration: Appearance.animFast } }

        border.color: root.awaitingConfirm ? root.accentColor : Colors.outline
        border.width: root.awaitingConfirm ? 2 : 1
        Behavior on border.color { ColorAnimation { duration: Appearance.animFast } }

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * root.fillLevel
            color: root.accentColor
            Behavior on color { ColorAnimation { duration: Appearance.animFast } }
        }

        Rectangle {
            anchors.fill: parent
            color: "#ffffff"
            opacity: root.isTriggered ? 0.45 : 0.0
            Behavior on opacity { Anim {} }
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: Appearance.spacingSmall

            Text {
                visible: root.icon !== ""
                text: root.icon
                color: root.fillLevel > 0.5 ? root.accentTextColor : Colors.textPrimary
                font.family: Appearance.fontFamilyIcons
                font.pixelSize: Appearance.fontSizeLarge
                Behavior on color { ColorAnimation { duration: Appearance.animFast } }
            }

            Text {
                text: root.awaitingConfirm ? root.confirmLabel : root.label
                color: root.fillLevel > 0.5 ? root.accentTextColor : Colors.textPrimary
                font.family: Appearance.fontFamily
                font.bold: true
                font.pixelSize: Appearance.fontSizeNormal
                Behavior on color { ColorAnimation { duration: Appearance.animFast } }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            enabled: !root.isTriggered
            cursorShape: root.isTriggered ? Qt.ArrowCursor : Qt.PointingHandCursor
            activeFocusOnTab: !root.isTriggered
            KeyNavigation.left: root.prevFocus
            KeyNavigation.right: root.nextFocus

            onPressed: { drainAnim.stop(); fillAnim.restart() }
            onReleased: { if (!root.isTriggered) { fillAnim.stop(); drainAnim.restart() } }
            onCanceled: { if (!root.isTriggered) { fillAnim.stop(); drainAnim.restart() } }

            readonly property var _holdKeys: [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter]

            Keys.onPressed: (event) => {
                if (event.isAutoRepeat || root.isTriggered) return
                if (ma._holdKeys.indexOf(event.key) === -1) return
                drainAnim.stop()
                fillAnim.restart()
                event.accepted = true
            }

            Keys.onReleased: (event) => {
                if (event.isAutoRepeat) return
                if (ma._holdKeys.indexOf(event.key) === -1) return
                if (!root.isTriggered) { fillAnim.stop(); drainAnim.restart() }
                event.accepted = true
            }
        }

        FocusRing {
            anchors.fill: parent
            radius: shape.radius
            active: ma.activeFocus
        }

        NumberAnimation {
            id: fillAnim
            target: root
            property: "fillLevel"
            to: 1.0
            duration: root.fillDuration * (1.0 - root.fillLevel)
            easing.type: Easing.InSine
            onFinished: {
                if (root.fillLevel >= 0.999) {
                    if (root.requireConfirm && !root.awaitingConfirm) {
                        root.awaitingConfirm = true
                        confirmTimer.restart()
                        drainAnim.restart()
                    } else {
                        root.isTriggered = true
                        root.awaitingConfirm = false
                        confirmTimer.stop()
                        root.triggered()
                        resetTimer.restart()
                    }
                }
            }
        }

        NumberAnimation {
            id: drainAnim
            target: root
            property: "fillLevel"
            to: 0.0
            duration: 500 * root.fillLevel
            easing.type: Easing.Bezier
            easing.bezierCurve: Appearance.easeStandard
        }

        Timer {
            id: resetTimer
            interval: root.autoResetTimeout
            onTriggered: root.reset()
        }

        Timer {
            id: confirmTimer
            interval: 3000
            onTriggered: root.awaitingConfirm = false
        }
    }
}
