import QtQuick
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.workspace.dbus as DBus
import "../i18n.js" as Lang
// Plugged-in drives: free space, open, safe removal and its result.
Item {
    id: v
    property bool wanted: false         // true while its panel is shown: free space is read again every 5 s
    // [{id, name, icon, mounted, free, total (bytes, NaN = unknown), busy, state ("", "opening", "removing", "safe", "failed"), message}]
    property var items: []
    readonly property int count: items.length
    function open(id) {
        const d = solid.data[id]
        if (!d) return
        if (d.Accessible && d["File Path"]) { Qt.openUrlExternally("file://" + encodeURI(d["File Path"])); return }
        mark(id, "opening"); run(id, "mount")
    }
    function remove(id) { mark(id, "removing"); run(id, "unmount") }

    // "safe" is said only of a drive that is seen to be unmounted, with everything on it, and never while it is mounted. The result of the unmounting alone is not enough: the engine
    // hears of it a little later, and by then another program may have mounted the drive again.
    property var marks: ({})            // what was asked for: id -> {state, message, ended (when the unmounting was said to be done)}
    function mark(id, state, message) { const m = Object.assign({}, marks); if (state) m[id] = { state: state, message: message ?? "" }; else delete m[id]; marks = m; later.start() }
    function run(id, what) {
        const service = solid.serviceForSource(id), job = service.startOperationCall(service.operationDescription(what))
        const mine = marks[id]
        job.finished.connect(j => { if ((j.error || j.result === false) && v.marks[id] === mine) v.mark(id, "failed", j.errorText || "") })
        limit.restart()
    }
    // The result of mounting and unmounting: Solid tells it on the session bus, the engine above does not pass it on.
    Instantiator {
        model: hot.sources
        delegate: DBus.SignalWatcher {
            required property string modelData
            busType: DBus.BusType.Session; service: "org.kde.plasmashell"; iface: "org.kde.Solid.Device"
            path: "/org/kde/solid/Device_" + modelData.replace(/[^A-Za-z0-9]/g, c => "_" + c.charCodeAt(0).toString(16).toUpperCase().padStart(2, "0"))
            function dbussetupDone(error, text) { v.done(modelData, "opening", Number(error)) }
            function dbusteardownDone(error, text) { v.done(modelData, "removing", Number(error)) }
        }
    }
    function done(id, what, error) {
        if (marks[id]?.waiting === what) mark(id, what)      // slower than our patience: a stick can write for minutes
        if (marks[id]?.state !== what) return
        if (error === 0) { if (what === "removing") { marks[id].ended = Date.now(); slow.restart() } later.start(); return }
        if (error === 4) { mark(id, ""); return }           // the user closed the password question
        mark(id, "failed", error === 1 ? Lang.t("You are not allowed to do this.") : error === 2 ? Lang.t("A program is using this device.") : what === "opening" ? Lang.t("Could not open the device.") : Lang.t("Could not remove it. Try again."))
    }
    Timer { id: limit; interval: 45000; onTriggered: { for (const id in v.marks) if (["opening", "removing"].includes(v.marks[id].state)) { const what = v.marks[id].state; v.mark(id, "failed", Lang.t("The device did not answer.")); v.marks[id].waiting = what } } }
    P5.DataSource { id: hot; engine: "hotplug"; connectedSources: sources; onSourcesChanged: later.start(); onNewData: later.start() }
    P5.DataSource { id: solid; engine: "soliddevice"; connectedSources: hot.sources; interval: v.wanted && v.count > 0 ? 5000 : 0; onNewData: later.start()
        onSourceRemoved: id => v.mark(id, "") }
    Timer { id: slow; interval: 3100; onTriggered: v.read() }
    Timer { id: later; interval: 60; running: true; onTriggered: v.read() }
    // mounted, at work, or something was asked of it that has not ended yet
    function inUse(id) { const d = solid.data[id], m = marks[id]; return !!d && (!!d.Accessible || (d.State ?? 0) !== 0 || !!m?.waiting || ["opening", "removing"].includes(m?.state)) }
    function read() {
        const out = []
        // first what has ended, for all: the answer for one part of a drive depends on the others
        for (const id of hot.sources) {
            const d = solid.data[id], m = marks[id]
            if (!d || !m) continue
            if (m.ended && !d.Accessible && !d.State) marks[id] = { state: "safe", message: "" }
            else if (d.Accessible && (m.state === "safe" || Date.now() - m.ended > 3000)) delete marks[id]      // mounted again
        }
        for (const id of hot.sources) {
            const h = hot.data[id], d = solid.data[id]
            if (!h || !d || !(d.Removable || d.Hotpluggable) || d.Ignored) continue
            let m = marks[id]
            const state = d.State ?? 0, here = !!d.Accessible
            const shared = hot.sources.some(o => o !== id && d["Parent UDI"] && solid.data[o]?.["Parent UDI"] === d["Parent UDI"] && inUse(o))       // another part of the same drive
            if (m?.state === "opening" && here && state === 0) { mark(id, ""); m = null; Qt.openUrlExternally("file://" + encodeURI(d["File Path"])) }
            out.push({ id: id, name: h.text || d.Description || d.Label || Lang.t("Device"), icon: h.icon || d.Icon || "drive-removable-media", mounted: here,
                       free: here && d["Free Space"] !== undefined ? Number(d["Free Space"]) : NaN, total: Number(d.Size ?? NaN), busy: state !== 0 || m?.state === "opening" || m?.state === "removing", state: m?.state === "safe" && (shared || state !== 0) ? "" : m?.state ?? "", message: m?.message ?? "" })
        }
        items = out
    }
}
