pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var entries: []
    property var pendingList: []
    property string _thumbSig: "\u0000never"

    property var pinned: []
    readonly property string thumbDir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/quickshell-clip-thumbs"

    Persist {
        id: store
        fileName: "clipboard.json"
        defaults: ({ pinned: [] })
        onLoaded: root.pinned = store.value("pinned") || []
    }

    function isPinned(id) {
        const list = root.pinned
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === String(id)) return true
        }
        return false
    }

    function togglePin(entry) {
        if (!entry) return
        const id = String(entry.id)
        const next = []
        let found = false
        for (let i = 0; i < root.pinned.length; i++) {
            if (root.pinned[i].id === id) { found = true; continue }
            next.push(root.pinned[i])
        }
        if (!found) next.unshift({ id: id, preview: entry.preview || "" })
        root.pinned = next
        store.set("pinned", next)
    }

    function refresh() {
        if (!listProc.running) listProc.running = true
    }

    function _withPinnedFirst(list) {
        if (root.pinned.length === 0) return list
        const order = {}
        for (let i = 0; i < root.pinned.length; i++) order[root.pinned[i].id] = i
        const pins = []
        const rest = []
        for (let i = 0; i < list.length; i++) {
            (String(list[i].id) in order ? pins : rest).push(list[i])
        }
        pins.sort((a, b) => order[String(a.id)] - order[String(b.id)])
        return pins.concat(rest)
    }

    function filtered(query) {
        const q = (query || "").trim().toLowerCase()
        if (!q) return root._withPinnedFirst(root.entries)
        return root._withPinnedFirst(root.entries.filter(e => e.isImage
            ? ("image".indexOf(q) === 0 || "binary".indexOf(q) === 0)
            : e.preview.toLowerCase().indexOf(q) !== -1))
    }

    function select(id) {
        selectProc.command = ["bash", "-c", "cliphist decode " + id + " | wl-copy"]
        selectProc.running = true
    }

    function clearAll() {
        clearProc.command = ["bash", "-c", "cliphist wipe"]
        clearProc.running = true
    }

    function remove(id) {
        removeProc.command = ["bash", "-c",
            "cliphist list | awk -F'\t' -v id=" + JSON.stringify(String(id))
            + " '$1==id' | cliphist delete"]
        removeProc.running = true
    }

    Process {
        id: listProc
        command: ["bash", "-c", "mkdir -p " + JSON.stringify(root.thumbDir) + "; cliphist list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(l => l.length > 0)
                const list = []
                const imageIds = []
                for (const line of lines) {
                    const idx = line.indexOf("\t")
                    if (idx === -1) continue
                    const id = line.substring(0, idx)
                    const preview = line.substring(idx + 1)
                    const isImage = preview.indexOf("binary data") !== -1
                    if (isImage) imageIds.push(id)
                    list.push({ id: id, preview: preview, isImage: isImage })
                }

                root.pendingList = list

                const sig = imageIds.join(",")
                if (sig === root._thumbSig) {
                    root.entries = list
                    root._prunePins()
                    return
                }
                root._thumbSig = sig

                const decode = imageIds.map(id =>
                    "[ -f " + JSON.stringify(root.thumbDir + "/" + id) + " ] || cliphist decode " + id +
                    " > " + JSON.stringify(root.thumbDir + "/" + id) + " 2>/dev/null"
                ).join("; ")

                const keep = imageIds.join(" ")
                const prune =
                    "cd " + JSON.stringify(root.thumbDir) + " 2>/dev/null && " +
                    "for f in *; do [ -e \"$f\" ] || continue; " +
                    "case \" " + keep + " \" in *\" $f \"*) ;; *) rm -f -- \"$f\";; esac; done"

                thumbProc.command = ["bash", "-c",
                    "mkdir -p " + JSON.stringify(root.thumbDir) + "; "
                    + (decode ? decode + "; " : "") + prune + "; true"]
                thumbProc.running = true
            }
        }
    }

    Process {
        id: thumbProc
        onExited: {
            root.entries = root.pendingList
            root._prunePins()
        }
    }

    function _prunePins() {
        if (root.pinned.length === 0) return
        const live = {}
        for (let i = 0; i < root.entries.length; i++) live[String(root.entries[i].id)] = true
        const kept = root.pinned.filter(p => live[p.id])
        if (kept.length === root.pinned.length) return
        root.pinned = kept
        store.set("pinned", kept)
    }

    Process { id: selectProc }
    Process { id: removeProc; onExited: root.refresh() }
    Process { id: clearProc; onExited: root.refresh() }
}
