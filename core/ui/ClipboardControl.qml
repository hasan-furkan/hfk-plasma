import QtQuick
import org.kde.kirigami as Kirigami
import "parts" as Parts
import "../i18n.js" as Lang
// Clipboard history: search, click to take, delete one, clear all. Contents of a panel.
Base {
    id: c
    required property var look
    required property var data
    property int maxHeight: 520
    readonly property var service: data.clipboard
    property bool sure: false           // asked before clearing
    signal taken()                      // the theme may close the panel
    implicitWidth: 380; implicitHeight: column.implicitHeight
    Binding { target: c.service; property: "wanted"; value: c.visible; when: c.service !== null }
    Component.onDestruction: if (service) { service.wanted = false; service.query = "" }
    onVisibleChanged: { sure = false; if (visible) { find.clear(); find.take() } }
    Component.onCompleted: find.take()
    Column {
        id: column
        width: parent.width; spacing: c.look.gap
        Item {
            width: parent.width; height: c.look.control
            Text { text: Lang.t("Clipboard"); x: c.look.pad; anchors.verticalCenter: parent.verticalCenter; color: c.look.text; font { family: c.look.titleFont; features: c.look.features; pixelSize: c.look.titleSize } }
            Row {
                anchors { right: parent.right; rightMargin: c.look.pad / 2 } spacing: 4
                Parts.Button { look: c.look; quiet: true; visible: !c.sure && (c.service?.count ?? 0) > 0; text: Lang.t("Clear"); onClicked: c.sure = true }
                Parts.Button { look: c.look; quiet: true; visible: c.sure; text: Lang.t("Cancel"); onClicked: c.sure = false }
                Parts.Button { look: c.look; danger: true; visible: c.sure; text: Lang.t("Delete all"); onClicked: { c.service.clear(); c.sure = false } }
            }
        }
        Parts.Field {
            id: find
            look: c.look; width: parent.width - c.look.pad * 2; x: c.look.pad; icon: "search-symbolic"; placeholder: Lang.t("Search the clipboard"); escapes: text !== ""
            onTextChanged: if (c.service) c.service.query = text
            onCancelled: clear()
            onAccepted: { const first = (c.service?.entries ?? [])[0]; if (first) c.use(first.id) }
            Keys.onDownPressed: c.go(0)
        }
        Parts.Txt { look: c.look; visible: (c.service?.entries ?? []).length === 0; width: parent.width; topPadding: 24; bottomPadding: 28; horizontalAlignment: Text.AlignHCenter; color: c.look.soft
            text: !c.service ? Lang.t("Clipboard history not available") : find.text ? Lang.t("No matching entries") : Lang.t("The clipboard is empty") }
        ListView {
            id: list
            width: parent.width; height: Math.min(contentHeight, Math.max(120, c.maxHeight - y)); visible: count > 0; clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
            model: c.service?.entries ?? []
            onModelChanged: if (c.next >= 0) { const n = c.next; c.next = -1; Qt.callLater(() => { if (count) c.go(Math.min(n, count - 1)); else find.take() }) }
            delegate: Rectangle {
                id: r
                required property var modelData
                required property int index
                readonly property bool image: modelData.kind === "image"
                readonly property string shown: modelData.kind === "files" ? decodeURIComponent(modelData.text).split(/\s*\n\s*/).map(f => f.replace(/^.*\//, "")).join(", ") : modelData.text.trim().replace(/[ \t]+/g, " ")
                width: ListView.view.width; height: Math.max(c.look.row, (image ? 76 : label.implicitHeight) + 20); radius: c.look.radius
                color: area.pressed ? c.look.press : area.containsMouse || drop.hovered ? c.look.hover : "transparent"
                border.width: activeFocus ? 1 : 0; border.color: c.look.focus
                activeFocusOnTab: true
                Keys.onReturnPressed: c.use(modelData.id)
                Keys.onDeletePressed: { c.next = index; c.service.remove(modelData.id) }
                Keys.onDownPressed: c.go(index + 1)
                Keys.onUpPressed: if (index === 0) find.take(); else c.go(index - 1)
                Accessible.role: Accessible.Button; Accessible.name: image ? Lang.t("Image") : shown
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.use(r.modelData.id) }
                Rectangle { visible: r.modelData.current; width: 6; height: 6; radius: 3; color: c.look.accent; x: 3; anchors.verticalCenter: parent.verticalCenter }
                Kirigami.Icon { id: kind; visible: r.modelData.kind === "files"; source: "document-multiple-symbolic"; isMask: true; color: c.look.soft; width: 18; height: 18; x: c.look.pad + 4; anchors.verticalCenter: parent.verticalCenter }
                Parts.Txt { id: label; look: c.look; visible: !r.image; text: r.shown; anchors { left: parent.left; leftMargin: c.look.pad + 4 + (kind.visible ? 28 : 0); right: parent.right; rightMargin: c.look.control + 8; verticalCenter: parent.verticalCenter } wrapMode: Text.WrapAtWordBoundaryOrAnywhere; maximumLineCount: 3; color: r.modelData.current ? c.look.accent : c.look.text }
                Kirigami.Icon { id: photo; visible: r.image; source: r.image ? r.modelData.picture : ""; width: 130; height: 76; x: c.look.pad + 4; anchors.verticalCenter: parent.verticalCenter }
                Parts.Txt { look: c.look; small: true; visible: r.image; text: Lang.t("Image") + "\n" + r.modelData.size; anchors { left: photo.right; leftMargin: c.look.pad; verticalCenter: parent.verticalCenter } }
                HoverHandler { id: drop }
                Parts.Button { look: c.look; quiet: true; icon: "edit-delete-symbolic"; label: Lang.t("Delete"); visible: drop.hovered || r.activeFocus || activeFocus; anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } onClicked: c.service.remove(r.modelData.id) }
            }
            Rectangle { visible: list.contentHeight > list.height; anchors.right: parent.right; width: c.look.scrollWidth; radius: width / 2; color: c.look.press; height: Math.max(24, list.height * list.visibleArea.heightRatio); y: list.visibleArea.yPosition * list.height }
        }
    }
    property int next: -1               // the row the keyboard goes to after a deletion
    function go(i) { if (i < 0 || i >= list.count) return; list.positionViewAtIndex(i, ListView.Contain); list.itemAtIndex(i)?.forceActiveFocus(Qt.TabFocusReason) }
    function use(id) { service.take(id); taken() }
}
