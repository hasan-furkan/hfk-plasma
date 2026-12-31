import QtQuick
import "parts" as Parts
import "../i18n.js" as Lang
// Network panel: Wi-Fi with password, hidden networks, cable and VPN. Needs data.network (core/services/Network.qml).
Base {
    id: ui
    required property var look
    required property var data
    property int maxHeight: 0
    implicitWidth: 320; implicitHeight: foot.y + foot.height
    readonly property var s: data.network
    readonly property bool shown: visible
    property string open: ""             // id of the row that is unfolded; "hidden" = the form for a hidden network
    property string mode: ""             // "password", "actions", "forget"
    property string profile: ""          // the saved connection the question "forget?" is about
    readonly property int indent: look.pad * 2 + look.iconSize
    onShownChanged: { if (s) s.wanted = shown; fold(); if (shown) recall() }
    Component.onCompleted: { if (s) s.wanted = shown; if (shown) recall() }
    Component.onDestruction: if (s) s.wanted = false
    Keys.onEscapePressed: e => { if (open) fold(); else e.accepted = false }
    function fold() { open = ""; mode = "" }
    function unfold(id, how) { if (open === id && mode === how) { fold(); return } open = id; mode = how }
    function press(w) {
        if (w.state === "connecting" || w.state === "leaving" || s.attempt?.id === w.id) unfold(w.id, "actions")
        else if (w.state === "on") unfold(w.id, "actions")
        else if (w.enterprise && !w.known) s.openSettings()
        else if (w.asks) unfold(w.id, "password")
        else { fold(); s.connect(w.id) }
    }
    function facts(id, brief) { const d = s.details[id]; return [Lang.t("Connected"), d?.address, brief ? "" : d?.speed].filter(Boolean).join(" · ") }
    function words(w, brief) {
        const a = s.attempt?.id === w.id ? s.attempt : null, f = s.failure?.id === w.id ? s.failure : null
        if (a?.asking) return Lang.t("Password needed: type it in the window that opened")
        if (a || w.state === "connecting") return Lang.t("Connecting…")
        if (w.state === "leaving") return Lang.t("Disconnecting…")
        if (w.state === "on") return facts(w.id, brief)
        if (f) return f.text
        return w.known ? Lang.t("Saved") : w.enterprise ? Lang.t("Company network, see settings") : w.secure ? "" : Lang.t("No password")
    }
    // a wrong password brings the field back by itself, also when it was told while the panel was closed
    function recall() {
        const f = s?.failure
        if (f?.hidden) { open = "hidden"; mode = "password" }
        else if (f?.wrong && f.fresh) { open = f.id; mode = "password" }
    }
    Connections { target: ui.s ?? null; function onFailureChanged() { if (ui.shown) ui.recall() } }
    readonly property string hiddenTry: s?.attempt?.hidden ? s.attempt.id : s?.failure?.hidden ? s.failure.id : ""

    Parts.Scroll {
        id: list
        look: ui.look; width: parent.width; height: implicitHeight; maxHeight: ui.maxHeight > 0 ? Math.max(1, ui.maxHeight - foot.height - 2 * ui.look.gap - 1) : 0
        component Empty: Parts.Txt { look: ui.look; small: true; x: ui.look.pad; width: parent.width - 2 * x; height: implicitHeight + ui.look.gap * 2; wrapMode: Text.WordWrap }

        Empty { visible: !ui.s; text: Lang.t("Network service not available.") }
        Parts.Row { look: ui.look; width: parent.width; visible: ui.s?.portal ?? false; icon: "internet-web-browser-symbolic"; title: Lang.t("This network asks you to log in"); note: Lang.t("Open the login page"); onClicked: ui.s.openPortal() }
        Parts.Section {
            look: ui.look; width: parent.width; title: "Wi-Fi"; visible: (ui.s?.hasWifi ?? false) || (ui.s?.wifiBlocked ?? false)
            Parts.Busy { look: ui.look; visible: ui.s?.scanning ?? false; anchors.verticalCenter: parent.verticalCenter }
            Parts.Button { look: ui.look; quiet: true; visible: (ui.s?.wifiOn ?? false) && !(ui.s?.scanning ?? false); icon: "view-refresh-symbolic"; label: Lang.t("Search again"); anchors.verticalCenter: parent.verticalCenter; onClicked: ui.s.scan() }
            Parts.Toggle { look: ui.look; label: "Wi-Fi"; checked: ui.s?.wifiOn ?? false; enabled: !(ui.s?.wifiBlocked ?? false); anchors.verticalCenter: parent.verticalCenter; onToggled: on => ui.s.setWifi(on) }
        }
        Empty {
            visible: text !== ""
            text: !ui.s ? "" : ui.s.wifiBlocked ? Lang.t("Wi-Fi is turned off by a key or a switch.") : !ui.s.hasWifi ? "" : !ui.s.wifiOn ? Lang.t("Wi-Fi is off.") : wifi.count > 0 ? "" : ui.s.scanning ? Lang.t("Searching for networks…") : Lang.t("No networks nearby.")
        }
        Parts.Each {
            id: wifi
            items: ui.s?.wifiOn ? ui.s.networks : []
            delegate: Column {
                id: entry
                required property string key
                readonly property var it: wifi.of(key)
                readonly property bool open: ui.open === key
                readonly property bool failed: ui.s?.failure?.id === key && it?.state === "off"
                width: parent?.width ?? 0
                Parts.Row {
                    look: ui.look; width: parent.width; title: entry.it?.title ?? ""; selected: entry.it?.state === "on"
                    icon: { const q = entry.it?.signal ?? 0; return "network-wireless-connected-" + (q > 75 ? "100" : q > 50 ? "75" : q > 25 ? "50" : q > 5 ? "25" : "00") + "-symbolic" }
                    whole: true; brief: entry.it ? ui.words(entry.it, true) : ""; note: entry.it ? ui.words(entry.it) : ""; noteColor: entry.failed ? ui.look.alarm : ui.look.soft
                    busy: entry.it?.state === "connecting" || entry.it?.state === "leaving" || ui.s?.attempt?.id === entry.key
                    onClicked: ui.press(entry.it)
                    onMenu: if (entry.it.known) ui.unfold(entry.key, "actions")
                    Parts.Button { look: ui.look; quiet: true; visible: entry.it?.known ?? false; icon: "overflow-menu-symbolic"; label: Lang.t("Options for {name}", { name: entry.it?.title }); anchors.verticalCenter: parent.verticalCenter; onClicked: ui.unfold(entry.key, "actions") }
                    Parts.Icon { look: ui.look; visible: entry.it?.secure ?? false; source: "lock-symbolic"; anchors.verticalCenter: parent.verticalCenter }
                }
                Loader {
                    active: entry.open; visible: active; x: ui.indent; width: parent.width - x - ui.look.pad
                    sourceComponent: ui.mode === "password" ? passwordForm : ui.mode === "forget" ? question : actions
                }
                Component {
                    id: passwordForm
                    Column {
                        spacing: ui.look.gap; bottomPadding: ui.look.gap; topPadding: 2
                        function go() { if (field.text.length < entry.it.minimum) return; const s = ui.s, id = entry.key, word = field.text; field.clear(); ui.fold(); s.connect(id, word) }
                        Component.onCompleted: field.take()
                        Parts.Field { id: field; look: ui.look; width: parent.width; password: true; placeholder: Lang.t("Password"); wrong: entry.failed && !text; escapes: true; onAccepted: parent.go(); onCancelled: ui.fold() }
                        Parts.Txt { look: ui.look; small: true; width: parent.width; wrapMode: Text.WordWrap; visible: field.text.length > 0 && field.text.length < entry.it?.minimum; text: Lang.n(entry.it?.minimum, "At least {n} character", "At least {n} characters") }
                        Row { spacing: ui.look.gap
                            Parts.Button { look: ui.look; primary: true; text: entry.failed ? Lang.t("Try again") : Lang.t("Connect"); enabled: field.text.length >= (entry.it?.minimum ?? 8); onClicked: parent.parent.go() }
                            Parts.Button { look: ui.look; text: Lang.t("Cancel"); onClicked: ui.fold() }
                        }
                    }
                }
                Component {
                    id: actions
                    Row {
                        spacing: ui.look.gap; bottomPadding: ui.look.gap; topPadding: 2
                        readonly property bool trying: entry.it?.state === "connecting" || ui.s?.attempt?.id === entry.key
                        Parts.Button { look: ui.look; text: parent.trying ? Lang.t("Cancel") : entry.it?.state === "off" ? Lang.t("Connect") : Lang.t("Disconnect"); onClicked: { if (entry.it.state === "off" && !parent.trying) ui.press(entry.it); else { ui.s.disconnect(entry.key); ui.fold() } } }
                        Parts.Button { look: ui.look; text: Lang.t("Forget…"); danger: true; visible: entry.it?.known ?? false; onClicked: { ui.profile = entry.it.profile; ui.mode = "forget" } }
                    }
                }
                Component {
                    id: question
                    Column {
                        readonly property bool same: entry.it?.profile === ui.profile
                        onSameChanged: if (!same) Qt.callLater(ui.fold)      // the row stands for another connection now
                        spacing: ui.look.gap; bottomPadding: ui.look.gap; topPadding: 2
                        Parts.Txt { look: ui.look; small: true; width: parent.width; wrapMode: Text.WordWrap; text: Lang.t("Forget this network? Its saved password is deleted.") }
                        Row { spacing: ui.look.gap
                            Parts.Button { look: ui.look; text: Lang.t("Cancel"); Component.onCompleted: forceActiveFocus(); onClicked: ui.fold() }
                            Parts.Button { look: ui.look; text: Lang.t("Forget"); danger: true; onClicked: { ui.s.forget(entry.key, ui.profile); ui.fold() } }
                        }
                    }
                }
            }
        }
        Column {
            width: parent.width; visible: (ui.s?.wifiOn ?? false) && (ui.s?.hasWifi ?? false)
            Parts.Row { look: ui.look; width: parent.width; icon: "list-add-symbolic"; title: Lang.t("Connect to a hidden network"); busy: !!ui.s?.attempt && ui.s.attempt.id === ui.hiddenTry && !ui.s.networks.some(w => w.id === ui.hiddenTry); note: busy ? Lang.t("Connecting…") : ""; onClicked: ui.unfold("hidden", "password") }
            Loader {
                active: ui.open === "hidden" && !!ui.s?.attempt?.hidden; visible: active; x: ui.indent
                sourceComponent: Row { bottomPadding: ui.look.gap; topPadding: 2; Parts.Button { look: ui.look; text: Lang.t("Cancel"); onClicked: { ui.s.disconnect(ui.hiddenTry); ui.fold() } } }
            }
            Loader {
                active: ui.open === "hidden" && !ui.s?.attempt?.hidden; visible: active; x: ui.indent; width: parent.width - x - ui.look.pad
                sourceComponent: Column {
                    id: form
                    readonly property bool ready: ssid.text.length > 0 && (pass.text.length === 0 || pass.text.length >= 8)
                    readonly property bool failed: !!ui.s.failure && ui.s.failure.id === ui.hiddenTry
                    spacing: ui.look.gap; bottomPadding: ui.look.gap; topPadding: 2
                    function go() { if (!ready) return; const s = ui.s, name = ssid.text, word = pass.text; pass.clear(); ui.fold(); s.connectHidden(name, word) }       // sent last: the form goes with it
                    Component.onCompleted: { if (failed) { ssid.text = ui.s.failure.title; pass.take() } else ssid.take() }
                    Parts.Txt { look: ui.look; small: true; color: ui.look.alarm; visible: form.failed; text: ui.s.failure?.text ?? "" }
                    Parts.Field { id: ssid; look: ui.look; width: parent.width; placeholder: Lang.t("Network name"); escapes: true; onAccepted: pass.take(); onCancelled: ui.fold() }
                    Parts.Field { id: pass; look: ui.look; width: parent.width; password: true; placeholder: Lang.t("Password (leave empty if none)"); escapes: true; onAccepted: form.go(); onCancelled: ui.fold() }
                    Row { spacing: ui.look.gap
                        Parts.Button { look: ui.look; primary: true; text: Lang.t("Connect"); enabled: form.ready; onClicked: form.go() }
                        Parts.Button { look: ui.look; text: Lang.t("Cancel"); onClicked: ui.fold() }
                    }
                }
            }
        }
        Parts.Section { look: ui.look; width: parent.width; title: Lang.t("Wired and VPN"); visible: others.count > 0 }
        Parts.Each {
            id: others
            items: ui.s?.connections ?? []
            delegate: Parts.Row {
                id: other
                required property string key
                readonly property var it: others.of(key)
                readonly property bool on: !!it && it.state !== "off"
                function flip() { if (on) ui.s.disconnect(key); else ui.s.connect(key) }
                look: ui.look; width: parent?.width ?? 0; icon: it?.icon ?? ""; title: it?.title ?? ""; selected: it?.state === "on"; busy: it?.state === "connecting" || it?.state === "leaving"
                brief: it?.state === "on" ? ui.facts(key, true) : ""; note: it?.state === "on" ? ui.facts(key) : it?.state === "connecting" ? Lang.t("Connecting…") : it?.kind === "vpn" ? "VPN" : ""
                onClicked: flip()
                Parts.Toggle { look: ui.look; label: other.title; checked: other.on; anchors.verticalCenter: parent.verticalCenter; onToggled: other.flip() }
            }
        }
    }
    Rectangle { visible: list.interactive; x: ui.look.pad; y: list.height + ui.look.gap; width: parent.width - 2 * x; height: 1; color: ui.look.line }       // the list goes on behind it
    Parts.Row { id: foot; y: list.height + (list.interactive ? 2 * ui.look.gap + 1 : 0); look: ui.look; width: parent.width; height: visible ? implicitHeight : 0; visible: !!ui.s; icon: "configure-symbolic"; title: Lang.t("Network settings"); onClicked: ui.s.openSettings() }      // stays in sight under a long list
}
