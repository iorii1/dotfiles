pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property bool ready: Pipewire.ready

    readonly property real volume: (root.sink && root.sink.audio) ? root.sink.audio.volume : 0
    readonly property bool muted: (root.sink && root.sink.audio) ? root.sink.audio.muted : true

    readonly property real micVolume: (root.source && root.source.audio) ? root.source.audio.volume : 0
    readonly property bool micMuted: (root.source && root.source.audio) ? root.source.audio.muted : true

    readonly property var sinks: root._select(true, false)
    readonly property var sources: root._select(false, false)
    readonly property var streams: root._select(true, true)

    function _select(wantSink, wantStream) {
        const out = []
        const nodes = Pipewire.nodes.values
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i]
            if (!n.audio) continue
            if (n.isSink !== wantSink || n.isStream !== wantStream) continue
            out.push(n)
        }
        return out
    }

    PwObjectTracker {
        objects: {
            const list = []
            if (root.sink) list.push(root.sink)
            if (root.source) list.push(root.source)
            return list
                .concat(root.sinks)
                .concat(root.sources)
                .concat(root.streams)
        }
    }

    function deviceName(node) {
        if (!node) return ""
        return node.nickname || node.description || node.name || "Unknown device"
    }

    function streamName(node) {
        if (!node) return ""
        const p = node.properties || ({})
        return p["application.name"]
            || p["media.name"]
            || node.description
            || node.name
            || "Unknown"
    }

    function setVolume(v) {
        if (!root.sink || !root.sink.audio) return
        root.sink.audio.volume = Math.max(0, Math.min(1, v))
    }

    function stepVolume(delta) {
        root.setVolume(root.volume + delta)
    }

    function setMuted(m) {
        if (!root.sink || !root.sink.audio) return
        root.sink.audio.muted = m
    }

    function toggleMute() {
        root.setMuted(!root.muted)
    }

    function setDefaultSink(node) {
        if (node) Pipewire.preferredDefaultAudioSink = node
    }

    function setMicVolume(v) {
        if (!root.source || !root.source.audio) return
        root.source.audio.volume = Math.max(0, Math.min(1, v))
    }

    function setMicMuted(m) {
        if (!root.source || !root.source.audio) return
        root.source.audio.muted = m
    }

    function toggleMicMute() {
        root.setMicMuted(!root.micMuted)
    }

    function setDefaultSource(node) {
        if (node) Pipewire.preferredDefaultAudioSource = node
    }

    function setStreamVolume(node, v) {
        if (!node || !node.audio) return
        node.audio.volume = Math.max(0, Math.min(1, v))
    }

    function toggleStreamMute(node) {
        if (!node || !node.audio) return
        node.audio.muted = !node.audio.muted
    }

    function iconFor(level, isMuted) {
        if (isMuted || level <= 0.001) return ""
        if (level < 0.5) return ""
        return ""
    }

    function micIconFor(isMuted) {
        return isMuted ? "" : ""
    }
}
