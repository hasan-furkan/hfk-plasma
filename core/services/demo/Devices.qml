import QtQuick
import "../../i18n.js" as Lang
// Made-up values of core/services/Devices.qml.
QtObject {
    property bool wanted: false
    property var items: [{ id: "a", name: "USB stick", icon: "drive-removable-media-usb", mounted: true, free: 41 * 1073741824, total: 57 * 1073741824, busy: false, state: "", message: "" },
        { id: "b", name: "Backup disk", icon: "drive-harddisk-usb", mounted: false, free: NaN, total: 931 * 1073741824, busy: false, state: "safe", message: "" },
        { id: "c", name: "Camera card", icon: "media-flash-sd-mmc", mounted: true, free: 2 * 1073741824, total: 29 * 1073741824, busy: false, state: "failed", message: Lang.t("A program is using this device.") }]
    readonly property int count: items.length
    function set(id, more) { items = items.map(d => d.id === id ? Object.assign({}, d, more) : d) }
    function open(id) { set(id, { mounted: true, state: "", message: "" }) }
    function remove(id) { set(id, { mounted: false, state: "safe", message: "", free: NaN }) }
}
