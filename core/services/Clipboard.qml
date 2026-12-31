import QtQuick
import QtQml.Models
import org.kde.plasma.private.clipboard as Klipper
import "../i18n.js" as Lang
// Clipboard history. Klipper runs inside plasmashell and starts with this model; it leaves out what a password manager marks as secret.
Item {
    id: c
    property bool wanted: false         // true while its panel is shown: only then the list below is made
    property string query: ""
    property var entries: []            // [{id, text, kind ("text", "image", "files"), picture, size, current, kept}] newest first, filtered by `query`
    readonly property int count: model.count
    readonly property int found: query ? entries.length : count       // what the list shows: a count beside it follows the search
    function take(id) { model.moveToTop(id) }           // puts it on the clipboard
    function remove(id) { model.remove(id) }
    function clear() {                  // one by one: model.clearHistory() opens Klipper's own question window
        const ids = []
        for (let i = 0; i < rows.count; ++i) { const m = rows.objectAt(i)?.model; if (m) ids.push(String(m.uuid)) }
        for (const id of ids) model.remove(id)
    }
    Klipper.HistoryModel { id: model; onCountChanged: later.start(); onDataChanged: later.start(); onRowsMoved: later.start(); onModelReset: later.start(); onLayoutChanged: later.start() }
    Instantiator { id: rows; active: c.wanted; model: c.wanted ? model : null; delegate: QtObject { required property var model; required property int index } onObjectAdded: later.start(); onObjectRemoved: later.start() }
    Timer { id: later; interval: 30; onTriggered: c.read() }
    onQueryChanged: read()                                // at once: Enter may follow the last letter
    onWantedChanged: if (wanted) later.start(); else entries = []
    function read() {
        if (!wanted) return
        const out = [], q = Lang.fold(query)
        for (let i = 0; i < rows.count; ++i) {
            const m = rows.objectAt(i)?.model
            if (!m) continue
            const text = String(m.display ?? ""), image = m.imageSize?.width > 0
            if (q && !Lang.fold(text).includes(q)) continue
            out.push({ id: String(m.uuid), text: text, kind: image ? "image" : /^file:\/\//.test(text) ? "files" : "text", picture: image ? m.decoration : "", size: image ? m.imageSize.width + " × " + m.imageSize.height : "", current: m.index === 0, kept: !!m.starred })
        }
        entries = out
    }
}
