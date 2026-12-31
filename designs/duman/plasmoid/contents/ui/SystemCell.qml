import QtQuick
import QtQuick.Layouts
// One value of the system piece: sign, main figure and, below it, the second one. Its width depends only on `widest` and `subWidest`.
Item {
    id: c
    property string part
    property string label
    property string glyph
    property color tint
    property string text
    property string widest: Style.pct(88)     // "100%" may use part of the gap on its right
    property string sub
    property string subWidest
    property bool alarm: false               // the main figure needs attention
    property bool subAlarm: false
    property bool quiet: false
    property var piece
    // measured in the bold cut, so that attention does not move the dock either
    readonly property TextMetrics mainRoom: TextMetrics { font.family: Style.sans; font.pixelSize: 15; font.weight: Font.DemiBold; text: c.widest }
    readonly property TextMetrics subRoom: TextMetrics { font.family: Style.sans; font.pixelSize: 12; font.weight: Font.DemiBold; text: c.subWidest }
    readonly property int room: Math.ceil(Math.max(mainRoom.advanceWidth, subRoom.advanceWidth))
    readonly property bool urgent: alarm || subAlarm
    readonly property bool shown: piece.open && piece.dock.part === part
    implicitWidth: r.implicitWidth + 28
    Layout.preferredWidth: implicitWidth; Layout.preferredHeight: 46
    Accessible.role: Accessible.Button
    Accessible.name: label + " " + text + (sub ? ", " + sub : "")
    Rectangle {
        anchors { fill: parent; topMargin: 5; bottomMargin: 5; leftMargin: 1; rightMargin: 1 } radius: 18
        color: c.urgent ? Style.alpha(Style.alarm, c.shown || m.containsMouse ? 0.34 : 0.24) : Qt.rgba(1, 1, 1, c.shown ? 0.12 : m.pressed ? 0.05 : m.containsMouse ? 0.08 : 0)
        border.width: c.urgent ? 1 : 0; border.color: Style.alpha(Style.alarm, 0.65)
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    RowLayout {
        id: r
        anchors.centerIn: parent; spacing: 6
        Glyph { name: c.glyph; color: c.urgent ? "#f0a08c" : c.tint; Layout.preferredWidth: 17; Layout.preferredHeight: 17 }
        ColumnLayout {
            spacing: -3
            Figure { text: c.text; widest: c.widest; font.weight: c.quiet && !c.alarm ? Font.Normal : Font.DemiBold; color: c.alarm ? "#ffc4b4" : c.quiet ? Style.soft : Style.text; Layout.preferredWidth: c.room }
            Label { visible: c.sub !== ""; text: c.sub; font.pixelSize: 12; font.weight: c.subAlarm ? Font.DemiBold : Font.Normal; elide: Text.ElideNone; color: c.subAlarm ? "#ffc4b4" : c.quiet && !c.alarm ? Style.faint : Style.soft; Layout.preferredWidth: c.room }
        }
    }
    MouseArea {
        id: m
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (containsMouse) c.piece.dock.rest(c.part)
        onClicked: c.piece.dock.toggle(c.part)
    }
}
