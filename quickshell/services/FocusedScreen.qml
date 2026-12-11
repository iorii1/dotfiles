pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property var monitor: {
        if (Hyprland.focusedMonitor) return Hyprland.focusedMonitor

        const ws = Hyprland.focusedWorkspace
        if (ws && ws.monitor) return ws.monitor

        return null
    }

    readonly property var screen: {
        const mon = root.monitor
        if (!mon) return null
        const screens = Quickshell.screens
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === mon.name) return screens[i]
        }
        return null
    }

    readonly property string name: root.monitor ? root.monitor.name : ""
}
