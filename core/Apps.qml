import QtQuick
import org.kde.kitemmodels as Models
import org.kde.plasma.private.kicker as Kicker
import "i18n.js" as Lang
// Installed programs, sorted by name.
Item {
    id: a
    property string query: ""
    property var all: []          // {id, name, icon, about}
    property bool ready: false
    readonly property var found: filter(all, Lang.fold(query))
    readonly property var byId: { const m = {}; for (const e of all) m[e.id] = e; return m }

    Kicker.RootModel {   // its first row is the model of all programs
        id: root
        autoPopulate: false
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: true
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        appNameFormat: 0
        Component.onCompleted: refresh()
        onRefreshed: later.restart()
        onCountChanged: later.restart()
    }
    Timer { id: later; interval: 100; running: true; onTriggered: a.read() }

    function filter(list, q) {
        const plain = e => ({ id: e.id, name: e.name, icon: e.icon, running: false, active: false, windows: 0 })
        if (!q) return list.map(plain)
        const score = e => { const n = Lang.fold(e.name); return n.startsWith(q) ? 0 : n.split(/[\s-]+/).some(w => w.startsWith(q)) ? 1 : n.includes(q) ? 2 : Lang.fold(e.about + " " + e.id).includes(q) ? 3 : 9 }
        return list.map(e => [score(e), e]).filter(p => p[0] < 9).sort((x, y) => x[0] - y[0]).map(p => plain(p[1]))
    }
    function read() {
        const model = root.count > 0 ? root.modelForRow(0) : null, seen = {}, out = []
        if (model) {
            const role = r => model.Models.KRoleNames.role(r), id = role("favoriteId"), about = role("description")
            for (let i = 0; i < model.count; ++i) {
                const at = model.index(i, 0), key = String(model.data(at, id) || "").replace(/^applications:/, "")
                if (!key || seen[key]) continue
                seen[key] = true
                out.push({ id: key, name: String(model.data(at, Qt.DisplayRole)), icon: model.data(at, Qt.DecorationRole), about: String(model.data(at, about) || "") })
            }
        }
        all = out
        ready = out.length > 0
    }
    function launch(id) {
        const model = root.count > 0 ? root.modelForRow(0) : null
        if (!model) return
        const role = model.Models.KRoleNames.role("favoriteId")
        for (let i = 0; i < model.count; ++i)
            if (String(model.data(model.index(i, 0), role) || "").replace(/^applications:/, "") === id) { model.trigger(i, "", null); return }
    }
}
