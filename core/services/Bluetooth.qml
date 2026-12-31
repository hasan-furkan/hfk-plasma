import QtQuick
import org.kde.bluezqt as BluezQt
import org.kde.plasma.private.bluetooth as Bt
import "../i18n.js" as Lang
// Bluetooth through KDE's module. Pairing goes through KDE's own assistant, which searches again by itself: the module can neither pair nor answer a PIN question from here.
Item {
    id: b
    property bool wanted: false          // a panel that shows the list is open; searching ends with it
    readonly property var manager: BluezQt.Manager
    readonly property bool available: manager.adapters.length > 0 || manager.bluetoothBlocked
    readonly property bool on: manager.bluetoothOperational
    readonly property int connectedCount: manager.connectedDevices.length
    readonly property bool searching: adapter?.discovering ?? false
    property var known: []               // {id, title, kind, icon, state, battery (-1 = unknown), failed}
    property var found: []               // the same, while searching
    // state: "on", "connecting", "leaving", "off"
    function setOn(wantedOn) {
        busy = ({}); failed = ({}); calls = ({})
        if (wantedOn && manager.bluetoothBlocked) manager.bluetoothBlocked = false
        for (const a of manager.adapters) a.powered = wantedOn
    }
    // The adapter turns down a stop while the start is still on its way: then it is stopped as soon as the start is through
    function search() {
        if (!on || !adapter) return
        if (hunt) { hunt.over = false; return }
        if (adapter.discovering) return         // somebody else's
        const h = hunt = { adapter: adapter, begun: false, over: false }
        adapter.startDiscovery().finished.connect(c => { h.begun = true; if (c.error !== 0) { if (hunt === h) hunt = null } else if (h.over) end(h) })
    }
    function stopSearch() { if (!hunt) return; if (hunt.begun) end(hunt); else hunt.over = true }
    function end(h) { h.adapter.stopDiscovery(); if (hunt === h) hunt = null }
    function connect(id) { run(id, "connecting", d => d.connectToDevice()) }
    function disconnect(id) { run(id, "leaving", d => d.disconnectFromDevice()) }
    function forget(id) { const d = manager.deviceForUbi(id); if (d) d.adapter.removeDevice(d) }
    function pair(id) { stopSearch(); Bt.LaunchApp.launchWizard() }

    readonly property var adapter: manager.usableAdapter
    property var hunt: null              // the search that was started here: {adapter, begun, over}
    property var busy: ({})              // id → state
    property var failed: ({})            // id → true
    property var calls: ({})             // id → the call that is on its way; the answer to one before it, or from before the adapter was turned off, says nothing
    function mark(map, id, value) { const m = Object.assign({}, map); if (value) m[id] = value; else delete m[id]; return m }
    function run(id, state, what) {
        const d = manager.deviceForUbi(id)
        if (!d || busy[id]) return
        failed = mark(failed, id, false); busy = mark(busy, id, state); read()
        const call = calls[id] = what(d)
        call.finished.connect(c => { if (calls[id] !== call) return; delete calls[id]; busy = mark(busy, id, false); failed = mark(failed, id, c.error !== 0 && state === "connecting"); read() })
    }
    function kind(d) {
        const T = BluezQt.Device
        switch (d.type) {
        case T.Headset: case T.Headphones: return Lang.t("Headphones")
        case T.OtherAudio: return screen(d) ? Lang.t("Television") : Lang.t("Audio device")
        case T.Keyboard: return Lang.t("Keyboard")
        case T.Mouse: return Lang.t("Mouse")
        case T.Joypad: return Lang.t("Game controller")
        case T.Tablet: return Lang.t("Drawing tablet")
        case T.Phone: return Lang.t("Phone")
        case T.Computer: return Lang.t("Computer")
        case T.Camera: return Lang.t("Camera")
        case T.Printer: return Lang.t("Printer")
        }
        return ""
    }
    // BlueZ calls a television "audio-card"; its class says it: major 4 (audio/video), minor 14 or 15 (monitor, display with speakers)
    function screen(d) { const c = d.deviceClass ?? 0; return (c >> 8 & 31) === 4 && (c >> 2 & 63) >= 14 }
    function picture(icon) {
        const known = { "audio-headset": "audio-headphones", "audio-headphones": "audio-headphones", "audio-card": "audio-speakers", "audio-speakers": "audio-speakers", "input-keyboard": "input-keyboard", "input-mouse": "input-mouse", "input-gaming": "input-gamepad", "phone": "smartphone", "computer": "computer" }
        return (known[icon] ?? "network-bluetooth") + "-symbolic"
    }
    function read() {
        if (!wanted) return
        const a = [], f = []
        for (const d of manager.devices) {
            if (d.blocked) continue
            const unnamed = !d.name || /^([0-9A-F]{2}[-:]){5}/i.test(d.name)
            const e = { id: d.ubi, title: unnamed ? d.address : d.friendlyName || d.name, kind: kind(d), icon: screen(d) ? "video-television-symbolic" : picture(d.icon), state: busy[d.ubi] ?? (d.connected ? "on" : "off"), battery: d.battery ? d.battery.percentage : -1, failed: !!failed[d.ubi] && !d.connected }
            if (d.paired) a.push(e)
            else if (searching && !unnamed) f.push(e)       // nameless ones are passers-by
        }
        // connected ones first when the panel opens; after that nobody changes place, so that a second click does not hit another device
        const place = (list, e) => { const i = list.findIndex(o => o.id === e.id); return i < 0 ? list.length : i }
        const by = old => (x, y) => place(old, x) - place(old, y) || (y.state === "on") - (x.state === "on") || x.title.localeCompare(y.title)
        a.sort(by(known)); f.sort(by(found))
        if (JSON.stringify(known) !== JSON.stringify(a)) known = a
        if (JSON.stringify(found) !== JSON.stringify(f)) found = f
    }
    onWantedChanged: { if (wanted) read(); else { stopSearch(); known = []; found = []; failed = ({}) } }
    onSearchingChanged: { if (!searching && hunt?.begun) hunt = null; later.start() }
    onOnChanged: later.start()
    Component.onDestruction: stopSearch()
    Timer { id: later; interval: 60; onTriggered: b.read() }
    // a search costs battery and disturbs sound, so it ends by itself
    Timer { interval: 60000; running: !!b.hunt; onTriggered: b.stopSearch() }
    Connections {
        target: b.manager
        enabled: b.wanted
        function onDeviceAdded() { later.start() }
        function onDeviceRemoved() { later.start() }
        function onDeviceChanged() { later.start() }
        function onConnectedDevicesChanged() { later.start() }
    }
}
