pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property var pinned: []

    Persist {
        id: store
        fileName: "dock.json"
        defaults: ({ pinned: [] })
        onLoaded: root.pinned = store.value("pinned") || []
    }

    function isPinned(entryId) {
        return root.pinned.indexOf(String(entryId)) !== -1
    }

    function toggle(entryId) {
        if (!entryId) return
        const id = String(entryId)
        const next = root.pinned.slice()
        const at = next.indexOf(id)
        if (at === -1) next.push(id)
        else next.splice(at, 1)
        root.pinned = next
        store.set("pinned", next)
    }

    function move(entryId, delta) {
        const id = String(entryId)
        const next = root.pinned.slice()
        const at = next.indexOf(id)
        if (at === -1) return
        const to = at + delta
        if (to < 0 || to >= next.length) return
        next.splice(at, 1)
        next.splice(to, 0, id)
        root.pinned = next
        store.set("pinned", next)
    }

    readonly property var entries: {
        const out = []
        for (let i = 0; i < root.pinned.length; i++) {
            const e = Apps.entryById(root.pinned[i])
            if (e) out.push(e)
        }
        return out
    }
}
