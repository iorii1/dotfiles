pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: false

    property var mutedApps: []

    property int _counter: 0
    property var _live: ({})

    readonly property int maxHistory: 100

    readonly property int maxPersisted: 50

    ListModel { id: activeModel }
    property alias active: activeModel

    ListModel { id: historyModel }
    property alias history: historyModel

    property bool _loaded: false

    Persist {
        id: store
        fileName: "notifications.json"
        defaults: ({ dnd: false, mutedApps: [], history: [] })

        onLoaded: {
            root.dnd = store.value("dnd") === true
            root.mutedApps = store.value("mutedApps") || []

            const saved = store.value("history") || []
            for (let i = 0; i < saved.length; i++) {
                const row = saved[i]
                historyModel.append({
                    uid: 0,
                    appName: row.appName || "System",
                    summary: row.summary || "",
                    body: row.body || "",
                    icon: row.icon || "",
                    image: row.image || "",
                    urgency: row.urgency || 0,
                    time: row.time || "",
                    actionsJson: "[]",
                    hasReply: false
                })
            }
            root._loaded = true
        }
    }

    function _persist() {
        if (!root._loaded) return
        const rows = []
        const n = Math.min(historyModel.count, root.maxPersisted)
        for (let i = 0; i < n; i++) {
            const r = historyModel.get(i)
            rows.push({
                appName: r.appName, summary: r.summary, body: r.body,
                icon: r.icon, image: r.image, urgency: r.urgency, time: r.time
            })
        }
        store.patch({ dnd: root.dnd, mutedApps: root.mutedApps, history: rows })
    }

    onDndChanged: root._persist()

    function isMuted(appName) {
        return root.mutedApps.indexOf(appName) !== -1
    }

    function toggleAppMute(appName) {
        if (!appName) return
        const next = root.mutedApps.slice()
        const i = next.indexOf(appName)
        if (i === -1) next.push(appName)
        else next.splice(i, 1)
        root.mutedApps = next
        root._persist()
    }

    function runLength(index) {
        if (index < 0 || index >= historyModel.count) return 0
        const app = historyModel.get(index).appName
        let n = 1
        for (let i = index + 1; i < historyModel.count; i++) {
            if (historyModel.get(i).appName !== app) break
            n++
        }
        return n
    }

    function isContinuation(index) {
        if (index <= 0) return false
        return historyModel.get(index).appName === historyModel.get(index - 1).appName
    }

    function dismissRun(index) {
        const n = root.runLength(index)
        for (let k = 0; k < n; k++) {
            root._release(historyModel.get(index).uid)
            historyModel.remove(index, 1)
        }
        root._persist()
    }

    function clearHistory() {
        for (let i = 0; i < historyModel.count; i++) {
            root._release(historyModel.get(i).uid)
        }
        historyModel.clear()
        root._persist()
    }

    function dismissHistory(uid) {
        for (let i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).uid === uid) {
                historyModel.remove(i, 1)
                break
            }
        }
        root._release(uid)
        root._persist()
    }

    function _release(uid) {
        if (!uid || !(uid in root._live)) return
        const n = root._live[uid]
        delete root._live[uid]
        if (n && typeof n.dismiss === "function") n.dismiss()
    }

    function _extractActions(n) {
        const out = []
        if (n.actions) {
            for (let i = 0; i < n.actions.length; i++) {
                const a = n.actions[i]
                out.push({ id: a.identifier || "", text: a.text || a.name || "Action" })
            }
        }
        return out
    }

    function _removeActive(uid) {
        for (let i = 0; i < activeModel.count; i++) {
            if (activeModel.get(i).uid === uid) {
                activeModel.remove(i, 1)
                break
            }
        }
    }

    function expire(uid) {
        root._removeActive(uid)
    }

    function dismiss(uid) {
        root._removeActive(uid)
        root._release(uid)
        root._stripActions(uid)
    }

    function _stripActions(uid) {
        for (let i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).uid === uid) {
                historyModel.setProperty(i, "actionsJson", "[]")
                historyModel.setProperty(i, "hasReply", false)
                break
            }
        }
    }

    function _inHistory(uid) {
        for (let i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).uid === uid) return true
        }
        return false
    }

    function invokeAction(uid, actionId) {
        const n = root._live[uid]
        if (n && typeof n.invokeAction === "function") n.invokeAction(actionId)
        root.dismiss(uid)
    }

    function replyPlaceholder(uid) {
        const n = root._live[uid]
        return (n && n.inlineReplyPlaceholder) ? n.inlineReplyPlaceholder : "Reply…"
    }

    function sendReply(uid, text) {
        const n = root._live[uid]
        if (n && typeof n.sendInlineReply === "function") n.sendInlineReply(text)
        root.dismiss(uid)
    }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        inlineReplySupported: true

        onNotification: (n) => {
            n.tracked = true
            root._counter++
            const uid = root._counter
            root._live[uid] = n

            if (n.closed) {
                n.closed.connect(() => root.dismiss(uid))
            }

            const appName = n.appName || "System"
            const row = {
                uid: uid,
                appName: appName,
                summary: n.summary || "",
                body: n.body || "",
                icon: n.appIcon || "",
                image: n.image || "",
                urgency: n.urgency,
                time: new Date().toLocaleTimeString(Qt.locale(), "hh:mm"),
                actionsJson: JSON.stringify(root._extractActions(n)),
                hasReply: n.hasInlineReply === true
            }

            historyModel.insert(0, row)
            if (historyModel.count > root.maxHistory) {
                for (let i = root.maxHistory; i < historyModel.count; i++) {
                    root._release(historyModel.get(i).uid)
                }
                historyModel.remove(root.maxHistory, historyModel.count - root.maxHistory)
            }
            root._persist()

            if (root.isMuted(appName)) return
            if (root.dnd && n.urgency !== 2) return

            activeModel.insert(0, row)
        }
    }
}
