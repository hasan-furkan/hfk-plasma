import QtQuick
import "parts" as Parts
import "../i18n.js" as Lang
// Plugged-in drives: free space, open, safe removal and its result. Contents of a panel.
Base {
    id: c
    required property var look
    required property var data
    property int maxHeight: 460
    readonly property var service: data.devices
    implicitWidth: 380; implicitHeight: column.implicitHeight
    Binding { target: c.service; property: "wanted"; value: c.visible; when: c.service !== null }
    Component.onDestruction: if (service) service.wanted = false
    function note(d) {
        if (d.state === "safe") return Lang.t("Safe to remove")
        if (d.state === "failed") return d.message || Lang.t("Could not remove it. A program may be using this device.")
        if (d.state === "removing") return Lang.t("Finishing writing, do not unplug")
        if (d.state === "opening") return Lang.t("Opening")
        if (!d.mounted) return isNaN(d.total) ? Lang.t("Not mounted") : Lang.t("Not mounted") + " · " + data.gb(d.total)
        return isNaN(d.free) ? Lang.t("Mounted") : Lang.t("{free} free of {total}", { free: data.gb(d.free), total: data.gb(d.total) })
    }
    Column {
        id: column
        width: parent.width; spacing: c.look.gap
        Item { width: parent.width; height: c.look.control; Text { text: Lang.t("Devices"); x: c.look.pad; anchors.verticalCenter: parent.verticalCenter; color: c.look.text; font { family: c.look.titleFont; features: c.look.features; pixelSize: c.look.titleSize } } }
        Parts.Txt { look: c.look; visible: (c.service?.count ?? 0) === 0; width: parent.width; topPadding: 20; bottomPadding: 26; horizontalAlignment: Text.AlignHCenter; color: c.look.soft; text: c.service ? Lang.t("No devices plugged in") : Lang.t("Devices cannot be read") }
        Parts.Scroll {
            look: c.look; width: parent.width; maxHeight: Math.max(120, c.maxHeight - y)
            Parts.Each {
                id: list
                items: c.service?.items ?? []
                delegate: Column {
                    id: d
                    required property string key
                    readonly property var it: list.of(key)
                    readonly property bool gauge: !!it && it.mounted && !isNaN(it.free) && it.total > 0
                    width: parent?.width ?? 0
                    Parts.Row {
                        look: c.look; width: parent.width; icon: d.it?.icon ?? ""; title: d.it?.name ?? ""; whole: true; note: d.it ? c.note(d.it) : ""; busy: d.it?.busy ?? false
                        noteColor: d.it?.state === "failed" ? c.look.alarm : d.it?.state === "safe" ? c.look.accent : c.look.soft
                        onClicked: if (d.it && !d.it.busy) c.service.open(d.key)
                        Parts.Button { look: c.look; quiet: true; visible: !!d.it?.mounted && !d.it.busy; icon: "media-eject-symbolic"; label: Lang.t("Safely remove"); anchors.verticalCenter: parent.verticalCenter; onClicked: c.service.remove(d.key) }
                    }
                    Rectangle {
                        visible: d.gauge; x: c.look.pad * 2 + c.look.iconSize; width: parent.width - x - c.look.pad; height: 4; radius: 2; color: c.look.groove
                        Rectangle { readonly property real used: d.gauge ? 1 - d.it.free / d.it.total : 0; width: parent.width * used; height: 4; radius: 2; color: used > 0.92 ? c.look.alarm : c.look.accent }
                    }
                    Item { width: 1; height: c.look.gap }
                }
            }
        }
    }
}
