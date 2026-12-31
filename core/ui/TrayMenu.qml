import QtQuick
import org.kde.kirigami as Kirigami
import "parts" as Parts
import "../i18n.js" as Lang
// The menu of a background program, drawn in the look of the theme. Submenus open in place, with a way back. No ground of its own.
Item {
    id: m
    required property var look
    property var menu: null             // the item's `menu`
    property string title: ""
    property int maxHeight: 600
    property var path: []               // ids of the submenus we are in
    readonly property var here: { let l = menu?.entries ?? []; for (const id of path) l = l.find(e => e.id === id || e.title === id)?.submenu ?? []; return l }
    readonly property var above: { let l = menu?.entries ?? [], e = null; for (const id of path) { e = l.find(e => e.id === id || e.title === id); l = e?.submenu ?? [] } return e }
    signal done()
    implicitWidth: look.menuWidth; implicitHeight: Math.min(maxHeight, column.implicitHeight + 12)
    onMenuChanged: if (path.length) path = []
    onPathChanged: Qt.callLater(() => { forceActiveFocus(); first() })     // the row the keyboard was on is gone
    function first() { for (let i = 0; i < rows.count; ++i) { const r = rows.itemAt(i); if (r.usable) { r.forceActiveFocus(Qt.TabFocusReason); return } } }
    function back() { if (path.length) path = path.slice(0, -1); else done() }
    Keys.onEscapePressed: back()
    Keys.onLeftPressed: if (path.length) back()
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    function step(by) {
        const n = rows.count; let at = -1
        for (let i = 0; i < n; ++i) if (rows.itemAt(i).activeFocus) at = i
        for (let k = 1; k <= n; ++k) { const r = rows.itemAt(((at < 0 && by < 0 ? 0 : at) + by * k + n * 2) % n); if (r.usable) { r.forceActiveFocus(Qt.TabFocusReason); return } }
    }
    Flickable {
        anchors { fill: parent; margins: 6 } contentHeight: column.implicitHeight; clip: contentHeight > height; interactive: contentHeight > height; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: column
            width: parent.width
            Line { visible: m.path.length > 0; text: m.above?.title ?? ""; lead: "go-previous-symbolic"; strong: true; onChosen: m.back() }
            Parts.Txt { look: m.look; small: true; visible: m.title !== "" && !m.path.length; text: m.title; color: m.look.faint; height: visible ? m.look.menuRow - 4 : 0; leftPadding: m.look.pad }
            Parts.Txt { look: m.look; visible: !m.here.length; color: m.look.soft; height: visible ? m.look.menuRow : 0; leftPadding: m.look.pad; text: m.menu?.busy ? Lang.t("Loading the menu") : m.menu?.failed ? Lang.t("This program has no menu") : Lang.t("Empty") }
            Repeater {
                id: rows
                model: m.here
                delegate: Line {
                    required property var modelData
                    text: modelData.title; line: modelData.separator; usable: modelData.enabled && !line; opens: !!modelData.submenu
                    lead: modelData.kind ? (modelData.checked ? (modelData.kind === "radio" ? "radio" : "checkmark-symbolic") : "") : modelData.icon
                    room: m.here.some(e => e.kind || e.icon)
                    onChosen: {
                        if (opens) { modelData.fill(); m.path = [...m.path, modelData.id ?? modelData.title]; return }
                        modelData.trigger(); m.done()
                    }
                }
            }
        }
    }
    component Line: Rectangle {
        id: l
        property string text
        property string lead: ""
        property bool line: false
        property bool usable: true
        property bool opens: false
        property bool strong: false
        property bool room: lead !== ""
        signal chosen()
        width: column.width; height: line ? 11 : m.look.menuRow; radius: m.look.radius
        color: !usable ? "transparent" : area.pressed ? m.look.press : area.containsMouse || activeFocus ? m.look.hover : "transparent"
        Keys.onReturnPressed: if (usable) chosen()
        Keys.onEnterPressed: if (usable) chosen()
        Keys.onSpacePressed: if (usable) chosen()
        Keys.onRightPressed: if (opens) chosen()
        Accessible.role: line ? Accessible.Separator : Accessible.MenuItem; Accessible.name: text
        Rectangle { visible: l.line; anchors { left: parent.left; right: parent.right; margins: m.look.pad; verticalCenter: parent.verticalCenter } height: 1; color: m.look.line }
        MouseArea { id: area; anchors.fill: parent; enabled: l.usable; hoverEnabled: true; onClicked: l.chosen() }
        Rectangle { visible: l.lead === "radio"; width: 7; height: 7; radius: 4; color: m.look.accent; x: m.look.pad + 5; anchors.verticalCenter: parent.verticalCenter }
        Kirigami.Icon { visible: l.lead !== "" && l.lead !== "radio"; source: visible ? l.lead : ""; width: 17; height: 17; x: m.look.pad; anchors.verticalCenter: parent.verticalCenter; color: l.lead.startsWith("checkmark") ? m.look.accent : m.look.text; isMask: l.lead.endsWith("-symbolic"); opacity: l.usable ? 1 : m.look.dim }
        Parts.Txt { visible: !l.line; look: m.look; text: l.text; font.weight: l.strong ? Font.DemiBold : Font.Normal; opacity: l.usable ? 1 : m.look.dim; anchors { left: parent.left; leftMargin: m.look.pad + (l.room ? 27 : 0); right: parent.right; rightMargin: m.look.pad + (l.opens ? 20 : 0); verticalCenter: parent.verticalCenter } }
        Kirigami.Icon { visible: l.opens; source: "go-next-symbolic"; isMask: true; color: m.look.soft; width: 14; height: 14; anchors { right: parent.right; rightMargin: m.look.pad; verticalCenter: parent.verticalCenter } }
    }
}
