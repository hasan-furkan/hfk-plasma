import QtQuick
// The one large figure of a panel.
Item {
    id: h
    property string value
    property string unit
    property string caption
    property bool unitFirst: false
    property int size: 56
    implicitWidth: line.width; implicitHeight: 56
    Row {
        id: line
        y: -8; x: -3; spacing: h.unitFirst ? 3 : 8
        layoutDirection: h.unitFirst ? Qt.RightToLeft : Qt.LeftToRight
        Label { id: v; text: h.value; font.pixelSize: h.size; font.weight: Font.Light; font.letterSpacing: -2 }
        Label { visible: h.value !== "–"; text: h.unit; font.pixelSize: 21; font.weight: Font.Light; color: Style.soft; anchors.baseline: v.baseline }
    }
}
