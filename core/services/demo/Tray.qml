import QtQuick
// Made-up values of core/services/Tray.qml.
QtObject {
    id: t
    property bool sounds: true
    component Menu: QtObject { property var entries: []; property bool busy: false; property bool failed: false; function open() {} function close() {} }
    function entry(title, more) { return Object.assign({ title: title, icon: "", separator: false, enabled: true, kind: "", checked: false, submenu: null, trigger: () => {}, fill: () => {} }, more) }
    readonly property Menu large: Menu { entries: [t.entry("Library"), t.entry("Store"), t.entry("", { separator: true }), t.entry("Status", { submenu: [t.entry("Online", { kind: "radio", checked: true }), t.entry("Away", { kind: "radio" }), t.entry("Invisible", { kind: "radio" })] }),
        t.entry("Sounds", { kind: "checkmark", checked: t.sounds, trigger: () => t.sounds = !t.sounds }), t.entry("Updating", { enabled: false }), t.entry("", { separator: true }), t.entry("Quit")] }
    readonly property Menu small: Menu { entries: [t.entry("Open"), t.entry("Quit")] }
    readonly property var items: [{ id: "shop", title: "Games", note: "", icon: "applications-games", picture: "", attention: false, passive: false, menuOnly: false, menu: large },
        { id: "chat", title: "Chat", note: "2 new messages", icon: "dialog-messages", picture: "", attention: true, passive: false, menuOnly: false, menu: small },
        { id: "notes", title: "Voice notes", note: "Not listening", icon: "audio-input-microphone", picture: "", attention: false, passive: false, menuOnly: false, menu: small },
        { id: "updates", title: "Updates", note: "The system is up to date", icon: "update-none", picture: "", attention: false, passive: true, menuOnly: false, menu: small }]
    readonly property var shown: items.filter(i => !i.passive)
    readonly property var hidden: items.filter(i => i.passive)
    readonly property bool attention: true
    signal wantsMenu(string id)
    function itemFor(desktopId) { const n = String(desktopId).replace(/\.desktop$/, "").toLowerCase(); return items.find(i => i.id === n) ?? null }
    function activate(id, x, y) { return true }
    function middle(id, x, y) {}
    function wheel(id, delta, sideways) {}
}
