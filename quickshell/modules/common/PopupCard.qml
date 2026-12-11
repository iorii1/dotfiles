import QtQuick
import QtQuick.Effects
import "../../config"

Item {
    id: root

    default property alias content: bg.data

    property alias radius: bg.radius
    property real elevation: 1.0

    // Entrance: fade/scale in when shown, out when hidden. Leave true for
    // cards that are not panels (notification cards, dock, overview tiles).
    property bool shown: true
    opacity: root.shown ? 1 : 0
    scale: root.shown ? 1 : Appearance.popupFromScale
    Behavior on opacity { Anim {} }
    Behavior on scale { PopAnim {} }

    MultiEffect {
        anchors.fill: bg
        source: bg
        shadowEnabled: root.elevation > 0
        shadowColor: Appearance.shadowColor
        shadowOpacity: Appearance.elevationOpacity * root.elevation
        shadowBlur: Appearance.elevationBlur
        shadowHorizontalOffset: 0
        shadowVerticalOffset: Math.round(Appearance.elevationOffset * root.elevation)
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Appearance.radiusLarge
        color: Colors.alpha(Colors.surfaceContainer, Appearance.surfaceOpacity)
        border.width: 1
        border.color: Colors.alpha(Colors.outline, 0.22)
        clip: true

        // Swallow clicks so they don't fall through to the panel backdrop.
        MouseArea { anchors.fill: parent }
    }
}
