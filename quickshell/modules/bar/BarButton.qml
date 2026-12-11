import QtQuick
import "../../config"
import "../common"

// Icon button for the bar: glyph, press feedback, click/flash via PressFx.
// Extra children (badges, dots) go in the overlay layer on top of the glyph.
Item {
    id: root

    property string icon: ""
    property color iconColor: Colors.textPrimary
    property int iconSize: Appearance.fontSizeLarge
    property int implicitW: 22

    readonly property bool hovered: fx.containsMouse

    signal activated()

    default property alias content: layer.data

    implicitWidth: root.implicitW
    implicitHeight: 20

    scale: fx.gestureScale
    Behavior on scale { Anim { duration: Appearance.animFast } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -6
        radius: 8
        color: "#ffffff"
        opacity: fx.flashOpacity
    }

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.iconColor
        font.family: Appearance.fontFamilyIcons
        font.pixelSize: root.iconSize
        Behavior on color { ColorAnimation { duration: Appearance.animFast } }
    }

    Item {
        id: layer
        anchors.fill: parent
    }

    PressFx {
        id: fx
        anchors.fill: parent
        anchors.margins: -4
        onActivated: root.activated()
    }
}
