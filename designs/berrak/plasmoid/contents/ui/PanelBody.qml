import QtQuick
// Common frame of a panel: name on the left, one fact on the right, content below. 28 px of air on every side.
FocusScope {
    id: b
    focus: true
    property string title
    property string note
    property real inner: 324
    property int side: 28
    default property alias content: col.data
    property alias spacing: col.spacing
    property real tail: 28
    implicitWidth: inner + 2 * side
    implicitHeight: col.y + col.implicitHeight + tail
    Label { x: b.side; y: b.side - 4; height: 20; verticalAlignment: Text.AlignVCenter; text: b.title; font.weight: Font.Medium }
    Label { x: b.side; y: b.side - 4; height: 20; width: b.inner; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: b.note; color: Style.soft }
    Column { id: col; x: b.side; y: b.side + 32; width: b.inner; spacing: 20 }
}
