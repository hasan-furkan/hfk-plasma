import QtQuick
import QtQuick as QQ
// Heading above a group of rows, with optional controls at the right (default children).
Item {
    id: s
    required property var look
    property string title: ""
    default property alias trailing: right.data
    implicitWidth: 320; implicitHeight: Math.max(look.control, label.implicitHeight)
    Txt { id: label; look: s.look; small: true; color: s.look.faint; text: s.title; anchors { left: parent.left; leftMargin: s.look.pad; right: right.left; verticalCenter: parent.verticalCenter } Accessible.role: Accessible.Heading; Accessible.name: s.title }
    QQ.Row { id: right; spacing: s.look.gap; anchors { right: parent.right; rightMargin: s.look.pad; verticalCenter: parent.verticalCenter } }
}
