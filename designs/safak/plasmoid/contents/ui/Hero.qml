import QtQuick
// Upper part of a panel: the piece of the dock seen large. A figure in the dark, light on the horizon below it.
Item {
    id: h
    property string title
    property string note
    property string figure
    property string unit
    property string caption
    property alias value: sky.value
    property alias reach: sky.reach
    property alias strength: sky.strength
    property alias radius: sky.radius
    property int side: 24
    property real size: 54
    property bool alone: false          // nothing follows below: the lower corners are round too
    default property alias content: over.data
    height: 164
    Sky { id: sky; anchors.fill: parent; radius: 24; footRadius: h.alone ? radius : 0; rim: false; reach: 0.56; high: "#192338"; low: "#101827" }
    Rectangle { visible: !h.alone; anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Style.line }
    Item { id: over; anchors.fill: parent }
    Label { x: h.side; y: h.side - 4; text: h.title; font.pixelSize: 15; font.weight: Font.Medium; color: "#d5d9e2" }
    Label { anchors.right: parent.right; anchors.rightMargin: h.side; y: h.side - 3; text: h.note; font.pixelSize: 14; color: Style.soft }
    Label { id: fig; x: h.side - 2; y: h.side + 16; width: Math.min(implicitWidth, h.width - 2 * h.side + 4); height: 65; verticalAlignment: Text.AlignVCenter; text: h.figure; font.pixelSize: h.size; font.weight: Font.Light; font.letterSpacing: -1 }
    Label { x: fig.x + fig.width + 8; anchors.baseline: fig.baseline; text: h.unit; font.pixelSize: 22; font.weight: Font.Light; color: "#d3d3dc" }
    Label { anchors.right: parent.right; anchors.rightMargin: h.side; anchors.baseline: fig.baseline; text: h.caption; font.pixelSize: 14; color: Style.soft }
}
