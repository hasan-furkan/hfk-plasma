import QtQuick
// Common ground of a panel: name on the left, one quiet fact on the right, content below.
FocusScope {
    focus: true
    id: b
    property string title
    property string note
    property real inner: 336
    property int side: 28
    property alias spacing: col.spacing
    default property alias content: col.data
    implicitWidth: inner + 2 * side
    implicitHeight: col.y + col.height + side
    Txt { x: b.side; y: b.side - 3; text: b.title; font.pixelSize: 16 }
    Txt { anchors.right: parent.right; anchors.rightMargin: b.side; y: b.side - 1; width: Math.min(implicitWidth, b.inner * 0.62); text: b.note; color: Style.soft; font.pixelSize: 14; font.weight: Font.Normal }
    Column { id: col; x: b.side; y: b.side + 40; width: b.inner; spacing: 24 }
}
