pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var device: UPower.displayDevice

    readonly property var cell: {
        const devices = UPower.devices.values
        for (let i = 0; i < devices.length; i++)
            if (devices[i].isLaptopBattery) return devices[i]
        return null
    }

    readonly property bool present: !!device && device.ready && device.isLaptopBattery
    readonly property int percent: Math.round((device ? device.percentage : 0) * 100)

    readonly property string state: {
        if (!device) return ""
        switch (device.state) {
        case UPowerDeviceState.Charging: return "charging"
        case UPowerDeviceState.Discharging: return "discharging"
        case UPowerDeviceState.Empty: return "empty"
        case UPowerDeviceState.FullyCharged: return "fully-charged"
        case UPowerDeviceState.PendingCharge: return "pending-charge"
        case UPowerDeviceState.PendingDischarge: return "pending-discharge"
        default: return "unknown"
        }
    }

    readonly property bool charging: state === "charging" || state === "fully-charged" || state === "pending-charge"

    readonly property string timeText: {
        if (!device) return ""
        if (!charging && device.timeToEmpty > 0) return _duration(device.timeToEmpty) + " remaining"
        if (charging && device.timeToFull > 0) return _duration(device.timeToFull) + " until full"
        return ""
    }

    function _duration(seconds) {
        const mins = Math.round(seconds / 60)
        if (mins < 60) return mins + (mins === 1 ? " minute" : " minutes")
        return (seconds / 3600).toFixed(1) + " hours"
    }

    property int chargeEndThreshold: 100

    readonly property string thresholdPath: cell && cell.nativePath
        ? "/sys/class/power_supply/" + cell.nativePath + "/charge_control_end_threshold"
        : ""

    onStateChanged: if (thresholdFile.path) thresholdFile.reload()

    FileView {
        id: thresholdFile
        path: root.thresholdPath
        printErrors: false
        onLoaded: {
            const v = parseInt(text())
            root.chargeEndThreshold = (v > 0 && v <= 100) ? v : 100
        }
        onLoadFailed: root.chargeEndThreshold = 100
    }
}
