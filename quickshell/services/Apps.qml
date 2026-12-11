pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property var entries: []

    property var usage: ({})

    property var _byId: ({})
    property var _byStartup: ({})
    property var _byName: ({})
    property bool _mapsReady: false

    function _buildMaps() {
        const byId = {}, byStartup = {}, byName = {}
        const apps = DesktopEntries.applications.values
        for (let i = 0; i < apps.length; i++) {
            const e = apps[i]
            byId[e.id] = e
            byId[String(e.id).toLowerCase()] = e
            if (e.startupClass) byStartup[String(e.startupClass).toLowerCase()] = e
            byName[String(e.name).toLowerCase().replace(/ /g, "")] = e
        }
        root._byId = byId
        root._byStartup = byStartup
        root._byName = byName
        root._mapsReady = true
    }

    function _ensureMaps() {
        if (!root._mapsReady) root._buildMaps()
    }

    // Idle launcher list, sorted once per entries/usage change instead of per query.
    readonly property var idleEntries: {
        const now = Date.now()
        return root.entries.filter(e => !e.action).sort((a, b) => {
            const d = root.frecencyBonus(b.id, now) - root.frecencyBonus(a.id, now)
            return d !== 0 ? d : a.name.localeCompare(b.name)
        })
    }

    Persist {
        id: store
        fileName: "launcher.json"
        defaults: ({ usage: {} })
        onLoaded: root.usage = store.value("usage") || ({})
    }

    function _text(v) {
        if (v === undefined || v === null) return ""
        if (Array.isArray(v)) return v.join(" ").toLowerCase()
        return String(v).toLowerCase()
    }

    function _refresh() {
        const list = []
        const apps = DesktopEntries.applications.values
        for (let i = 0; i < apps.length; i++) {
            const e = apps[i]
            if (e.noDisplay) continue

            list.push({
                id: e.id,
                name: e.name,
                comment: e.comment || "",
                icon: e.icon || "",
                entry: e,
                action: null,
                haystack: {
                    name: root._text(e.name),
                    generic: root._text(e.genericName),
                    keywords: root._text(e.keywords),
                    categories: root._text(e.categories),
                    comment: root._text(e.comment)
                }
            })

            const actions = e.actions || []
            for (let a = 0; a < actions.length; a++) {
                const act = actions[a]
                list.push({
                    id: e.id + ":" + act.id,
                    name: act.name,
                    comment: e.name,
                    icon: act.icon || e.icon || "",
                    entry: e,
                    action: act,
                    haystack: {
                        name: root._text(act.name),
                        generic: root._text(e.name),
                        keywords: "",
                        categories: "",
                        comment: ""
                    }
                })
            }
        }
        list.sort((a, b) => a.name.localeCompare(b.name))
        root.entries = list
        root._buildMaps()
    }

    function _scoreField(text, q) {
        if (!text || !q) return -1
        if (text === q) return 1000
        if (text.startsWith(q)) return 800 - Math.min(100, text.length)

        const idx = text.indexOf(q)
        if (idx === 0) return 700
        if (idx > 0) {
            const boundary = text[idx - 1] === " " || text[idx - 1] === "-" || text[idx - 1] === "."
            return (boundary ? 600 : 400) - Math.min(100, idx)
        }

        let score = 0
        let ti = 0
        let run = 0
        for (let qi = 0; qi < q.length; qi++) {
            const c = q[qi]
            let found = -1
            while (ti < text.length) {
                if (text[ti] === c) { found = ti; break }
                ti++
            }
            if (found === -1) return -1

            const startsWord = found === 0
                || text[found - 1] === " " || text[found - 1] === "-" || text[found - 1] === "."
            score += startsWord ? 20 : 4
            run = (found === ti && qi > 0) ? run + 1 : 0
            score += run * 6
            ti = found + 1
        }
        return Math.max(1, score - Math.min(50, text.length))
    }

    function score(item, q, now) {
        const h = item.haystack
        const candidates = [
            [h.name, 1.0],
            [h.generic, 0.6],
            [h.keywords, 0.5],
            [h.comment, 0.35],
            [h.categories, 0.25]
        ]

        let best = -1
        for (let i = 0; i < candidates.length; i++) {
            const s = root._scoreField(candidates[i][0], q)
            if (s >= 0) best = Math.max(best, s * candidates[i][1])
        }
        if (best < 0) return -1

        if (item.action) best *= 0.9

        return best + root.frecencyBonus(item.id, now)
    }

    function frecencyBonus(id, nowMs) {
        const u = root.usage[id]
        if (!u) return 0
        const ageDays = ((nowMs !== undefined ? nowMs : Date.now()) - (u.last || 0)) / 86400000
        const recency = Math.max(0, 1 - ageDays / 14)
        return Math.min(300, (u.count || 0) * 25) * (0.4 + 0.6 * recency)
    }

    function filtered(query) {
        const q = (query || "").trim().toLowerCase()

        if (!q) return root.idleEntries

        const now = Date.now()
        const scored = []
        for (let i = 0; i < root.entries.length; i++) {
            const s = root.score(root.entries[i], q, now)
            if (s >= 0) scored.push({ item: root.entries[i], s: s })
        }
        scored.sort((a, b) => b.s !== a.s ? b.s - a.s : a.item.name.localeCompare(b.item.name))
        return scored.map(x => x.item)
    }

    function entryById(id) {
        root._ensureMaps()
        return root._byId[id] || null
    }

    function entryForAppId(appId) {
        if (!appId) return null
        root._ensureMaps()
        const want = String(appId).toLowerCase()
        return root._byStartup[want] || root._byId[want] || root._byName[want.replace(/ /g, "")] || null
    }

    // Accepts a launcher item ({id, entry, action}) or a bare DesktopEntry.
    function launch(item) {
        if (!item) return
        root._recordUse(item.id)

        const target = item.action || item.entry || item
        if (typeof target.execute === "function") target.execute()
    }

    function _recordUse(id) {
        const next = Object.assign({}, root.usage)
        const prev = next[id] || { count: 0, last: 0 }
        next[id] = { count: (prev.count || 0) + 1, last: Date.now() }
        root.usage = next
        store.set("usage", next)
    }

    Component.onCompleted: root._refresh()

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { root._refresh() }
    }
}
