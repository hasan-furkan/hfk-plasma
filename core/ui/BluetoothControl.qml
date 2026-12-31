import QtQuick
import "parts" as Parts
import "../i18n.js" as Lang
// Bluetooth panel. Needs data.bluetooth (core/services/Bluetooth.qml).
Parts.Scroll {
    id: ui
    required property var data
    readonly property var s: data.bluetooth
    readonly property bool shown: visible
    property string open: ""             // id of the unfolded device
    property bool sure: false            // it asks whether to forget the device
    readonly property int indent: look.pad * 2 + look.iconSize
    onShownChanged: { if (s) s.wanted = shown; fold() }
    Component.onCompleted: if (s) s.wanted = shown
    Component.onDestruction: if (s) s.wanted = false
    Keys.onEscapePressed: e => { if (open) fold(); else e.accepted = false }
    function fold() { open = ""; sure = false }
    function words(d) {
        const state = d.state === "connecting" ? Lang.t("Connecting…") : d.state === "leaving" ? Lang.t("Disconnecting…") : d.state === "on" ? Lang.t("Connected") : d.failed ? Lang.t("Could not connect: is it on and nearby?") : ""
        return [state || d.kind, d.battery >= 0 ? Lang.t("Battery {percent}", { percent: Lang.percent(d.battery) }) : ""].filter(Boolean).join(" · ")
    }
    component Empty: Parts.Txt { look: ui.look; small: true; x: ui.look.pad; width: parent.width - 2 * x; height: implicitHeight + ui.look.gap * 2; wrapMode: Text.WordWrap }

    Parts.Section {
        look: ui.look; width: parent.width; title: "Bluetooth"; visible: ui.s?.available ?? false
        Parts.Toggle { look: ui.look; label: "Bluetooth"; checked: ui.s?.on ?? false; anchors.verticalCenter: parent.verticalCenter; onToggled: on => ui.s.setOn(on) }
    }
    Empty { visible: text !== ""; text: !ui.s ? Lang.t("Bluetooth service not available.") : !ui.s.available ? Lang.t("No Bluetooth adapter found.") : !ui.s.on ? Lang.t("Bluetooth is off.") : known.count === 0 ? Lang.t("No paired devices.") : "" }
    Parts.Each {
        id: known
        items: ui.s?.on ? ui.s.known : []
        delegate: Column {
            id: entry
            required property string key
            readonly property var it: known.of(key)
            width: parent?.width ?? 0
            Parts.Row {
                look: ui.look; width: parent.width; iconEnd: true; icon: entry.it?.icon ?? ""; title: entry.it?.title ?? ""; whole: true; note: entry.it ? ui.words(entry.it) : ""; noteColor: entry.it?.failed ? ui.look.alarm : ui.look.soft
                selected: entry.it?.state === "on"; busy: entry.it?.state === "connecting" || entry.it?.state === "leaving"
                onClicked: { if (entry.it.state === "off") { ui.fold(); ui.s.connect(entry.key) } else more() }
                onMenu: more()
                function more() { const same = ui.open === entry.key; ui.fold(); if (!same) ui.open = entry.key }
                Parts.Button { look: ui.look; quiet: true; icon: "overflow-menu-symbolic"; label: Lang.t("Options for {name}", { name: entry.it?.title }); anchors.verticalCenter: parent.verticalCenter; onClicked: parent.parent.more() }
            }
            Column {
                visible: ui.open === entry.key; x: ui.indent; width: parent.width - x - ui.look.pad; spacing: ui.look.gap; topPadding: 2; bottomPadding: ui.look.gap
                Parts.Txt { look: ui.look; small: true; visible: ui.sure; width: parent.width; wrapMode: Text.WordWrap; text: Lang.t("Forget this device? You will have to pair it again to use it.") }
                Row { spacing: ui.look.gap
                    Parts.Button { look: ui.look; visible: !ui.sure; text: entry.it?.state === "on" ? Lang.t("Disconnect") : Lang.t("Connect"); enabled: entry.it?.state === "on" || entry.it?.state === "off"; onClicked: { if (entry.it.state === "on") ui.s.disconnect(entry.key); else ui.s.connect(entry.key); ui.fold() } }
                    Parts.Button { look: ui.look; visible: ui.sure; text: Lang.t("Cancel"); onClicked: ui.fold() }
                    Parts.Button { look: ui.look; danger: true; text: ui.sure ? Lang.t("Forget") : Lang.t("Forget…"); onClicked: { if (ui.sure) { ui.s.forget(entry.key); ui.fold() } else ui.sure = true } }
                }
            }
        }
    }
    Parts.Section {
        look: ui.look; width: parent.width; title: Lang.t("New device"); visible: ui.s?.on ?? false
        Parts.Busy { look: ui.look; visible: ui.s?.searching ?? false; anchors.verticalCenter: parent.verticalCenter }
        Parts.Button { look: ui.look; text: ui.s?.searching ? Lang.t("Stop") : Lang.t("Search"); anchors.verticalCenter: parent.verticalCenter; onClicked: { if (ui.s.searching) ui.s.stopSearch(); else ui.s.search() } }
    }
    Empty { visible: (ui.s?.on ?? false) && (ui.s?.searching ?? false) && fresh.count === 0; text: Lang.t("Searching… Put the device in pairing mode.") }
    Parts.Each {
        id: fresh
        items: ui.s?.on ? ui.s.found : []
        delegate: Parts.Row {
            required property string key
            readonly property var it: fresh.of(key)
            look: ui.look; width: parent?.width ?? 0; icon: it?.icon ?? ""; title: it?.title ?? ""; note: it?.kind ?? ""
            onClicked: ui.s.pair(key)
            Parts.Txt { look: ui.look; small: true; text: Lang.t("Pair"); anchors.verticalCenter: parent.verticalCenter }
        }
    }
}
