pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bluez

Singleton {
    id: root

    readonly property var adapter: Bluez.Bluetooth.defaultAdapter

    readonly property bool powered: !!adapter && adapter.enabled
    readonly property bool discovering: !!adapter && adapter.discovering

    readonly property bool refreshing: root.discovering

    readonly property var devices: {
        if (!adapter) return []
        const all = Bluez.Bluetooth.devices.values
        const paired = []
        for (let i = 0; i < all.length; i++)
            if (all[i].paired) paired.push(all[i])
        return paired
    }

    readonly property var discovered: {
        if (!adapter) return []
        const all = Bluez.Bluetooth.devices.values
        const out = []
        for (let i = 0; i < all.length; i++) {
            const d = all[i]
            if (d.paired) continue
            if (!d.name && !d.deviceName) continue
            out.push(d)
        }
        return out
    }

    function toggle() {
        if (adapter) adapter.enabled = !adapter.enabled
    }

    function connectDevice(device) {
        if (device) device.connect()
    }

    function disconnectDevice(device) {
        if (device) device.disconnect()
    }

    function startScan() {
        if (!adapter || !root.powered) return
        adapter.discovering = true
    }

    function stopScan() {
        if (adapter) adapter.discovering = false
    }

    function pair(device) {
        if (!device) return
        device.pair()
    }

    function cancelPair(device) {
        if (device) device.cancelPair()
    }

    function forget(device) {
        if (device) device.forget()
    }

    function iconFor(device) {
        const name = device && device.icon ? String(device.icon) : ""
        if (name.indexOf("headset") !== -1 || name.indexOf("headphone") !== -1) return ""
        if (name.indexOf("audio") !== -1 || name.indexOf("speaker") !== -1) return ""
        if (name.indexOf("mouse") !== -1) return ""
        if (name.indexOf("keyboard") !== -1) return ""
        if (name.indexOf("phone") !== -1) return ""
        if (name.indexOf("computer") !== -1) return ""
        if (name.indexOf("watch") !== -1) return ""
        if (name.indexOf("gaming") !== -1 || name.indexOf("joypad") !== -1) return ""
        if (name.indexOf("printer") !== -1) return ""
        return ""
    }

    function displayName(device) {
        if (!device) return ""
        return device.name || device.deviceName || device.address || "Unknown device"
    }
}
