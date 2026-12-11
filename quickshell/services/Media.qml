pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: {
        const out = []
        const list = Mpris.players.values
        for (let i = 0; i < list.length; i++) {
            if (list[i].trackTitle && list[i].trackTitle !== "") out.push(list[i])
        }
        return out
    }

    property string pinned: ""

    readonly property var active: {
        const list = root.players
        if (list.length === 0) return null

        if (root.pinned !== "") {
            for (let i = 0; i < list.length; i++) {
                if (list[i].dbusName === root.pinned) return list[i]
            }
        }

        for (let i = 0; i < list.length; i++) {
            if (list[i].playbackState === MprisPlaybackState.Playing) return list[i]
        }
        return list[0]
    }

    readonly property bool hasActive: root.active !== null
    readonly property bool playing: root.hasActive
        && root.active.playbackState === MprisPlaybackState.Playing

    readonly property bool hasChoice: root.players.length > 1

    function select(player) {
        root.pinned = player ? player.dbusName : ""
    }

    function isActive(player) {
        return !!player && root.active === player
    }

    function displayName(player) {
        if (!player) return ""
        return player.identity || player.dbusName || "Unknown player"
    }
}
