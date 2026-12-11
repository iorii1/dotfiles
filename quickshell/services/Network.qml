pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking as Net

Singleton {
    id: root

    readonly property var device: {
        const devices = Net.Networking.devices.values
        for (let i = 0; i < devices.length; i++)
            if (devices[i].type === Net.DeviceType.Wifi) return devices[i]
        return null
    }

    readonly property bool wifiEnabled: Net.Networking.wifiEnabled

    readonly property var active: {
        if (!device) return null
        const nets = device.networks.values
        for (let i = 0; i < nets.length; i++)
            if (nets[i].connected) return nets[i]
        return null
    }

    readonly property bool connected: !!active
    readonly property string ssid: active ? active.name : ""
    readonly property int signalStrength: active ? Math.round(active.signalStrength * 100) : 0

    readonly property var networks: {
        if (!device) return []
        const list = device.networks.values.slice()
        list.sort((a, b) => b.signalStrength - a.signalStrength)
        return list
    }

    function isSecure(network) {
        if (!network) return false
        return network.security !== Net.WifiSecurityType.Open
            && network.security !== Net.WifiSecurityType.Owe
    }

    function isEnterprise(network) {
        if (!network) return false
        const s = network.security
        return s === Net.WifiSecurityType.Wpa2Eap
            || s === Net.WifiSecurityType.WpaEap
            || s === Net.WifiSecurityType.Wpa3SuiteB192
            || s === Net.WifiSecurityType.DynamicWep
            || s === Net.WifiSecurityType.Leap
    }

    readonly property var wiredDevice: {
        const devices = Net.Networking.devices.values
        for (let i = 0; i < devices.length; i++)
            if (devices[i].type === Net.DeviceType.Wired) return devices[i]
        return null
    }

    readonly property bool wiredConnected: !!root.wiredDevice && root.wiredDevice.connected
    readonly property bool wiredHasLink: !!root.wiredDevice && root.wiredDevice.hasLink

    property bool scanning: false
    property string connectingTo: ""
    property string lastError: ""
    property var pending: null

    property var passwordFor: null

    function scan() {
        if (!device || device.scannerEnabled) return
        device.scannerEnabled = true
        root.scanning = true
        scanTimer.restart()
    }

    function stopScan() {
        if (device) device.scannerEnabled = false
        root.scanning = false
        scanTimer.stop()
    }

    function toggleWifi() {
        Net.Networking.wifiEnabled = !Net.Networking.wifiEnabled
    }

    function connectTo(network) {
        if (!network) return
        root.lastError = ""
        root.passwordFor = null
        root.connectingTo = network.name
        root.pending = network
        network.connect()
    }

    function connectWithPassword(network, psk) {
        if (!network) return
        root.lastError = ""
        root.passwordFor = null
        root.connectingTo = network.name
        root.pending = network
        network.connectWithPsk(psk)
    }

    function cancelPassword() {
        root.passwordFor = null
        root.connectingTo = ""
    }

    function disconnectFrom(network) {
        if (network) network.disconnect()
    }

    function forget(network) {
        if (!network) return
        if (root.passwordFor === network) root.passwordFor = null
        network.forget()
    }

    Timer {
        id: scanTimer
        interval: 4000
        onTriggered: root.scanning = false
    }

    Connections {
        target: root.pending

        function onConnectionFailed(reason) {
            const net = root.pending

            if (reason === Net.ConnectionFailReason.NoSecrets) {
                if (root.isEnterprise(net)) {
                    root.lastError = "\"" + root.connectingTo
                        + "\" is an enterprise network -- set it up once with nmtui"
                } else {
                    root.passwordFor = net
                    root.lastError = ""
                }
            } else {
                root.lastError = "Could not connect to \"" + root.connectingTo + "\" ("
                    + Net.ConnectionFailReason.toString(reason) + ")"
            }

            root.connectingTo = ""
            root.pending = null
        }

        function onConnectedChanged() {
            if (root.pending && root.pending.connected) {
                root.connectingTo = ""
                root.pending = null
            }
        }
    }
}
