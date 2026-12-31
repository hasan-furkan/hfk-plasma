import QtQuick
import "../../i18n.js" as Lang
// Made-up values with the names of ../Network.qml. A password is right when it is "rightpassword".
Item {
    id: n
    property bool wanted: false
    readonly property string name: networks.find(w => w.state === "on")?.title ?? ""
    readonly property bool active: name !== ""
    readonly property bool online: active
    property bool connecting: attempt !== null
    property bool portal: false
    property bool hasWifi: true
    property bool wifiBlocked: false
    property bool wifiOn: true
    readonly property bool scanning: searching.running
    readonly property var details: { const d = {}; for (const w of networks) if (w.state === "on") d[w.id] = { address: "192.168.1.42", speed: "866 Mbit/s" }; return d }
    property var attempt: null
    property var failure: null
    property var networks: [["Home", "on", true, 82, true], ["Library", "off", true, 38, true], ["Neighbor 5G", "off", false, 64, true], ["Café", "off", false, 41, false]].map(w => ({ id: "wifi:" + w[0], title: w[0], profile: w[2] ? w[0] : "", state: w[1], known: w[2], signal: w[3], secure: w[4], enterprise: false, asks: w[4] && !w[2], minimum: 8 }))
    property var connections: [{ id: "con:1", title: "Work VPN", state: "off", kind: "vpn", icon: "network-vpn-symbolic" }]
    property string secret: ""
    function edit(id, f) { networks = networks.map(w => w.id === id ? Object.assign({}, w, f) : w); connections = connections.map(c => c.id === id ? Object.assign({}, c, f) : c) }
    function setWifi(on) { wifiOn = on; edit(networks.find(w => w.state === "on")?.id, { state: "off" }) }
    function scan() { searching.restart() }
    function connect(id, password) {
        if (id.startsWith("con:")) { edit(id, { state: "on" }); return }
        const w = networks.find(x => x.id === id)
        failure = null; secret = w.asks ? password : "rightpassword"; attempt = { id: id, title: w.title, fresh: !w.known, password: !!password, path: "", asking: false }; edit(id, { state: "connecting" }); wait.restart()
    }
    function disconnect(id) { if (attempt?.id === id) { attempt = null; wait.stop() } edit(id, { state: "off" }) }
    function forget(id, profile) { edit(id, { state: "off", known: false, profile: "", asks: networks.find(w => w.id === id)?.secure ?? false }) }
    function connectHidden(ssid, password) { failure = null; secret = password; attempt = { id: "wifi:" + ssid, title: ssid, fresh: true, hidden: true, password: !!password, path: "", asking: false }; wait.restart() }
    function openSettings() {}
    function openPortal() {}
    Timer { id: searching; interval: 1500 }
    Timer { id: wait; interval: 1500; onTriggered: {
        const a = n.attempt; n.attempt = null
        if (n.secret !== "rightpassword") { n.edit(a.id, { state: "off" }); n.failure = { id: a.id, title: a.title, text: Lang.t("Wrong password"), wrong: true, fresh: true, hidden: !!a.hidden }; return }
        n.edit(n.networks.find(w => w.state === "on")?.id, { state: "off" }); n.edit(a.id, { state: "on", known: true, asks: false })
    } }
}
