pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower as UPower

Singleton {
    id: root

    readonly property var available: ["power-saver", "balanced", "performance"]

    readonly property string current: {
        switch (UPower.PowerProfiles.profile) {
        case UPower.PowerProfile.PowerSaver: return "power-saver"
        case UPower.PowerProfile.Performance: return "performance"
        default: return "balanced"
        }
    }

    function set(profile) {
        switch (profile) {
        case "power-saver": UPower.PowerProfiles.profile = UPower.PowerProfile.PowerSaver; break
        case "performance": UPower.PowerProfiles.profile = UPower.PowerProfile.Performance; break
        default: UPower.PowerProfiles.profile = UPower.PowerProfile.Balanced
        }
    }
}
