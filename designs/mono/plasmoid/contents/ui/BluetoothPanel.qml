import QtQuick
import "core/i18n.js" as Lang
Body {
    id: p
    property var d
    property alias control: list.control
    readonly property var near: (d.bluetooth?.known ?? []).find(k => k.state === "on" && k.battery >= 0) ?? null
    title: Lang.t("Wireless devices")
    note: near ? Lang.t("Battery {percent}", { percent: Lang.percent(near.battery) }) : ""
    Fig { visible: p.d.bluetooth?.on ?? false; size: 128; small: 22; value: String(p.d.bluetooth?.connectedCount ?? 0); post: Lang.t("connected") }
    Reach { id: list; focus: true }
}
