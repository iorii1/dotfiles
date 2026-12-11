pragma Singleton
import QtQuick

QtObject {
    id: root

    readonly property string fontFamily: _resolveFont(["JetBrainsMono Nerd Font", "Inter", "Adwaita Sans"])
    readonly property string fontFamilyMono: _resolveFont(["JetBrainsMono Nerd Font Mono", "JetBrainsMono Nerd Font", "Adwaita Mono"])

    readonly property string fontFamilyIcons: "JetBrainsMono Nerd Font"

    function _resolveFont(prefs) {
        const available = Qt.fontFamilies()
        for (let i = 0; i < prefs.length; i++) {
            if (available.indexOf(prefs[i]) !== -1) return prefs[i]
        }
        return prefs[prefs.length - 1]
    }

    readonly property int fontSizeSmall: 11
    readonly property int fontSizeNormal: 13
    readonly property int fontSizeLarge: 16

    property real roundingScale: 1.0

    readonly property int radiusSmall: Math.round(8 * roundingScale)
    readonly property int radiusNormal: Math.round(12 * roundingScale)
    readonly property int radiusLarge: Math.round(18 * roundingScale)

    readonly property int spacingSmall: 6
    readonly property int spacingNormal: 10
    readonly property int spacingLarge: 16

    readonly property int barHeight: 34
    readonly property int barMargin: 6

    property real animScale: 1.0

    readonly property int animInstant: Math.round(90 * animScale)
    readonly property int animFast: Math.round(150 * animScale)
    readonly property int animNormal: Math.round(250 * animScale)
    readonly property int animSlow: Math.round(400 * animScale)
    readonly property int animAmbient: Math.round(700 * animScale)
    readonly property int animPulse: Math.round(1100 * animScale)

    readonly property var easeStandard: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
    readonly property var easeDecelerate: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
    readonly property var easeAccelerate: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]

    readonly property real hoverScale: 1.08
    readonly property real pressScale: 0.88
    readonly property real hoverScaleSubtle: 1.02
    readonly property real pressScaleSubtle: 0.96

    readonly property real pressDip: 0.92

    readonly property real popupFromScale: 0.94
    readonly property real popFromScale: 0.85
    readonly property real overshootCard: 1.15
    readonly property real overshootPop: 1.4
    // Capped stagger; index can be -1 while a delegate is being destroyed.
    function staggerDelay(index) {
        return Math.max(0, Math.min(index * 22, 200))
    }

    readonly property real surfaceOpacity: 0.85
    readonly property real layerOpacity: 0.4

    readonly property color shadowColor: "#66000000"
    readonly property real elevationOpacity: 0.28
    readonly property real elevationBlur: 0.4
    readonly property int elevationOffset: 5
}
