import QtQuick
import "../../i18n.js" as Lang
// Made-up values with the names of ../Bluetooth.qml.
QtObject {
    property bool wanted: false
    property bool available: true
    property bool on: true
    readonly property int connectedCount: known.filter(d => d.state === "on").length
    property bool searching: false
    property var known: [{ id: "a", title: "Living room headphones", kind: Lang.t("Headphones"), icon: "audio-headset", state: "on", battery: 70, failed: false }, { id: "b", title: "Gamepad", kind: Lang.t("Game controller"), icon: "input-gaming", state: "off", battery: -1, failed: false }]
    property var found: searching ? [{ id: "c", title: "Kitchen speaker", kind: Lang.t("Audio device"), icon: "audio-speakers", state: "off", battery: -1, failed: false }] : []
    function state(id, s) { known = known.map(d => d.id === id ? Object.assign({}, d, { state: s, battery: s === "on" ? 70 : -1 }) : d) }
    function setOn(v) { on = v; if (!v) searching = false }
    function search() { searching = true }
    function stopSearch() { searching = false }
    function connect(id) { state(id, "on") }
    function disconnect(id) { state(id, "off") }
    function forget(id) { known = known.filter(d => d.id !== id) }
    function pair(id) {}
}
