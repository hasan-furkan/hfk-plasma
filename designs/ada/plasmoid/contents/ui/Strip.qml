import QtQuick
import "core/i18n.js" as Lang
// The face of a piece: a head that never moves, then its name, value and note. The dock and the open panel show the same strip, so one becomes the other.
Item {
    id: s
    property string module
    property var d
    property bool panel: false        // inside an open panel: the value moves up into the body
    property real reveal: 1           // 0 only the head, 1 everything
    readonly property bool mirrored: ["network", "bluetooth", "sound", "devices", "clipboard", "notifications", "calendar"].includes(module)      // the right half of the dock
    property var dock                 // for the dials and the length of the title
    readonly property bool tune: module === "music" && !panel
    readonly property bool dials: module === "system"
    // name, value, note; ring NaN = the piece has no gauge; aside = far end of an open panel
    readonly property var facts: {
        switch (module) {
        case "music": return { name: panel ? Lang.t("Music") : "", value: panel ? "" : d.trackTitle, note: "", ring: NaN, aside: d.trackTimes }
        case "network": return { name: panel ? (d.online ? d.networkName || Lang.t("Connected") : Lang.t("No connection")) : Lang.t("Network"), value: d.online ? d.networkName || Lang.t("Connected") : Lang.t("Offline"), note: "", ring: NaN, aside: d.online ? "↓ " + Style.speed(d.netDown) + "   ↑ " + Style.speed(d.netUp) : "" }
        case "bluetooth": {
            const b = d.bluetooth, n = b?.connectedCount ?? 0, one = (b?.known ?? []).find(k => k.state === "on")
            return { name: !panel ? "Bluetooth" : !b?.on ? Lang.t("Off") : n ? Lang.n(n, "{n} device connected", "{n} devices connected") : Lang.t("No device connected"), value: !b?.on ? Lang.t("Off") : one ? one.title : n ? Lang.t("Connected") : Lang.t("On"), note: "", ring: one?.battery >= 0 ? one.battery : NaN }
        }
        case "sound": return { name: Lang.t("Sound"), value: d.muted ? Lang.c("volume", "Muted") : Style.pct(d.volume), note: "", ring: d.muted ? 0 : d.volume }
        case "devices": {
            const all = d.devices?.items ?? [], one = all.find(i => i.mounted && i.total > 0 && !isNaN(i.free))
            return { name: panel ? Lang.n(all.length, "{n} device plugged in", "{n} devices plugged in") : one?.name ?? all[0]?.name ?? Lang.t("Device"), value: one ? Style.big(one.free).join(" ") : "", note: one ? Lang.t("free") : "", ring: one ? (1 - one.free / one.total) * 100 : NaN }
        }
        case "clipboard": { const n = d.clipboard?.count ?? 0; return { name: panel ? (n ? Lang.n(d.clipboard.found, "{n} entry", "{n} entries") : "") : Lang.t("Clipboard"), value: n ? String(n) : Lang.t("Empty"), note: n ? Lang.n(n, "entry", "entries") : "", ring: NaN } }
        case "notifications": {
            const o = d.notifications, n = o?.unread ?? 0
            return { name: !panel ? Lang.c("piece", "Notifications") : n ? Lang.t("{n} unread", { n: n }) : Lang.t("All read"), value: n ? Lang.t("{n} new", { n: n }) : o?.quiet ? Lang.c("piece", "Do not disturb") : Lang.t("Nothing new"), note: "", ring: o?.jobs > 0 ? o.jobsPercentage : NaN }
        }
        case "calendar": return { name: d.dateLong, value: "", note: "", ring: NaN }
        }
        return { name: "", value: "", note: "", ring: NaN }
    }
    readonly property real headWidth: module === "calendar" ? clock.implicitWidth + 40 : tune ? 50 + dock.titleRoom + 20 : dials ? face.item?.width ?? Style.unit : Style.unit
    readonly property real fullWidth: headWidth + (words.implicitWidth > 0 ? words.implicitWidth + (module === "calendar" ? 2 : 6) + 20 : 0)
    readonly property string glyph: ["music", "system", "calendar", "launcher"].includes(module) ? "" : module === "network" ? (d.online ? "net" : "offline")
        : module === "sound" ? (d.muted ? "mute" : "volume") : module === "notifications" && d.notifications?.quiet ? "quiet" : module
    implicitHeight: Style.unit
    property real spare: 0            // room left over at each end: widened pieces are equally wide, whatever they have to say
    Behavior on spare { enabled: s.dock?.ready ?? false; NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } }

    Item {
        id: head
        width: s.headWidth; height: Style.unit
        x: s.mirrored ? s.width - width - s.spare : 0
        Ring { visible: Style.known(s.facts.ring); anchors.centerIn: parent; width: 38; height: 38; value: s.facts.ring
            color: s.facts.urgent || s.facts.ring >= 90 && !["sound", "bluetooth", "notifications"].includes(s.module) ? Style.alarm : Style.accent }
        Glyph { visible: s.glyph !== ""; anchors.centerIn: parent; width: 20; height: 20; name: s.glyph
            color: s.module === "network" && !s.d.online ? Style.alarm : s.module === "bluetooth" && !(s.d.bluetooth?.connectedCount > 0) || s.glyph === "quiet" ? Style.faint : Style.text }
        Rectangle { visible: s.module === "notifications" && (s.d.notifications?.unread ?? 0) > 0; x: head.width / 2 + 3; y: 13; width: 10; height: 10; radius: 5; color: Style.accent; border { width: 2; color: Style.top } }
        Glyph { visible: s.module === "launcher"; anchors.centerIn: parent; width: 22; height: 22; name: "mark"; color: Style.accent }
        Loader { active: s.module === "music"; sourceComponent: s.tune ? inDock : inPanel
            Component { id: inDock; Tune { d: s.d; room: s.dock.titleRoom } }
            Component { id: inPanel; Item { width: Style.unit; height: Style.unit; Cover { x: 6; y: 6; width: 36; height: 36; radius: 18; source: s.d.trackArt } } } }
        Loader { id: face; active: s.dials; sourceComponent: Dials { dock: s.dock } }
        T { id: clock; visible: s.module === "calendar"; anchors.centerIn: parent; text: s.d.time; font.pixelSize: 17; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
    Row {
        id: words
        spacing: 7
        height: Style.unit
        opacity: s.reveal
        visible: opacity > 0 && !s.tune && !s.dials
        x: s.mirrored ? head.x - width - (s.module === "calendar" ? 2 : 6) : head.width + 6
        T { visible: text !== ""; anchors.verticalCenter: parent.verticalCenter; text: s.facts.name; color: s.panel || s.module === "calendar" ? Style.text : Style.soft; font.weight: s.panel ? Font.DemiBold : Font.Medium; width: Math.min(implicitWidth, 180) }
        T { visible: text !== "" && !s.panel; anchors.verticalCenter: parent.verticalCenter; text: s.facts.value; font.weight: Font.DemiBold; width: Math.min(implicitWidth, 150) }
        T { visible: text !== "" && !s.panel; anchors.verticalCenter: parent.verticalCenter; text: s.facts.note; color: s.facts.urgent ? Style.alarm : Style.soft; width: Math.min(implicitWidth, 120) }
    }
    T { visible: s.panel && text !== ""; opacity: s.reveal; anchors.verticalCenter: parent.verticalCenter; x: s.mirrored ? Style.pad : s.width - width - Style.pad; text: s.facts.aside ?? ""; color: Style.soft; font.pixelSize: 13; font.features: { "tnum": 1 } }
}
