import QtQuick
import QtQuick.Layouts
// Common frame of a panel: serif title, quiet note on the right, content below.
FocusScope {
    id: b
    property string title
    property string note
    property color noteColor: Style.soft
    property real contentWidth: 336
    default property alias content: col.data
    property alias spacing: col.spacing
    implicitWidth: contentWidth + 48
    implicitHeight: col.implicitHeight + 24 + 20 + 24
    RowLayout {
        id: head
        x: 24; y: 18; width: b.contentWidth; height: 28
        Label { text: b.title; font.family: Style.serif; font.pixelSize: 20; font.weight: Font.Medium; Layout.fillWidth: true }
        Label { text: b.note; font.pixelSize: 13; color: b.noteColor }
    }
    ColumnLayout { id: col; x: 24; y: 60; width: b.contentWidth; spacing: 16 }
    Binding { target: b; property: "implicitHeight"; value: col.implicitHeight + 60 + 24 }
}
