import QtQuick
import "../../i18n.js" as Lang
// Made-up values of core/services/Clipboard.qml.
QtObject {
    id: c
    property bool wanted: false
    property string query: ""
    readonly property int found: entries.length
    property var all: [{ id: "1", text: "https://example.org/recipes/lentil-soup", kind: "text", picture: "", size: "", current: true, kept: false },
        { id: "2", text: "Let's meet at two tomorrow, I will send the files tonight.\nThank you", kind: "text", picture: "", size: "", current: false, kept: false },
        { id: "3", text: "", kind: "image", picture: "preferences-desktop-wallpaper", size: "1920 × 1200", current: false, kept: false },
        { id: "4", text: "file:///home/user/Documents/report.pdf", kind: "files", picture: "", size: "", current: false, kept: false },
        { id: "5", text: "#e2a45c", kind: "text", picture: "", size: "", current: false, kept: false }]
    readonly property var entries: all.filter(e => Lang.fold(e.text).includes(Lang.fold(query))).map((e, i) => Object.assign({}, e, { current: e === all[0] }))
    readonly property int count: all.length
    function take(id) { all = [...all.filter(e => e.id === id), ...all.filter(e => e.id !== id)] }
    function remove(id) { all = all.filter(e => e.id !== id) }
    function clear() { all = [] }
}
