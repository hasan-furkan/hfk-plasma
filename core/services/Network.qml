import QtQuick
import org.kde.kcmutils as KCM
import org.kde.kitemmodels as Models
import org.kde.plasma.networkmanagement as NM
import org.kde.plasma.workspace.dbus as DBus
import "../i18n.js" as Lang
// Network through KDE's NetworkManager module. Name and online state are always known; the lists are filled and searched only while `wanted`.
Item {
    id: n
    property bool wanted: false          // a panel that shows the lists is open
    property string name: ""
    property bool active: false
    property bool connecting: false
    // connectivity: 0 unknown, 1 none, 2 portal (a web page asks for a login), 3 limited, 4 full
    readonly property bool online: status.connectivity === 4 || (status.connectivity === 0 && active)
    readonly property bool portal: status.connectivity === 2
    readonly property bool hasWifi: devices.item?.wirelessDeviceAvailable ?? false
    readonly property bool wifiBlocked: radio.item ? !radio.item.wirelessHwEnabled : false    // by a key or the firmware
    readonly property bool wifiOn: radio.item?.wirelessEnabled ?? false
    readonly property bool scanning: wanted && wifiOn && (handler.scanning || justAsked.running)
    property var networks: []            // Wi-Fi: {id, title, profile (uuid of the saved connection, "" = none), state, known, signal, secure, enterprise, asks, minimum}; connected, known, then by signal
    property var connections: []         // cable, VPN …: {id, title, state, kind: "wired" | "vpn" | "other", icon}
    property var details: ({})           // id → {address, speed}, of every connection that is on
    property var attempt: null           // {turn, id, title, fresh, hidden, password, asking}: what we are connecting to now, also after the panel has closed; asking = KDE's own password window is open
    property var failure: null           // {id, title, text, wrong, fresh, hidden}: why the last attempt ended; wrong = the password, fresh = the network was not known before
    // state: "on", "connecting", "leaving", "off"

    function setWifi(on) { failure = null; if (!on) attempt = dropped = null; handler.enableWireless(on) }
    function scan() { handler.requestScan(); justAsked.restart() }
    function connect(id, password) {
        const r = rows[id]
        if (!r) return
        failure = null
        const turn = r.wifi ? begin({ id: id, title: r.title, fresh: !r.uuid, password: !!password, path: r.uuid ? r.connection : "", sent: !!r.uuid, asking: false, device: r.device && r.device !== "/" ? r.device : wifiDevice }) : 0
        if (r.uuid) { handler.activateConnection(r.connection, r.device, r.specific); return }
        // KDE's module does not tell which connection it makes. What was saved before is asked first: only one that was not there can be ours, and only ours is ever removed again
        const go = () => { if (attempt?.turn !== turn) return; alter(turn, { sent: true }); if (password) handler.addAndActivateConnection(r.device, r.specific, password); else handler.addAndActivateConnection(r.device, r.specific) }
        call("/Settings", "Settings", "ListConnections", [], "", v => { alter(turn, { saved: Array.from(v[0] ?? []).map(String) }); go() }, go)
    }
    function disconnect(id) {
        const r = rows[id], a = attempt?.id === id ? attempt : null
        if (a) { if (a.sent && !a.path) dropped = a; attempt = null }
        if (a?.path) handler.deactivateConnection(a.path, a.device)
        else if (r?.connection && r.state !== "off") handler.deactivateConnection(r.connection, r.device)
    }
    // profile = the one the question was about; a name can have several, and the row may show another one by now
    function forget(id, profile) { const r = rows[id]; if (!profile || r?.uuid !== profile || !r.connection) return; handler.removeConnection(r.connection); if (failure?.id === id) failure = null }
    function connectHidden(ssid, password) {
        const id = "wifi:" + ssid, bytes = new Uint8Array(unescape(encodeURIComponent(ssid)).split("").map(c => c.charCodeAt(0))).buffer
        failure = null
        const turn = begin({ id: id, title: ssid, fresh: true, hidden: true, password: !!password, path: "", asking: false, device: "" })
        const settings = { "connection": { "id": ssid, "type": "802-11-wireless" }, "802-11-wireless": { "ssid": bytes, "hidden": true, "mode": "infrastructure" } }
        if (password) settings["802-11-wireless-security"] = { "key-mgmt": "wpa-psk", "psk": password }
        const failed = text => { if (attempt?.turn === turn) fail(text, false, false); else if (dropped?.turn === turn) dropped = null }
        findAdapter(device => { if (attempt?.turn !== turn) return
            if (!device) return failed(Lang.t("No Wi-Fi adapter found"))
            alter(turn, { device: device, sent: true })
            call("", "", "AddAndActivateConnection", [settings, new DBus.objectPath(device), new DBus.objectPath("/")], "(a{sa{sv}}oo)", v => {
                const path = String(v[0] ?? "")
                if (dropped?.turn === turn) { dropped = null; handler.deactivateConnection(path, device) } else alter(turn, { path: path, seen: true })
            }, () => failed(Lang.t("Network not found"))) })
    }
    // The Wi-Fi adapter: of a listed network, or asked for when no network is in sight. "" = there is none
    function findAdapter(then) {
        if (wifiDevice) return then(wifiDevice)
        call("", "", "GetDevices", [], "", v => {
            const all = Array.from(v[0] ?? []).map(String)
            let left = all.length, told = false
            const next = (path, type) => { --left; if (!told && (type === 2 || !left)) { told = true; then(type === 2 ? path : "") } }        // 2 = NM_DEVICE_TYPE_WIFI
            if (!left) then("")
            for (const path of all) call(path.replace(/^.*NetworkManager/, ""), "org.freedesktop.DBus.Properties", "Get", [service + ".Device", "DeviceType"], "(ss)", t => next(path, Number(t[0])), () => next(path, 0))
        }, () => then(""))
    }
    function openSettings() { KCM.KCMLauncher.openSystemSettings("kcm_networkmanagement") }
    function openPortal() { Qt.openUrlExternally(status.networkCheckUrl) }

    property var rows: ({})
    property string wifiDevice: ""
    readonly property string service: "org.freedesktop.NetworkManager"
    function call(path, part, member, args, signature, done, failed) {
        const reply = DBus.SystemBus.asyncCall({ service: service, path: "/org/freedesktop/NetworkManager" + path, iface: part.startsWith("org.") ? part : service + (part ? "." + part : ""), member: member, arguments: args, signature: signature })
        reply.finished.connect(() => reply.isError ? failed() : done(reply.values ?? []))
    }
    // An answer belongs to the attempt that asked, never to a later one for the same name
    property int turns: 0
    property var dropped: null           // an attempt the user has cancelled before its connection was known: that is ended as soon as it shows
    readonly property bool awake: wanted || !!attempt || !!dropped       // an attempt goes on without the panel
    property var running: []             // Wi-Fi connections that are on or being made: {connection, device, state}
    function begin(a) { a.turn = ++turns; attempt = dropped = null; attempt = a; patience.restart(); return a.turn }
    function alter(turn, more) { if (attempt?.turn === turn) attempt = Object.assign({}, attempt, more) }
    // ours = it is proven that what this attempt made has failed. A network that never worked is not kept then; this also closes KDE's own password window
    function fail(text, wrong, ours) {
        const a = attempt
        if (!a) return
        failure = { id: a.id, title: a.title, text: text, wrong: wrong, fresh: a.fresh, hidden: !!a.hidden }
        attempt = null
        if (ours && a.fresh && a.path) handler.removeConnection(a.path)
    }
    // NetworkManager's device states: 60 needs a password, 100 connected, 120 failed; reasons in NetworkManager's NMDeviceStateReason
    function deviceState(state, reason) {
        // The adapter does not say which connection it speaks of: it is ours once that was seen on it, and as long as no other one is there
        if (attempt) read()
        if (!attempt?.seen) return
        if (state === 100) { attempt = null; return }
        if (![60, 120].includes(state)) return
        if (attempt.path && running.some(c => c.device === attempt.device && c.connection !== attempt.path)) { attempt = null; return }
        const secret = [7, 8, 9, 10].includes(reason)
        if (state === 60 && secret) {
            if (attempt.fresh) fail(attempt.password ? Lang.t("Wrong password") : Lang.t("This network needs a password"), true, true)
            else if (wanted) alter(attempt.turn, { asking: true })
            else attempt = null         // KDE's window asks, and nobody looks at ours
        } else if (state === 120) {
            if (secret) fail(attempt.fresh ? Lang.t("Wrong password") : Lang.t("The saved password is wrong: forget the network and reconnect"), true, true)
            else fail(reason === 53 ? Lang.t("Network not found") : [5, 6, 15, 16, 17].includes(reason) ? Lang.t("The network gave no address") : reason === 11 ? Lang.t("The network did not answer") : Lang.t("Could not connect"), false, true)
        }
    }
    Timer { id: patience; interval: 60000; onTriggered: {
        n.dropped = null
        if (n.attempt && !n.attempt.asking) n.read()
        if (n.attempt && !n.attempt.asking) n.fail(Lang.t("The network did not answer"), false, n.running.some(c => c.connection === n.attempt.path && c.device === n.attempt.device))
    } }
    Timer { id: justAsked; interval: 2500 }

    NM.NetworkStatus { id: status }
    NM.NetworkModel { id: model }
    NM.Handler {
        id: handler
        onConnectionActivationFailed: (path, message) => { if (n.attempt && (n.attempt.path ? n.attempt.path === path : !!n.attempt.saved && !n.attempt.saved.includes(path))) n.fail(Lang.t("Could not connect"), false, true) }
    }
    component Watch: Connections {
        function onDataChanged() { later.start() }
        function onRowsInserted() { later.start() }
        function onRowsRemoved() { later.start() }
        function onModelReset() { later.start() }
    }
    Watch { target: model }
    Timer { id: later; interval: n.awake ? 60 : 500; running: true; onTriggered: n.read() }
    Loader { id: devices; active: n.wanted; sourceComponent: NM.AvailableDevices {} }
    Loader { id: radio; active: n.wanted; sourceComponent: NM.EnabledConnections {} }
    Loader { id: shown; active: n.awake; sourceComponent: NM.AppletProxyModel { sourceModel: model } }
    Loader {
        active: !!n.attempt?.device
        sourceComponent: DBus.SignalWatcher {
            busType: DBus.BusType.System; service: n.service; path: n.attempt?.device ?? ""; iface: n.service + ".Device"
            function dbusStateChanged(state, old, reason) { n.deviceState(Number(state), Number(reason)) }
        }
    }
    Timer { interval: 15000; repeat: true; running: n.wanted && n.wifiOn && !n.attempt; onTriggered: handler.requestScan() }
    onWantedChanged: {
        if (wanted) { scan(); later.restart() }
        else { failure = null; if (attempt?.asking) attempt = null }
    }
    onAwakeChanged: if (!awake) { networks = []; connections = []; details = ({}); rows = ({}); running = [] }
    onWifiOnChanged: if (wanted && wifiOn) scan()

    function read() {
        const role = r => model.Models.KRoleNames.role(r)
        const state = role("ConnectionState"), type = role("Type"), label = role("Name")
        let best = "", rank = 0, busy = false
        for (let i = 0; i < model.rowCount(); ++i) {
            const at = model.index(i, 0), st = model.data(at, state)
            if (st === NM.Enums.Activating) busy = true
            if (st !== NM.Enums.Activated) continue
            const kind = model.data(at, type)
            const r = kind === NM.Enums.Wired ? 3 : kind === NM.Enums.Wireless ? 2 : 1   // bridges, VPNs and loopback only when nothing else is up
            if (r > rank) { rank = r; best = String(model.data(at, label) || "") }
        }
        if (name !== best) name = best
        if (active !== rank > 0) active = rank > 0
        if (connecting !== busy) connecting = busy
        if (awake && shown.item) readLists(shown.item)
    }
    function readLists(m) {
        const E = NM.Enums, map = {}, wifi = [], other = [], names = {}, live = []
        for (const r of ["ConnectionState", "Type", "ItemUniqueName", "Name", "Ssid", "Uuid", "ConnectionPath", "DevicePath", "SpecificPath", "Signal", "SecurityType", "ConnectionIcon", "ConnectionDetailsModel"]) names[r] = m.Models.KRoleNames.role(r)
        const info = {}
        for (let i = 0; i < m.rowCount(); ++i) {
            const at = m.index(i, 0), get = r => m.data(at, names[r]), type = get("Type"), st = get("ConnectionState"), isWifi = type === E.Wireless
            const state = st === E.Activated ? "on" : st === E.Activating ? "connecting" : st === E.Deactivating ? "leaving" : "off"
            const uuid = String(get("Uuid") || ""), ssid = String(get("Ssid") || get("Name") || ""), icon = String(get("ConnectionIcon") || "")
            const id = isWifi ? "wifi:" + ssid : "con:" + uuid
            const r = { wifi: isWifi, title: isWifi ? ssid : String(get("ItemUniqueName") || get("Name")), uuid: uuid, connection: String(get("ConnectionPath") || ""), device: String(get("DevicePath") || ""), specific: String(get("SpecificPath") || ""), state: state }
            if (isWifi && r.connection && (state === "on" || state === "connecting")) live.push({ id: id, connection: r.connection, device: r.device, state: state })
            if (state === "on") info[id] = readDetails(get("ConnectionDetailsModel"))
            if (isWifi) {
                // of several saved ones with the same name the one in use, else the one that stood here before
                const rank = (u, st) => !u ? 0 : st !== "off" ? 3 : u === rows[id]?.uuid ? 2 : 1
                if (!ssid || (map[id] && rank(uuid, state) <= rank(map[id].uuid, wifi.find(w => w.id === id).state))) continue
                if (r.device && r.device !== "/") wifiDevice = r.device
                const sec = get("SecurityType"), open = [E.NoneSecurity, E.OWE, E.UnknownSecurity].includes(sec), psk = [E.StaticWep, E.WpaPsk, E.Wpa2Psk, E.SAE].includes(sec)
                const old = map[id] ? wifi.findIndex(w => w.id === id) : -1
                if (old >= 0) wifi.splice(old, 1)
                wifi.push({ id: id, title: ssid, profile: uuid, state: state, known: uuid !== "", signal: Math.round(get("Signal") || 0), secure: !open, enterprise: !open && !psk, asks: psk && !uuid, minimum: sec === E.StaticWep ? 5 : 8 })
            } else {
                const kind = type === E.Wired ? "wired" : type === E.Vpn || /vpn/.test(icon) ? "vpn" : "other"
                if (!uuid || (type === E.UnknownConnectionType && kind === "other")) continue    // loopback, tun and the like belong to other programs
                other.push({ id: id, title: r.title, state: state, kind: kind, icon: kind === "vpn" ? "network-vpn-symbolic" : kind === "wired" ? "network-wired-symbolic" : icon })
            }
            map[id] = r
        }
        const order = w => w.state !== "off" ? 0 : w.known ? 1 : 2
        // signal in steps of 10, so that the rows do not jump about under the hand
        wifi.sort((a, b) => order(a) - order(b) || Math.round(b.signal / 10) - Math.round(a.signal / 10) || a.title.localeCompare(b.title))
        rows = map; running = live
        if (JSON.stringify(networks) !== JSON.stringify(wifi)) networks = wifi
        if (JSON.stringify(connections) !== JSON.stringify(other)) connections = other
        if (JSON.stringify(details) !== JSON.stringify(info)) details = info
        // last, because the end of an attempt can empty the lists
        const find = a => live.find(c => a?.sent && c.device === a.device && (a.path ? c.connection === a.path : !a.hidden && c.id === a.id && !a.saved?.includes(c.connection)))
        const ours = find(attempt), late = find(dropped)
        if (late) { dropped = null; handler.deactivateConnection(late.connection, late.device) }
        if (ours?.state === "on") attempt = null
        else if (ours && !attempt.seen) alter(attempt.turn, { seen: true, path: attempt.path || (attempt.saved ? ours.connection : "") })
    }
    // the details model holds translated labels, so the values are recognised by their form; the first address is the computer's own
    function readDetails(m) {
        const out = { address: "", speed: "" }
        if (!m) return out
        const role = m.Models.KRoleNames.role("detailValue")
        for (let i = 0; i < m.rowCount(); ++i) {
            const v = String(m.data(m.index(i, 0), role) || "")
            if (!out.address && /^\d+\.\d+\.\d+\.\d+/.test(v)) out.address = v.replace(/\/\d+$/, "")
            else if (!out.speed && /^\d[\d.,\s]*[^\d\s:.,/]+\/[^\d\s:,/]+$/.test(v)) out.speed = v.replace(/bit/i, "bit")       // a number and a unit "per" something: MBit/s, Gb/sek.
        }
        return out
    }
}
