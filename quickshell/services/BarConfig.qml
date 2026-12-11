pragma Singleton
import QtQuick
import Quickshell
import "../config"

Singleton {
    id: root

    readonly property var defaults: ({
        barHeight: Appearance.barHeight,
        barMargin: Appearance.barMargin,
        barRadius: Appearance.radiusLarge,
        barOpacity: 0.88,
        animScale: 1.0,
        roundingScale: 1.0,
        showWorkspaces: true,
        showWindowTitle: true,
        showDock: true,
        showCava: true,
        showMedia: true,
        showNotifications: true,
        showClock: true,
        showTray: true,
        showVolume: true,
        showQuickSettings: true,
        showDashboard: true,
        showBattery: true,
        showWifi: true,
        showBluetooth: true,
        showPower: true
    })

    // Initial values come from defaults, so the schema is written once.
    property int barHeight: root.defaults.barHeight
    property int barMargin: root.defaults.barMargin
    property int barRadius: root.defaults.barRadius
    property real barOpacity: root.defaults.barOpacity
    property real animScale: root.defaults.animScale
    property real roundingScale: root.defaults.roundingScale

    onAnimScaleChanged: Appearance.animScale = root.animScale
    onRoundingScaleChanged: Appearance.roundingScale = root.roundingScale

    property bool showWorkspaces: root.defaults.showWorkspaces
    property bool showWindowTitle: root.defaults.showWindowTitle
    property bool showDock: root.defaults.showDock
    property bool showCava: root.defaults.showCava
    property bool showMedia: root.defaults.showMedia
    property bool showNotifications: root.defaults.showNotifications
    property bool showClock: root.defaults.showClock
    property bool showTray: root.defaults.showTray
    property bool showVolume: root.defaults.showVolume
    property bool showQuickSettings: root.defaults.showQuickSettings
    property bool showDashboard: root.defaults.showDashboard
    property bool showBattery: root.defaults.showBattery
    property bool showWifi: root.defaults.showWifi
    property bool showBluetooth: root.defaults.showBluetooth
    property bool showPower: root.defaults.showPower


    Persist {
        id: store
        fileName: "bar.json"
        defaults: root.defaults
        onLoaded: root.applyObject(store.values)
    }

    function reset() {
        root.applyObject(root.defaults)
        root.save()
    }

    function applyObject(c) {
        for (const k in root.defaults) {
            if (k in c && typeof c[k] === typeof root.defaults[k]) root[k] = c[k]
        }
    }

    function serialize() {
        const o = {}
        for (const k in root.defaults) o[k] = root[k]
        return o
    }

    function save() {
        store.patch(root.serialize())
    }
}
